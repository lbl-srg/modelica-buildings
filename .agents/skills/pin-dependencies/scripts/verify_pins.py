#!/usr/bin/env python3
"""Validate GitHub Action SHA pins, uv-only usage (no pip), transitive Python dependency pins, 3-day minimum age, and PyPI + OSV/GHSA security advisories."""

from __future__ import annotations

import argparse
import concurrent.futures
import dataclasses
import datetime
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.parse
import urllib.request

try:
    import tomllib
except ModuleNotFoundError:  # pragma: no cover - Python < 3.11 fallback
    tomllib = None  # type: ignore[assignment]

EXTERNAL_ACTION_PIN_RE = re.compile(
    r"^([A-Za-z0-9_.-]+/[A-Za-z0-9_./-]+)@([0-9a-f]{40})\s+#\s*(\S+)"
)
DOCKER_ACTION_PIN_RE = re.compile(r"^docker://\S+@sha256:[0-9a-f]{64}(\s+#.*)?$")
PYPI_EXACT_RE = re.compile(
    r"^[A-Za-z0-9]([A-Za-z0-9._-]*[A-Za-z0-9])?(\[[A-Za-z0-9_,.-]+\])?==[A-Za-z0-9_.*+!-]+$"
)
GIT_URL_PIN_RE = re.compile(
    r"^[A-Za-z0-9_.-]+(\[[A-Za-z0-9_,.-]+\])?\s*@\s*git\+https://[^\s@]+@[0-9a-f]{40}$"
)
GITHUB_GIT_EXTRACT_RE = re.compile(
    r"github\.com/([A-Za-z0-9_.-]+)/([A-Za-z0-9_.-]+?)(?:\.git)?[@#]([0-9a-f]{40})\b",
    re.IGNORECASE,
)
GITHUB_ARCHIVE_EXTRACT_RE = re.compile(
    r"github\.com/([A-Za-z0-9_.-]+)/([A-Za-z0-9_.-]+)/archive/(?:[A-Za-z0-9_./-]+/)?([0-9a-f]{40})(?:\.tar\.gz|\.zip)\b",
    re.IGNORECASE,
)
ARCHIVE_HASH_RE = re.compile(r"--hash=sha256:[0-9a-f]{64}\b")
NON_PYPI_URL_RE = re.compile(r"(\bhttps?://|\bgit\+|\bgithub\.com/)", re.IGNORECASE)

PIP_CMD_RE = re.compile(
    r"(?:^|[\s:;&|(`-])"
    r"(?:[\w${}()./\"'-]*python3?(?:\.\d+)?\s+-m\s+pip|(?:[\w${}()./\"'-]+/)?pip3?)"
    r"\s+(?:install|download|wheel|freeze|sync|compile|uninstall)\b"
)
UV_PIP_SUBCMD_RE = re.compile(
    r"(?:\buv|\$\(?\{?UV\}?\)?)\"?\s+pip\s+(?:install|download|wheel|freeze|sync|compile|uninstall)\b"
)
UV_PIP_INSTALL_RE = re.compile(
    r"(?:\buv|\$\(?\{?UV\}?\)?)\"?\s+pip\s+install\b"
)
REQ_FLAG_RE = re.compile(r"(?:^|\s)(?:-r|--requirement)(?:\s|=)")
MAKEFILE_PIP_VAR_RE = re.compile(r"^\s*PIP\s*[:?]?=\s*\S*pip3?\b")
MAKEFILE_PIP_CALL_RE = re.compile(r"\$\(PIP\)\s+(?:install|download|wheel|uninstall)\b")
UV_UNPINNED_WITH_RE = re.compile(r"--with(?:=|\s+)([\"']?)([^\"'\s]+)\1")
ADVISORY_ID_RE = re.compile(r"^(?:GHSA-[A-Z0-9]{4}-[A-Z0-9]{4}-[A-Z0-9]{4}|PYSEC-\d{4}-\d+|CVE-\d{4}-\d+)$")

PEP440_RE = re.compile(
    r"^\s*v?"
    r"(?:(?P<epoch>[0-9]+)!)"
    r"?(?P<release>[0-9]+(?:\.[0-9]+)*)"
    r"(?P<pre>[-._]?(?P<pre_l>alpha|a|beta|b|preview|pre|c|rc)[-._]?(?P<pre_n>[0-9]+)?)?"
    r"(?P<post>(?:-(?P<post_n1>[0-9]+))|(?:[-._]?(?P<post_l>post|rev|r)[-._]?(?P<post_n2>[0-9]+)?))?"
    r"(?P<dev>[-._]?dev[-._]?(?P<dev_n>[0-9]+)?)?"
    r"(?:\+(?P<local>[a-zA-Z0-9._-]+))?\s*$",
    re.IGNORECASE,
)

# Downstream repositories are permitted to install a BuildingsPy release/commit
# that is < 3 days old on PyPI or GitHub, while all of BuildingsPy's transitive
# third-party dependencies must still be >= 3 days old.
AGE_EXEMPT_PYPI_PACKAGES = {"buildingspy"}
AGE_EXEMPT_GITHUB_REPOS = {"lbl-srg/buildingspy"}

SKIP_DIRS = {
    ".git",
    ".venv",
    "venv",
    "virEnv",
    "__pycache__",
    "node_modules",
    "thirdParty",
    "ReferenceResults",
    "build",
    "dist",
    "output",
}

GHSA_CACHE_TTL_SECONDS = 6 * 3600


@dataclasses.dataclass(frozen=True)
class GitHubRef:
    owner: str
    repo: str
    sha: str
    tag: str | None
    location: str


@dataclasses.dataclass(frozen=True)
class IgnoredAdvisory:
    advisory_id: str
    package: str | None  # normalized package/repo name, or None for wildcard CLI --ignore-advisory
    expires: datetime.date | None
    reason: str
    source: str


@dataclasses.dataclass
class AdvisoryFinding:
    ecosystem: str  # "PyPI" or "GitHub Actions"
    package: str
    norm_package: str
    version: str
    all_ids: set[str]
    fixed_versions: set[str]
    summary: str
    locations: set[str]

    @property
    def primary_id(self) -> str:
        ghsas = sorted(i for i in self.all_ids if i.startswith("GHSA-"))
        if ghsas:
            g = ghsas[0]
            return "GHSA-" + g[5:].lower()
        pysecs = sorted(i for i in self.all_ids if i.startswith("PYSEC-"))
        if pysecs:
            return pysecs[0]
        return sorted(self.all_ids)[0]


def normalize_pkg_name(name: str) -> str:
    return re.sub(r"[-_.]+", "-", name.strip()).lower()


def normalize_eco_pkg(ecosystem: str, name: str) -> str:
    if ecosystem == "GitHub Actions":
        parts = name.strip().split("/")
        return "/".join(parts[:2]).lower() if len(parts) >= 2 else name.strip().lower()
    return normalize_pkg_name(name)


def parse_iso8601_utc(ts: str) -> datetime.datetime:
    return datetime.datetime.fromisoformat(ts.replace("Z", "+00:00"))


def pep440_key(ver_str: str) -> tuple | None:
    """Pure-stdlib PEP 440 / SemVer comparison key matching packaging.version.Version ordering."""
    m = PEP440_RE.match(ver_str)
    if not m:
        return None
    epoch = int(m.group("epoch") or 0)
    rel = [int(x) for x in m.group("release").split(".")]
    while len(rel) > 1 and rel[-1] == 0:
        rel.pop()
    release = tuple(rel)

    pre_l = m.group("pre_l")
    pre_n = int(m.group("pre_n") or 0) if pre_l is not None else 0
    post_present = m.group("post") is not None
    post_n = int(m.group("post_n1") or m.group("post_n2") or 0) if post_present else 0
    dev_present = m.group("dev") is not None
    dev_n = int(m.group("dev_n") or 0) if dev_present else 0

    if pre_l is None and not post_present and dev_present:
        phase = (-2, 0, 0, -1, dev_n)
    elif pre_l is not None:
        pl = pre_l.lower()
        if pl in ("a", "alpha"):
            pk = 0
        elif pl in ("b", "beta"):
            pk = 1
        else:
            pk = 2
        if dev_present:
            sub = (-1, dev_n)
        elif post_present:
            sub = (1, post_n)
        else:
            sub = (0, 0)
        phase = (-1, pk, pre_n, sub[0], sub[1])
    else:
        if post_present and dev_present:
            phase = (0, 1, post_n, -1, dev_n)
        elif post_present:
            phase = (0, 1, post_n, 0, 0)
        else:
            phase = (0, 0, 0, 0, 0)

    local = m.group("local") or ""
    return (epoch, release, phase, local.lower())


