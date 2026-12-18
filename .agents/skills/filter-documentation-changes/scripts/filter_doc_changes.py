#!/usr/bin/env python3
"""Determine whether changes to Modelica (.mo) files are documentation-only.

This module and CLI flag all changes between two versions (git branches, commits,
working tree, or file/directory pairs) and identify which Modelica models have
changes *exclusively* in documentation:
  1. HTML ``info`` and ``revisions`` sections inside ``Documentation(...)``
     annotations.
  2. Documentation strings (``string_comment``) of ``constant``, ``parameter``,
     variable, or class (``model``, ``block``, ``package``, ``connector``,
     ``record``, ``type``, ``function``) instantiation clauses (including
     ``replaceable`` short-class/component clauses and ``constrainedby`` comments).
  3. Modelica source comments (``// ...`` and ``/* ... */``) and non-semantic
     whitespace, unless ``--disallow-code-comments`` is specified.

Optionally, ``--include-class-comments`` also treats class definition header
description strings (e.g., ``model MyModel "Summary"``) and ``enumeration``
literal descriptions as documentation-only.

Parsing follows a 3-tier cascade:
  1. Pure-Python Modelica Concrete Syntax (MLS 3.6 Appendix B) lexer &
     recursive-descent parser (zero external dependencies; runs in parallel).
  2. OpenModelica (OMEdit) MCP server (``http://localhost:3000/mcp``) if Tier 1
     cannot parse a file.
  3. OpenModelica compiler CLI (``omc``) using isolated ``.mos`` scripts if
     both Tier 1 and Tier 2 are unavailable or fail.
"""

from __future__ import annotations

import argparse
from concurrent.futures import ProcessPoolExecutor, as_completed
from dataclasses import asdict, dataclass, field
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import threading
import urllib.error
import urllib.request
import uuid
from typing import Any, Callable, Iterable, Optional, Sequence


# ---------------------------------------------------------------------------
# Modelica Lexical Specification (MLS 3.6 Appendix B.1)
# ---------------------------------------------------------------------------

MODELICA_KEYWORDS: frozenset[str] = frozenset({
    "algorithm", "and", "annotation", "block", "break", "class", "connect",
    "connector", "constant", "constrainedby", "der", "discrete", "each",
    "else", "elseif", "elsewhen", "encapsulated", "end", "enumeration",
    "equation", "expandable", "extends", "external", "false", "final", "flow",
    "for", "function", "if", "import", "impure", "in", "initial", "inner",
    "input", "loop", "model", "not", "operator", "or", "outer", "output",
    "package", "parameter", "partial", "protected", "public", "pure", "record",
    "redeclare", "replaceable", "return", "stream", "then", "true", "type",
    "when", "while", "within",
})

BUILTIN_SCALAR_TYPES: frozenset[str] = frozenset({
    "Real", "Integer", "Boolean", "String",
})

CLASS_PREFIX_STARTERS: frozenset[str] = frozenset({
    "encapsulated", "partial", "class", "model", "operator", "record",
    "block", "expandable", "connector", "type", "package", "pure",
    "impure", "function",
})

TWO_CHAR_OPS: frozenset[str] = frozenset({
    ":=", ".+", ".-", ".*", "./", ".^", "==", "<>", "<=", ">=",
})

SINGLE_CHAR_OPS: frozenset[str] = frozenset({
    "(", ")", "[", "]", "{", "}", ".", ",", ";", ":", "=",
    "+", "-", "*", "/", "^", "<", ">",
})


class ModelicaParseError(Exception):
    """Raised when the pure-Python Modelica lexer or parser fails."""

    def __init__(self, message: str, line: int = 0, col: int = 0) -> None:
        self.line = line
        self.col = col
        loc = f" at line {line}, col {col}" if line > 0 else ""
        super().__init__(f"{message}{loc}")


class MCPUnavailableError(Exception):
    """Raised when the OpenModelica MCP server is unreachable or unsupported."""


@dataclass(frozen=True)
class Token:
    """A lexical token in a Modelica source file."""

    kind: str       # 'KEYWORD', 'IDENT', 'STRING', 'NUMBER', 'OP', 'EOF'
    text: str
    line: int
    col: int
    index: int
    context: str = ""


@dataclass(frozen=True)
class CodeComment:
    """A Modelica // or /* ... */ source comment."""

    kind: str       # 'LINE' or 'BLOCK'
    text: str
    line: int
    col: int


@dataclass
class ParseOptions:
    """Configuration controlling what counts as documentation-only."""

    include_class_comments: bool = False
    allow_code_comments: bool = True
    parser_mode: str = "auto"  # 'auto', 'python', 'mcp', 'omc'
    mcp_url: str = field(
        default_factory=lambda: os.environ.get(
            "OPENMODELICA_MCP_URL", "http://localhost:3000/mcp"
        )
    )
    omc_bin: str = "omc"


@dataclass
class DocSlot:
    """Captured documentation element in a parsed Modelica file."""

    category: str   # 'html_info', 'html_revisions', 'constant_doc', 'parameter_doc',
                    # 'variable_doc', 'instantiation_doc', 'class_header_doc'
    key: str        # Qualified path/slot identifier for change classification
    value: str      # Evaluated string content


@dataclass
class CanonicalModelicaFile:
    """Canonical non-documentation representation of a parsed Modelica file."""

    class_names: list[str]
    within_name: str
    canonical_tokens: list[Token]
    code_comments: list[CodeComment]
    doc_slots: list[DocSlot]


def unescape_modelica_string(raw_token_text: str) -> str:
    """Evaluate a Modelica STRING token literal into its unescaped string value."""
    # Strip surrounding double quotes
    inner = raw_token_text[1:-1]
    out: list[str] = []
    i = 0
    n = len(inner)
    escape_map = {
        '"': '"',
        "\\": "\\",
        "'": "'",
        "?": "?",
        "a": "\a",
        "b": "\b",
        "f": "\f",
        "n": "\n",
        "r": "\r",
        "t": "\t",
        "v": "\v",
    }
    while i < n:
        ch = inner[i]
        if ch == "\\" and i + 1 < n:
            nxt = inner[i + 1]
            out.append(escape_map.get(nxt, nxt))
            i += 2
        else:
            out.append(ch)
            i += 1
    return "".join(out)


def tokenize_modelica(source: str) -> tuple[list[Token], list[CodeComment]]:
    """Tokenize Modelica source text per MLS 3.6 Appendix B.1.

    Returns ``(tokens, code_comments)``, ending ``tokens`` with an ``EOF`` token.
    """
    tokens: list[Token] = []
    comments: list[CodeComment] = []
    n = len(source)
    i = 0
    line = 1
    col = 1

    # Skip optional UTF-8 BOM
    if source.startswith("\ufeff"):
        i = 1

    while i < n:
        ch = source[i]

        # Whitespace
        if ch in " \t\r\n\f\v":
            if ch == "\n":
                line += 1
                col = 1
            else:
                col += 1
            i += 1
            continue

        # Line comment //
        if ch == "/" and i + 1 < n and source[i + 1] == "/":
            start_i = i
            start_line, start_col = line, col
            i += 2
            col += 2
            while i < n and source[i] != "\n":
                i += 1
                col += 1
            comments.append(
                CodeComment("LINE", source[start_i:i], start_line, start_col)
            )
            continue

        # Block comment /* ... */
        if ch == "/" and i + 1 < n and source[i + 1] == "*":
            start_i = i
            start_line, start_col = line, col
            i += 2
            col += 2
            closed = False
            while i < n:
                if source[i] == "*" and i + 1 < n and source[i + 1] == "/":
                    i += 2
                    col += 2
                    closed = True
                    break
                if source[i] == "\n":
                    line += 1
                    col = 1
                else:
                    col += 1
                i += 1
            if not closed:
                raise ModelicaParseError(
                    "Unterminated /* ... */ block comment", start_line, start_col
                )
            comments.append(
                CodeComment("BLOCK", source[start_i:i], start_line, start_col)
            )
            continue

        # String literal "..."
        if ch == '"':
            start_i = i
            start_line, start_col = line, col
            i += 1
            col += 1
            closed = False
            while i < n:
                c = source[i]
                if c == "\\":
                    if i + 1 >= n:
                        raise ModelicaParseError(
                            "Unterminated escape in string literal",
                            start_line,
                            start_col,
                        )
                    if source[i + 1] == "\n":
                        line += 1
                        col = 1
                    else:
                        col += 2
                    i += 2
                    continue
                if c == '"':
                    i += 1
                    col += 1
                    closed = True
                    break
                if c == "\n":
                    line += 1
                    col = 1
                else:
                    col += 1
                i += 1
            if not closed:
                raise ModelicaParseError(
                    "Unterminated string literal", start_line, start_col
                )
            tokens.append(
                Token(
                    "STRING",
                    source[start_i:i],
                    start_line,
                    start_col,
                    len(tokens),
                )
            )
            continue

        # Quoted identifier '...'
        if ch == "'":
            start_i = i
            start_line, start_col = line, col
            i += 1
            col += 1
            closed = False
            while i < n:
                c = source[i]
                if c == "\\":
                    if i + 1 >= n:
                        raise ModelicaParseError(
                            "Unterminated escape in quoted identifier",
                            start_line,
                            start_col,
                        )
                    i += 2
                    col += 2
                    continue
                if c == "'":
                    i += 1
                    col += 1
                    closed = True
                    break
                if c == "\n":
                    raise ModelicaParseError(
                        "Newline in quoted identifier", start_line, start_col
                    )
                i += 1
                col += 1
            if not closed:
                raise ModelicaParseError(
                    "Unterminated quoted identifier", start_line, start_col
                )
            tokens.append(
                Token(
                    "IDENT",
                    source[start_i:i],
                    start_line,
                    start_col,
                    len(tokens),
                )
            )
            continue

        # Identifier or keyword
        if ch.isalpha() or ch == "_":
            start_i = i
            start_line, start_col = line, col
            while i < n and (source[i].isalnum() or source[i] == "_"):
                i += 1
                col += 1
            word = source[start_i:i]
            kind = "KEYWORD" if word in MODELICA_KEYWORDS else "IDENT"
            tokens.append(Token(kind, word, start_line, start_col, len(tokens)))
            continue

        # Unsigned number
        if ch.isdigit():
            start_i = i
            start_line, start_col = line, col
            while i < n and source[i].isdigit():
                i += 1
                col += 1
            # Decimal fraction, unless followed by elementwise operator (.+, .-, .*, ./, .^)
            if (
                i < n
                and source[i] == "."
                and not (i + 1 < n and source[i : i + 2] in TWO_CHAR_OPS)
            ):
                i += 1
                col += 1
                while i < n and source[i].isdigit():
                    i += 1
                    col += 1
            # Exponent part
            if i < n and source[i] in "eE":
                exp_i, exp_col = i, col
                i += 1
                col += 1
                if i < n and source[i] in "+-":
                    i += 1
                    col += 1
                if i < n and source[i].isdigit():
                    while i < n and source[i].isdigit():
                        i += 1
                        col += 1
                else:
                    # Roll back if not a valid exponent
                    i, col = exp_i, exp_col
            tokens.append(
                Token(
                    "NUMBER",
                    source[start_i:i],
                    start_line,
                    start_col,
                    len(tokens),
                )
            )
            continue

        # Two-character operators
        if i + 1 < n and source[i : i + 2] in TWO_CHAR_OPS:
            op = source[i : i + 2]
            tokens.append(Token("OP", op, line, col, len(tokens)))
            i += 2
            col += 2
            continue

        # Single-character operators / delimiters
        if ch in SINGLE_CHAR_OPS:
            tokens.append(Token("OP", ch, line, col, len(tokens)))
            i += 1
            col += 1
            continue

        raise ModelicaParseError(
            f"Unexpected character {ch!r}", line, col
        )

    tokens.append(Token("EOF", "", line, col, len(tokens)))
    return tokens, comments


# ---------------------------------------------------------------------------
# Modelica Recursive-Descent Parser & Canonicalizer (MLS 3.6 Appendix B.2)
# ---------------------------------------------------------------------------


