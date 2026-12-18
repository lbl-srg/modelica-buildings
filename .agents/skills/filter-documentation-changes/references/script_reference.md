# Script Reference: `filter_doc_changes.py`

## 1. Purpose & Design Rationale (`SKILL.md` vs. `AGENTS.md`)

`filter_doc_changes.py` programmatically flags all file changes between two versions and determines whether modified Modelica (`.mo`) classes contain **only** documentation changes.

### Why This Feature Is Packaged as `.agents/skills/filter-documentation-changes/SKILL.md`

- **Progressive Disclosure vs. Always-On Context Cost**: `AGENTS.md` files are always-on directory rules loaded into every conversation turn across the repository, consuming context budget during unrelated simulation or modeling work. `SKILL.md` loads only its short `name` and `description` metadata by default and expands full instructions on demand when reviewing Modelica changes.
- **Co-Located Tooling**: `.agents/skills/filter-documentation-changes/` encapsulates `SKILL.md`, `scripts/filter_doc_changes.py`, `references/script_reference.md`, and `examples/` in one cohesive package while leaving `.agents/skills/` clean and extensible for future `SKILL.md` packages without directory clashes.

---

## 2. Classification Rules (What Counts as Documentation-Only)

| Modelica Construct | Example | Default (`documentation_only`) | Notes / CLI Override |
| :--- | :--- | :--- | :--- |
| `Documentation(info=...)` | `Documentation(info="<html>...</html>")` | **Yes** (`html_info`) | Includes `"..." + "..."` concatenation and adding/removing `Documentation` or `info` |
| `Documentation(revisions=...)` | `Documentation(revisions="<html>...</html>")` | **Yes** (`html_revisions`) | Includes `"..." + "..."` concatenation and adding a new `revisions` section |
| `constant` description string | `constant Real c = 1 "Constant doc";` | **Yes** (`constant_doc`) | Includes adding/removing a previously absent description string |
| `parameter` description string | `parameter Real k = 1 "Gain";` | **Yes** (`parameter_doc`) | Preserves parameter bindings, `min`/`max`/`unit` attributes, and `Dialog` annotations |
| Variable / connector description | `Real x "State";`, `RealInput u "Input";` | **Yes** (`variable_doc` / `instantiation_doc`) | Applies to `public` and `protected` declarations |
| Class instantiation description | `PID con(k=1) "Controller";` | **Yes** (`instantiation_doc`) | Covers `model`, `block`, `package`, `connector`, `record`, `function` instances |
| `replaceable` / `redeclare` short class & `constrainedby` | `replaceable package Medium = ... "Medium" constrainedby ... "Constraint";` | **Yes** (`instantiation_doc`) | Excludes `redeclare` inside `annotation(choices(choice(... "GUI label")))` |
| Source comments & whitespace | `// note`, `/* block */`, line wrapping | **Yes** (`code_comment`, `whitespace`) | Pass `--disallow-code-comments` to flag `//` and `/* ... */` edits |
| Class definition header description | `model MyModel "One-line summary"` | **No** (flagged) | Pass `--include-class-comments` to treat as documentation-only |
| `enumeration` literal description | `type E = enumeration(a "desc a")` | **No** (flagged) | Pass `--include-class-comments` to treat as documentation-only |
| Attribute / parameter string values | `unit="K"` $\rightarrow$ `unit="degC"`, `parameter String s="a"` | **No** (flagged) | Always flagged as semantic/binding change |
| Non-`Documentation` annotations | `Dialog(...)`, `Placement(...)`, `Icon(...)`, `Diagram(...)`, `experiment(...)`, `Text(textString="...")`, `__Dymola_Commands(file="..." "label")` | **No** (flagged) | Always flagged as non-documentation annotation change |
| Equations, algorithms, `connect`, `assert` messages | `y = 2*u;`, `assert(x > 0, "msg");` | **No** (flagged) | Always flagged with exact old/new line and column |
| Added / Deleted / Renamed / Non-`.mo` files | `A`, `D`, `R`, `.mos`, `.py`, `package.order` | **No** (flagged) | Always listed in non-documentation flagged changes |

---

## 3. Three-Tier Parsing Architecture & Parallel Execution

1. **Batch Git Discovery & Blob Streaming**:
   - Uses `git diff --raw --no-abbrev -z -M` to collect all changed paths, statuses, and blob SHAs in a single command.
   - Reads all old/new `.mo` blobs in a single `git cat-file --batch` stream (avoiding per-file `git show` subprocess overhead).
2. **Parallel Worker Pool**:
   - Dispatches modified `.mo` pairs across `concurrent.futures.ProcessPoolExecutor` (`-j / --jobs`, defaulting to `os.cpu_count()`).
3. **Parser Cascade (`--parser auto|python|mcp|omc`)**:
   - **Tier 1 (`python`)**: Pure-Python Modelica 3.6 Concrete Syntax lexer (`tokenize_modelica`) and recursive-descent parser (`parse_modelica_python`). Zero third-party Python or OpenModelica dependencies. Parses all 6,100+ `.mo` files in `Buildings` in ~1.7 seconds.
   - **Tier 2 (`mcp`)**: Streamable HTTP JSON-RPC 2.0 client connecting to the OpenModelica (OMEdit) MCP server (`http://localhost:3000/mcp`). Loads old and new code into isolated scratch classes (`__DocFilter_<uid>_Old` / `_New`), strips documentation, compares listings, and deletes the scratch classes.
   - **Tier 3 (`omc`)**: Standalone OpenModelica CLI fallback. Verifies matching `within` headers, rewrites `within ...;` to `within;` in a temporary sandbox so `omc` parses the file in ~0.1 s without loading `Buildings`, clears `Documentation` (`setDocumentationAnnotation`) and component comments (`setComponentComment`), and compares `list(...)` AST outputs.