def version_in_osv_affected(ver_str: str, aff: dict) -> tuple[bool, list[str]]:
    """Evaluate OSV ranges and explicit version lists for a package/action version."""
    fixes: list[str] = []
    for rng in aff.get("ranges", []):
        for ev in rng.get("events", []):
            if "fixed" in ev and ev["fixed"]:
                fixes.append(str(ev["fixed"]))

    explicit_versions = [str(x) for x in aff.get("versions", [])]
    if ver_str in explicit_versions or ver_str.lstrip("vV") in explicit_versions:
        return True, fixes

    vk = pep440_key(ver_str)
    if vk is None:
        return False, fixes

    for ev_ver in explicit_versions:
        evk = pep440_key(ev_ver)
        if evk is not None and evk == vk:
            return True, fixes

    for rng in aff.get("ranges", []):
        if rng.get("type") not in ("ECOSYSTEM", "SEMVER"):
            continue
        events = rng.get("events", [])
        cur_intro: str | None = None
        for ev in events:
            if "introduced" in ev:
                if cur_intro is not None:
                    ik = pep440_key(cur_intro)
                    if cur_intro == "0" or (ik is not None and vk >= ik):
                        return True, fixes
                cur_intro = str(ev["introduced"])
            elif "fixed" in ev and cur_intro is not None:
                fk = pep440_key(str(ev["fixed"]))
                ik = pep440_key(cur_intro)
                lo_ok = (cur_intro == "0") or (ik is not None and vk >= ik)
                hi_ok = fk is not None and vk < fk
                if lo_ok and hi_ok:
                    return True, fixes
                cur_intro = None
            elif "last_affected" in ev and cur_intro is not None:
                lk = pep440_key(str(ev["last_affected"]))
                ik = pep440_key(cur_intro)
                lo_ok = (cur_intro == "0") or (ik is not None and vk >= ik)
                hi_ok = lk is not None and vk <= lk
                if lo_ok and hi_ok:
                    return True, fixes
                cur_intro = None
        if cur_intro is not None:
            ik = pep440_key(cur_intro)
            if cur_intro == "0" or (ik is not None and vk >= ik):
                return True, fixes
    return False, fixes


def build_uv_env() -> dict[str, str]:
    uv_env = os.environ.copy()
    if "UV_PYTHON_INSTALL_DIR" not in uv_env:
        default_py_dir = pathlib.Path.home() / ".local" / "share" / "uv" / "python"
        try:
            default_py_dir.mkdir(parents=True, exist_ok=True)
            with tempfile.NamedTemporaryFile(dir=default_py_dir):
                pass
        except OSError:
            uv_env["UV_PYTHON_INSTALL_DIR"] = str(pathlib.Path(tempfile.gettempdir()) / "uv-python")
    return uv_env


def should_skip(path: pathlib.Path, root: pathlib.Path) -> bool:
    rel_parts = path.relative_to(root).parts
    return any(p in SKIP_DIRS for p in rel_parts)


def detect_mode(root: pathlib.Path) -> str:
    if (root / "Buildings" / "package.mo").exists():
        try:
            branch = subprocess.check_output(
                ["git", "-C", str(root), "rev-parse", "--abbrev-ref", "HEAD"],
                text=True,
                stderr=subprocess.DEVNULL,
            ).strip()
            if branch.startswith("maint_"):
                return "requirements"
        except Exception:
            pass
        if not (root / "pyproject.toml").exists() and (root / "requirements.txt").exists():
            return "requirements"
    return "uv-lock"


def load_ignored_advisories(
    root: pathlib.Path,
    ignore_file: pathlib.Path | None,
    no_ignore_file: bool,
    cli_ignores: list[str],
) -> tuple[list[IgnoredAdvisory], list[str]]:
    entries: list[IgnoredAdvisory] = []
    errors: list[str] = []
    today = datetime.datetime.now(datetime.timezone.utc).date()

    if not no_ignore_file:
        target = ignore_file if ignore_file is not None else (
            root / ".agents" / "skills" / "pin-dependencies" / "ignored-advisories.toml"
        )
        if ignore_file is not None and not target.is_file():
            errors.append(f"Specified --ignore-file does not exist: {target}")
        elif target.is_file():
            if tomllib is None:
                errors.append("Python >= 3.11 (tomllib) is required to parse ignored-advisories.toml.")
            else:
                rel = target.relative_to(root) if target.is_relative_to(root) else target
                try:
                    raw_toml = tomllib.loads(target.read_text(encoding="utf-8"))
                except Exception as exc:
                    errors.append(f"{rel}: Invalid TOML syntax: {exc}")
                    raw_toml = {}
                unknown_keys = set(raw_toml.keys()) - {"ignore"}
                if unknown_keys:
                    errors.append(f"{rel}: Unknown top-level key(s) {sorted(unknown_keys)} (only [[ignore]] is allowed).")
                raw_list = raw_toml.get("ignore", [])
                if not isinstance(raw_list, list):
                    errors.append(f"{rel}: 'ignore' must be an array of [[ignore]] tables.")
                    raw_list = []
                for idx, item in enumerate(raw_list, start=1):
                    if not isinstance(item, dict):
                        errors.append(f"{rel} [[ignore]] #{idx}: Entry must be a table.")
                        continue
                    extra = set(item.keys()) - {"id", "package", "expires", "reason"}
                    if extra:
                        errors.append(f"{rel} [[ignore]] #{idx}: Unknown field(s) {sorted(extra)}.")
                    adv_id = str(item.get("id", "")).strip().upper()
                    pkg = str(item.get("package", "")).strip()
                    expires_raw = item.get("expires", "")
                    reason = str(item.get("reason", "")).strip()

                    if not ADVISORY_ID_RE.match(adv_id):
                        errors.append(
                            f"{rel} [[ignore]] #{idx}: Invalid advisory id {adv_id!r} "
                            "(expected GHSA-xxxx-xxxx-xxxx, PYSEC-YYYY-NNN, or CVE-YYYY-NNNN)."
                        )
                    if not pkg:
                        errors.append(f"{rel} [[ignore]] #{idx} ({adv_id}): Missing required 'package' field.")
                    if len(reason) < 10:
                        errors.append(
                            f"{rel} [[ignore]] #{idx} ({adv_id}): 'reason' must be at least 10 characters explaining why no fix is available."
                        )

                    exp_date: datetime.date | None = None
                    if isinstance(expires_raw, datetime.datetime):
                        exp_date = expires_raw.date()
                    elif isinstance(expires_raw, datetime.date):
                        exp_date = expires_raw
                    elif isinstance(expires_raw, str) and expires_raw.strip():
                        try:
                            exp_date = datetime.date.fromisoformat(expires_raw.strip())
                        except ValueError:
                            errors.append(
                                f"{rel} [[ignore]] #{idx} ({adv_id}): Invalid 'expires' date {expires_raw!r} (expected YYYY-MM-DD)."
                            )
                    else:
                        errors.append(f"{rel} [[ignore]] #{idx} ({adv_id}): Missing required 'expires' (YYYY-MM-DD) field.")

                    if exp_date is not None and exp_date < today:
                        errors.append(
                            f"{rel} [[ignore]] #{idx} ({adv_id} on {pkg}): Allowlist entry expired on {exp_date.isoformat()} "
                            f"(today is {today.isoformat()})."
                        )

                    norm_pkg = pkg.lower() if "/" in pkg else normalize_pkg_name(pkg)
                    entries.append(
                        IgnoredAdvisory(
                            advisory_id=adv_id,
                            package=norm_pkg,
                            expires=exp_date,
                            reason=reason,
                            source=str(rel),
                        )
                    )

    for raw_cli in cli_ignores:
        for tok in raw_cli.split(","):
            adv_id = tok.strip().upper()
            if not adv_id:
                continue
            if not ADVISORY_ID_RE.match(adv_id):
                errors.append(f"Invalid --ignore-advisory ID: {adv_id!r}")
                continue
            entries.append(
                IgnoredAdvisory(
                    advisory_id=adv_id,
                    package=None,
                    expires=None,
                    reason="CLI --ignore-advisory",
                    source="--ignore-advisory",
                )
            )

    return entries, errors


