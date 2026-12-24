# Examples & Verification Suite for `filter-documentation-changes`

This directory contains a realistic Modelica package snapshot pair (`v1/` and `v2/` for `Buildings.Examples.DocFilterDemo`) and an executable demonstration and verification runner (`run_demo_and_tests.py`) evaluating `scripts/filter_doc_changes.py`.

## Directory Layout

- `v1/` — Baseline snapshot of `Buildings.Examples.DocFilterDemo` (including subpackage `Controls/` and `Resources/Scripts/Dymola/`).
- `v2/` — Updated snapshot containing documentation-only edits, tricky semantic/annotation lookalikes, added/deleted/renamed `.mo` models, and modified non-`.mo` files.
- `run_demo_and_tests.py` — Standalone executable demo + `unittest` verification suite covering parallel directory mode, temporary Git branch-vs-branch (`--merge-base` + `git mv`) mode, CLI flags, parser modes (`auto`, `python`, `omc`), and Python API usage.

## Example Model & File Matrix (`v1` $\rightarrow$ `v2`)

| File Path | Change Summary (`v1` $\rightarrow$ `v2`) | Default `documentation_only` | CLI Override Behavior |
| :--- | :--- | :---: | :--- |
| `HtmlInfoAndRevisions.mo` | Updates multi-line HTML `info` (using `"..." + "..."` concatenation, escaped quotes `\"`, `modelica://` links, and literal `//` / `/* */` inside HTML strings) and adds a new `revisions` section | **Yes** | Remains **Yes** under `--disallow-code-comments` |
| `StandardComponentDocs.mo` | Updates doc strings on `constant`, `parameter` (including adding a missing doc string on `k`), `RealInput`/`RealOutput` connectors, `Gain` block instance, `protected` variable, and `replaceable package Medium = ...` | **Yes** | **Yes** in both `python` and `omc` parsers |
| `ComponentAndPackageDocs.mo` | Updates doc strings across `constant` (`"..." + "..."` concatenation), `parameter`, `final parameter`, connectors, `PID` block, `TemperatureTwoPort` model, `protected` variable/block, and adds both `replaceable package Medium` and `constrainedby` doc strings | **Yes** | **Yes** in both `python` and `omc` parsers |
| `Controls/CombinedDocsAndCodeComments.mo` | Nested subpackage `block` combining `Documentation(info, revisions)`, parameter/connector/variable doc strings, `//` and `/* ... */` equation comments, and line-wrapping whitespace | **Yes** | **No** when `--disallow-code-comments` is passed |
| `ClassHeaderDescriptionChanged.mo` | Changes class header description (`model ClassHeaderDescriptionChanged "..."`) + `revisions` | **No** | Becomes **Yes** when `--include-class-comments` is passed |
| `ParameterStringValueChanged.mo` | Changes `parameter String controlMode = "heating"` $\rightarrow$ `"cooling"` while keeping its doc string `"Operating mode selector"` identical | **No** | Always **No** |
| `UnitAttributeChanged.mo` | Changes `unit="K"` $\rightarrow$ `unit="degC"` alongside a parameter doc string and `revisions` update | **No** | Always **No** |
| `DialogAndIconTextChanged.mo` | Changes `Dialog(group=...)` and `Icon(graphics={Text(textString=...)})` alongside a parameter doc string update | **No** | Always **No** |
| `PlacementChanged.mo` | Changes component `Placement(transformation(extent=...))` coordinates alongside a component doc string update | **No** | Always **No** |
| `EquationChanged.mo` | Reverses `(TOut - TIn)` $\rightarrow$ `(TIn - TOut)` in `equation` alongside HTML `info` and `revisions` updates | **No** | Always **No** |
| `AssertMessageChanged.mo` | Changes only the diagnostic string literal inside `assert(m_flow_nominal > 0, "...")` + `revisions` | **No** | Always **No** |
| `ChoicesAnnotationChanged.mo` | Changes only the GUI label string inside `annotation(choices(choice(redeclare ... "label")))` | **No** | Always **No** |
| `DeprecatedPump.mo` | Present in `v1/`, deleted in `v2/` (`D`) | **No** | Always **No** |
| `NewHeatRecovery.mo` | Absent in `v1/`, added in `v2/` (`A`) | **No** | Always **No** |
| `LegacySensor.mo` $\rightarrow$ `SupplyTemperatureSensor.mo` | Renamed via `git mv` in Git mode (`R*`) or `D` + `A` in directory mode | **No** | Always **No** |
| `package.order`, `Resources/.../ConvertDocFilterDemo.mos` | Modified non-`.mo` files (`M`) | **No** | Always **No** |
| `package.mo`, `Controls/package.mo`, `Controls/package.order` | Unchanged between `v1/` and `v2/` | *(not flagged)* | Never flagged |

## Running the Demo and Tests

Run the full demonstration (directory diff + temporary Git branch diff) followed by the automated `unittest` suite from the repository root:

```bash
python3 .agents/skills/filter-documentation-changes/examples/run_demo_and_tests.py
```

Run only the `unittest` suite without the demo banner output:

```bash
python3 .agents/skills/filter-documentation-changes/examples/run_demo_and_tests.py --no-demo
```

Enforce strict 100% parity between `--parser omc` (Tier 3 fallback) and `--parser python` (Tier 1) on `constrainedby` comments and equation-level `//` comments:

```bash
python3 .agents/skills/filter-documentation-changes/examples/run_demo_and_tests.py --no-demo --strict-omc-parity
```

Or invoke `filter_doc_changes.py` directly on the example directories:

```bash
python3 .agents/skills/filter-documentation-changes/scripts/filter_doc_changes.py \
  --old .agents/skills/filter-documentation-changes/examples/v1 \
  --new .agents/skills/filter-documentation-changes/examples/v2 \
  -j 4
```