class _ModelicaParser:
    """Parses Modelica token stream and builds canonical non-doc token sequence."""

    def __init__(
        self,
        tokens: list[Token],
        comments: list[CodeComment],
        options: ParseOptions,
    ) -> None:
        self.tokens = tokens
        self.comments = comments
        self.options = options
        self.pos = 0
        self.in_annotation = 0
        self.scope_stack: list[str] = []
        self.within_name: str = ""
        self.top_class_names: list[str] = []
        self.doc_slots: list[DocSlot] = []

        # Token actions:
        # - excluded_indices: token indices omitted from canonical stream
        # - token_contexts: optional context labels attached to kept tokens
        self.excluded_indices: set[int] = set()
        self.token_contexts: dict[int, str] = {}

    # -- Low-level token helpers --------------------------------------------

    def peek(self, offset: int = 0) -> Token:
        idx = self.pos + offset
        if idx >= len(self.tokens):
            return self.tokens[-1]
        return self.tokens[idx]

    def at(self, kind: str, text: Optional[str] = None, offset: int = 0) -> bool:
        tok = self.peek(offset)
        if tok.kind != kind:
            return False
        if text is not None and tok.text != text:
            return False
        return True

    def at_kw(self, kw: str, offset: int = 0) -> bool:
        tok = self.peek(offset)
        return tok.kind == "KEYWORD" and tok.text == kw

    def at_op(self, op: str, offset: int = 0) -> bool:
        tok = self.peek(offset)
        return tok.kind == "OP" and tok.text == op

    def advance(self, context: str = "") -> Token:
        tok = self.tokens[self.pos]
        if context and tok.index not in self.token_contexts:
            self.token_contexts[tok.index] = context
        if tok.kind != "EOF":
            self.pos += 1
        return tok

    def expect_kw(self, kw: str, context: str = "") -> Token:
        tok = self.peek()
        if tok.kind != "KEYWORD" or tok.text != kw:
            raise ModelicaParseError(
                f"Expected keyword {kw!r}, got {tok.text!r} ({tok.kind})",
                tok.line,
                tok.col,
            )
        return self.advance(context)

    def expect_op(self, op: str, context: str = "") -> Token:
        tok = self.peek()
        if tok.kind != "OP" or tok.text != op:
            raise ModelicaParseError(
                f"Expected {op!r}, got {tok.text!r} ({tok.kind})",
                tok.line,
                tok.col,
            )
        return self.advance(context)

    def expect_ident(self, context: str = "") -> Token:
        tok = self.peek()
        if tok.kind != "IDENT":
            raise ModelicaParseError(
                f"Expected identifier, got {tok.text!r} ({tok.kind})",
                tok.line,
                tok.col,
            )
        return self.advance(context)

    def exclude_range(self, start_idx: int, end_idx: int) -> None:
        for idx in range(start_idx, end_idx):
            self.excluded_indices.add(idx)

    def current_qual_scope(self) -> str:
        parts = [p for p in [self.within_name, *self.scope_stack] if p]
        return ".".join(parts)

    # -- Grammar productions ------------------------------------------------

    def parse(self) -> CanonicalModelicaFile:
        """Parse ``stored_definition`` and build canonical projection."""
        # [ "within" [ name ] ";" ]
        if self.at_kw("within"):
            self.advance("within")
            if not self.at_op(";"):
                self.within_name = self.parse_name("within")
            self.expect_op(";", "within")

        # { [ "final" ] class_definition ";" }
        while not self.at("EOF"):
            if self.at_kw("final"):
                self.advance("class_def")
            cls_name = self.parse_class_definition(is_replaceable_short_slot=False)
            if cls_name:
                qual = (
                    f"{self.within_name}.{cls_name}"
                    if self.within_name
                    else cls_name
                )
                self.top_class_names.append(qual)
            self.expect_op(";", "class_def")

        canonical_tokens = [
            Token(
                kind=t.kind,
                text=t.text,
                line=t.line,
                col=t.col,
                index=t.index,
                context=self.token_contexts.get(t.index, ""),
            )
            for t in self.tokens
            if t.kind != "EOF" and t.index not in self.excluded_indices
        ]

        return CanonicalModelicaFile(
            class_names=self.top_class_names,
            within_name=self.within_name,
            canonical_tokens=canonical_tokens,
            code_comments=self.comments,
            doc_slots=self.doc_slots,
        )

    def parse_name(self, context: str = "") -> str:
        parts: list[str] = []
        if self.at_op("."):
            self.advance(context)
            parts.append("")
        ident = self.expect_ident(context)
        parts.append(ident.text)
        while self.at_op(".") and self.at("IDENT", offset=1):
            self.advance(context)
            nxt = self.expect_ident(context)
            parts.append(nxt.text)
        return ".".join(parts)

    def is_at_class_prefixes(self) -> bool:
        tok = self.peek()
        return tok.kind == "KEYWORD" and tok.text in CLASS_PREFIX_STARTERS

    def parse_class_prefixes(self) -> str:
        """Parse ``class_prefixes`` and return the primary specialization keyword."""
        if self.at_kw("encapsulated"):
            self.advance("class_prefix")
        if self.at_kw("partial"):
            self.advance("class_prefix")

        if self.at_kw("class") or self.at_kw("model") or self.at_kw("block") or self.at_kw("type") or self.at_kw("package"):
            return self.advance("class_prefix").text
        if self.at_kw("expandable"):
            self.advance("class_prefix")
            return self.expect_kw("connector", "class_prefix").text
        if self.at_kw("connector") or self.at_kw("record"):
            return self.advance("class_prefix").text
        if self.at_kw("pure") or self.at_kw("impure"):
            self.advance("class_prefix")
            if self.at_kw("operator"):
                self.advance("class_prefix")
            return self.expect_kw("function", "class_prefix").text
        if self.at_kw("operator"):
            self.advance("class_prefix")
            if self.at_kw("record") or self.at_kw("function"):
                return self.advance("class_prefix").text
            return "operator"
        if self.at_kw("function"):
            return self.advance("class_prefix").text

        tok = self.peek()
        raise ModelicaParseError(
            f"Expected class prefix, got {tok.text!r}", tok.line, tok.col
        )

    def parse_class_definition(self, is_replaceable_short_slot: bool = False) -> str:
        """Parse ``class_definition`` and return defined class identifier."""
        self.parse_class_prefixes()

        # Form 1b: "extends" IDENT [ class_modification ] string_comment composition "end" IDENT
        if self.at_kw("extends"):
            self.advance("class_extends")
            ident = self.expect_ident("class_name")
            if self.at_op("("):
                self.parse_class_modification(context="class_extends_mod")
            self.scope_stack.append(ident.text)
            try:
                self.parse_string_comment(
                    strip=(self.in_annotation == 0 and self.options.include_class_comments),
                    category="class_header_doc",
                    slot_key=f"{self.current_qual_scope()}.__header__",
                    kept_context="class_header_doc",
                )
                self.parse_composition()
                self.expect_kw("end", "class_end")
                end_ident = self.expect_ident("class_end")
                if end_ident.text != ident.text:
                    raise ModelicaParseError(
                        f"Mismatched end identifier {end_ident.text!r} for class {ident.text!r}",
                        end_ident.line,
                        end_ident.col,
                    )
            finally:
                self.scope_stack.pop()
            return ident.text

        ident = self.expect_ident("class_name")

        # Short or der class specifier: IDENT "=" ...
        if self.at_op("="):
            self.advance("short_class")
            if self.at_kw("enumeration"):
                self.advance("enumeration")
                self.expect_op("(", "enumeration")
                if self.at_op(":"):
                    self.advance("enumeration")
                elif not self.at_op(")"):
                    self.scope_stack.append(ident.text)
                    try:
                        self.parse_enum_list()
                    finally:
                        self.scope_stack.pop()
                self.expect_op(")", "enumeration")
                strip_short = self.in_annotation == 0 and (
                    is_replaceable_short_slot or self.options.include_class_comments
                )
                cat = "instantiation_doc" if is_replaceable_short_slot else "class_header_doc"
                self.parse_comment(
                    strip_string=strip_short,
                    category=cat,
                    slot_key=f"{self.current_qual_scope()}.{ident.text}",
                    kept_context=cat,
                )
                return ident.text

            if self.at_kw("der"):
                self.advance("der_class")
                self.expect_op("(", "der_class")
                self.parse_name("der_class")
                self.expect_op(",", "der_class")
                self.expect_ident("der_class")
                while self.at_op(","):
                    self.advance("der_class")
                    self.expect_ident("der_class")
                self.expect_op(")", "der_class")
                strip_der = self.in_annotation == 0 and (
                    is_replaceable_short_slot or self.options.include_class_comments
                )
                cat = "instantiation_doc" if is_replaceable_short_slot else "class_header_doc"
                self.parse_comment(
                    strip_string=strip_der,
                    category=cat,
                    slot_key=f"{self.current_qual_scope()}.{ident.text}",
                    kept_context=cat,
                )
                return ident.text

            # IDENT "=" base_prefix type_specifier [ array_subscripts ] [ class_modification ] comment
            self.parse_type_prefix()
            self.parse_name("short_class_target")
            if self.at_op("["):
                self.parse_array_subscripts("short_class_dims")
            if self.at_op("("):
                self.parse_class_modification(context="short_class_mod")
            strip_short = self.in_annotation == 0 and (
                is_replaceable_short_slot or self.options.include_class_comments
            )
            cat = "instantiation_doc" if is_replaceable_short_slot else "class_header_doc"
            self.parse_comment(
                strip_string=strip_short,
                category=cat,
                slot_key=f"{self.current_qual_scope()}.{ident.text}",
                kept_context=cat,
            )
            return ident.text

        # Form 1a: IDENT string_comment composition "end" IDENT
        self.scope_stack.append(ident.text)
        try:
            self.parse_string_comment(
                strip=(self.in_annotation == 0 and self.options.include_class_comments),
                category="class_header_doc",
                slot_key=f"{self.current_qual_scope()}.__header__",
                kept_context="class_header_doc",
            )
            self.parse_composition()
            self.expect_kw("end", "class_end")
            end_ident = self.expect_ident("class_end")
            if end_ident.text != ident.text:
                raise ModelicaParseError(
                    f"Mismatched end identifier {end_ident.text!r} for class {ident.text!r}",
                    end_ident.line,
                    end_ident.col,
                )
        finally:
            self.scope_stack.pop()
        return ident.text

    def parse_enum_list(self) -> None:
        self.parse_enumeration_literal()
        while self.at_op(","):
            self.advance("enumeration")
            self.parse_enumeration_literal()

    def parse_enumeration_literal(self) -> None:
        lit = self.expect_ident("enum_literal")
        self.parse_comment(
            strip_string=(self.in_annotation == 0 and self.options.include_class_comments),
            category="class_header_doc",
            slot_key=f"{self.current_qual_scope()}.{lit.text}",
            kept_context="enum_literal_doc",
        )

    def parse_composition(self) -> None:
        self.parse_element_list()

        while True:
            if self.at_kw("public") or self.at_kw("protected"):
                self.advance("visibility")
                self.parse_element_list()
            elif self.at_kw("equation"):
                self.advance("equation_section")
                self.parse_equation_section()
            elif self.at_kw("initial") and self.at_kw("equation", offset=1):
                self.advance("equation_section")
                self.advance("equation_section")
                self.parse_equation_section()
            elif self.at_kw("algorithm"):
                self.advance("algorithm_section")
                self.parse_algorithm_section()
            elif self.at_kw("initial") and self.at_kw("algorithm", offset=1):
                self.advance("algorithm_section")
                self.advance("algorithm_section")
                self.parse_algorithm_section()
            elif self.at_kw("external"):
                self.advance("external")
                if self.at("STRING"):
                    self.advance("external_lang")
                # Optional [ component_reference "=" ] IDENT "(" [ expression_list ] ")"
                if not self.at_kw("annotation") and not self.at_op(";"):
                    self.parse_external_function_call()
                if self.at_kw("annotation"):
                    self.parse_annotation_clause(standalone_semicolon=False)
                self.expect_op(";", "external")
            elif self.at_kw("annotation"):
                self.parse_annotation_clause(standalone_semicolon=True)
            else:
                break

    def parse_external_function_call(self) -> None:
        saved_pos = self.pos
        # Check if there is `component_reference "="`
        try:
            self.parse_component_reference("external_call")
            if self.at_op("="):
                self.advance("external_call")
            else:
                self.pos = saved_pos
        except ModelicaParseError:
            self.pos = saved_pos

        self.expect_ident("external_call")
        self.expect_op("(", "external_call")
        if not self.at_op(")"):
            self.parse_expression_list("external_call")
        self.expect_op(")", "external_call")

    def _at_section_boundary(self) -> bool:
        tok = self.peek()
        if tok.kind == "EOF":
            return True
        if tok.kind == "KEYWORD":
            if tok.text in {
                "public",
                "protected",
                "equation",
                "algorithm",
                "external",
                "end",
            }:
                return True
            if tok.text == "initial" and self.peek(1).kind == "KEYWORD" and self.peek(1).text in {"equation", "algorithm"}:
                return True
        return False

    def parse_element_list(self) -> None:
        while not self._at_section_boundary():
            if self.at_kw("annotation"):
                self.parse_annotation_clause(standalone_semicolon=True)
                continue
            self.parse_element()
            self.expect_op(";", "element")

    def parse_element(self) -> None:
        if self.at_kw("import"):
            self.parse_import_clause()
            return

        if self.at_kw("extends"):
            self.parse_extends_clause()
            return

        has_redeclare = False
        has_replaceable = False
        while self.peek().kind == "KEYWORD" and self.peek().text in {
            "redeclare",
            "final",
            "inner",
            "outer",
            "replaceable",
        }:
            kw = self.advance("element_prefix").text
            if kw == "redeclare":
                has_redeclare = True
            elif kw == "replaceable":
                has_replaceable = True

        if self.is_at_class_prefixes():
            cls_name = self.parse_class_definition(
                is_replaceable_short_slot=(has_replaceable or has_redeclare)
            )
            slot_name = cls_name
        else:
            slot_name = self.parse_component_clause()

        if self.at_kw("constrainedby"):
            self.parse_constraining_clause(
                slot_key=f"{self.current_qual_scope()}.{slot_name}.__constrainedby__"
            )

    def parse_import_clause(self) -> None:
        self.expect_kw("import", "import")
        if self.at("IDENT") and self.at_op("=", offset=1):
            self.advance("import")
            self.advance("import")
            self.parse_name("import")
        else:
            # Manual dotted-name scan so we can also handle `.*` or `.{a, b}`
            if self.at_op("."):
                self.advance("import")
            self.expect_ident("import")
            while True:
                if self.at_op(".*"):
                    self.advance("import")
                    break
                if self.at_op(".") and self.at_op("*", offset=1):
                    self.advance("import")
                    self.advance("import")
                    break
                if self.at_op(".") and self.at_op("{", offset=1):
                    self.advance("import")
                    self.advance("import")
                    self.expect_ident("import")
                    while self.at_op(","):
                        self.advance("import")
                        self.expect_ident("import")
                    self.expect_op("}", "import")
                    break
                if self.at_op(".") and self.at("IDENT", offset=1):
                    self.advance("import")
                    self.expect_ident("import")
                else:
                    break
        # import comments are not constant/parameter/variable/instantiation docs
        self.parse_comment(
            strip_string=False,
            category="import_doc",
            slot_key=f"{self.current_qual_scope()}.__import__",
            kept_context="import_doc",
        )

    def parse_extends_clause(self) -> None:
        self.expect_kw("extends", "extends")
        self.parse_name("extends")
        if self.at_op("("):
            self.parse_class_modification(context="extends_mod", allow_break=True)
        if self.at_kw("annotation"):
            self.parse_annotation_clause(standalone_semicolon=False)

    def parse_constraining_clause(self, slot_key: str) -> None:
        self.expect_kw("constrainedby", "constrainedby")
        self.parse_name("constrainedby")
        if self.at_op("("):
            self.parse_class_modification(context="constrainedby_mod")
        self.parse_comment(
            strip_string=(self.in_annotation == 0),
            category="instantiation_doc",
            slot_key=slot_key,
            kept_context="constrainedby_doc",
        )

    def parse_type_prefix(self) -> set[str]:
        prefixes: set[str] = set()
        if self.at_kw("flow") or self.at_kw("stream"):
            prefixes.add(self.advance("type_prefix").text)
        if self.at_kw("discrete") or self.at_kw("parameter") or self.at_kw("constant"):
            prefixes.add(self.advance("type_prefix").text)
        if self.at_kw("input") or self.at_kw("output"):
            prefixes.add(self.advance("type_prefix").text)
        return prefixes

    @staticmethod
    def _classify_component_doc_category(prefixes: set[str], type_name: str) -> str:
        if "constant" in prefixes:
            return "constant_doc"
        if "parameter" in prefixes:
            return "parameter_doc"
        if type_name in BUILTIN_SCALAR_TYPES:
            return "variable_doc"
        return "instantiation_doc"

    def parse_component_clause(self) -> str:
        prefixes = self.parse_type_prefix()
        type_name = self.parse_name("component_type")
        doc_cat = self._classify_component_doc_category(prefixes, type_name)
        if self.at_op("["):
            self.parse_array_subscripts("component_dims")
        first_name = self.parse_component_declaration(doc_cat)
        while self.at_op(","):
            self.advance("component_list")
            self.parse_component_declaration(doc_cat)
        return first_name

    def parse_component_clause1(self) -> str:
        prefixes = self.parse_type_prefix()
        type_name = self.parse_name("component_type")
        doc_cat = self._classify_component_doc_category(prefixes, type_name)
        return self.parse_component_declaration1(doc_cat)

    def parse_component_declaration(self, doc_cat: str) -> str:
        ident = self.expect_ident("component_name")
        if self.at_op("["):
            self.parse_array_subscripts("component_dims")
        if self.at_op("(") or self.at_op("=") or self.at_op(":="):
            self.parse_modification(context="component_mod")
        if self.at_kw("if"):
            self.advance("condition_attribute")
            self.parse_expression("condition_attribute")
        self.parse_comment(
            strip_string=(self.in_annotation == 0),
            category=doc_cat,
            slot_key=f"{self.current_qual_scope()}.{ident.text}",
            kept_context=doc_cat,
        )
        return ident.text

    def parse_component_declaration1(self, doc_cat: str) -> str:
        ident = self.expect_ident("component_name")
        if self.at_op("["):
            self.parse_array_subscripts("component_dims")
        if self.at_op("(") or self.at_op("=") or self.at_op(":="):
            self.parse_modification(context="component_mod")
        self.parse_comment(
            strip_string=(self.in_annotation == 0),
            category=doc_cat,
            slot_key=f"{self.current_qual_scope()}.{ident.text}",
            kept_context=doc_cat,
        )
        return ident.text

    def parse_modification(self, context: str = "modification") -> None:
        if self.at_op("("):
            self.parse_class_modification(context=context)
            if self.at_op("="):
                self.advance(context)
                if self.at_kw("break"):
                    self.advance(context)
                else:
                    self.parse_expression(context)
        elif self.at_op("="):
            self.advance(context)
            if self.at_kw("break"):
                self.advance(context)
            else:
                self.parse_expression(context)
        elif self.at_op(":="):
            self.advance(context)
            self.parse_expression(context)
        else:
            tok = self.peek()
            raise ModelicaParseError(
                f"Expected modification, got {tok.text!r}", tok.line, tok.col
            )

    def parse_class_modification(
        self, context: str = "class_mod", allow_break: bool = False
    ) -> None:
        self.expect_op("(", context)
        if not self.at_op(")"):
            self.parse_argument(context=context, allow_break=allow_break)
            while self.at_op(","):
                self.advance(context)
                self.parse_argument(context=context, allow_break=allow_break)
        self.expect_op(")", context)

    def parse_argument(
        self, context: str = "argument", allow_break: bool = False
    ) -> None:
        if allow_break and self.at_kw("break"):
            self.advance(context)
            if self.at_kw("connect"):
                self.parse_connect_clause()
            else:
                self.parse_name(context)
            return

        has_redeclare = False
        has_replaceable = False
        while self.peek().kind == "KEYWORD" and self.peek().text in {
            "each",
            "final",
            "redeclare",
            "replaceable",
        }:
            kw = self.advance(context).text
            if kw == "redeclare":
                has_redeclare = True
            elif kw == "replaceable":
                has_replaceable = True

        if has_redeclare or has_replaceable:
            if self.is_at_class_prefixes():
                cls_name = self.parse_class_definition(
                    is_replaceable_short_slot=True
                )
                slot_name = cls_name
            else:
                slot_name = self.parse_component_clause1()
            if self.at_kw("constrainedby"):
                self.parse_constraining_clause(
                    slot_key=f"{self.current_qual_scope()}.{slot_name}.__constrainedby__"
                )
            return

        # Standard element_modification: name [ modification ] string_comment
        # Note: in some vendor annotations, positional expressions (e.g. string or literal) can appear.
        if self.in_annotation > 0 and not (
            self.at("IDENT") or (self.at_op(".") and self.at("IDENT", offset=1))
        ):
            self.parse_expression("annotation_arg")
            return

        self.parse_name(context)
        if self.at_op("(") or self.at_op("=") or self.at_op(":="):
            self.parse_modification(context=context)
        # string_comment on element_modification (e.g. __Dymola_Commands(file="..." "Simulate and plot"))
        # is NOT a constant/parameter/variable/instantiation documentation string!
        self.parse_string_comment(
            strip=False,
            category="modification_comment",
            slot_key="",
            kept_context="modification_comment",
        )

    # -- Annotations & Documentation(info=..., revisions=...) ---------------

    def parse_annotation_clause(self, standalone_semicolon: bool) -> None:
        """Parse ``annotation ( ... )`` (and trailing ``;`` if standalone).

        Strips ``info`` and ``revisions`` string entries inside ``Documentation(...)``.
        If ``Documentation(...)`` becomes empty, strips ``Documentation(...)``;
        if ``annotation(...)`` becomes empty, strips ``annotation(...)`` (and its
        standalone ``;`` if ``standalone_semicolon=True``).
        """
        ann_kw_tok = self.expect_kw("annotation", "annotation")
        lparen_tok = self.expect_op("(", "annotation")

        self.in_annotation += 1
        arg_spans: list[tuple[int, int, bool]] = []  # (start_idx, end_idx, removed)
        comma_indices: list[int] = []
        try:
            if not self.at_op(")"):
                while True:
                    arg_start = self.peek().index
                    is_removed = self._parse_top_annotation_argument()
                    arg_end = self.peek().index
                    arg_spans.append((arg_start, arg_end, is_removed))
                    if self.at_op(","):
                        comma_tok = self.advance("annotation")
                        comma_indices.append(comma_tok.index)
                    else:
                        break
        finally:
            self.in_annotation -= 1

        rparen_tok = self.expect_op(")", "annotation")
        semi_tok: Optional[Token] = None
        if standalone_semicolon:
            semi_tok = self.expect_op(";", "annotation")

        kept_args = [i for i, (_, _, rem) in enumerate(arg_spans) if not rem]
        if not kept_args:
            # Entire annotation(...) has no non-documentation content -> exclude all of it
            end_idx = (semi_tok.index + 1) if semi_tok is not None else (rparen_tok.index + 1)
            self.exclude_range(ann_kw_tok.index, end_idx)
        else:
            # Exclude removed arguments and normalize commas so exactly (len(kept_args) - 1) commas remain
            for start_i, end_i, rem in arg_spans:
                if rem:
                    self.exclude_range(start_i, end_i)
            for c_idx in comma_indices:
                self.excluded_indices.add(c_idx)
            # Re-enable the comma immediately following each kept argument except the last kept argument
            for k in kept_args[:-1]:
                # Find the comma at position k (guaranteed to exist since k < arg_spans[-1])
                self.excluded_indices.discard(comma_indices[k])

    def _parse_top_annotation_argument(self) -> bool:
        """Parse one argument inside ``annotation(...)``.

        Returns ``True`` if the entire argument was documentation-only and excluded.
        """
        if (
            self.at("IDENT", "Documentation")
            and (self.at_op(",", offset=1) or self.at_op(")", offset=1))
        ):
            doc_ident = self.advance("documentation_annotation")
            self.excluded_indices.add(doc_ident.index)
            return True

        if (
            self.at("IDENT", "Documentation")
            and self.at_op("(", offset=1)
        ):
            doc_ident = self.advance("documentation_annotation")
            doc_lparen = self.advance("documentation_annotation")

            sub_spans: list[tuple[int, int, bool]] = []
            sub_commas: list[int] = []
            if not self.at_op(")"):
                while True:
                    s_start = self.peek().index
                    s_removed = self._parse_documentation_subargument()
                    s_end = self.peek().index
                    sub_spans.append((s_start, s_end, s_removed))
                    if self.at_op(","):
                        c_tok = self.advance("documentation_annotation")
                        sub_commas.append(c_tok.index)
                    else:
                        break
            doc_rparen = self.expect_op(")", "documentation_annotation")
            # Optional trailing string_comment on Documentation(...)
            after_doc_start = self.peek().index
            self.parse_string_comment(
                strip=False,
                category="modification_comment",
                slot_key="",
                kept_context="documentation_annotation",
            )
            has_trailing_str = self.peek().index > after_doc_start

            kept_subs = [i for i, (_, _, rem) in enumerate(sub_spans) if not rem]
            if not kept_subs and not has_trailing_str:
                self.exclude_range(doc_ident.index, doc_rparen.index + 1)
                return True

            for s_start, s_end, rem in sub_spans:
                if rem:
                    self.exclude_range(s_start, s_end)
            for c_idx in sub_commas:
                self.excluded_indices.add(c_idx)
            for k in kept_subs[:-1]:
                self.excluded_indices.discard(sub_commas[k])
            return False

        self.parse_argument(context="annotation_arg")
        return False

    def _parse_documentation_subargument(self) -> bool:
        """Parse one argument inside ``Documentation(...)``.

        Returns ``True`` if it is a pure ``info = <string_expr>`` or
        ``revisions = <string_expr>`` entry that should be stripped.
        """
        saved_pos = self.pos
        if (
            self.at("IDENT")
            and self.peek().text in {"info", "revisions"}
            and self.at_op("=", offset=1)
        ):
            field_name = self.advance("documentation_field").text
            self.advance("documentation_field")  # '='
            str_val = self._try_parse_pure_string_expr()
            if str_val is not None and not self.at("STRING"):
                cat = "html_info" if field_name == "info" else "html_revisions"
                self.doc_slots.append(
                    DocSlot(
                        category=cat,
                        key=f"{self.current_qual_scope()}.Documentation.{field_name}",
                        value=str_val,
                    )
                )
                return True
            # Roll back if expression was not a pure string concatenation
            self.pos = saved_pos

        self.parse_argument(context="documentation_other_arg")
        return False

    def _try_parse_pure_string_expr(self) -> Optional[str]:
        """Parse ``STRING { "+" STRING }`` if the entire expression is string concat."""
        if not self.at("STRING"):
            return None
        parts: list[str] = [unescape_modelica_string(self.advance("doc_string").text)]
        while self.at_op("+") and self.at("STRING", offset=1):
            self.advance("doc_string")
            parts.append(unescape_modelica_string(self.advance("doc_string").text))
        # Ensure the expression ends cleanly before `,` or `)`
        if not (self.at_op(",") or self.at_op(")")):
            return None
        return "".join(parts)

    # -- Comments (string_comment + annotation) -----------------------------

    def parse_comment(
        self,
        strip_string: bool,
        category: str,
        slot_key: str,
        kept_context: str,
    ) -> None:
        self.parse_string_comment(
            strip=strip_string,
            category=category,
            slot_key=slot_key,
            kept_context=kept_context,
        )
        if self.at_kw("annotation"):
            self.parse_annotation_clause(standalone_semicolon=False)

    def parse_string_comment(
        self,
        strip: bool,
        category: str,
        slot_key: str,
        kept_context: str,
    ) -> None:
        if not self.at("STRING"):
            return
        effective_ctx = "annotation_arg" if self.in_annotation > 0 else kept_context
        start_idx = self.peek().index
        parts: list[str] = [unescape_modelica_string(self.advance(effective_ctx).text)]
        while self.at_op("+"):
            self.advance(effective_ctx)
            str_tok = self.peek()
            if str_tok.kind != "STRING":
                raise ModelicaParseError(
                    f"Expected STRING after '+' in string_comment, got {str_tok.text!r}",
                    str_tok.line,
                    str_tok.col,
                )
            parts.append(unescape_modelica_string(self.advance(effective_ctx).text))
        end_idx = self.peek().index
        if strip:
            self.exclude_range(start_idx, end_idx)
            self.doc_slots.append(
                DocSlot(category=category, key=slot_key, value="".join(parts))
            )

    # -- Equations & Algorithms ---------------------------------------------

    def _at_block_terminator(self, terminators: set[str]) -> bool:
        tok = self.peek()
        if tok.kind == "EOF":
            return True
        return tok.kind == "KEYWORD" and tok.text in terminators

    def parse_equation_section(self) -> None:
        while not self._at_section_boundary():
            if self.at_kw("annotation"):
                self.parse_annotation_clause(standalone_semicolon=True)
                continue
            self.parse_equation()
            self.expect_op(";", "equation")

    def parse_equation_list(self, terminators: set[str]) -> None:
        while not self._at_block_terminator(terminators):
            self.parse_equation()
            self.expect_op(";", "equation")

    def parse_equation(self) -> None:
        if self.at_kw("if"):
            self.advance("if_equation")
            self.parse_expression("if_equation")
            self.expect_kw("then", "if_equation")
            self.parse_equation_list({"elseif", "else", "end"})
            while self.at_kw("elseif"):
                self.advance("if_equation")
                self.parse_expression("if_equation")
                self.expect_kw("then", "if_equation")
                self.parse_equation_list({"elseif", "else", "end"})
            if self.at_kw("else"):
                self.advance("if_equation")
                self.parse_equation_list({"end"})
            self.expect_kw("end", "if_equation")
            self.expect_kw("if", "if_equation")
        elif self.at_kw("for"):
            self.advance("for_equation")
            self.parse_for_indices("for_equation")
            self.expect_kw("loop", "for_equation")
            self.parse_equation_list({"end"})
            self.expect_kw("end", "for_equation")
            self.expect_kw("for", "for_equation")
        elif self.at_kw("when"):
            self.advance("when_equation")
            self.parse_expression("when_equation")
            self.expect_kw("then", "when_equation")
            self.parse_equation_list({"elsewhen", "end"})
            while self.at_kw("elsewhen"):
                self.advance("when_equation")
                self.parse_expression("when_equation")
                self.expect_kw("then", "when_equation")
                self.parse_equation_list({"elsewhen", "end"})
            self.expect_kw("end", "when_equation")
            self.expect_kw("when", "when_equation")
        elif self.at_kw("connect"):
            self.parse_connect_clause()
        else:
            self.parse_simple_expression("equation")
            if self.at_op("="):
                self.advance("equation")
                self.parse_expression("equation")

        self.parse_comment(
            strip_string=False,
            category="equation_comment",
            slot_key="",
            kept_context="equation_comment",
        )

    def parse_connect_clause(self) -> None:
        self.expect_kw("connect", "connect")
        self.expect_op("(", "connect")
        self.parse_component_reference("connect")
        self.expect_op(",", "connect")
        self.parse_component_reference("connect")
        self.expect_op(")", "connect")

    def parse_algorithm_section(self) -> None:
        while not self._at_section_boundary():
            if self.at_kw("annotation"):
                self.parse_annotation_clause(standalone_semicolon=True)
                continue
            self.parse_statement()
            self.expect_op(";", "statement")

    def parse_statement_list(self, terminators: set[str]) -> None:
        while not self._at_block_terminator(terminators):
            self.parse_statement()
            self.expect_op(";", "statement")

    def parse_statement(self) -> None:
        if self.at_kw("break") or self.at_kw("return"):
            self.advance("statement")
        elif self.at_kw("if"):
            self.advance("if_statement")
            self.parse_expression("if_statement")
            self.expect_kw("then", "if_statement")
            self.parse_statement_list({"elseif", "else", "end"})
            while self.at_kw("elseif"):
                self.advance("if_statement")
                self.parse_expression("if_statement")
                self.expect_kw("then", "if_statement")
                self.parse_statement_list({"elseif", "else", "end"})
            if self.at_kw("else"):
                self.advance("if_statement")
                self.parse_statement_list({"end"})
            self.expect_kw("end", "if_statement")
            self.expect_kw("if", "if_statement")
        elif self.at_kw("for"):
            self.advance("for_statement")
            self.parse_for_indices("for_statement")
            self.expect_kw("loop", "for_statement")
            self.parse_statement_list({"end"})
            self.expect_kw("end", "for_statement")
            self.expect_kw("for", "for_statement")
        elif self.at_kw("while"):
            self.advance("while_statement")
            self.parse_expression("while_statement")
            self.expect_kw("loop", "while_statement")
            self.parse_statement_list({"end"})
            self.expect_kw("end", "while_statement")
            self.expect_kw("while", "while_statement")
        elif self.at_kw("when"):
            self.advance("when_statement")
            self.parse_expression("when_statement")
            self.expect_kw("then", "when_statement")
            self.parse_statement_list({"elsewhen", "end"})
            while self.at_kw("elsewhen"):
                self.advance("when_statement")
                self.parse_expression("when_statement")
                self.expect_kw("then", "when_statement")
                self.parse_statement_list({"elsewhen", "end"})
            self.expect_kw("end", "when_statement")
            self.expect_kw("when", "when_statement")
        elif self.at_op("("):
            # "(" output_expression_list ")" ":=" component_reference function_call_args
            self.advance("statement")
            self.parse_output_expression_list("statement")
            self.expect_op(")", "statement")
            self.expect_op(":=", "statement")
            self.parse_component_reference("statement")
            self.parse_function_call_args("statement")
        else:
            if self.at_kw("der") or self.at_kw("initial") or self.at_kw("pure"):
                self.advance("statement")
                self.parse_function_call_args("statement")
            else:
                self.parse_component_reference("statement")
                if self.at_op(":="):
                    self.advance("statement")
                    self.parse_expression("statement")
                elif self.at_op("("):
                    self.parse_function_call_args("statement")
                else:
                    tok = self.peek()
                    raise ModelicaParseError(
                        f"Expected ':=' or '(' in statement, got {tok.text!r}",
                        tok.line,
                        tok.col,
                    )

        self.parse_comment(
            strip_string=False,
            category="statement_comment",
            slot_key="",
            kept_context="statement_comment",
        )

    def parse_for_indices(self, context: str = "for") -> None:
        self.parse_for_index(context)
        while self.at_op(","):
            self.advance(context)
            self.parse_for_index(context)

    def parse_for_index(self, context: str = "for") -> None:
        self.expect_ident(context)
        if self.at_kw("in"):
            self.advance(context)
            self.parse_expression(context)

    # -- Expressions --------------------------------------------------------

    def parse_expression(self, context: str = "expr") -> None:
        if self.at_kw("if"):
            self.advance(context)
            self.parse_expression(context)
            self.expect_kw("then", context)
            self.parse_expression(context)
            while self.at_kw("elseif"):
                self.advance(context)
                self.parse_expression(context)
                self.expect_kw("then", context)
                self.parse_expression(context)
            self.expect_kw("else", context)
            self.parse_expression(context)
        else:
            self.parse_simple_expression(context)

    def parse_simple_expression(self, context: str = "expr") -> None:
        self.parse_logical_expression(context)
        if self.at_op(":"):
            self.advance(context)
            self.parse_logical_expression(context)
            if self.at_op(":"):
                self.advance(context)
                self.parse_logical_expression(context)

    def parse_logical_expression(self, context: str = "expr") -> None:
        self.parse_logical_term(context)
        while self.at_kw("or"):
            self.advance(context)
            self.parse_logical_term(context)

    def parse_logical_term(self, context: str = "expr") -> None:
        self.parse_logical_factor(context)
        while self.at_kw("and"):
            self.advance(context)
            self.parse_logical_factor(context)

    def parse_logical_factor(self, context: str = "expr") -> None:
        if self.at_kw("not"):
            self.advance(context)
        self.parse_relation(context)

    def parse_relation(self, context: str = "expr") -> None:
        self.parse_arithmetic_expression(context)
        if self.peek().kind == "OP" and self.peek().text in {
            "<",
            "<=",
            ">",
            ">=",
            "==",
            "<>",
        }:
            self.advance(context)
            self.parse_arithmetic_expression(context)

    def parse_arithmetic_expression(self, context: str = "expr") -> None:
        if self.peek().kind == "OP" and self.peek().text in {"+", "-", ".+", ".-"}:
            self.advance(context)
        self.parse_term(context)
        while self.peek().kind == "OP" and self.peek().text in {
            "+",
            "-",
            ".+",
            ".-",
        }:
            self.advance(context)
            self.parse_term(context)

    def parse_term(self, context: str = "expr") -> None:
        self.parse_factor(context)
        while self.peek().kind == "OP" and self.peek().text in {
            "*",
            "/",
            ".*",
            "./",
        }:
            self.advance(context)
            self.parse_factor(context)

    def parse_factor(self, context: str = "expr") -> None:
        self.parse_primary(context)
        while self.peek().kind == "OP" and self.peek().text in {"^", ".^"}:
            self.advance(context)
            # Note: exponent can have unary +/- in some expressions like x^-1, though MLS requires parens
            if self.peek().kind == "OP" and self.peek().text in {"+", "-"}:
                self.advance(context)
            self.parse_primary(context)

    def parse_primary(self, context: str = "expr") -> None:
        tok = self.peek()
        if tok.kind in {"NUMBER", "STRING"}:
            self.advance(context)
            return

        if tok.kind == "KEYWORD" and tok.text in {"false", "true", "end"}:
            self.advance(context)
            return

        if tok.kind == "KEYWORD" and tok.text in {"der", "initial", "pure"}:
            self.advance(context)
            self.parse_function_call_args(context)
            if self.at_op("["):
                self.parse_array_subscripts(context)
            return

        if tok.kind == "OP" and tok.text == "(":
            self.advance(context)
            self.parse_output_expression_list(context)
            self.expect_op(")", context)
            if self.at_op("["):
                self.parse_array_subscripts(context)
            return

        if tok.kind == "OP" and tok.text == "[":
            self.advance(context)
            self.parse_expression_list(context)
            while self.at_op(";"):
                self.advance(context)
                self.parse_expression_list(context)
            self.expect_op("]", context)
            return

        if tok.kind == "OP" and tok.text == "{":
            self.advance(context)
            if not self.at_op("}"):
                self.parse_function_arguments(context)
            self.expect_op("}", context)
            return

        if tok.kind == "IDENT" or (tok.kind == "OP" and tok.text == "."):
            self.parse_component_reference_or_call(context)
            return

        raise ModelicaParseError(
            f"Unexpected token {tok.text!r} ({tok.kind}) in expression",
            tok.line,
            tok.col,
        )

    def parse_component_reference(self, context: str = "comp_ref") -> None:
        if self.at_op("."):
            self.advance(context)
        self.expect_ident(context)
        if self.at_op("["):
            self.parse_array_subscripts(context)
        while self.at_op(".") and self.at("IDENT", offset=1):
            self.advance(context)
            self.expect_ident(context)
            if self.at_op("["):
                self.parse_array_subscripts(context)

    def parse_component_reference_or_call(self, context: str = "expr") -> None:
        self.parse_component_reference(context)
        if self.at_op("("):
            self.parse_function_call_args(context)
            # Modelica 3.5+ allows indexing or field access on function calls, e.g. f(x)[1] or f(x).y
            while True:
                if self.at_op("["):
                    self.parse_array_subscripts(context)
                elif self.at_op(".") and self.at("IDENT", offset=1):
                    self.advance(context)
                    self.expect_ident(context)
                    if self.at_op("("):
                        self.parse_function_call_args(context)
                else:
                    break

    def parse_function_call_args(self, context: str = "call") -> None:
        self.expect_op("(", context)
        if not self.at_op(")"):
            self.parse_function_arguments(context)
        self.expect_op(")", context)

    def parse_function_arguments(self, context: str = "call") -> None:
        if self.at("IDENT") and self.at_op("=", offset=1):
            self.parse_named_arguments(context)
            return

        self.parse_function_argument(context)
        if self.at_kw("for"):
            self.advance(context)
            self.parse_for_indices(context)
            return

        while self.at_op(","):
            self.advance(context)
            if self.at("IDENT") and self.at_op("=", offset=1):
                self.parse_named_arguments(context)
                return
            self.parse_function_argument(context)
            if self.at_kw("for"):
                self.advance(context)
                self.parse_for_indices(context)
                return

    def parse_named_arguments(self, context: str = "call") -> None:
        self.expect_ident(context)
        self.expect_op("=", context)
        self.parse_function_argument(context)
        while self.at_op(","):
            self.advance(context)
            self.expect_ident(context)
            self.expect_op("=", context)
            self.parse_function_argument(context)

    def parse_function_argument(self, context: str = "call") -> None:
        if self.at_kw("function"):
            self.advance(context)
            self.parse_name(context)
            self.expect_op("(", context)
            if not self.at_op(")"):
                self.parse_named_arguments(context)
            self.expect_op(")", context)
        else:
            self.parse_expression(context)

    def parse_output_expression_list(self, context: str = "expr") -> None:
        if self.at_op(")"):
            return
        if not self.at_op(","):
            self.parse_expression(context)
        while self.at_op(","):
            self.advance(context)
            if not self.at_op(",") and not self.at_op(")"):
                self.parse_expression(context)

    def parse_expression_list(self, context: str = "expr") -> None:
        self.parse_expression(context)
        while self.at_op(","):
            self.advance(context)
            self.parse_expression(context)

    def parse_array_subscripts(self, context: str = "subscript") -> None:
        self.expect_op("[", context)
        self.parse_subscript(context)
        while self.at_op(","):
            self.advance(context)
            self.parse_subscript(context)
        self.expect_op("]", context)

    def parse_subscript(self, context: str = "subscript") -> None:
        if self.at_op(":"):
            self.advance(context)
        else:
            self.parse_expression(context)