def check_github_workflows(root: pathlib.Path, gh_refs: list[GitHubRef]) -> list[str]:
    errors: list[str] = []
    wf_dir = root / ".github" / "workflows"
    if not wf_dir.is_dir():
        return ["Missing .github/workflows directory (required GitHub workflows not found)."]

    yml_files = sorted(list(wf_dir.glob("*.yml")) + list(wf_dir.glob("*.yaml")))
    if not yml_files:
        return ["No workflow YAML files found in .github/workflows/."]

    actions_dir = root / ".github" / "actions"
    if actions_dir.is_dir():
        yml_files.extend(sorted(actions_dir.rglob("*.yml")))
        yml_files.extend(sorted(actions_dir.rglob("*.yaml")))

    for yml in yml_files:
        rel = yml.relative_to(root)
        for lineno, raw in enumerate(yml.read_text(encoding="utf-8").splitlines(), start=1):
            stripped = raw.strip()
            if not stripped or stripped.startswith("#"):
                continue
            m = re.match(r"^(?:-\s+)?uses:\s*(.+)$", stripped)
            if not m:
                continue
            val = m.group(1).strip()
            if (val.startswith('"') or val.startswith("'")) and "#" in val:
                q = val[0]
                end_q = val.find(q, 1)
                if end_q != -1:
                    val = val[1:end_q] + val[end_q + 1 :]
            else:
                val = val.strip("\"'")

            if val.startswith("./") or val.startswith(".\\"):
                continue
            if val.startswith("docker://"):
                if not DOCKER_ACTION_PIN_RE.match(val):
                    errors.append(
                        f"{rel}:{lineno}: Docker action must be pinned to @sha256:<64-hex>: {raw.strip()}"
                    )
                continue
            am = EXTERNAL_ACTION_PIN_RE.match(val)
            if not am:
                errors.append(
                    f"{rel}:{lineno}: GitHub Action must be pinned to 40-char commit SHA with '# v...' comment: {raw.strip()}"
                )
            else:
                action_path, sha, tag_comment = am.group(1), am.group(2), am.group(3)
                parts = action_path.split("/")
                owner, repo = parts[0], parts[1]
                gh_refs.append(GitHubRef(owner, repo, sha, tag_comment, f"{rel}:{lineno}"))
    return errors


def iter_logical_script_lines(lines: list[str]) -> list[tuple[int, str]]:
    """Join backslash-continued script/Makefile lines into logical commands."""
    logical: list[tuple[int, str]] = []
    buf = ""
    start = 1
    for lineno, raw in enumerate(lines, start=1):
        stripped = raw.strip()
        if not buf and (not stripped or stripped.startswith("#")):
            continue
        code = raw.split("#", 1)[0].rstrip()
        if not buf:
            start = lineno
        if code.endswith("\\"):
            buf += code[:-1] + " "
        else:
            buf += code
            if buf.strip():
                logical.append((start, buf.strip()))
            buf = ""
    if buf.strip():
        logical.append((start, buf.strip()))
    return logical


def check_no_pip_and_uv_invocations(root: pathlib.Path) -> list[str]:
    errors: list[str] = []
    candidates: list[pathlib.Path] = []

    wf_dir = root / ".github"
    if wf_dir.is_dir():
        candidates.extend(sorted(wf_dir.rglob("*.yml")))
        candidates.extend(sorted(wf_dir.rglob("*.yaml")))
    if (root / ".travis.yml").is_file():
        candidates.append(root / ".travis.yml")

    for path in sorted(root.rglob("*")):
        if not path.is_file() or should_skip(path, root):
            continue
        if (
            path.name in ("Makefile", "makefile", "RootMakefile")
            or path.name.startswith("Makefile.")
            or path.suffix == ".sh"
        ):
            candidates.append(path)

    seen: set[pathlib.Path] = set()
    for path in candidates:
        resolved = path.resolve()
        if resolved in seen:
            continue
        seen.add(resolved)
        rel = path.relative_to(root)
        try:
            lines = path.read_text(encoding="utf-8", errors="ignore").splitlines()
        except OSError:
            continue
        for lineno, line in enumerate(lines, start=1):
            stripped = line.strip()
            if not stripped or stripped.startswith("#"):
                continue
            code_part = line.split("#", 1)[0]
            code_no_uv_pip = UV_PIP_SUBCMD_RE.sub("", code_part)
            if MAKEFILE_PIP_VAR_RE.search(code_no_uv_pip) or MAKEFILE_PIP_CALL_RE.search(code_no_uv_pip):
                errors.append(f"{rel}:{lineno}: Disallowed Makefile PIP usage (use uv instead): {stripped}")
            elif PIP_CMD_RE.search(code_no_uv_pip):
                errors.append(f"{rel}:{lineno}: Disallowed pip invocation (use uv instead): {stripped}")

            if "uv run" in code_part:
                for wm in UV_UNPINNED_WITH_RE.finditer(code_part):
                    spec = wm.group(2)
                    if spec.startswith("$"):
                        continue
                    for item in spec.split(","):
                        item = item.strip()
                        if item and "==" not in item and "@" not in item:
                            errors.append(
                                f"{rel}:{lineno}: Unpinned 'uv run --with {item}' (use pyproject.toml/uv.lock or exact == pin): {stripped}"
                            )

        # Enforce --no-deps on every 'uv pip install -r / --requirement' command
        for start_lineno, logical_cmd in iter_logical_script_lines(lines):
            for subcmd in re.split(r"(?:&&|\|\||;)", logical_cmd):
                if UV_PIP_INSTALL_RE.search(subcmd) and REQ_FLAG_RE.search(subcmd):
                    if "--no-deps" not in subcmd:
                        errors.append(
                            f"{rel}:{start_lineno}: 'uv pip install -r' must include '--no-deps' so unpinned transitive "
                            f"dependencies cannot be installed: {subcmd.strip()}"
                        )
    return errors


def validate_dep_spec_uv(spec: str, loc: str) -> list[str]:
    pkg_part = spec.split(";", 1)[0].strip()
    if NON_PYPI_URL_RE.search(pkg_part):
        if not GIT_URL_PIN_RE.match(pkg_part):
            return [
                f"{loc}: Non-PyPI dependency must use full 40-char commit SHA "
                f"('pkg @ git+https://...@<40-hex-sha>'): {spec!r}"
            ]
        return []
    if not PYPI_EXACT_RE.match(pkg_part):
        return [f"{loc}: Dependency must be pinned with exact '==': {spec!r}"]
    return []


