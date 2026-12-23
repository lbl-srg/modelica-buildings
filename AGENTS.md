# Modelica Buildings Library — Agent Guidelines

Follow these repository requirements on every task:

1. **Python Dependencies, `uv`, 3-Day Age, & Transitive Security Pinning**:
   - Always use `uv` to manage and install Python dependencies everywhere; never use `pip`.
   - On `master` and non-`maint_*` branches: every Python invocation environment (`.` root/CI, `Buildings/Resources/Documentation/userGuide/`, `Buildings/Resources/Scripts/EnergyPlus/`, `Buildings/Resources/src/fluid/heatpumps/calibration/doc/`) must use `pyproject.toml` and `uv.lock` with exact `==` version pins, `[tool.uv] exclude-newer = "3 days"`, and 40-character commit SHAs (`git+https://...@<40-char-sha>`) for non-PyPI GitHub dependencies.
   - On `maint_*` branches only: use `requirements.txt` (for backward compatibility) with exact `==` version pins for all direct and transitive PyPI packages (verified via `uv pip compile`), `--no-deps` on every `uv pip install -r` invocation, and archive URLs with `--hash=sha256:<64-hex>` for non-PyPI GitHub dependencies.
   - Do not update package versions unless required by a security advisory or Python dependency conflict.
   - Every Python package (direct and transitive) and every GitHub Action in `.github/workflows/*.yml` must be **at least 3 days old** and pass transitive PyPI + OSV/GHSA security checks (including unfixed advisories unless temporarily documented with an expiry date in `.agents/skills/pin-dependencies/ignored-advisories.toml`). `BuildingsPy` (`buildingspy` on PyPI or `lbl-srg/BuildingsPy` on GitHub) is exempt from the 3-day age wait (`exclude-newer-package = { buildingspy = false }`), while all of its transitive third-party dependencies must still be at least 3 days old.
   - All GitHub Actions in `.github/workflows/*.yml` must be pinned to a 40-character commit SHA with a `# vX.Y.Z` version comment.
   - Read and follow `.agents/skills/pin-dependencies/SKILL.md` and run `python3 .agents/skills/pin-dependencies/scripts/verify_pins.py --audit-online --min-age-days 3` whenever adding or modifying Python code, dependencies, Makefiles, shell scripts, or GitHub Actions workflows.

2. **Modelica Modeling, Simulation, Formatting, & Release Notes**:
   - Use `.agents/skills/modelica-formatting/SKILL.md`, `.agents/skills/modelica-backward-compatibility/SKILL.md`, `.agents/skills/dymola-simulation/SKILL.md`, `.agents/skills/omc-simulation/SKILL.md`, `.agents/skills/scientific-style/SKILL.md`, and `.agents/skills/update-release-notes/SKILL.md` when working on Modelica `.mo` models and documentation.