def parse_modelica_python(
    source: str, options: ParseOptions
) -> CanonicalModelicaFile:
    """Parse Modelica source with the pure-Python MLS lexer + recursive-descent parser."""
    tokens, comments = tokenize_modelica(source)
    parser = _ModelicaParser(tokens, comments, options)
    return parser.parse()


# ---------------------------------------------------------------------------
# Comparison Result Data Structures
# ---------------------------------------------------------------------------


@dataclass
class FileChangeResult:
    """Classification result for a single file between two versions."""

    path: str
    status: str                          # 'M', 'A', 'D', 'R', 'C', 'T', 'U'
    is_modelica: bool
    documentation_only: bool
    class_names: list[str] = field(default_factory=list)
    parser_used: Optional[str] = None    # 'python', 'openmodelica_mcp', 'omc'
    doc_change_kinds: list[str] = field(default_factory=list)
    reason: str = ""
    old_path: Optional[str] = None
    fallback_notes: list[str] = field(default_factory=list)


# ---------------------------------------------------------------------------
# Tier 1: Pure-Python Comparison
# ---------------------------------------------------------------------------

_CONTEXT_DESCRIPTIONS: dict[str, str] = {
    "class_header_doc": (
        "class definition header description changed "
        "(pass --include-class-comments to treat as documentation-only)"
    ),
    "enum_literal_doc": (
        "enumeration literal description changed "
        "(pass --include-class-comments to treat as documentation-only)"
    ),
    "import_doc": "import clause comment changed",
    "equation_comment": "equation string comment changed",
    "statement_comment": "algorithm statement string comment changed",
    "modification_comment": "modification/annotation comment string changed",
    "annotation_arg": "non-Documentation annotation changed",
    "documentation_other_arg": "non-info/revisions Documentation field changed",
    "component_mod": "parameter/component modification or binding changed",
    "condition_attribute": "conditional component 'if' expression changed",
    "equation": "equation changed",
    "if_equation": "conditional equation changed",
    "for_equation": "for-equation changed",
    "when_equation": "when-equation changed",
    "connect": "connect(...) clause changed",
    "statement": "algorithm statement changed",
}