def check_uv_lock_mode(
    root: pathlib.Path,
    pypi_out: dict[tuple[str, str], set[str]],
    gh_refs: list[GitHubRef],
    min_age_days: float,
) -> list[str]:
    errors: list[str] = []
    if tomllib is None:
        return ["Python >= 3.11 (tomllib) is required to validate pyproject.toml and uv.lock."]

    pyprojects = [
        p for p in sorted(root.rglob("pyproject.toml")) if not should_skip(p, root)
    ]
    if not pyprojects:
        errors.append("No pyproject.toml found in repository (expected pyproject.toml + uv.lock).")
        return errors

    for req_file in sorted(root.rglob("*requirements*.txt")):
        if should_skip(req_file, root):
            continue
        errors.append(
            f"{req_file.relative_to(root)}: Unexpected requirements file in uv-lock mode (migrate to pyproject.toml + uv.lock)."
        )

    uv_bin = shutil.which("uv")
    uv_env = build_uv_env() if uv_bin else {}
    now = datetime.datetime.now(datetime.timezone.utc)
    cutoff = now - datetime.timedelta(days=min_age_days) if min_age_days > 0 else None

    for pp in pyprojects:
        rel_pp = pp.relative_to(root)
        data = tomllib.loads(pp.read_text(encoding="utf-8"))
        tool_uv = data.get("tool", {}).get("uv", {})

        if min_age_days > 0:
            if tool_uv.get("exclude-newer") != "3 days":
                errors.append(
                    f"{rel_pp}: Missing mandatory '[tool.uv] exclude-newer = \"3 days\"' (found {tool_uv.get('exclude-newer')!r})."
                )
            excl_pkgs = tool_uv.get("exclude-newer-package", {})
            for ep_name, ep_val in excl_pkgs.items():
                if normalize_pkg_name(ep_name) not in AGE_EXEMPT_PYPI_PACKAGES or ep_val is not False:
                    errors.append(
                        f"{rel_pp}: Disallowed [tool.uv.exclude-newer-package] entry {ep_name!r}={ep_val!r} "
                        f"(only 'buildingspy = false' is permitted)."
                    )

        dep_lists: list[tuple[str, list]] = []
        build_reqs = data.get("build-system", {}).get("requires", [])
        if build_reqs:
            dep_lists.append(("build-system.requires", build_reqs))
        proj_deps = data.get("project", {}).get("dependencies", [])
        if proj_deps:
            dep_lists.append(("project.dependencies", proj_deps))
        for extra_name, extra_deps in data.get("project", {}).get("optional-dependencies", {}).items():
            dep_lists.append((f"project.optional-dependencies.{extra_name}", extra_deps))
        for grp_name, grp_deps in data.get("dependency-groups", {}).items():
            str_deps = [d for d in grp_deps if isinstance(d, str)]
            dep_lists.append((f"dependency-groups.{grp_name}", str_deps))
        for uv_key in ("override-dependencies", "constraint-dependencies", "build-constraint-dependencies"):
            uv_deps = tool_uv.get(uv_key, [])
            if uv_deps:
                dep_lists.append((f"tool.uv.{uv_key}", uv_deps))

        for section, items in dep_lists:
            for item in items:
                loc = f"{rel_pp} [{section}]"
                errs = validate_dep_spec_uv(item, loc)
                errors.extend(errs)
                pkg_part = item.split(";", 1)[0].strip()
                gm = GITHUB_GIT_EXTRACT_RE.search(pkg_part)
                if gm:
                    gh_refs.append(GitHubRef(gm.group(1), gm.group(2), gm.group(3), None, loc))
                elif "==" in pkg_part and not NON_PYPI_URL_RE.search(pkg_part):
                    name, ver = pkg_part.split("==", 1)
                    base_name = name.split("[", 1)[0].strip()
                    pypi_out.setdefault((base_name, ver.strip()), set()).add(str(rel_pp))

        lock_path = pp.parent / "uv.lock"
        rel_lock = lock_path.relative_to(root)
        if not lock_path.is_file():
            errors.append(f"{rel_pp}: Missing sibling uv.lock ({rel_lock}).")
            continue

        lock_data = tomllib.loads(lock_path.read_text(encoding="utf-8"))
        if min_age_days > 0:
            lock_opts = lock_data.get("options", {})
            if lock_opts.get("exclude-newer-span") != "P3D":
                errors.append(
                    f"{rel_lock}: Missing '[options] exclude-newer-span = \"P3D\"' (re-run 'uv lock' with exclude-newer = \"3 days\")."
                )
            for ep_name, ep_val in lock_opts.get("exclude-newer-package", {}).items():
                if normalize_pkg_name(ep_name) not in AGE_EXEMPT_PYPI_PACKAGES or ep_val is not False:
                    errors.append(
                        f"{rel_lock}: Disallowed [options.exclude-newer-package] entry {ep_name!r}={ep_val!r}."
                    )

        for pkg_entry in lock_data.get("package", []):
            name = pkg_entry.get("name", "")
            ver = pkg_entry.get("version", "")
            src = pkg_entry.get("source", {})
            if src.get("editable") == "." or src.get("virtual") == ".":
                continue
            if "git" in src:
                git_url = src["git"]
                if not re.search(r"#[0-9a-f]{40}$", git_url):
                    errors.append(
                        f"{rel_lock}: Package {name!r} git source lacks 40-char commit hash: {git_url!r}"
                    )
                else:
                    gm = GITHUB_GIT_EXTRACT_RE.search(git_url)
                    if gm:
                        gh_refs.append(GitHubRef(gm.group(1), gm.group(2), gm.group(3), None, str(rel_lock)))
            elif "url" in src:
                sdist = pkg_entry.get("sdist", {})
                wheels = pkg_entry.get("wheels", [])
                has_hash = bool(sdist.get("hash")) or any(w.get("hash") for w in wheels)
                if not has_hash:
                    errors.append(
                        f"{rel_lock}: Non-PyPI URL package {name!r} is missing sha256 hash in uv.lock."
                    )
            elif "registry" in src and name and ver:
                pypi_out.setdefault((name, ver), set()).add(str(rel_lock))
                if cutoff is not None and normalize_pkg_name(name) not in AGE_EXEMPT_PYPI_PACKAGES:
                    upload_times: list[str] = []
                    sdist = pkg_entry.get("sdist", {})
                    if "upload-time" in sdist:
                        upload_times.append(sdist["upload-time"])
                    for whl in pkg_entry.get("wheels", []):
                        if "upload-time" in whl:
                            upload_times.append(whl["upload-time"])
                    if upload_times:
                        latest_str = max(upload_times)
                        if parse_iso8601_utc(latest_str) > cutoff:
                            errors.append(
                                f"{rel_lock}: Locked package {name}=={ver} is newer than {min_age_days:g} days "
                                f"(upload-time={latest_str} > {cutoff.isoformat()})."
                            )

        if uv_bin:
            proc = subprocess.run(
                [uv_bin, "lock", "--check", "--offline", "--project", str(pp.parent)],
                capture_output=True,
                text=True,
                env=uv_env,
            )
            if proc.returncode != 0:
                proc2 = subprocess.run(
                    [uv_bin, "lock", "--check", "--project", str(pp.parent)],
                    capture_output=True,
                    text=True,
                    env=uv_env,
                )
                if proc2.returncode != 0:
                    errors.append(
                        f"{rel_lock}: 'uv lock --check' failed:\n{proc2.stderr.strip()}"
                    )
    return errors


def iter_logical_req_lines(text: str) -> list[tuple[int, str]]:
    logical: list[tuple[int, str]] = []
    buf = ""
    start_line = 1
    for lineno, raw in enumerate(text.splitlines(), start=1):
        if not buf and (not raw.strip() or raw.lstrip().startswith("#")):
            continue
        if not buf:
            start_line = lineno
        cleaned = re.sub(r"\s+#.*$", "", raw).rstrip()
        if cleaned.endswith("\\"):
            buf += cleaned[:-1].rstrip() + " "
        else:
            buf += cleaned
            if buf.strip():
                logical.append((start_line, buf.strip()))
            buf = ""
    if buf.strip():
        logical.append((start_line, buf.strip()))
    return logical


def collect_req_entries_recursive(req_file: pathlib.Path, seen: set[pathlib.Path] | None = None) -> list[str]:
    if seen is None:
        seen = set()
    resolved = req_file.resolve()
    if resolved in seen or not req_file.is_file():
        return []
    seen.add(resolved)
    entries: list[str] = []
    for _, entry in iter_logical_req_lines(req_file.read_text(encoding="utf-8")):
        if entry.startswith(("-r ", "--requirement ")):
            sub_rel = entry.split(None, 1)[1].strip()
            entries.extend(collect_req_entries_recursive(req_file.parent / sub_rel, seen))
        elif entry.startswith("--requirement="):
            sub_rel = entry.split("=", 1)[1].strip()
            entries.extend(collect_req_entries_recursive(req_file.parent / sub_rel, seen))
        else:
            entries.append(entry)
    return entries


