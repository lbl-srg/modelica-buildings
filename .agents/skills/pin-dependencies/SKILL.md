---
name: pin-dependencies
description: >-
  Enforce exact version and hash pinning, transitive dependency completeness,
  3-day minimum release age (with the BuildingsPy exemption), PyPI + OSV/GHSA
  security advisory checks (including unfixed advisories via time-bounded
  allowlists), and uv-only usage for Python dependencies and GitHub Actions.
  Use whenever adding, updating, or reviewing Python scripts, dependencies,
  pyproject.toml, uv.lock, requirements.txt, Makefiles, shell scripts, or
  .github/workflows/*.yml files.
---

# Pin Python Dependencies (`uv`) and GitHub Actions

Follow these mandatory rules whenever adding or modifying Python code, dependencies, build scripts, or GitHub Actions workflows in this repository.

## Constitution Rules

1. **Do not upgrade existing versions unnecessarily**: Keep existing package and action versions unchanged unless an upgrade is required to resolve a known security advisory or a Python dependency conflict.
2. **Always use `uv`, never `pip`**: Use `uv` (`uv sync --locked`, `uv run --locked`, `uv venv`, `uv pip install --no-deps -r`) everywhere—in GitHub Actions, `.travis.yml`, `Makefile`s, shell scripts, and documentation. Never invoke `pip`, `pip3`, or `python -m pip`.
3. **Python dependency format & transitive completeness**:
   - **Standard repositories & non-`maint_*` branches**: Every Python environment must have a `pyproject.toml` and `uv.lock`. Pin every direct, extra, group, and override dependency in `pyproject.toml` with exact `==` (`package==X.Y.Z`), configure `[tool.uv] exclude-newer = "3 days"`, and keep `uv.lock` synchronized (`uv lock --check`).
   - **`modelica-buildings` `maint_*` branches only**: Use `requirements.txt` (do not add `pyproject.toml` or `uv.lock`) for backward compatibility. Every direct **and** transitive package resolved by `uv pip compile` must be explicitly pinned via `package==X.Y.Z`, and every `uv pip install -r` invocation must pass `--no-deps`.
4. **Hashes for non-PyPI packages**:
   - Packages from `pypi.org` do **not** need `--hash` annotations in `pyproject.toml` or `requirements.txt`.
   - Packages from `github.com` or any non-PyPI source **must** be pinned to an immutable cryptographic hash:
     - In `pyproject.toml` + `uv.lock`: `pkg @ git+https://github.com/<org>/<repo>.git@<40-char-commit-sha>`
     - In `maint_*` `requirements.txt`: `pkg @ https://github.com/<org>/<repo>/archive/<40-char-commit-sha>.tar.gz --hash=sha256:<64-char-sha256>`
5. **GitHub Actions SHA pinning**:
   - Pin every external `uses:` in `.github/workflows/*.yml` to a full 40-character commit SHA (dereferenced commit SHA `^{}`, never an annotated tag SHA) followed by a `# vX.Y.Z` version comment:
     ```yaml
     - uses: actions/checkout@d23441a48e516b6c34aea4fa41551a30e30af803 # v6.1.0
     ```
6. **Minimum 3-day age & transitive PyPI + OSV/GHSA security checks (with `BuildingsPy` exemption)**:
   - Every direct and transitive Python package **and** every GitHub Action (`uses: <owner>/<repo>@<40-char-sha>`) must be **at least 3 days old** (by PyPI upload timestamp, GitHub commit `committer.date`, and GitHub Release `published_at`) and audited against **both PyPI and OSV / GitHub Advisory Database (`GHSA`)**.
   - **Unfixed advisories (`fixed_in = []`)**: All non-withdrawn advisories fail validation by default—even when upstream has not published a fix yet. If an upstream package has no patched release yet (or its fix is `< 3` days old) and cannot be removed, document a temporary `[[ignore]]` entry with `id`, `package`, `expires` (`YYYY-MM-DD`), and `reason` in `.agents/skills/pin-dependencies/ignored-advisories.toml`. `verify_pins.py` automatically fails when an ignore entry expires or as soon as a patched version is `>= 3` days old on PyPI.
   - **Exception for `BuildingsPy`**: Any downstream repository that installs `BuildingsPy` (`buildingspy` on PyPI or `lbl-srg/BuildingsPy` on GitHub) **is allowed** to use a `BuildingsPy` version that is `< 3` days old (configure `exclude-newer-package = { buildingspy = false }` under `[tool.uv]` where needed), while **all** of `BuildingsPy`'s transitive third-party dependencies must still be `>= 3` days old and free of unallowlisted security advisories.

## Procedure When Adding or Updating Dependencies

1. **Resolve exact GitHub Action commit SHAs (`>= 3` days old)**:
   ```bash
   git ls-remote --tags https://github.com/<owner>/<repo>.git "refs/tags/vX.Y.Z*"
   ```
   Always use the dereferenced `^{}` commit SHA if listed, and verify its commit/release date is at least 3 days old.

2. **Add or update Python packages with `uv`**:
   - For `pyproject.toml` + `uv.lock` environments:
     Ensure `[tool.uv]` sets `exclude-newer = "3 days"` (plus `exclude-newer-package = { buildingspy = false }` only in environments that install `buildingspy`), add exact `package==X.Y.Z` entries in `pyproject.toml`, and run:
     ```bash
     uv lock
     uv lock --check
     ```
   - For `maint_*` `requirements.txt` environments:
     Pin all direct and transitive dependencies with `==` (verified via `uv pip compile`), install with `uv pip install --no-deps -r`, and compute tarball hashes for non-PyPI URLs with `sha256sum`.

3. **Run the repository pin, transitive closure, age, and PyPI + OSV/GHSA security validator before finishing**:
   ```bash
   python3 .agents/skills/pin-dependencies/scripts/verify_pins.py --audit-online --min-age-days 3
   ```
   Fix all reported errors before committing.