def _describe_token_mismatch(
    old_tokens: list[Token], new_tokens: list[Token]
) -> str:
    min_len = min(len(old_tokens), len(new_tokens))
    diff_idx = min_len
    for idx in range(min_len):
        t1 = old_tokens[idx]
        t2 = new_tokens[idx]
        if t1.kind != t2.kind or t1.text != t2.text:
            diff_idx = idx
            break

    if diff_idx < min_len:
        t1 = old_tokens[diff_idx]
        t2 = new_tokens[diff_idx]
        ctx = t2.context or t1.context
        ctx_desc = _CONTEXT_DESCRIPTIONS.get(ctx, f"non-documentation token ({ctx or 'code'}) changed")
        return (
            f"Old L{t1.line}:{t1.col} ({t1.text!r}) != "
            f"New L{t2.line}:{t2.col} ({t2.text!r}): {ctx_desc}"
        )

    if len(old_tokens) < len(new_tokens):
        extra = new_tokens[min_len]
        ctx_desc = _CONTEXT_DESCRIPTIONS.get(
            extra.context, f"added non-documentation construct ({extra.context or 'code'})"
        )
        return f"New L{extra.line}:{extra.col} ({extra.text!r}): {ctx_desc}"

    removed = old_tokens[min_len]
    ctx_desc = _CONTEXT_DESCRIPTIONS.get(
        removed.context, f"removed non-documentation construct ({removed.context or 'code'})"
    )
    return f"Old L{removed.line}:{removed.col} ({removed.text!r}): {ctx_desc}"