def check_requirements_mode(
    root: pathlib.Path,
    pypi_out: dict[tuple[str, str], set[str]],
    gh_refs: list[GitHubRef],
    audit_online: bool,
) -> list[str]:
    errors: list[str] = []
    for pp in sorted(root.rglob("pyproject.toml")):
        if not should_skip(pp, root):
            errors.append(
                f"{pp.relative_to(root)}: Unexpected pyproject.toml on maint_* branch (must use requirements.txt)."
            )

    req_files = [
        p for p in sorted(root.rglob("*requirements*.txt")) if not should_skip(p, root)
    ]
    if not req_files:
        errors.append("No *requirements*.txt files found in repository.")
        return errors

    uv_bin = shutil.which("uv")
    uv_env = build_uv_env() if uv_bin else {}

    for rf in req_files:
        rel_rf = rf.relative_to(root)
        file_has_pin_error = False
        for lineno, entry in iter_logical_req_lines(rf.read_text(encoding="utf-8")):
            if entry.startswith(("-r ", "--requirement ", "--requirement=")):
                continue
            if NON_PYPI_URL_RE.search(entry):
                if not ARCHIVE_HASH_RE.search(entry):
                    errors.append(
                        f"{rel_rf}:{lineno}: Non-PyPI dependency in requirements.txt must include '--hash=sha256:<64-hex>': {entry}"
                    )
                    file_has_pin_error = True
                if not re.search(r"[0-9a-f]{40}", entry):
                    errors.append(
                        f"{rel_rf}:{lineno}: GitHub URL in requirements.txt must reference an immutable 40-char commit SHA: {entry}"
                    )
                    file_has_pin_error = True
                else:
                    am = GITHUB_ARCHIVE_EXTRACT_RE.search(entry) or GITHUB_GIT_EXTRACT_RE.search(entry)
                    if am:
                        gh_refs.append(GitHubRef(am.group(1), am.group(2), am.group(3), None, f"{rel_rf}:{lineno}"))
            else:
                no_hash = re.sub(r"\s+--hash=\S+", "", entry).strip()
                pkg_part = no_hash.split(";", 1)[0].strip()
                if not PYPI_EXACT_RE.match(pkg_part):
                    errors.append(
                        f"{rel_rf}:{lineno}: PyPI dependency in requirements.txt must be pinned with exact '==': {entry}"
                    )
                    file_has_pin_error = True
                else:
                    name, ver = pkg_part.split("==", 1)
                    base_name = name.split("[", 1)[0].strip()
                    pypi_out.setdefault((base_name, ver.strip()), set()).add(str(rel_rf))

        # Verify transitive completeness of requirements.txt using 'uv pip compile'
        if uv_bin and not file_has_pin_error:
            all_entries = collect_req_entries_recursive(rf)
            clean_lines: list[str] = []
            override_lines: list[str] = []
            pinned_names: set[str] = set()
            for entry in all_entries:
                no_hash = re.sub(r"\s+--hash=\S+", "", entry).strip()
                clean_lines.append(no_hash)
                pkg_part = no_hash.split(";", 1)[0].strip()
                if "@" in pkg_part:
                    nm = pkg_part.split("@", 1)[0].split("[", 1)[0].strip()
                    if nm:
                        pinned_names.add(normalize_pkg_name(nm))
                elif "==" in pkg_part:
                    override_lines.append(no_hash)
                    nm = pkg_part.split("==", 1)[0].split("[", 1)[0].strip()
                    if nm:
                        pinned_names.add(normalize_pkg_name(nm))

            if clean_lines:
                with tempfile.TemporaryDirectory(prefix="verify_pins_req_") as td:
                    in_f = pathlib.Path(td) / "requirements.in"
                    ov_f = pathlib.Path(td) / "overrides.txt"
                    in_f.write_text("\n".join(clean_lines) + "\n", encoding="utf-8")
                    ov_f.write_text("\n".join(override_lines) + "\n", encoding="utf-8")
                    base_cmd = [
                        uv_bin,
                        "pip",
                        "compile",
                        "--quiet",
                        "--no-header",
                        "--no-annotate",
                        "--python-version",
                        "3.12",
                        "--python-platform",
                        "linux",
                        "--override",
                        str(ov_f),
                        str(in_f),
                    ]
                    proc = None
                    if not audit_online:
                        proc = subprocess.run(
                            [*base_cmd, "--offline"],
                            capture_output=True,
                            text=True,
                            env=uv_env,
                        )
                    if proc is None or proc.returncode != 0:
                        proc = subprocess.run(
                            base_cmd,
                            capture_output=True,
                            text=True,
                            env=uv_env,
                        )
                    if proc.returncode != 0:
                        errors.append(
                            f"{rel_rf}: Transitive resolution via 'uv pip compile' failed:\n{proc.stderr.strip()}"
                        )
                    else:
                        missing_transitive: list[str] = []
                        for out_line in proc.stdout.splitlines():
                            s = out_line.strip()
                            if not s or s.startswith("#"):
                                continue
                            pkg_part = s.split(";", 1)[0].strip()
                            if "@" in pkg_part:
                                raw_nm = pkg_part.split("@", 1)[0].split("[", 1)[0].strip()
                                norm_nm = normalize_pkg_name(raw_nm)
                                if norm_nm not in pinned_names:
                                    missing_transitive.append(pkg_part)
                            elif "==" in pkg_part:
                                raw_nm, ver = pkg_part.split("==", 1)
                                base_nm = raw_nm.split("[", 1)[0].strip()
                                norm_nm = normalize_pkg_name(base_nm)
                                ver_s = ver.strip()
                                if norm_nm not in pinned_names:
                                    missing_transitive.append(f"{base_nm}=={ver_s}")
                                    pypi_out.setdefault((base_nm, ver_s), set()).add(f"{rel_rf} (transitive)")
                                else:
                                    pypi_out.setdefault((base_nm, ver_s), set()).add(str(rel_rf))
                        if missing_transitive:
                            errors.append(
                                f"{rel_rf}: Missing unpinned transitive dependency(ies) resolved by 'uv pip compile': "
                                f"{sorted(set(missing_transitive))} (all transitive dependencies must be explicitly pinned in {rel_rf})."
                            )
    return errors


def fetch_json_with_retry(
    url: str,
    headers: dict[str, str],
    allow_404: bool = False,
    data: bytes | None = None,
    timeout: int = 20,
) -> dict | list | None:
    last_exc: Exception | None = None
    for attempt in range(3):
        req = urllib.request.Request(url, data=data, headers=headers)
        try:
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                return json.loads(resp.read().decode("utf-8"))
        except urllib.error.HTTPError as exc:
            if allow_404 and exc.code == 404:
                return None
            if exc.code == 401 and "Authorization" in headers:
                headers = {k: v for k, v in headers.items() if k != "Authorization"}
                continue
            if exc.code in (500, 502, 503, 504) and attempt < 2:
                time.sleep(0.4 * (attempt + 1))
                last_exc = exc
                continue
            raise
        except urllib.error.URLError as exc:
            if attempt < 2:
                time.sleep(0.4 * (attempt + 1))
                last_exc = exc
                continue
            raise
    if last_exc:
        raise last_exc
    return None


def resolve_github_token() -> str | None:
    tok = os.environ.get("GITHUB_TOKEN") or os.environ.get("GH_TOKEN")
    if tok:
        return tok.strip()
    gh_bin = shutil.which("gh")
    if gh_bin:
        try:
            proc = subprocess.run(
                [gh_bin, "auth", "token"],
                capture_output=True,
                text=True,
                timeout=3,
            )
            if proc.returncode == 0 and proc.stdout.strip():
                return proc.stdout.strip()
        except Exception:
            pass
    return None


def merge_finding(
    findings_by_pkg: dict[tuple[str, str, str], list[AdvisoryFinding]],
    candidate: AdvisoryFinding,
) -> None:
    key = (candidate.ecosystem, candidate.norm_package, candidate.version)
    bucket = findings_by_pkg.setdefault(key, [])
    overlapping = [f for f in bucket if f.all_ids & candidate.all_ids]
    if not overlapping:
        bucket.append(candidate)
        return
    primary = overlapping[0]
    primary.all_ids.update(candidate.all_ids)
    primary.fixed_versions.update(candidate.fixed_versions)
    primary.locations.update(candidate.locations)
    if (not primary.summary or primary.summary.startswith("#")) and candidate.summary and not candidate.summary.startswith("#"):
        primary.summary = candidate.summary
    elif not primary.summary and candidate.summary:
        primary.summary = candidate.summary
    for extra in overlapping[1:]:
        primary.all_ids.update(extra.all_ids)
        primary.fixed_versions.update(extra.fixed_versions)
        primary.locations.update(extra.locations)
        if (not primary.summary or primary.summary.startswith("#")) and extra.summary and not extra.summary.startswith("#"):
            primary.summary = extra.summary
        bucket.remove(extra)


def audit_pypi_packages(
    pypi_pkgs: dict[tuple[str, str], set[str]],
    min_age_days: float,
    findings_by_pkg: dict[tuple[str, str, str], list[AdvisoryFinding]],
) -> list[str]:
    errors: list[str] = []
    now = datetime.datetime.now(datetime.timezone.utc)
    cutoff = now - datetime.timedelta(days=min_age_days) if min_age_days > 0 else None

    norm: dict[tuple[str, str], tuple[str, str, set[str]]] = {}
    for (pkg, ver), locs in pypi_pkgs.items():
        key = (normalize_pkg_name(pkg), ver)
        if key not in norm:
            norm[key] = (pkg, ver, set(locs))
        else:
            norm[key][2].update(locs)

    raw_findings: list[AdvisoryFinding] = []

    def check_one(item: tuple[str, str, set[str]]) -> tuple[list[str], list[AdvisoryFinding]]:
        pkg, ver, locs = item
        item_errs: list[str] = []
        item_findings: list[AdvisoryFinding] = []
        url = f"https://pypi.org/pypi/{urllib.parse.quote(pkg)}/{urllib.parse.quote(ver)}/json"
        try:
            vinfo = fetch_json_with_retry(url, headers={"User-Agent": "pin-dependencies-validator"})
        except Exception as exc:
            return ([f"PyPI lookup failed for {pkg}=={ver} ({sorted(locs)}): {exc}"], [])
        assert isinstance(vinfo, dict)

        for v in vinfo.get("vulnerabilities", []):
            if v.get("withdrawn"):
                continue
            vid = str(v.get("id", "")).strip().upper()
            if not vid:
                continue
            aliases = {str(a).strip().upper() for a in (v.get("aliases") or []) if str(a).strip()}
            fixed_in = {str(f).strip() for f in (v.get("fixed_in") or []) if str(f).strip()}
            summary = str(v.get("summary") or v.get("details") or "").splitlines()[0][:200]
            item_findings.append(
                AdvisoryFinding(
                    ecosystem="PyPI",
                    package=pkg,
                    norm_package=normalize_pkg_name(pkg),
                    version=ver,
                    all_ids={vid} | aliases,
                    fixed_versions=fixed_in,
                    summary=summary,
                    locations=set(locs),
                )
            )

        if cutoff is not None and normalize_pkg_name(pkg) not in AGE_EXEMPT_PYPI_PACKAGES:
            times = [
                u["upload_time_iso_8601"]
                for u in vinfo.get("urls", [])
                if "upload_time_iso_8601" in u
            ]
            if times:
                latest_str = max(times)
                if parse_iso8601_utc(latest_str) > cutoff:
                    item_errs.append(
                        f"PyPI package {pkg}=={ver} is newer than {min_age_days:g} days "
                        f"(uploaded {latest_str} > {cutoff.isoformat()}) in {sorted(locs)}"
                    )
        return (item_errs, item_findings)

    with concurrent.futures.ThreadPoolExecutor(max_workers=16) as pool:
        for res_errs, res_findings in pool.map(check_one, norm.values()):
            errors.extend(res_errs)
            raw_findings.extend(res_findings)

    for f in raw_findings:
        merge_finding(findings_by_pkg, f)
    return errors