---

## 4. Command-Line Interface Reference

```text
usage: filter_doc_changes.py [-h] [--repo REPO] [--base BASE] [--target TARGET]
                             [--merge-base] [--include-untracked]
                             [--paths [PATHS ...]] [--old OLD] [--new NEW]
                             [--validate-parse PATH [PATH ...]]
                             [--include-class-comments] [--disallow-code-comments]
                             [--parser {auto,python,mcp,omc}] [--mcp-url MCP_URL]
                             [--omc-bin OMC_BIN] [-j JOBS]
                             [--format {text,json}] [--json]
                             [--only-doc] [--only-non-doc]
```

### Key Options

- `--repo PATH`: Git repository root (default: `.`).
- `--base REF`: Base git branch, tag, or commit (default: `HEAD`).
- `--target REF`: Target git branch, tag, or commit. Omit to compare `--base` against the working tree.
- `--merge-base`: Compare against `git merge-base <base> <target>` (three-dot `base...target` semantics).
- `--include-untracked`: Include untracked files when comparing against the working tree.
- `--paths PATH ...`: Restrict git diff to one or more subdirectories/files.
- `--old PATH --new PATH`: Compare two `.mo` files or two directory trees directly without git.
- `--validate-parse PATH ...`: Validate pure-Python Modelica parsing across `.mo` files/directories in parallel.
- `--include-class-comments`: Treat class header descriptions (`model M "summary"`) and `enumeration` literal descriptions as documentation-only.
- `--disallow-code-comments`: Flag `//` and `/* ... */` source comment changes as non-documentation changes.
- `--parser {auto,python,mcp,omc}`: Select parser mode (`auto` runs `python` $\rightarrow$ `mcp` $\rightarrow$ `omc`).
- `-j, --jobs N`: Number of parallel worker processes (default: CPU core count).
- `--format {text,json}` / `--json`: Emit human-readable report or structured JSON.
- `--only-doc` / `--only-non-doc`: Filter displayed sections in text output.

### Exit Codes

- `0`: Comparison (or `--validate-parse`) completed successfully.
- `1`: `--validate-parse` encountered one or more `.mo` parse failures.
- `2`: Invalid CLI arguments, invalid git revision, or runtime I/O error.

---

## 5. JSON Output Schema

```json
{
  "comparison": {
    "base": "master (1a17eb2381)",
    "target": "HEAD (093cddcf67)",
    "include_class_comments": false,
    "allow_code_comments": true,
    "parser_mode": "auto"
  },
  "summary": {
    "total_flagged_changes": 33,
    "documentation_only_count": 5,
    "non_documentation_count": 28,
    "documentation_only_models": [
      "Buildings.Controls.OBC.CDL.Reals.PID"
    ]
  },
  "documentation_only_files": [
    {
      "path": "Buildings/Controls/OBC/CDL/Reals/PID.mo",
      "status": "M",
      "is_modelica": true,
      "documentation_only": true,
      "class_names": ["Buildings.Controls.OBC.CDL.Reals.PID"],
      "parser_used": "python",
      "doc_change_kinds": ["html_info", "html_revisions"],
      "reason": "Only documentation changed (html_info, html_revisions)",
      "old_path": null,
      "fallback_notes": []
    }
  ],
  "other_changed_files": [
    {
      "path": "Buildings/Controls/OBC/CDL/Reals/Ramp.mo",
      "status": "M",
      "is_modelica": true,
      "documentation_only": false,
      "class_names": ["Buildings.Controls.OBC.CDL.Reals.Ramp"],
      "parser_used": "python",
      "doc_change_kinds": [],
      "reason": "Old L15:24 ('raisingSlewRate') != New L15:24 ('0.001'): parameter/component modification or binding changed",
      "old_path": null,
      "fallback_notes": []
    }
  ],
  "all_results": []
}
```

---

## 6. Python Library API

`filter_doc_changes.py` can also be imported directly from Python workflows or test suites:

```python
from pathlib import Path
import sys

sys.path.insert(0, ".agents/skills/filter-documentation-changes/scripts")
from filter_doc_changes import ParseOptions, compare_modelica_contents

opts = ParseOptions(include_class_comments=False, allow_code_comments=True)
result = compare_modelica_contents("MyModel.mo", old_mo_text, new_mo_text, opts)
print(result.documentation_only, result.doc_change_kinds, result.reason)
```

---

## 7. Examples & Automated Verification Suite

A complete set of example Modelica models (`v1/` and `v2/` snapshots) and an automated demonstration + `unittest` suite are located in:

- [examples/README.md](../examples/README.md) — Matrix of positive documentation-only models and negative lookalike traps.
- [examples/run_demo_and_tests.py](../examples/run_demo_and_tests.py) — Runs parallel directory comparisons, temporary Git branch-vs-branch (`--merge-base` + `git mv`) checks, CLI flag overrides, and strict Tier 1 (`python`) vs. Tier 3 (`omc`) parity tests.