def _compute_doc_change_kinds(
    old_parsed: CanonicalModelicaFile,
    new_parsed: CanonicalModelicaFile,
    old_source: str,
    new_source: str,
) -> list[str]:
    kinds: list[str] = []
    seen: set[str] = set()

    def add_kind(k: str) -> None:
        if k not in seen:
            seen.add(k)
            kinds.append(k)

    old_by_cat_key: dict[tuple[str, str], list[str]] = {}
    for s in old_parsed.doc_slots:
        old_by_cat_key.setdefault((s.category, s.key), []).append(s.value)

    new_by_cat_key: dict[tuple[str, str], list[str]] = {}
    for s in new_parsed.doc_slots:
        new_by_cat_key.setdefault((s.category, s.key), []).append(s.value)

    all_keys = list(dict.fromkeys([*old_by_cat_key.keys(), *new_by_cat_key.keys()]))
    for cat, key in all_keys:
        if old_by_cat_key.get((cat, key), []) != new_by_cat_key.get((cat, key), []):
            add_kind(cat)

    old_comments = [(c.kind, c.text) for c in old_parsed.code_comments]
    new_comments = [(c.kind, c.text) for c in new_parsed.code_comments]
    if old_comments != new_comments:
        add_kind("code_comment")

    if not kinds and old_source != new_source:
        add_kind("whitespace")

    return kinds


def compare_via_python(
    path: str, old_source: str, new_source: str, options: ParseOptions
) -> FileChangeResult:
    """Tier 1: Compare two Modelica sources using the pure-Python MLS parser."""
    old_parsed = parse_modelica_python(old_source, options)
    new_parsed = parse_modelica_python(new_source, options)

    class_names = new_parsed.class_names or old_parsed.class_names

    if not options.allow_code_comments:
        old_c = [(c.kind, c.text) for c in old_parsed.code_comments]
        new_c = [(c.kind, c.text) for c in new_parsed.code_comments]
        if old_c != new_c:
            return FileChangeResult(
                path=path,
                status="M",
                is_modelica=True,
                documentation_only=False,
                class_names=class_names,
                parser_used="python",
                reason="Modelica source comment (// or /* ... */) changed (--disallow-code-comments active)",
            )

    old_toks = old_parsed.canonical_tokens
    new_toks = new_parsed.canonical_tokens
    if len(old_toks) != len(new_toks) or any(
        a.kind != b.kind or a.text != b.text for a, b in zip(old_toks, new_toks)
    ):
        reason = _describe_token_mismatch(old_toks, new_toks)
        return FileChangeResult(
            path=path,
            status="M",
            is_modelica=True,
            documentation_only=False,
            class_names=class_names,
            parser_used="python",
            reason=reason,
        )

    doc_kinds = _compute_doc_change_kinds(
        old_parsed, new_parsed, old_source, new_source
    )
    return FileChangeResult(
        path=path,
        status="M",
        is_modelica=True,
        documentation_only=True,
        class_names=class_names,
        parser_used="python",
        doc_change_kinds=doc_kinds,
        reason="Only documentation changed (" + ", ".join(doc_kinds or ["none"]) + ")",
    )


# ---------------------------------------------------------------------------
# Shared Helpers for Tier 2 (OpenModelica MCP) & Tier 3 (omc CLI)
# ---------------------------------------------------------------------------

def _skip_ws_and_comments(source: str, pos: int) -> Optional[int]:
    """Advance past whitespace, ``//`` line comments, and ``/* ... */`` block comments.

    Returns the updated index, or ``None`` if an unterminated ``/*`` block
    comment is encountered. Executes in linear O(n) time without backtracking.
    """
    n = len(source)
    i = pos
    while i < n:
        ch = source[i]
        if ch.isspace():
            i += 1
            continue
        if ch == "/" and i + 1 < n:
            nxt = source[i + 1]
            if nxt == "/":
                nl = source.find("\n", i + 2)
                if nl == -1:
                    return n
                i = nl + 1
                continue
            if nxt == "*":
                end = source.find("*/", i + 2)
                if end == -1:
                    return None
                i = end + 2
                continue
        break
    return i


def _scan_modelica_ident(source: str, pos: int) -> Optional[tuple[str, int]]:
    """Scan a single Modelica IDENT (unquoted or single-quoted) at ``pos``."""
    n = len(source)
    if pos >= n:
        return None
    ch = source[pos]
    if ch.isalpha() or ch == "_":
        k = pos + 1
        while k < n and (source[k].isalnum() or source[k] == "_"):
            k += 1
        word = source[pos:k]
        if word in MODELICA_KEYWORDS:
            return None
        return word, k
    if ch == "'":
        k = pos + 1
        while k < n:
            c = source[k]
            if c == "\\":
                if k + 1 >= n or source[k + 1] == "\n":
                    return None
                k += 2
                continue
            if c == "'":
                if k == pos + 1:
                    return None
                return source[pos : k + 1], k + 1
            if c == "\n":
                return None
            k += 1
        return None
    return None


def _strip_within_header(source: str) -> tuple[str, str]:
    """Extract ``within`` package name and rewrite header to standalone ``within;``."""
    has_bom = source.startswith("\ufeff")
    fallback = ("\ufeffwithin;\n" + source[1:]) if has_bom else ("within;\n" + source)

    within_pos = _skip_ws_and_comments(source, 1 if has_bom else 0)
    if within_pos is None or not source.startswith("within", within_pos):
        return "", fallback

    n = len(source)
    j: Optional[int] = within_pos + 6
    if j < n and (source[j].isalnum() or source[j] == "_"):
        return "", fallback

    prefix = source[:within_pos]
    j = _skip_ws_and_comments(source, j)
    if j is None or j >= n:
        return "", fallback

    if source[j] == ";":
        return "", f"{prefix}within;{source[j + 1 :]}"

    parts: list[str] = []
    if source[j] == ".":
        parts.append("")
        j = _skip_ws_and_comments(source, j + 1)
        if j is None:
            return "", fallback

    first = _scan_modelica_ident(source, j)
    if first is None:
        return "", fallback
    ident_text, j = first
    parts.append(ident_text)

    while True:
        j = _skip_ws_and_comments(source, j)
        if j is None or j >= n:
            return "", fallback
        if source[j] != ".":
            break
        j = _skip_ws_and_comments(source, j + 1)
        if j is None:
            return "", fallback
        nxt = _scan_modelica_ident(source, j)
        if nxt is None:
            return "", fallback
        ident_text, j = nxt
        parts.append(ident_text)

    if source[j] != ";":
        return "", fallback

    pkg = ".".join(parts)
    rest = source[j + 1 :]
    return pkg, f"{prefix}within;{rest}"


# ---------------------------------------------------------------------------
# Tier 2: OpenModelica MCP Server Fallback
# ---------------------------------------------------------------------------

_MCP_LOCK = threading.Lock()


class _SimpleMCPClient:
    """Minimal JSON-RPC 2.0 Streamable HTTP client for the OpenModelica MCP server."""

    def __init__(self, url: str, timeout: float = 5.0) -> None:
        self.url = url
        self.timeout = timeout
        self.session_id: Optional[str] = None
        self._next_id = 1

    def _post(self, payload: dict[str, Any], expect_reply: bool = True) -> Any:
        data = json.dumps(payload).encode("utf-8")
        headers = {
            "Content-Type": "application/json",
            "Accept": "application/json, text/event-stream",
        }
        if self.session_id:
            headers["Mcp-Session-Id"] = self.session_id

        req = urllib.request.Request(
            self.url, data=data, headers=headers, method="POST"
        )
        try:
            with urllib.request.urlopen(req, timeout=self.timeout) as resp:
                sid = resp.headers.get("Mcp-Session-Id")
                if sid:
                    self.session_id = sid
                raw = resp.read().decode("utf-8", errors="replace").strip()
        except (urllib.error.URLError, TimeoutError, OSError) as exc:
            raise MCPUnavailableError(
                f"OpenModelica MCP server unreachable at {self.url}: {exc}"
            ) from exc

        if not expect_reply or not raw:
            return None

        # Handle either application/json or text/event-stream (SSE `data: ...`)
        if raw.startswith("event:") or "\ndata:" in raw or raw.startswith("data:"):
            last_json = None
            for line in raw.splitlines():
                if line.startswith("data:"):
                    chunk = line[len("data:") :].strip()
                    if chunk:
                        last_json = json.loads(chunk)
            if last_json is None:
                raise MCPUnavailableError("Empty SSE response from MCP server")
            msg = last_json
        else:
            msg = json.loads(raw)

        if "error" in msg:
            raise MCPUnavailableError(f"MCP RPC error: {msg['error']}")
        return msg.get("result")

    def initialize(self) -> None:
        req_id = self._next_id
        self._next_id += 1
        self._post(
            {
                "jsonrpc": "2.0",
                "id": req_id,
                "method": "initialize",
                "params": {
                    "protocolVersion": "2025-03-26",
                    "capabilities": {},
                    "clientInfo": {
                        "name": "filter_doc_changes",
                        "version": "1.0.0",
                    },
                },
            },
            expect_reply=True,
        )
        self._post(
            {"jsonrpc": "2.0", "method": "notifications/initialized"},
            expect_reply=False,
        )

    def list_tools(self) -> dict[str, Any]:
        req_id = self._next_id
        self._next_id += 1
        res = self._post(
            {"jsonrpc": "2.0", "id": req_id, "method": "tools/list", "params": {}},
            expect_reply=True,
        )
        tools = (res or {}).get("tools", [])
        return {t["name"]: t for t in tools if isinstance(t, dict) and "name" in t}

    def call_tool(self, name: str, arguments: dict[str, Any]) -> str:
        req_id = self._next_id
        self._next_id += 1
        res = self._post(
            {
                "jsonrpc": "2.0",
                "id": req_id,
                "method": "tools/call",
                "params": {"name": name, "arguments": arguments},
            },
            expect_reply=True,
        )
        if not res:
            return ""
        if res.get("isError"):
            raise MCPUnavailableError(f"MCP tool {name} returned error: {res}")
        texts = [
            item.get("text", "")
            for item in res.get("content", [])
            if isinstance(item, dict) and item.get("type") == "text"
        ]
        return "\n".join(texts)