def query_osv_batch(
    targets: list[tuple[str, str, str, set[str]]],
    findings_by_pkg: dict[tuple[str, str, str], list[AdvisoryFinding]],
) -> bool:
    """Tier 1: Query https://api.osv.dev/v1/querybatch for PyPI packages and GitHub Actions."""
    headers = {"User-Agent": "pin-dependencies-validator", "Content-Type": "application/json"}
    vuln_cache: dict[str, dict] = {}
    try:
        for offset in range(0, len(targets), 400):
            chunk = targets[offset : offset + 400]
            queries = []
            query_meta: list[tuple[str, str, str, set[str]]] = []
            for eco, pkg, ver, locs in chunk:
                queries.append({"package": {"name": pkg, "ecosystem": eco}, "version": ver})
                query_meta.append((eco, pkg, ver, locs))
                if eco == "GitHub Actions" and not ver.startswith("v"):
                    queries.append({"package": {"name": pkg, "ecosystem": eco}, "version": f"v{ver}"})
                    query_meta.append((eco, pkg, ver, locs))

            payload = json.dumps({"queries": queries}).encode("utf-8")
            resp = fetch_json_with_retry(
                "https://api.osv.dev/v1/querybatch",
                headers=headers,
                data=payload,
                timeout=8,
            )
            if not isinstance(resp, dict):
                return False
            results = resp.get("results", [])
            for meta, res in zip(query_meta, results):
                eco, pkg, ver, locs = meta
                for stub in res.get("vulns") or []:
                    vid = str(stub.get("id", "")).strip()
                    if not vid:
                        continue
                    if vid not in vuln_cache:
                        vfull = fetch_json_with_retry(
                            f"https://api.osv.dev/v1/vulns/{urllib.parse.quote(vid)}",
                            headers={"User-Agent": "pin-dependencies-validator"},
                            timeout=10,
                        )
                        assert isinstance(vfull, dict)
                        vuln_cache[vid] = vfull
                    vdata = vuln_cache[vid]
                    if vdata.get("withdrawn"):
                        continue
                    aliases = {str(a).strip().upper() for a in (vdata.get("aliases") or []) if str(a).strip()}
                    fixed_in: set[str] = set()
                    for aff in vdata.get("affected") or []:
                        aff_pkg = aff.get("package") or {}
                        if aff_pkg.get("ecosystem") == eco and normalize_eco_pkg(eco, aff_pkg.get("name", "")) == normalize_eco_pkg(eco, pkg):
                            _, fixes = version_in_osv_affected(ver, aff)
                            fixed_in.update(fixes)
                    summary = str(vdata.get("summary") or vdata.get("details") or "").splitlines()[0][:200]
                    merge_finding(
                        findings_by_pkg,
                        AdvisoryFinding(
                            ecosystem=eco,
                            package=pkg,
                            norm_package=normalize_eco_pkg(eco, pkg),
                            version=ver,
                            all_ids={vid.upper()} | aliases,
                            fixed_versions=fixed_in,
                            summary=summary,
                            locations=set(locs),
                        ),
                    )
        return True
    except Exception:
        return False


def query_github_advisories_rest(
    targets: list[tuple[str, str, str, set[str]]],
    token: str,
    findings_by_pkg: dict[tuple[str, str, str], list[AdvisoryFinding]],
) -> bool:
    """Tier 2: Query authenticated GET https://api.github.com/advisories."""
    headers = {
        "User-Agent": "pin-dependencies-validator",
        "Accept": "application/vnd.github+json",
        "X-GitHub-Api-Version": "2022-11-28",
        "Authorization": f"Bearer {token}",
    }
    by_gh_eco: dict[str, list[tuple[str, str, str, set[str]]]] = {"pip": [], "actions": []}
    for eco, pkg, ver, locs in targets:
        gh_eco = "pip" if eco == "PyPI" else "actions"
        by_gh_eco[gh_eco].append((eco, pkg, ver, locs))

    try:
        for gh_eco, items in by_gh_eco.items():
            for offset in range(0, len(items), 20):
                chunk = items[offset : offset + 20]
                affects_param = ",".join(f"{pkg}@{ver}" for _, pkg, ver, _ in chunk)
                url = (
                    f"https://api.github.com/advisories?ecosystem={gh_eco}"
                    f"&affects={urllib.parse.quote(affects_param, safe='@,/')}&per_page=100"
                )
                req = urllib.request.Request(url, headers=headers)
                with urllib.request.urlopen(req, timeout=15) as resp:
                    advisories = json.loads(resp.read().decode("utf-8"))
                if not isinstance(advisories, list):
                    return False
                for adv in advisories:
                    if adv.get("withdrawn_at"):
                        continue
                    ghsa_id = str(adv.get("ghsa_id", "")).strip().upper()
                    if not ghsa_id:
                        continue
                    aliases: set[str] = set()
                    if adv.get("cve_id"):
                        aliases.add(str(adv["cve_id"]).strip().upper())
                    for ident in adv.get("identifiers") or []:
                        val = str(ident.get("value", "")).strip().upper()
                        if ADVISORY_ID_RE.match(val):
                            aliases.add(val)
                    summary = str(adv.get("summary") or "").splitlines()[0][:200]
                    for eco, pkg, ver, locs in chunk:
                        for vuln_entry in adv.get("vulnerabilities") or []:
                            vpkg = (vuln_entry.get("package") or {}).get("name", "")
                            if normalize_eco_pkg(eco, vpkg) != normalize_eco_pkg(eco, pkg):
                                continue
                            first_patched = vuln_entry.get("first_patched_version")
                            fixed_set: set[str] = set()
                            if isinstance(first_patched, str) and first_patched.strip():
                                fixed_set.add(first_patched.strip())
                            elif isinstance(first_patched, dict) and first_patched.get("identifier"):
                                fixed_set.add(str(first_patched["identifier"]).strip())
                            merge_finding(
                                findings_by_pkg,
                                AdvisoryFinding(
                                    ecosystem=eco,
                                    package=pkg,
                                    norm_package=normalize_eco_pkg(eco, pkg),
                                    version=ver,
                                    all_ids={ghsa_id} | aliases,
                                    fixed_versions=fixed_set,
                                    summary=summary,
                                    locations=set(locs),
                                ),
                            )
        return True
    except Exception:
        return False


def ensure_local_ghsa_index() -> dict[str, dict[str, list[dict]]]:
    """Tier 3: Sparse git cache of github/advisory-database (advisories/github-reviewed) with SHA-keyed JSON index."""
    cache_dir = pathlib.Path(tempfile.gettempdir()) / "verify_pins_ghsa_db"
    stamp_file = cache_dir / ".fetched_at"
    now_ts = time.time()
    need_fetch = True

    if (cache_dir / ".git").is_dir() and stamp_file.is_file():
        try:
            age = now_ts - float(stamp_file.read_text(encoding="utf-8").strip())
            if age < GHSA_CACHE_TTL_SECONDS:
                need_fetch = False
        except ValueError:
            need_fetch = True

    if not (cache_dir / ".git").is_dir():
        if cache_dir.exists():
            shutil.rmtree(cache_dir)
        subprocess.run(
            [
                "git",
                "clone",
                "--quiet",
                "--depth=1",
                "--filter=blob:none",
                "--sparse",
                "https://github.com/github/advisory-database.git",
                str(cache_dir),
            ],
            check=True,
            timeout=180,
        )
        subprocess.run(
            ["git", "-C", str(cache_dir), "sparse-checkout", "set", "advisories/github-reviewed"],
            check=True,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            timeout=180,
        )
        stamp_file.write_text(str(now_ts), encoding="utf-8")
    elif need_fetch:
        fetch_p = subprocess.run(
            ["git", "-C", str(cache_dir), "fetch", "--quiet", "--depth=1", "--filter=blob:none", "origin", "HEAD"],
            capture_output=True,
            text=True,
            timeout=120,
        )
        if fetch_p.returncode == 0:
            subprocess.run(
                ["git", "-C", str(cache_dir), "reset", "--quiet", "--hard", "FETCH_HEAD"],
                check=True,
                timeout=60,
            )
            stamp_file.write_text(str(now_ts), encoding="utf-8")

    head_sha = subprocess.check_output(
        ["git", "-C", str(cache_dir), "rev-parse", "HEAD"],
        text=True,
    ).strip()
    index_file = cache_dir / f".parsed_index_{head_sha}.json"
    if index_file.is_file():
        return json.loads(index_file.read_text(encoding="utf-8"))

    index: dict[str, dict[str, list[dict]]] = {"PyPI": {}, "GitHub Actions": {}}
    reviewed_dir = cache_dir / "advisories" / "github-reviewed"
    for jpath in reviewed_dir.rglob("GHSA-*.json"):
        data = json.loads(jpath.read_text(encoding="utf-8"))
        if data.get("withdrawn"):
            continue
        vid = str(data.get("id", "")).strip().upper()
        if not vid:
            continue
        aliases = [str(a).strip().upper() for a in (data.get("aliases") or []) if str(a).strip()]
        summary = str(data.get("summary") or "").splitlines()[0][:200]
        for aff in data.get("affected") or []:
            pkg_obj = aff.get("package") or {}
            eco = pkg_obj.get("ecosystem", "")
            name = pkg_obj.get("name", "")
            if eco in ("PyPI", "GitHub Actions") and name:
                norm_nm = normalize_eco_pkg(eco, name)
                index[eco].setdefault(norm_nm, []).append(
                    {
                        "id": vid,
                        "aliases": aliases,
                        "summary": summary,
                        "ranges": aff.get("ranges") or [],
                        "versions": aff.get("versions") or [],
                    }
                )

    tmp_index = cache_dir / f".parsed_index_{head_sha}.{os.getpid()}.tmp"
    tmp_index.write_text(json.dumps(index), encoding="utf-8")
    tmp_index.replace(index_file)
    return index


