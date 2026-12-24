---
name: filter-documentation-changes
description: >-
  Use this skill to review and flag all changes between two git branches, commits,
  working-tree versions, or Modelica (.mo) file/directory pairs, and programmatically
  identify which Modelica models changed exclusively in documentation (HTML info and
  revisions sections, component/instantiation documentation strings, and code comments).
---

# Skill: Filter Documentation-Only Changes in Modelica Classes

## Overview

When reviewing changes across a Modelica library (such as comparing a feature or maintenance branch against `master`), use this skill and its parallel Python tool [filter_doc_changes.py](./scripts/filter_doc_changes.py) to:

1. **Flag all changed files** between two versions (including modified, added, deleted, renamed, and non-`.mo` files).
2. **Programmatically identify documentation-only Modelica models** — `.mo` files whose changes occur *exclusively* in:
   - HTML `info` and `revisions` strings inside `Documentation(...)` annotations,
   - Documentation strings (`string_comment`) of `constant`, `parameter`, variable, or class (`model`, `block`, `package`, `connector`, `record`, `type`, `function`) instantiation clauses (including `replaceable` short-class/package clauses and `constrainedby` comments), and
   - Modelica code comments (`// ...` and `/* ... */`) and non-semantic whitespace (configurable).

For full CLI options, JSON output schema, Python API usage, and grammar classification details, see [script_reference.md](./references/script_reference.md).

---

## Parsing Order (3-Tier Cascade)

By default (`--parser auto`), [filter_doc_changes.py](./scripts/filter_doc_changes.py) parses Modelica files in this strict priority order:

1. **Tier 1 — Pure-Python MLS Parser (No OpenModelica dependency)**: Tokenizes and parses Modelica Concrete Syntax (MLS 3.6 Appendix B) in pure Python across CPU cores in parallel (`ProcessPoolExecutor`), streaming git blobs via `git cat-file --batch`.
2. **Tier 2 — OpenModelica MCP Server**: If Tier 1 ever fails to parse a file, queries the OpenModelica (OMEdit) MCP server (`http://localhost:3000/mcp` or `$OPENMODELICA_MCP_URL`) using isolated temporary scratch class names so loaded `Buildings` classes are never mutated on disk.
3. **Tier 3 — `omc` Command Line**: If Tier 2 is unreachable or fails, runs `/usr/bin/omc` in isolated per-worker temporary directories to normalize documentation annotations and component comments and compare the parsed AST listings.

If any file in `--parser auto` mode triggers a fallback or fails all three tiers (reported in `fallback_notes`), and OMEdit is open in your session with MCP tools mounted directly in the agent, you may also inspect the class directly via the `openmodelica` MCP tools before falling back to `omc`.

---

## Workflow

### 1. Compare Current Branch or Working Tree Against Another Branch

- **Feature branch vs. `master` (since branch divergence — recommended for PR reviews)**:
  ```bash
  python3 .agents/skills/filter-documentation-changes/scripts/filter_doc_changes.py \
    --base master --target HEAD --merge-base
  ```
- **Working tree (including uncommitted edits) vs. `master`**:
  ```bash
  python3 .agents/skills/filter-documentation-changes/scripts/filter_doc_changes.py \
    --base master --include-untracked
  ```
- **Direct two-branch or commit comparison (`branchA` vs. `branchB`)**:
  ```bash
  python3 .agents/skills/filter-documentation-changes/scripts/filter_doc_changes.py \
    --base maint_13.x --target master
  ```
- **Restrict to specific package paths or emit machine-readable JSON**:
  ```bash
  python3 .agents/skills/filter-documentation-changes/scripts/filter_doc_changes.py \
    --base master --target HEAD --merge-base \
    --paths Buildings/Controls/OBC --json
  ```

### 2. Compare Explicit `.mo` Files or Directories

To compare standalone `.mo` file pairs or directory snapshots outside git:

```bash
python3 .agents/skills/filter-documentation-changes/scripts/filter_doc_changes.py \
  --old path/to/v1/Model.mo \
  --new path/to/v2/Model.mo
```

(`--old` and `--new` also accept two directories, flagging added, deleted, and non-`.mo` files while evaluating all modified `.mo` files in parallel.)

For runnable example `.mo` pairs and an automated verification suite, see [examples/README.md](./examples/README.md) and [run_demo_and_tests.py](./examples/run_demo_and_tests.py).

### 3. Optional Rule Adjustments

- **Class header & enumeration literal descriptions**: By default, changing the description string on a class definition header (e.g., `model PID "New summary"`) or an `enumeration` literal is **flagged as a non-documentation change** because it is a class definition rather than an instantiation clause. Pass `--include-class-comments` if the user wants class-header descriptions treated as documentation-only.
- **Source code comments (`//` and `/* ... */`)**: Treated as documentation-only by default. Pass `--disallow-code-comments` to flag `//` and `/* ... */` edits as code changes.
- **Parallelism**: Defaults to all available CPU cores (`-j / --jobs <N>`).

### 4. Review and Report Findings

When presenting results to the user:
1. State the exact comparison range (`base -> target`) and total flagged file count.
2. List the **Documentation-Only Modelica Models** (both file path and fully-qualified Modelica class name, along with `doc_change_kinds` such as `html_info`, `html_revisions`, `parameter_doc`, `instantiation_doc`, `code_comment`).
3. List the **Non-Documentation / Other Flagged Changes** (modified `.mo` files with semantic/code/annotation changes and their exact line/column mismatch reason, plus added/deleted/renamed `.mo` files and non-`.mo` files) that require full engineering/code review.