_TOP_CLASS_DECL_RE = re.compile(
    r"\b(class|model|record|block|connector|type|package|function)\s+([A-Za-z_][A-Za-z0-9_]*)\b"
)


def _rewrite_top_class_name(standalone_src: str, orig_name: str, scratch_name: str) -> str:
    """Rename top-level class identifier and ``end <Name>;`` for scratch MCP loading."""
    replaced_decl = re.sub(
        rf"\b(class|model|record|block|connector|type|package|function)(\s+){re.escape(orig_name)}\b",
        rf"\1\2{scratch_name}",
        standalone_src,
        count=1,
    )
    replaced_end = re.sub(
        rf"\bend(\s+){re.escape(orig_name)}(\s*;)",
        rf"end\1{scratch_name}\2",
        replaced_decl,
    )
    return replaced_end


def compare_via_om_mcp(
    path: str, old_source: str, new_source: str, options: ParseOptions
) -> FileChangeResult:
    """Tier 2: Compare two Modelica files using the OpenModelica (OMEdit) MCP server."""
    if not options.allow_code_comments:
        _, old_comments = tokenize_modelica(old_source)
        _, new_comments = tokenize_modelica(new_source)
        if [(c.kind, c.text) for c in old_comments] != [
            (c.kind, c.text) for c in new_comments
        ]:
            return FileChangeResult(
                path=path,
                status="M",
                is_modelica=True,
                documentation_only=False,
                parser_used="openmodelica_mcp",
                reason="Modelica source comment (// or /* ... */) changed (--disallow-code-comments active)",
            )

    old_within, old_standalone = _strip_within_header(old_source)
    new_within, new_standalone = _strip_within_header(new_source)
    if old_within != new_within:
        return FileChangeResult(
            path=path,
            status="M",
            is_modelica=True,
            documentation_only=False,
            parser_used="openmodelica_mcp",
            reason=f"'within' clause changed ({old_within!r} -> {new_within!r})",
        )

    m_old = _TOP_CLASS_DECL_RE.search(old_standalone)
    m_new = _TOP_CLASS_DECL_RE.search(new_standalone)
    if not m_old or not m_new:
        raise MCPUnavailableError("Could not locate top-level class declaration for MCP scratch isolation")
    if m_old.group(1) != m_new.group(1) or m_old.group(2) != m_new.group(2):
        return FileChangeResult(
            path=path,
            status="M",
            is_modelica=True,
            documentation_only=False,
            parser_used="openmodelica_mcp",
            reason=f"Top-level class header changed ({m_old.group(0)!r} -> {m_new.group(0)!r})",
        )

    specialization = m_new.group(1)
    orig_cls = m_new.group(2)
    qual_name = f"{new_within}.{orig_cls}" if new_within else orig_cls

    with _MCP_LOCK:
        client = _SimpleMCPClient(options.mcp_url)
        client.initialize()
        tools = client.list_tools()

        required = {"createClass", "setSourceCode"}
        if not required.issubset(tools.keys()):
            raise MCPUnavailableError(
                f"OpenModelica MCP server missing required tools ({required - tools.keys()})"
            )
        if "getSourceCode" not in tools and "list" not in tools and "evalExpression" not in tools:
            raise MCPUnavailableError(
                "OpenModelica MCP server does not expose AST listing/inspection tools"
            )

        uid = uuid.uuid4().hex[:8]
        scratch_old = f"__DocFilter_{uid}_Old"
        scratch_new = f"__DocFilter_{uid}_New"
        src_old = _rewrite_top_class_name(old_standalone, orig_cls, scratch_old)
        src_new = _rewrite_top_class_name(new_standalone, orig_cls, scratch_new)

        try:
            for s_name, s_code in ((scratch_old, src_old), (scratch_new, src_new)):
                client.call_tool(
                    "createClass",
                    {"className": s_name, "specialization": specialization},
                )
                client.call_tool(
                    "setSourceCode",
                    {"className": s_name, "sourceCode": s_code},
                )

            if "evalExpression" in tools:
                inc = "true" if options.include_class_comments else "false"
                expr_tpl = (
                    'setDocumentationAnnotation({cls}, "", "");'
                )
                for s_name in (scratch_old, scratch_new):
                    client.call_tool("evalExpression", {"expression": expr_tpl.format(cls=s_name)})
                    if inc == "true":
                        client.call_tool(
                            "evalExpression",
                            {"expression": f'setClassComment({s_name}, "");'},
                        )
                norm_old = client.call_tool(
                    "evalExpression", {"expression": f"list({scratch_old})"}
                ).replace(scratch_old, orig_cls)
                norm_new = client.call_tool(
                    "evalExpression", {"expression": f"list({scratch_new})"}
                ).replace(scratch_new, orig_cls)
            else:
                raise MCPUnavailableError(
                    "OpenModelica MCP server lacks evalExpression needed for AST comment stripping"
                )
        finally:
            if "deleteClass" in tools:
                for s_name in (scratch_old, scratch_new):
                    try:
                        client.call_tool("deleteClass", {"className": s_name})
                    except Exception:
                        pass

    doc_only = _postprocess_om_listing(norm_old) == _postprocess_om_listing(
        norm_new
    )
    return FileChangeResult(
        path=path,
        status="M",
        is_modelica=True,
        documentation_only=doc_only,
        class_names=[qual_name],
        parser_used="openmodelica_mcp",
        doc_change_kinds=["documentation"] if doc_only else [],
        reason=(
            "Only documentation changed (verified via OpenModelica MCP)"
            if doc_only
            else "Non-documentation AST difference detected via OpenModelica MCP"
        ),
    )


# ---------------------------------------------------------------------------
# Tier 3: OpenModelica CLI (`omc`) Fallback
# ---------------------------------------------------------------------------

_OMC_NORMALIZE_MOS_TEMPLATE = """\
topClasses := parseFile("{mo_file}");
if size(topClasses, 1) == 0 then
  print("OMC_PARSE_ERROR:\\n" + getErrorString() + "\\n");
  exit(2);
end if;
ok := loadFile("{mo_file}");
if not ok then
  print("OMC_LOAD_ERROR:\\n" + getErrorString() + "\\n");
  exit(2);
end if;

includeClassComments := {include_class_comments};

for k in 1:size(topClasses, 1) loop
  topCls := topClasses[k];
  print("===TOP_CLASS:" + typeNameString(topCls) + "===\\n");
  classes := getClassNames(topCls, recursive=true, qualified=true);
  for i in 1:size(classes, 1) loop
    cls := classes[i];
    setDocumentationAnnotation(cls, "", "");
    if includeClassComments or (isReplaceable(cls) and isShortDefinition(cls)) then
      setClassComment(cls, "");
    end if;
    comps := getComponents(cls, useQuotes=true);
    for j in 1:size(comps, 1) loop
      setComponentComment(cls, stringTypeName(comps[j, 2]), "");
    end for;
  end for;
  print("===NORMALIZED_START===\\n");
  print(list(topCls) + "\\n");
  print("===NORMALIZED_END===\\n");
end for;
"""


def _postprocess_om_listing(listing: str) -> str:
    """Normalize an OpenModelica ``list(...)`` AST dump.

    Strips residual ``//`` and ``/* ... */`` comments inside ``equation`` /
    ``algorithm`` sections and removes ``constrainedby ... "string_comment"``
    strings outside ``annotation(...)`` (which OpenModelica's
    ``setComponentComment`` cannot clear directly).
    """
    try:
        tokens, _ = tokenize_modelica(listing)
    except ModelicaParseError:
        return listing.strip()

    kept: list[str] = []
    i = 0
    n = len(tokens)
    ann_depth = 0
    while i < n:
        tok = tokens[i]
        if tok.kind == "EOF":
            break

        if (
            ann_depth == 0
            and tok.kind == "KEYWORD"
            and tok.text == "annotation"
            and i + 1 < n
            and tokens[i + 1].kind == "OP"
            and tokens[i + 1].text == "("
        ):
            kept.append(tok.text)
            kept.append("(")
            ann_depth = 1
            i += 2
            continue

        if ann_depth > 0:
            if tok.kind == "OP" and tok.text == "(":
                ann_depth += 1
            elif tok.kind == "OP" and tok.text == ")":
                ann_depth -= 1
            kept.append(tok.text)
            i += 1
            continue

        if tok.kind == "KEYWORD" and tok.text == "constrainedby":
            kept.append(tok.text)
            i += 1
            # Copy dotted type_specifier: ["."] IDENT { "." IDENT }
            if i < n and tokens[i].kind == "OP" and tokens[i].text == ".":
                kept.append(tokens[i].text)
                i += 1
            if i < n and tokens[i].kind == "IDENT":
                kept.append(tokens[i].text)
                i += 1
                while (
                    i + 1 < n
                    and tokens[i].kind == "OP"
                    and tokens[i].text == "."
                    and tokens[i + 1].kind == "IDENT"
                ):
                    kept.append(".")
                    kept.append(tokens[i + 1].text)
                    i += 2
            # Copy optional class_modification (...)
            if i < n and tokens[i].kind == "OP" and tokens[i].text == "(":
                depth = 1
                kept.append("(")
                i += 1
                while i < n and depth > 0:
                    if tokens[i].kind == "OP" and tokens[i].text == "(":
                        depth += 1
                    elif tokens[i].kind == "OP" and tokens[i].text == ")":
                        depth -= 1
                    kept.append(tokens[i].text)
                    i += 1
            # Strip trailing string_comment on constraining_clause: STRING { "+" STRING }
            if i < n and tokens[i].kind == "STRING":
                i += 1
                while (
                    i + 1 < n
                    and tokens[i].kind == "OP"
                    and tokens[i].text == "+"
                    and tokens[i + 1].kind == "STRING"
                ):
                    i += 2
            continue

        kept.append(tok.text)
        i += 1

    return " ".join(kept)


def _normalize_with_omc(
    standalone_source: str, options: ParseOptions
) -> tuple[list[str], str]:
    """Run ``omc`` in an isolated temporary directory to strip docs and list AST."""
    if shutil.which(options.omc_bin) is None:
        raise RuntimeError(
            f"OpenModelica compiler binary {options.omc_bin!r} not found in PATH"
        )

    with tempfile.TemporaryDirectory(prefix="filter_doc_omc_") as tmpdir:
        mo_path = Path(tmpdir) / "input.mo"
        mos_path = Path(tmpdir) / "normalize.mos"
        mo_path.write_text(standalone_source, encoding="utf-8")
        mos_content = _OMC_NORMALIZE_MOS_TEMPLATE.format(
            mo_file=str(mo_path).replace("\\", "/"),
            include_class_comments=(
                "true" if options.include_class_comments else "false"
            ),
        )
        mos_path.write_text(mos_content, encoding="utf-8")

        proc = subprocess.run(
            [options.omc_bin, str(mos_path)],
            cwd=tmpdir,
            capture_output=True,
            text=True,
            check=False,
        )
        if proc.returncode != 0 or "OMC_PARSE_ERROR:" in proc.stdout or "OMC_LOAD_ERROR:" in proc.stdout:
            err_detail = (proc.stderr or proc.stdout).strip()
            raise RuntimeError(f"omc failed to parse file: {err_detail}")

        top_classes = re.findall(r"===TOP_CLASS:([^=]+)===", proc.stdout)
        blocks = re.findall(
            r"===NORMALIZED_START===\n(.*?)\n===NORMALIZED_END===",
            proc.stdout,
            flags=re.DOTALL,
        )
        raw_listing = "\n\n".join(blocks).strip()
        return top_classes, _postprocess_om_listing(raw_listing)