def audit_osv_and_ghsa(
    pypi_pkgs: dict[tuple[str, str], set[str]],
    gh_refs: list[GitHubRef],
    findings_by_pkg: dict[tuple[str, str, str], list[AdvisoryFinding]],
) -> tuple[list[str], str]:
    """Audit all PyPI packages (direct + transitive) and GitHub Actions against OSV / GitHub Advisory Database."""
    targets: list[tuple[str, str, str, set[str]]] = []
    norm_pypi: dict[tuple[str, str], tuple[str, str, set[str]]] = {}
    for (pkg, ver), locs in pypi_pkgs.items():
        key = (normalize_pkg_name(pkg), ver)
        if key not in norm_pypi:
            norm_pypi[key] = (pkg, ver, set(locs))
        else:
            norm_pypi[key][2].update(locs)
    for pkg, ver, locs in sorted(norm_pypi.values()):
        targets.append(("PyPI", pkg, ver, locs))

    norm_gha: dict[tuple[str, str], tuple[str, str, set[str]]] = {}
    for ref in gh_refs:
        if not ref.tag:
            continue
        ver_clean = ref.tag.strip().lstrip("vV")
        if not ver_clean or not ver_clean[0].isdigit():
            continue
        slug = f"{ref.owner}/{ref.repo}"
        key = (slug.lower(), ver_clean)
        if key not in norm_gha:
            norm_gha[key] = (slug, ver_clean, {ref.location})
        else:
            norm_gha[key][2].add(ref.location)
    for slug, ver_clean, locs in sorted(norm_gha.values()):
        targets.append(("GitHub Actions", slug, ver_clean, locs))

    if not targets:
        return ([], "none")

    if query_osv_batch(targets, findings_by_pkg):
        return ([], "osv.dev")

    token = resolve_github_token()
    if token and query_github_advisories_rest(targets, token, findings_by_pkg):
        return ([], "github-rest-advisories")

    try:
        index = ensure_local_ghsa_index()
    except Exception as exc:
        return ([f"Failed to query OSV.dev, GitHub Advisories API, and github/advisory-database fallback: {exc}"], "failed")

    for eco, pkg, ver, locs in targets:
        norm_nm = normalize_eco_pkg(eco, pkg)
        for adv_entry in index.get(eco, {}).get(norm_nm, []):
            matched, fixes = version_in_osv_affected(ver, adv_entry)
            if matched:
                merge_finding(
                    findings_by_pkg,
                    AdvisoryFinding(
                        ecosystem=eco,
                        package=pkg,
                        norm_package=norm_nm,
                        version=ver,
                        all_ids={adv_entry["id"]} | set(adv_entry.get("aliases") or []),
                        fixed_versions=set(fixes),
                        summary=adv_entry.get("summary", ""),
                        locations=set(locs),
                    ),
                )
    return ([], "github/advisory-database")


def evaluate_advisory_findings(
    findings_by_pkg: dict[tuple[str, str, str], list[AdvisoryFinding]],
    ignored: list[IgnoredAdvisory],
    min_age_days: float,
) -> tuple[list[str], int]:
    """Fail on every non-withdrawn advisory (including fixed_in=[]) unless validly allowlisted without a mature fix."""
    errors: list[str] = []
    ignored_count = 0
    now = datetime.datetime.now(datetime.timezone.utc)
    cutoff = now - datetime.timedelta(days=min_age_days) if min_age_days > 0 else now

    for key in sorted(findings_by_pkg.keys()):
        for finding in sorted(findings_by_pkg[key], key=lambda f: f.primary_id):
            matching_ignore: IgnoredAdvisory | None = None
            for ig in ignored:
                if ig.advisory_id in finding.all_ids and (
                    ig.package is None or ig.package == finding.norm_package
                ):
                    matching_ignore = ig
                    break

            cur_vk = pep440_key(finding.version)
            applicable_fixes = sorted(
                fv
                for fv in finding.fixed_versions
                if cur_vk is None or (pep440_key(fv) is not None and pep440_key(fv) > cur_vk)  # type: ignore[operator]
            )

            if matching_ignore is None:
                if applicable_fixes:
                    errors.append(
                        f"Security advisory on {finding.ecosystem} {finding.package}=={finding.version} "
                        f"({sorted(finding.locations)}): {finding.primary_id} (fixed in {applicable_fixes}) — {finding.summary}"
                    )
                else:
                    errors.append(
                        f"Unfixed security advisory on {finding.ecosystem} {finding.package}=={finding.version} "
                        f"({sorted(finding.locations)}): {finding.primary_id} (fixed_in=[]; if unavoidable, add a "
                        f"time-bounded [[ignore]] entry in .agents/skills/pin-dependencies/ignored-advisories.toml) — {finding.summary}"
                    )
                continue

            # Matched an active allowlist entry: verify no upstream fix >= min_age_days old already exists!
            if applicable_fixes:
                if finding.ecosystem == "GitHub Actions":
                    errors.append(
                        f"Allowlisted advisory {finding.primary_id} on GitHub Action {finding.package}@{finding.version} "
                        f"({sorted(finding.locations)}) has upstream fixed version(s) {applicable_fixes}; "
                        f"upgrade the action and remove the allowlist entry in {matching_ignore.source}."
                    )
                    continue

                mature_fixes: list[str] = []
                for fv in applicable_fixes:
                    url = f"https://pypi.org/pypi/{urllib.parse.quote(finding.package)}/{urllib.parse.quote(fv)}/json"
                    try:
                        finfo = fetch_json_with_retry(
                            url,
                            headers={"User-Agent": "pin-dependencies-validator"},
                            allow_404=True,
                        )
                    except Exception:
                        finfo = None
                    if isinstance(finfo, dict):
                        ftimes = [
                            u["upload_time_iso_8601"]
                            for u in finfo.get("urls", [])
                            if "upload_time_iso_8601" in u
                        ]
                        if ftimes and parse_iso8601_utc(max(ftimes)) <= cutoff:
                            mature_fixes.append(fv)
                if mature_fixes:
                    errors.append(
                        f"Allowlisted advisory {finding.primary_id} on {finding.package}=={finding.version} "
                        f"({sorted(finding.locations)}) now has patched PyPI release(s) >= {min_age_days:g} days old "
                        f"({mature_fixes}); upgrade {finding.package} and remove the allowlist entry in {matching_ignore.source}."
                    )
                    continue

            ignored_count += 1

    return (errors, ignored_count)


def inspect_github_ref_via_git(owner: str, repo: str, sha: str, tags: set[str]) -> tuple[str, str, dict[str, str]]:
    """Verify commit SHA and extract committer & tag dates via blobless git fetch (no REST API rate limits)."""
    remote_url = f"https://github.com/{owner}/{repo}.git"
    with tempfile.TemporaryDirectory(prefix="verify_pins_gh_") as tmpd:
        subprocess.run(["git", "-C", tmpd, "init", "--bare", "-q"], check=True)
        fetch_proc = subprocess.run(
            ["git", "-C", tmpd, "fetch", "--quiet", "--depth=1", "--filter=blob:none", remote_url, sha],
            capture_output=True,
            text=True,
            timeout=30,
        )
        if fetch_proc.returncode != 0:
            raise RuntimeError(fetch_proc.stderr.strip() or f"git fetch failed for {remote_url} {sha}")
        show_out = subprocess.check_output(
            ["git", "-C", tmpd, "show", "-s", "--format=%H|%cI", "FETCH_HEAD"],
            text=True,
        ).strip()
        resolved_sha, committer_iso = show_out.split("|", 1)

        tag_dates: dict[str, str] = {}
        for tag in sorted(tags):
            tproc = subprocess.run(
                [
                    "git",
                    "-C",
                    tmpd,
                    "fetch",
                    "--quiet",
                    "--depth=1",
                    "--filter=blob:none",
                    remote_url,
                    f"refs/tags/{tag}:refs/tags/{tag}",
                ],
                capture_output=True,
                text=True,
                timeout=30,
            )
            if tproc.returncode == 0:
                ref_date = subprocess.check_output(
                    ["git", "-C", tmpd, "for-each-ref", "--format=%(creatordate:iso-strict)", f"refs/tags/{tag}"],
                    text=True,
                ).strip()
                if ref_date:
                    tag_dates[tag] = ref_date
        return resolved_sha.lower(), committer_iso, tag_dates


def audit_github_refs(gh_refs: list[GitHubRef], min_age_days: float) -> list[str]:
    if not gh_refs:
        return []
    errors: list[str] = []
    now = datetime.datetime.now(datetime.timezone.utc)
    cutoff = now - datetime.timedelta(days=min_age_days) if min_age_days > 0 else None

    token = resolve_github_token()
    base_headers = {
        "User-Agent": "pin-dependencies-validator",
        "Accept": "application/vnd.github+json",
        "X-GitHub-Api-Version": "2022-11-28",
    }
    if token:
        base_headers["Authorization"] = f"Bearer {token}"

    grouped: dict[tuple[str, str, str], dict] = {}
    for ref in gh_refs:
        key = (ref.owner.lower(), ref.repo.lower(), ref.sha.lower())
        entry = grouped.setdefault(
            key,
            {"owner": ref.owner, "repo": ref.repo, "sha": ref.sha.lower(), "tags": set(), "locs": set()},
        )
        if ref.tag:
            entry["tags"].add(ref.tag)
        entry["locs"].add(ref.location)

    def check_one(entry: dict) -> list[str]:
        owner, repo, sha = entry["owner"], entry["repo"], entry["sha"]
        repo_slug = f"{owner}/{repo}".lower()
        locs = sorted(entry["locs"])
        tags: set[str] = entry["tags"]
        item_errs: list[str] = []

        resolved_sha: str | None = None
        committer_date: str | None = None
        tag_pub_dates: dict[str, str] = {}

        if token:
            try:
                commit_url = f"https://api.github.com/repos/{owner}/{repo}/commits/{sha}"
                cdata = fetch_json_with_retry(commit_url, headers=dict(base_headers))
                assert isinstance(cdata, dict)
                resolved_sha = cdata.get("sha", "").lower()
                committer_date = cdata.get("commit", {}).get("committer", {}).get("date")
                if cutoff is not None and repo_slug not in AGE_EXEMPT_GITHUB_REPOS:
                    for tag in sorted(tags):
                        rel_url = f"https://api.github.com/repos/{owner}/{repo}/releases/tags/{urllib.parse.quote(tag)}"
                        rdata = fetch_json_with_retry(rel_url, headers=dict(base_headers), allow_404=True)
                        if isinstance(rdata, dict) and rdata.get("published_at"):
                            tag_pub_dates[tag] = rdata["published_at"]
            except urllib.error.HTTPError as exc:
                if exc.code not in (401, 403):
                    return [f"GitHub API lookup failed for {owner}/{repo}@{sha} ({locs}): {exc}"]

        if resolved_sha is None:
            try:
                resolved_sha, committer_date, tag_pub_dates = inspect_github_ref_via_git(
                    owner, repo, sha, tags if (cutoff is not None and repo_slug not in AGE_EXEMPT_GITHUB_REPOS) else set()
                )
            except Exception as exc:
                return [f"GitHub commit lookup failed for {owner}/{repo}@{sha} ({locs}): {exc}"]

        if resolved_sha != sha:
            item_errs.append(
                f"GitHub commit SHA mismatch for {owner}/{repo}@{sha} ({locs}): got {resolved_sha!r}"
            )

        if cutoff is not None and repo_slug not in AGE_EXEMPT_GITHUB_REPOS:
            if not committer_date:
                item_errs.append(f"Missing committer timestamp for {owner}/{repo}@{sha} ({locs}).")
            elif parse_iso8601_utc(committer_date) > cutoff:
                item_errs.append(
                    f"GitHub reference {owner}/{repo}@{sha} is newer than {min_age_days:g} days "
                    f"(committed {committer_date} > {cutoff.isoformat()}) in {locs}"
                )

            for tag, pub_str in sorted(tag_pub_dates.items()):
                if parse_iso8601_utc(pub_str) > cutoff:
                    item_errs.append(
                        f"GitHub Action tag/release {owner}/{repo} {tag} is newer than {min_age_days:g} days "
                        f"(dated {pub_str} > {cutoff.isoformat()}) in {locs}"
                    )
        return item_errs

    with concurrent.futures.ThreadPoolExecutor(max_workers=8) as pool:
        for res in pool.map(check_one, grouped.values()):
            errors.extend(res)
    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--repo-root",
        type=pathlib.Path,
        default=pathlib.Path.cwd(),
        help="Repository root to validate (default: current directory).",
    )
    parser.add_argument(
        "--mode",
        choices=["auto", "uv-lock", "requirements"],
        default="auto",
        help="Dependency mode to enforce (default: auto).",
    )
    parser.add_argument(
        "--audit-online",
        "--audit-pypi",
        dest="audit_online",
        action="store_true",
        help="Query PyPI, OSV/GHSA, and GitHub to verify transitive security advisories and >= min-age-days release/commit age.",
    )
    parser.add_argument(
        "--min-age-days",
        type=float,
        default=3.0,
        help="Minimum allowed release/commit age in days for Python packages and GitHub Actions (default: 3).",
    )
    parser.add_argument(
        "--ignore-advisory",
        action="append",
        default=[],
        help="Explicitly ignore an unfixed advisory ID (GHSA-..., PYSEC-..., CVE-...); repeatable.",
    )
    parser.add_argument(
        "--ignore-file",
        type=pathlib.Path,
        default=None,
        help="Path to TOML file of time-bounded [[ignore]] entries (default: .agents/skills/pin-dependencies/ignored-advisories.toml).",
    )
    parser.add_argument(
        "--no-ignore-file",
        action="store_true",
        help="Ignore the repository ignored-advisories.toml file (for strict/negative auditing).",
    )
    args = parser.parse_args()

    root = args.repo_root.resolve()
    mode = detect_mode(root) if args.mode == "auto" else args.mode

    errors: list[str] = []
    pypi_pkgs: dict[tuple[str, str], set[str]] = {}
    gh_refs: list[GitHubRef] = []

    ignored_entries, ignore_errs = load_ignored_advisories(
        root, args.ignore_file, args.no_ignore_file, args.ignore_advisory
    )
    errors.extend(ignore_errs)

    errors.extend(check_github_workflows(root, gh_refs))
    errors.extend(check_no_pip_and_uv_invocations(root))
    if mode == "uv-lock":
        errors.extend(check_uv_lock_mode(root, pypi_pkgs, gh_refs, args.min_age_days))
    else:
        errors.extend(check_requirements_mode(root, pypi_pkgs, gh_refs, args.audit_online))

    adv_source = "offline"
    ignored_hit_count = 0
    if args.audit_online:
        findings_by_pkg: dict[tuple[str, str, str], list[AdvisoryFinding]] = {}
        if pypi_pkgs:
            errors.extend(audit_pypi_packages(pypi_pkgs, args.min_age_days, findings_by_pkg))
        osv_errs, adv_source = audit_osv_and_ghsa(pypi_pkgs, gh_refs, findings_by_pkg)
        errors.extend(osv_errs)
        eval_errs, ignored_hit_count = evaluate_advisory_findings(
            findings_by_pkg, ignored_entries, args.min_age_days
        )
        errors.extend(eval_errs)
        if gh_refs:
            errors.extend(audit_github_refs(gh_refs, args.min_age_days))

    if errors:
        print(f"PIN VALIDATION FAILED (mode={mode}, {len(errors)} error(s)):", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    online_parts: list[str] = []
    if args.audit_online:
        online_parts.append(f"advisories=pypi+{adv_source}")
        online_parts.append(f"{len(gh_refs)} GitHub SHA ref(s) audited")
        if ignored_hit_count:
            online_parts.append(f"{ignored_hit_count} allowlisted unfixed advisory(ies)")
    online_note = (", " + ", ".join(online_parts)) if online_parts else ""
    print(
        f"OK: All GitHub Actions, uv invocations, and transitive Python dependencies "
        f"({len(pypi_pkgs)} PyPI specs, min_age_days={args.min_age_days:g}{online_note}) "
        f"passed validation in '{mode}' mode."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