def compare_via_omc(
    path: str, old_source: str, new_source: str, options: ParseOptions
) -> FileChangeResult:
    """Tier 3: Compare two Modelica files using standalone ``omc`` CLI scripts."""
    if not options.allow_code_comments:
        _, old_comments = tokenize_modelica(old_source)
        _, new_comments = tokenize_modelica(new_source)
        if [(c.kind, c.text) for c in old_comments] != [
            (c.kind, c.text) for c in new_comments
        ]:
            return FileChangeResult(
                path=path,
                status="M",
                is_modelica=True,
                documentation_only=False,
                parser_used="omc",
                reason="Modelica source comment (// or /* ... */) changed (--disallow-code-comments active)",
            )

    old_within, old_standalone = _strip_within_header(old_source)
    new_within, new_standalone = _strip_within_header(new_source)
    if old_within != new_within:
        return FileChangeResult(
            path=path,
            status="M",
            is_modelica=True,
            documentation_only=False,
            parser_used="omc",
            reason=f"'within' clause changed ({old_within!r} -> {new_within!r})",
        )

    old_classes, old_listing = _normalize_with_omc(old_standalone, options)
    new_classes, new_listing = _normalize_with_omc(new_standalone, options)

    raw_names = new_classes or old_classes
    qual_names = [
        f"{new_within}.{c}" if new_within else c for c in raw_names
    ]

    if old_listing == new_listing:
        return FileChangeResult(
            path=path,
            status="M",
            is_modelica=True,
            documentation_only=True,
            class_names=qual_names,
            parser_used="omc",
            doc_change_kinds=["documentation"],
            reason="Only documentation changed (verified via omc)",
        )

    # Identify first differing line in normalized omc listing
    old_lines = old_listing.splitlines()
    new_lines = new_listing.splitlines()
    diff_summary = "Normalized Modelica AST differs"
    for idx, (l1, l2) in enumerate(zip(old_lines, new_lines), start=1):
        if l1 != l2:
            diff_summary = (
                f"Normalized AST line {idx} differs: {l1.strip()!r} -> {l2.strip()!r}"
            )
            break
    else:
        diff_summary = (
            f"Normalized AST line count differs ({len(old_lines)} vs {len(new_lines)})"
        )

    return FileChangeResult(
        path=path,
        status="M",
        is_modelica=True,
        documentation_only=False,
        class_names=qual_names,
        parser_used="omc",
        reason=diff_summary,
    )


# ---------------------------------------------------------------------------
# 3-Tier Cascade Entry Point (Worker-Safe for Parallel Execution)
# ---------------------------------------------------------------------------


def compare_modelica_contents(
    path: str,
    old_source: str,
    new_source: str,
    options: Optional[ParseOptions] = None,
) -> FileChangeResult:
    """Compare two versions of a ``.mo`` file using the configured parser cascade.

    Order in ``auto`` mode:
      1. Pure-Python MLS lexer + recursive-descent parser (no OpenModelica dependency)
      2. OpenModelica MCP server (``http://localhost:3000/mcp``)
      3. ``omc`` command line
    """
    opts = options or ParseOptions()

    if old_source == new_source:
        try:
            parsed = parse_modelica_python(new_source, opts)
            cls_names = parsed.class_names
        except Exception:
            cls_names = []
        return FileChangeResult(
            path=path,
            status="U",
            is_modelica=True,
            documentation_only=False,
            class_names=cls_names,
            parser_used="python",
            reason="Files are identical (no changes)",
        )

    mode = opts.parser_mode
    notes: list[str] = []

    if mode == "python":
        return compare_via_python(path, old_source, new_source, opts)
    if mode == "mcp":
        return compare_via_om_mcp(path, old_source, new_source, opts)
    if mode == "omc":
        return compare_via_omc(path, old_source, new_source, opts)

    # mode == 'auto': 1) Pure Python -> 2) OpenModelica MCP -> 3) omc CLI
    try:
        return compare_via_python(path, old_source, new_source, opts)
    except ModelicaParseError as py_err:
        notes.append(f"Python parser fallback triggered: {py_err}")

    try:
        res = compare_via_om_mcp(path, old_source, new_source, opts)
        res.fallback_notes = notes
        return res
    except MCPUnavailableError as mcp_err:
        notes.append(f"OpenModelica MCP fallback triggered: {mcp_err}")

    try:
        res = compare_via_omc(path, old_source, new_source, opts)
        res.fallback_notes = notes
        return res
    except Exception as omc_err:
        notes.append(f"omc CLI failed: {omc_err}")
        return FileChangeResult(
            path=path,
            status="M",
            is_modelica=True,
            documentation_only=False,
            parser_used=None,
            reason=f"All 3 parsers failed to parse file ({'; '.join(notes)})",
            fallback_notes=notes,
        )


def _worker_compare_task(
    task: tuple[str, str, str, ParseOptions]
) -> FileChangeResult:
    path, old_src, new_src, opts = task
    return compare_modelica_contents(path, old_src, new_src, opts)


# ---------------------------------------------------------------------------
# Git Diff & Directory Comparison Orchestration (Parallel)
# ---------------------------------------------------------------------------


@dataclass
class DiffItem:
    """Raw file change discovered between two versions."""

    path: str
    status: str                  # 'M', 'A', 'D', 'R', 'C', 'T'
    old_path: Optional[str] = None
    old_blob: Optional[str] = None
    new_blob: Optional[str] = None
    old_fs_path: Optional[Path] = None
    new_fs_path: Optional[Path] = None


def _run_git(repo: Path, args: Sequence[str]) -> bytes:
    proc = subprocess.run(
        ["git", *args],
        cwd=str(repo),
        capture_output=True,
        check=False,
    )
    if proc.returncode != 0:
        err = proc.stderr.decode("utf-8", errors="replace").strip()
        raise RuntimeError(f"git {' '.join(args)} failed: {err}")
    return proc.stdout


def _batch_read_git_blobs(repo: Path, shas: Iterable[str]) -> dict[str, str]:
    """Read arbitrarily many git blobs in a single ``git cat-file --batch`` call."""
    unique_shas = [s for s in dict.fromkeys(shas) if s and set(s) != {"0"}]
    if not unique_shas:
        return {}

    proc = subprocess.Popen(
        ["git", "cat-file", "--batch"],
        cwd=str(repo),
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
    )
    assert proc.stdin is not None and proc.stdout is not None
    req_bytes = ("\n".join(unique_shas) + "\n").encode("ascii")
    out, err = proc.communicate(req_bytes)
    if proc.returncode != 0:
        raise RuntimeError(
            f"git cat-file --batch failed: {err.decode('utf-8', errors='replace')}"
        )

    blobs: dict[str, str] = {}
    pos = 0
    n = len(out)
    req_idx = 0
    while pos < n and req_idx < len(unique_shas):
        nl = out.find(b"\n", pos)
        if nl == -1:
            break
        header = out[pos:nl].decode("ascii", errors="replace").split()
        pos = nl + 1
        sha = header[0]
        req_sha = unique_shas[req_idx]
        req_idx += 1
        if len(header) >= 3 and header[1] == "blob":
            size = int(header[2])
            content = out[pos : pos + size]
            pos += size
            if pos < n and out[pos : pos + 1] == b"\n":
                pos += 1
            decoded = content.decode("utf-8", errors="replace")
            blobs[sha] = decoded
            blobs[req_sha] = decoded
        else:
            raise RuntimeError(f"Unexpected git cat-file header: {' '.join(header)}")
    return blobs


def discover_git_changes(
    repo: Path,
    base_ref: str,
    target_ref: Optional[str] = None,
    use_merge_base: bool = False,
    include_untracked: bool = False,
    paths: Optional[Sequence[str]] = None,
) -> tuple[str, str, list[DiffItem]]:
    """Discover all changed files between ``base_ref`` and ``target_ref`` (or working tree)."""
    resolved_base = (
        _run_git(repo, ["rev-parse", "--verify", base_ref]).decode("ascii").strip()
    )
    if use_merge_base:
        mb_target = target_ref or "HEAD"
        resolved_base = (
            _run_git(repo, ["merge-base", resolved_base, mb_target])
            .decode("ascii")
            .strip()
        )

    diff_cmd = ["diff", "--raw", "--no-abbrev", "-z", "-M", resolved_base]
    target_label = "WORKING_TREE"
    if target_ref is not None:
        resolved_target = (
            _run_git(repo, ["rev-parse", "--verify", target_ref])
            .decode("ascii")
            .strip()
        )
        diff_cmd.append(resolved_target)
        target_label = f"{target_ref} ({resolved_target[:10]})"
    if paths:
        diff_cmd.append("--")
        diff_cmd.extend(paths)

    raw_out = _run_git(repo, diff_cmd)
    parts = raw_out.split(b"\x00")
    items: list[DiffItem] = []
    idx = 0
    while idx < len(parts) and parts[idx]:
        meta = parts[idx].decode("utf-8", errors="replace")
        idx += 1
        # Format: :<oldmode> <newmode> <oldsha> <newsha> <status>
        # e.g. ":100644 100644 1234abc 5678def M"
        fields = meta.lstrip(":").split()
        old_sha, new_sha, raw_status = fields[2], fields[3], fields[4]
        status_code = raw_status[0]

        if status_code in {"R", "C"}:
            old_p = parts[idx].decode("utf-8", errors="replace")
            new_p = parts[idx + 1].decode("utf-8", errors="replace")
            idx += 2
            items.append(
                DiffItem(
                    path=new_p,
                    old_path=old_p,
                    status=status_code,
                    old_blob=old_sha,
                    new_blob=new_sha if target_ref is not None else None,
                    new_fs_path=(repo / new_p) if target_ref is None else None,
                )
            )
        else:
            p = parts[idx].decode("utf-8", errors="replace")
            idx += 1
            items.append(
                DiffItem(
                    path=p,
                    status=status_code,
                    old_blob=old_sha if status_code != "A" else None,
                    new_blob=(
                        new_sha
                        if (target_ref is not None and status_code != "D")
                        else None
                    ),
                    new_fs_path=(
                        (repo / p)
                        if (target_ref is None and status_code != "D")
                        else None
                    ),
                )
            )

    if target_ref is None and include_untracked:
        ls_cmd = ["ls-files", "--others", "--exclude-standard", "-z"]
        if paths:
            ls_cmd.append("--")
            ls_cmd.extend(paths)
        untracked_out = _run_git(repo, ls_cmd)
        for raw_u in untracked_out.split(b"\x00"):
            if raw_u:
                up = raw_u.decode("utf-8", errors="replace")
                items.append(
                    DiffItem(path=up, status="A", new_fs_path=repo / up)
                )

    base_label = f"{base_ref} ({resolved_base[:10]})"
    return base_label, target_label, items


def _is_devnull(path: Path) -> bool:
    return str(path) == os.devnull


def discover_path_pair_changes(old_path: Path, new_path: Path) -> list[DiffItem]:
    """Discover changed files between two files or two directories.

    Also handles single-file additions (``old_path`` missing or ``/dev/null``
    while ``new_path`` is a file) and single-file removals (``old_path`` is a
    file while ``new_path`` is missing or ``/dev/null``) without raising.
    """
    old_is_null = _is_devnull(old_path)
    new_is_null = _is_devnull(new_path)

    if old_path.is_file() and not old_is_null and new_path.is_file() and not new_is_null:
        return [
            DiffItem(
                path=str(new_path),
                old_path=str(old_path) if old_path != new_path else None,
                status="M",
                old_fs_path=old_path,
                new_fs_path=new_path,
            )
        ]

    # Single-file added in v2 (absent or /dev/null in v1, regular file in v2)
    if (old_is_null or not old_path.exists()) and new_path.is_file() and not new_is_null:
        return [
            DiffItem(
                path=str(new_path),
                status="A",
                new_fs_path=new_path,
            )
        ]

    # Single-file removed in v2 (regular file in v1, absent or /dev/null in v2)
    if old_path.is_file() and not old_is_null and (new_is_null or not new_path.exists()):
        return [
            DiffItem(
                path=str(old_path),
                status="D",
                old_fs_path=old_path,
            )
        ]

    if old_path.is_dir() and new_path.is_dir():
        old_files = {
            p.relative_to(old_path).as_posix(): p
            for p in old_path.rglob("*")
            if p.is_file()
        }
        new_files = {
            p.relative_to(new_path).as_posix(): p
            for p in new_path.rglob("*")
            if p.is_file()
        }
        all_rels = sorted(set(old_files.keys()) | set(new_files.keys()))
        items: list[DiffItem] = []
        for rel in all_rels:
            in_old = rel in old_files
            in_new = rel in new_files
            if in_old and in_new:
                if old_files[rel].read_bytes() != new_files[rel].read_bytes():
                    items.append(
                        DiffItem(
                            path=rel,
                            status="M",
                            old_fs_path=old_files[rel],
                            new_fs_path=new_files[rel],
                        )
                    )
            elif in_new:
                items.append(
                    DiffItem(path=rel, status="A", new_fs_path=new_files[rel])
                )
            else:
                items.append(
                    DiffItem(path=rel, status="D", old_fs_path=old_files[rel])
                )
        return items

    raise ValueError(
        f"--old ({old_path}) and --new ({new_path}) must both be files or both be directories"
    )


_STATUS_REASON_LABELS: dict[str, str] = {
    "A": "Added file (new model/file)",
    "D": "Deleted file",
    "R": "Renamed file",
    "C": "Copied file",
    "T": "File type changed",
}


def evaluate_diff_items(
    items: Sequence[DiffItem],
    options: ParseOptions,
    repo: Optional[Path] = None,
    max_workers: Optional[int] = None,
) -> list[FileChangeResult]:
    """Classify all changed files, analyzing modified ``.mo`` files in parallel."""
    # Batch-fetch any required git blobs upfront in one fast streaming call
    blob_shas: list[str] = []
    for it in items:
        if it.status == "M" and it.path.endswith(".mo"):
            if it.old_blob:
                blob_shas.append(it.old_blob)
            if it.new_blob:
                blob_shas.append(it.new_blob)
    blob_map = _batch_read_git_blobs(repo, blob_shas) if (repo and blob_shas) else {}

    results_by_idx: dict[int, FileChangeResult] = {}
    parallel_tasks: list[tuple[int, tuple[str, str, str, ParseOptions]]] = []

    for idx, it in enumerate(items):
        is_mo = it.path.endswith(".mo")
        if not is_mo:
            results_by_idx[idx] = FileChangeResult(
                path=it.path,
                old_path=it.old_path,
                status=it.status,
                is_modelica=False,
                documentation_only=False,
                reason=f"Non-Modelica file ({it.status})",
            )
            continue

        if it.status != "M":
            reason = _STATUS_REASON_LABELS.get(
                it.status, f"File status {it.status}"
            )
            if it.old_path:
                reason = f"{reason}: {it.old_path} -> {it.path}"
            results_by_idx[idx] = FileChangeResult(
                path=it.path,
                old_path=it.old_path,
                status=it.status,
                is_modelica=True,
                documentation_only=False,
                reason=reason,
            )
            continue

        if it.new_blob is None and (
            it.new_fs_path is None or not it.new_fs_path.is_file()
        ):
            results_by_idx[idx] = FileChangeResult(
                path=it.path,
                old_path=it.old_path,
                status="D",
                is_modelica=True,
                documentation_only=False,
                reason="Deleted file",
            )
            continue

        if it.old_blob is None and (
            it.old_fs_path is None or not it.old_fs_path.is_file()
        ):
            results_by_idx[idx] = FileChangeResult(
                path=it.path,
                old_path=it.old_path,
                status="A",
                is_modelica=True,
                documentation_only=False,
                reason="Added file (new model/file)",
            )
            continue

        old_src = (
            blob_map[it.old_blob]
            if it.old_blob
            else it.old_fs_path.read_text(encoding="utf-8", errors="replace")
        )
        new_src = (
            blob_map[it.new_blob]
            if it.new_blob
            else it.new_fs_path.read_text(encoding="utf-8", errors="replace")
        )
        parallel_tasks.append((idx, (it.path, old_src, new_src, options)))

    workers = max_workers or os.cpu_count() or 1
    # Note: OpenModelica MCP workspace is stateful, so serialize if forced to MCP
    if options.parser_mode == "mcp" or len(parallel_tasks) <= 1 or workers <= 1:
        for idx, task in parallel_tasks:
            results_by_idx[idx] = _worker_compare_task(task)
    else:
        with ProcessPoolExecutor(max_workers=min(workers, len(parallel_tasks))) as pool:
            fut_to_idx = {
                pool.submit(_worker_compare_task, task): idx
                for idx, task in parallel_tasks
            }
            for fut in as_completed(fut_to_idx):
                results_by_idx[fut_to_idx[fut]] = fut.result()

    return [results_by_idx[i] for i in range(len(items))]


# ---------------------------------------------------------------------------
# Parse Validation Mode (for bulk grammar verification)
# ---------------------------------------------------------------------------


def _worker_validate_parse(args: tuple[str, ParseOptions]) -> tuple[str, Optional[str]]:
    file_path, opts = args
    try:
        src = Path(file_path).read_text(encoding="utf-8", errors="replace")
        parse_modelica_python(src, opts)
        return (file_path, None)
    except Exception as exc:
        return (file_path, str(exc))


def validate_parse_paths(
    targets: Sequence[Path], options: ParseOptions, max_workers: Optional[int] = None
) -> tuple[int, list[tuple[str, str]]]:
    mo_files: list[str] = []
    for t in targets:
        if t.is_file() and t.suffix == ".mo":
            mo_files.append(str(t))
        elif t.is_dir():
            mo_files.extend(str(p) for p in sorted(t.rglob("*.mo")) if p.is_file())
    workers = max_workers or os.cpu_count() or 1
    failures: list[tuple[str, str]] = []
    tasks = [(f, options) for f in mo_files]
    with ProcessPoolExecutor(max_workers=min(workers, max(1, len(tasks)))) as pool:
        for fpath, err in pool.map(_worker_validate_parse, tasks, chunksize=32):
            if err is not None:
                failures.append((fpath, err))
    return len(mo_files), failures


# ---------------------------------------------------------------------------
# Reporting (Human-Readable & JSON)
# ---------------------------------------------------------------------------


def format_report_json(
    base_label: str,
    target_label: str,
    results: Sequence[FileChangeResult],
    options: ParseOptions,
) -> str:
    doc_only = [r for r in results if r.documentation_only]
    non_doc = [r for r in results if not r.documentation_only and r.status != "U"]
    payload = {
        "comparison": {
            "base": base_label,
            "target": target_label,
            "include_class_comments": options.include_class_comments,
            "allow_code_comments": options.allow_code_comments,
            "parser_mode": options.parser_mode,
        },
        "summary": {
            "total_flagged_changes": len(doc_only) + len(non_doc),
            "documentation_only_count": len(doc_only),
            "non_documentation_count": len(non_doc),
            "documentation_only_models": [
                cls for r in doc_only for cls in (r.class_names or [r.path])
            ],
        },
        "documentation_only_files": [asdict(r) for r in doc_only],
        "other_changed_files": [asdict(r) for r in non_doc],
        "all_results": [asdict(r) for r in results],
    }
    return json.dumps(payload, indent=2)


def format_report_text(
    base_label: str,
    target_label: str,
    results: Sequence[FileChangeResult],
    only_doc: bool = False,
    only_non_doc: bool = False,
) -> str:
    doc_only = [r for r in results if r.documentation_only]
    non_doc = [r for r in results if not r.documentation_only and r.status != "U"]
    unchanged = [r for r in results if r.status == "U"]

    lines: list[str] = []
    lines.append(f"Comparison: {base_label} -> {target_label}")
    lines.append(
        f"Summary: {len(doc_only) + len(non_doc)} changed file(s) flagged | "
        f"{len(doc_only)} documentation-only Modelica file(s) | "
        f"{len(non_doc)} non-documentation change(s)"
        + (f" | {len(unchanged)} unchanged" if unchanged else "")
    )
    lines.append("=" * 78)

    if not only_non_doc:
        lines.append(f"\nDocumentation-Only Modelica Changes ({len(doc_only)}):")
        if not doc_only:
            lines.append("  (none)")
        for r in doc_only:
            cls_str = f" [{', '.join(r.class_names)}]" if r.class_names else ""
            kinds_str = ", ".join(r.doc_change_kinds) if r.doc_change_kinds else "doc"
            lines.append(
                f"  [DOC-ONLY] {r.path}{cls_str} "
                f"(kinds: {kinds_str}; parser: {r.parser_used})"
            )

    if not only_doc:
        lines.append(f"\nNon-Documentation / Other Flagged Changes ({len(non_doc)}):")
        if not non_doc:
            lines.append("  (none)")
        for r in non_doc:
            cls_str = f" [{', '.join(r.class_names)}]" if r.class_names else ""
            lines.append(
                f"  [{r.status}] {r.path}{cls_str} -> {r.reason}"
            )

    return "\n".join(lines)


# ---------------------------------------------------------------------------
# CLI Argument Parser & Entry Point
# ---------------------------------------------------------------------------


def build_arg_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="filter_doc_changes.py",
        description=(
            "Flag all changes between two git versions or file/directory pairs "
            "and identify Modelica (.mo) models whose changes are exclusively in "
            "HTML Documentation (info/revisions) or component/instantiation "
            "documentation strings."
        ),
    )

    mode_group = parser.add_argument_group("Comparison Source")
    mode_group.add_argument(
        "--repo",
        type=Path,
        default=Path("."),
        help="Git repository path when comparing git refs (default: current directory).",
    )
    mode_group.add_argument(
        "--base",
        type=str,
        default=None,
        help="Base git branch/commit/tag (e.g., master, origin/master, HEAD~1). Defaults to HEAD when comparing working tree.",
    )
    mode_group.add_argument(
        "--target",
        type=str,
        default=None,
        help="Target git branch/commit/tag. Omit to compare --base against the current working tree.",
    )
    mode_group.add_argument(
        "--merge-base",
        action="store_true",
        help="Compare from git merge-base(base, target) (equivalent to three-dot 'base...target').",
    )
    mode_group.add_argument(
        "--include-untracked",
        action="store_true",
        help="Also flag untracked files when comparing against the working tree.",
    )
    mode_group.add_argument(
        "--paths",
        nargs="*",
        default=None,
        help="Optional repository subpaths to restrict git diff.",
    )
    mode_group.add_argument(
        "--old",
        type=Path,
        default=None,
        help="Explicit old .mo file or directory (bypasses git).",
    )
    mode_group.add_argument(
        "--new",
        type=Path,
        default=None,
        help="Explicit new .mo file or directory (bypasses git).",
    )
    mode_group.add_argument(
        "--validate-parse",
        nargs="+",
        type=Path,
        default=None,
        metavar="PATH",
        help="Validate pure-Python Modelica parsing across one or more .mo files/directories.",
    )

    rule_group = parser.add_argument_group("Documentation Scope Rules")
    rule_group.add_argument(
        "--include-class-comments",
        action="store_true",
        help=(
            "Also treat class definition header descriptions (e.g., 'model M \"summary\"') "
            "and enumeration literal descriptions as documentation-only."
        ),
    )
    rule_group.add_argument(
        "--disallow-code-comments",
        action="store_true",
        help="Flag Modelica // and /* ... */ code comment edits as non-documentation changes.",
    )

    exec_group = parser.add_argument_group("Parser & Parallel Execution")
    exec_group.add_argument(
        "--parser",
        choices=["auto", "python", "mcp", "omc"],
        default="auto",
        help="Parser tier selection: 'auto' tries python -> mcp -> omc (default: auto).",
    )
    exec_group.add_argument(
        "--mcp-url",
        type=str,
        default=os.environ.get(
            "OPENMODELICA_MCP_URL", "http://localhost:3000/mcp"
        ),
        help="OpenModelica MCP server URL (default: http://localhost:3000/mcp).",
    )
    exec_group.add_argument(
        "--omc-bin",
        type=str,
        default="omc",
        help="Path or name of OpenModelica compiler CLI binary (default: omc).",
    )
    exec_group.add_argument(
        "-j",
        "--jobs",
        type=int,
        default=os.cpu_count() or 1,
        help="Maximum parallel worker processes (default: CPU count).",
    )

    out_group = parser.add_argument_group("Output Formatting")
    out_group.add_argument(
        "--format",
        choices=["text", "json"],
        default="text",
        help="Output format (default: text).",
    )
    out_group.add_argument(
        "--json",
        action="store_true",
        help="Shorthand for --format json.",
    )
    out_group.add_argument(
        "--only-doc",
        action="store_true",
        help="In text output, list only documentation-only Modelica files.",
    )
    out_group.add_argument(
        "--only-non-doc",
        action="store_true",
        help="In text output, list only non-documentation changes.",
    )
    return parser


def main(argv: Optional[Sequence[str]] = None) -> int:
    parser = build_arg_parser()
    args = parser.parse_args(argv)

    options = ParseOptions(
        include_class_comments=args.include_class_comments,
        allow_code_comments=not args.disallow_code_comments,
        parser_mode=args.parser,
        mcp_url=args.mcp_url,
        omc_bin=args.omc_bin,
    )

    if args.validate_parse:
        total, failures = validate_parse_paths(
            args.validate_parse, options, max_workers=args.jobs
        )
        if failures:
            print(
                f"Parsed {total} .mo files: {len(failures)} failed.",
                file=sys.stderr,
            )
            for fpath, err in failures[:30]:
                print(f"  [FAIL] {fpath}: {err}", file=sys.stderr)
            return 1
        print(f"Successfully parsed all {total} .mo files with pure-Python parser.")
        return 0

    if (args.old is None) != (args.new is None):
        parser.error("Both --old and --new must be provided together.")

    try:
        if args.old is not None and args.new is not None:
            base_label = str(args.old)
            target_label = str(args.new)
            diff_items = discover_path_pair_changes(args.old, args.new)
            results = evaluate_diff_items(
                diff_items, options, repo=None, max_workers=args.jobs
            )
        else:
            repo_path = args.repo.resolve()
            base_ref = args.base or "HEAD"
            base_label, target_label, diff_items = discover_git_changes(
                repo=repo_path,
                base_ref=base_ref,
                target_ref=args.target,
                use_merge_base=args.merge_base,
                include_untracked=args.include_untracked,
                paths=args.paths,
            )
            results = evaluate_diff_items(
                diff_items, options, repo=repo_path, max_workers=args.jobs
            )
    except Exception as exc:
        print(f"Error: {exc}", file=sys.stderr)
        return 2

    out_fmt = "json" if args.json else args.format
    if out_fmt == "json":
        print(format_report_json(base_label, target_label, results, options))
    else:
        print(
            format_report_text(
                base_label,
                target_label,
                results,
                only_doc=args.only_doc,
                only_non_doc=args.only_non_doc,
            )
        )
    return 0


if __name__ == "__main__":
    sys.exit(main())
