#!/usr/bin/env python3
"""Executable demonstration and black-box verification suite for filter_doc_changes.py.

Demonstrates and verifies:
1. Parallel directory comparison (--old v1 --new v2 -j 4) in text and --json modes
2. Git branch-vs-branch comparison (--repo <tmp> --base main --target doc-and-code-updates --merge-base),
   including git mv renames, added/deleted files, non-.mo files, --paths, and --include-untracked
3. Rule override flags (--include-class-comments, --disallow-code-comments)
4. Parser modes (--parser auto, --parser python, --parser omc, and --validate-parse)
5. Direct Python API usage (ParseOptions, compare_modelica_contents)

Usage:
  python3 .agents/skills/filter-documentation-changes/examples/run_demo_and_tests.py
  python3 .agents/skills/filter-documentation-changes/examples/run_demo_and_tests.py --no-demo
  python3 .agents/skills/filter-documentation-changes/examples/run_demo_and_tests.py --strict-omc-parity
"""

from __future__ import annotations

import argparse
import json
import os
import shutil
import subprocess
import sys
import tempfile
import time
import unittest
from pathlib import Path

EXAMPLES_DIR = Path(__file__).resolve().parent
SKILL_DIR = EXAMPLES_DIR.parent
SCRIPT_PATH = SKILL_DIR / "scripts" / "filter_doc_changes.py"
V1_DIR = EXAMPLES_DIR / "v1"
V2_DIR = EXAMPLES_DIR / "v2"

STRICT_OMC_PARITY = True

EXPECTED_DOC_ONLY_DEFAULT = {
    "ComponentAndPackageDocs.mo",
    "Controls/CombinedDocsAndCodeComments.mo",
    "HtmlInfoAndRevisions.mo",
    "StandardComponentDocs.mo",
}

EXPECTED_NEGATIVE_MO_DEFAULT = {
    "AssertMessageChanged.mo",
    "ChoicesAnnotationChanged.mo",
    "ClassHeaderDescriptionChanged.mo",
    "DialogAndIconTextChanged.mo",
    "EquationChanged.mo",
    "ParameterStringValueChanged.mo",
    "PlacementChanged.mo",
    "UnitAttributeChanged.mo",
}

UNCHANGED_FILES = {
    "package.mo",
    "Controls/package.mo",
    "Controls/package.order",
}


def run_cli(*args: str, cwd: Path | None = None) -> subprocess.CompletedProcess[str]:
    """Invoke filter_doc_changes.py with the given CLI arguments."""
    cmd = [sys.executable, str(SCRIPT_PATH), *args]
    return subprocess.run(
        cmd,
        cwd=str(cwd) if cwd else None,
        text=True,
        capture_output=True,
        check=False,
    )


def run_git(repo: Path, *args: str) -> subprocess.CompletedProcess[str]:
    """Run a git command inside temporary repository `repo`."""
    env = os.environ.copy()
    env.setdefault("GIT_AUTHOR_NAME", "QA Verifier")
    env.setdefault("GIT_AUTHOR_EMAIL", "qa@example.org")
    env.setdefault("GIT_COMMITTER_NAME", "QA Verifier")
    env.setdefault("GIT_COMMITTER_EMAIL", "qa@example.org")
    return subprocess.run(
        ["git", *args],
        cwd=str(repo),
        env=env,
        text=True,
        capture_output=True,
        check=True,
    )


def build_temp_git_repo(root: Path) -> Path:
    """Create a realistic git repo with `main` and `doc-and-code-updates` branches.

    History graph:
      C0 (v1 snapshot) ---> C1 (unrelated NOTES.txt on main)   [main]
                       \\
                        +-> C2 (v2 snapshot + git mv rename)   [doc-and-code-updates]
    """
    repo = root / "demo_repo"
    shutil.copytree(V1_DIR, repo)

    run_git(repo, "init")
    run_git(repo, "checkout", "-b", "main")
    run_git(repo, "add", ".")
    run_git(repo, "commit", "-m", "Initial v1 package snapshot")

    # Create a feature branch before adding an extra commit on main so --merge-base is exercised.
    run_git(repo, "checkout", "-b", "doc-and-code-updates")

    # Perform real git deletion and git mv rename.
    run_git(repo, "rm", "DeprecatedPump.mo")
    run_git(repo, "mv", "LegacySensor.mo", "SupplyTemperatureSensor.mo")

    # Copy all v2 files (updated models, renamed target content, added model, non-.mo files).
    for src in sorted(V2_DIR.rglob("*")):
        if src.is_file():
            rel = src.relative_to(V2_DIR)
            dst = repo / rel
            dst.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(src, dst)

    run_git(repo, "add", ".")
    run_git(repo, "commit", "-m", "Apply v2 documentation and code updates")

    # Advance main independently so `main` and `doc-and-code-updates` diverge.
    run_git(repo, "checkout", "main")
    (repo / "NOTES.txt").write_text("Main branch maintenance note.\n", encoding="utf-8")
    run_git(repo, "add", "NOTES.txt")
    run_git(repo, "commit", "-m", "Add maintenance note on main")

    run_git(repo, "checkout", "doc-and-code-updates")
    return repo


def run_demo() -> None:
    """Print human-readable demonstration outputs for directory and git modes."""
    banner = "=" * 78
    print(banner)
    print("DEMO 1: Parallel Directory Comparison (--old examples/v1 --new examples/v2 -j 4)")
    print(banner)
    dir_proc = run_cli("--old", str(V1_DIR), "--new", str(V2_DIR), "-j", "4")
    print(dir_proc.stdout.rstrip())
    if dir_proc.stderr:
        print("STDERR:", dir_proc.stderr.rstrip(), file=sys.stderr)
    print()

    print(banner)
    print("DEMO 2: Git Branch Comparison (--base main --target doc-and-code-updates --merge-base)")
    print(banner)
    with tempfile.TemporaryDirectory(prefix="doc_filter_git_demo_") as tmp:
        repo = build_temp_git_repo(Path(tmp))
        git_proc = run_cli(
            "--repo",
            str(repo),
            "--base",
            "main",
            "--target",
            "doc-and-code-updates",
            "--merge-base",
            "-j",
            "4",
        )
        print(git_proc.stdout.rstrip())
        if git_proc.stderr:
            print("STDERR:", git_proc.stderr.rstrip(), file=sys.stderr)
    print()


class FilterDocChangesVerificationTests(unittest.TestCase):
    """Black-box QA test suite verifying filter_doc_changes.py against documented rules."""

    def test_validate_parse_on_v1_and_v2(self) -> None:
        proc = run_cli("--validate-parse", str(V1_DIR), str(V2_DIR), "-j", "4")
        self.assertEqual(proc.returncode, 0, msg=proc.stdout + proc.stderr)

    def test_directory_comparison_text_and_json(self) -> None:
        text_proc = run_cli("--old", str(V1_DIR), "--new", str(V2_DIR), "-j", "4")
        self.assertEqual(text_proc.returncode, 0, msg=text_proc.stderr)
        self.assertIn("Documentation-Only Modelica Changes (4):", text_proc.stdout)
        self.assertIn("[DOC-ONLY] HtmlInfoAndRevisions.mo", text_proc.stdout)
        self.assertIn("[DOC-ONLY] StandardComponentDocs.mo", text_proc.stdout)
        self.assertIn("[DOC-ONLY] ComponentAndPackageDocs.mo", text_proc.stdout)
        self.assertIn("[DOC-ONLY] Controls/CombinedDocsAndCodeComments.mo", text_proc.stdout)

        json_proc = run_cli("--old", str(V1_DIR), "--new", str(V2_DIR), "-j", "4", "--json")
        self.assertEqual(json_proc.returncode, 0, msg=json_proc.stderr)
        payload = json.loads(json_proc.stdout)

        for key in (
            "comparison",
            "summary",
            "documentation_only_files",
            "other_changed_files",
            "all_results",
        ):
            self.assertIn(key, payload)

        doc_paths = {item["path"] for item in payload["documentation_only_files"]}
        other_paths = {item["path"] for item in payload["other_changed_files"]}

        self.assertEqual(doc_paths, EXPECTED_DOC_ONLY_DEFAULT)
        self.assertTrue(EXPECTED_NEGATIVE_MO_DEFAULT.issubset(other_paths))

        # Verify added, deleted, and non-.mo files are flagged as non-documentation changes.
        other_by_path = {item["path"]: item for item in payload["other_changed_files"]}
        self.assertEqual(other_by_path["DeprecatedPump.mo"]["status"], "D")
        self.assertFalse(other_by_path["DeprecatedPump.mo"]["documentation_only"])

        self.assertEqual(other_by_path["NewHeatRecovery.mo"]["status"], "A")
        self.assertFalse(other_by_path["NewHeatRecovery.mo"]["documentation_only"])

        self.assertEqual(other_by_path["package.order"]["status"], "M")
        self.assertFalse(other_by_path["package.order"]["is_modelica"])
        self.assertFalse(other_by_path["package.order"]["documentation_only"])

        mos_rel = "Resources/Scripts/Dymola/ConvertDocFilterDemo.mos"
        self.assertEqual(other_by_path[mos_rel]["status"], "M")
        self.assertFalse(other_by_path[mos_rel]["is_modelica"])
        self.assertFalse(other_by_path[mos_rel]["documentation_only"])

        # Unchanged files must never be flagged.
        all_flagged = doc_paths | other_paths
        self.assertTrue(UNCHANGED_FILES.isdisjoint(all_flagged))

        # Verify fully-qualified Modelica class names and doc_change_kinds.
        doc_by_path = {item["path"]: item for item in payload["documentation_only_files"]}
        self.assertEqual(
            doc_by_path["HtmlInfoAndRevisions.mo"]["class_names"],
            ["Buildings.Examples.DocFilterDemo.HtmlInfoAndRevisions"],
        )
        self.assertTrue(
            {"html_info", "html_revisions"}.issubset(
                set(doc_by_path["HtmlInfoAndRevisions.mo"]["doc_change_kinds"])
            )
        )
        self.assertEqual(
            doc_by_path["Controls/CombinedDocsAndCodeComments.mo"]["class_names"],
            ["Buildings.Examples.DocFilterDemo.Controls.CombinedDocsAndCodeComments"],
        )
        self.assertIn(
            "code_comment",
            doc_by_path["Controls/CombinedDocsAndCodeComments.mo"]["doc_change_kinds"],
        )

        self.assertEqual(payload["summary"]["documentation_only_count"], 4)
        self.assertEqual(payload["summary"]["non_documentation_count"], len(other_paths))
        self.assertEqual(
            payload["summary"]["total_flagged_changes"],
            4 + len(other_paths),
        )

    def test_cli_rule_flags_include_class_and_disallow_code_comments(self) -> None:
        # 1. --include-class-comments promotes ClassHeaderDescriptionChanged.mo ONLY.
        inc_proc = run_cli(
            "--old",
            str(V1_DIR),
            "--new",
            str(V2_DIR),
            "--include-class-comments",
            "-j",
            "4",
            "--json",
        )
        self.assertEqual(inc_proc.returncode, 0, msg=inc_proc.stderr)
        inc_payload = json.loads(inc_proc.stdout)
        inc_doc_paths = {item["path"] for item in inc_payload["documentation_only_files"]}
        self.assertEqual(
            inc_doc_paths,
            EXPECTED_DOC_ONLY_DEFAULT | {"ClassHeaderDescriptionChanged.mo"},
        )
        # Every other negative lookalike must remain flagged!
        inc_other_paths = {item["path"] for item in inc_payload["other_changed_files"]}
        self.assertTrue(
            (EXPECTED_NEGATIVE_MO_DEFAULT - {"ClassHeaderDescriptionChanged.mo"}).issubset(
                inc_other_paths
            )
        )

        # 2. --disallow-code-comments flags CombinedDocsAndCodeComments.mo,
        #    but keeps HtmlInfoAndRevisions.mo (whose // and /* */ are inside HTML strings).
        dis_proc = run_cli(
            "--old",
            str(V1_DIR),
            "--new",
            str(V2_DIR),
            "--disallow-code-comments",
            "-j",
            "4",
            "--json",
        )
        self.assertEqual(dis_proc.returncode, 0, msg=dis_proc.stderr)
        dis_payload = json.loads(dis_proc.stdout)
        dis_doc_paths = {item["path"] for item in dis_payload["documentation_only_files"]}
        self.assertEqual(
            dis_doc_paths,
            EXPECTED_DOC_ONLY_DEFAULT - {"Controls/CombinedDocsAndCodeComments.mo"},
        )
        dis_other_paths = {item["path"] for item in dis_payload["other_changed_files"]}
        self.assertIn("Controls/CombinedDocsAndCodeComments.mo", dis_other_paths)

    def test_git_branch_merge_base_rename_paths_and_working_tree(self) -> None:
        with tempfile.TemporaryDirectory(prefix="doc_filter_git_test_") as tmp:
            repo = build_temp_git_repo(Path(tmp))

            # A. Branch comparison with --merge-base
            proc = run_cli(
                "--repo",
                str(repo),
                "--base",
                "main",
                "--target",
                "doc-and-code-updates",
                "--merge-base",
                "-j",
                "4",
                "--json",
            )
            self.assertEqual(proc.returncode, 0, msg=proc.stderr)
            payload = json.loads(proc.stdout)

            doc_paths = {item["path"] for item in payload["documentation_only_files"]}
            other_by_path = {item["path"]: item for item in payload["other_changed_files"]}

            self.assertEqual(doc_paths, EXPECTED_DOC_ONLY_DEFAULT)
            # NOTES.txt was committed on main after divergence, so --merge-base excludes it.
            self.assertNotIn("NOTES.txt", other_by_path)

            # Verify git mv rename detection (LegacySensor.mo -> SupplyTemperatureSensor.mo).
            self.assertIn("SupplyTemperatureSensor.mo", other_by_path)
            renamed_entry = other_by_path["SupplyTemperatureSensor.mo"]
            self.assertTrue(
                renamed_entry["status"].startswith("R"),
                msg=f"Expected R* rename status, got {renamed_entry}",
            )
            self.assertEqual(renamed_entry["old_path"], "LegacySensor.mo")
            self.assertFalse(renamed_entry["documentation_only"])

            # Without --merge-base, direct diff between main and doc-and-code-updates sees NOTES.txt.
            direct_proc = run_cli(
                "--repo",
                str(repo),
                "--base",
                "main",
                "--target",
                "doc-and-code-updates",
                "--json",
            )
            self.assertEqual(direct_proc.returncode, 0, msg=direct_proc.stderr)
            direct_other = {
                item["path"] for item in json.loads(direct_proc.stdout)["other_changed_files"]
            }
            self.assertIn("NOTES.txt", direct_other)

            # B. Subpath filtering (--paths Controls)
            sub_proc = run_cli(
                "--repo",
                str(repo),
                "--base",
                "main",
                "--target",
                "doc-and-code-updates",
                "--merge-base",
                "--paths",
                "Controls",
                "--json",
            )
            self.assertEqual(sub_proc.returncode, 0, msg=sub_proc.stderr)
            sub_payload = json.loads(sub_proc.stdout)
            self.assertEqual(
                [item["path"] for item in sub_payload["documentation_only_files"]],
                ["Controls/CombinedDocsAndCodeComments.mo"],
            )
            self.assertEqual(sub_payload["other_changed_files"], [])

            # C. Working-tree comparison with --include-untracked
            (repo / "ScratchUntracked.mo").write_text(
                'within Buildings.Examples.DocFilterDemo;\nmodel ScratchUntracked "Scratch"\nend ScratchUntracked;\n',
                encoding="utf-8",
            )
            wt_proc = run_cli(
                "--repo",
                str(repo),
                "--base",
                "HEAD",
                "--include-untracked",
                "--json",
            )
            self.assertEqual(wt_proc.returncode, 0, msg=wt_proc.stderr)
            wt_other = {
                item["path"]: item for item in json.loads(wt_proc.stdout)["other_changed_files"]
            }
            self.assertIn("ScratchUntracked.mo", wt_other)
            self.assertFalse(wt_other["ScratchUntracked.mo"]["documentation_only"])

    def test_parser_modes_auto_and_python(self) -> None:
        auto_proc = run_cli(
            "--old", str(V1_DIR), "--new", str(V2_DIR), "--parser", "auto", "-j", "4", "--json"
        )
        py_proc = run_cli(
            "--old", str(V1_DIR), "--new", str(V2_DIR), "--parser", "python", "-j", "4", "--json"
        )
        self.assertEqual(auto_proc.returncode, 0, msg=auto_proc.stderr)
        self.assertEqual(py_proc.returncode, 0, msg=py_proc.stderr)

        auto_payload = json.loads(auto_proc.stdout)
        py_payload = json.loads(py_proc.stdout)
        self.assertEqual(
            {i["path"] for i in auto_payload["documentation_only_files"]},
            {i["path"] for i in py_payload["documentation_only_files"]},
        )
        for item in auto_payload["documentation_only_files"]:
            self.assertEqual(item["parser_used"], "python")
            self.assertEqual(item["fallback_notes"], [])

    def test_parser_mode_omc(self) -> None:
        if shutil.which("omc") is None:
            self.skipTest("omc not installed in PATH")

        omc_proc = run_cli(
            "--old", str(V1_DIR), "--new", str(V2_DIR), "--parser", "omc", "-j", "4", "--json"
        )
        self.assertEqual(omc_proc.returncode, 0, msg=omc_proc.stderr)
        omc_payload = json.loads(omc_proc.stdout)

        omc_doc_paths = {item["path"] for item in omc_payload["documentation_only_files"]}
        omc_other_paths = {item["path"] for item in omc_payload["other_changed_files"]}

        # Core models that MUST match in --parser omc:
        self.assertIn("HtmlInfoAndRevisions.mo", omc_doc_paths)
        self.assertIn("StandardComponentDocs.mo", omc_doc_paths)
        self.assertTrue(EXPECTED_NEGATIVE_MO_DEFAULT.issubset(omc_other_paths))

        # Verify --parser omc with --include-class-comments on ClassHeaderDescriptionChanged.mo
        omc_inc = run_cli(
            "--old",
            str(V1_DIR / "ClassHeaderDescriptionChanged.mo"),
            "--new",
            str(V2_DIR / "ClassHeaderDescriptionChanged.mo"),
            "--parser",
            "omc",
            "--include-class-comments",
            "--json",
        )
        self.assertEqual(omc_inc.returncode, 0, msg=omc_inc.stderr)
        omc_inc_payload = json.loads(omc_inc.stdout)
        self.assertEqual(omc_inc_payload["summary"]["documentation_only_count"], 1)

        # Check full parity between --parser python and --parser omc on edge-case constructs:
        # 1) ComponentAndPackageDocs.mo (constrainedby trailing string_comment)
        # 2) Controls/CombinedDocsAndCodeComments.mo (// and /* */ comments inside equation)
        missing_in_omc = sorted(EXPECTED_DOC_ONLY_DEFAULT - omc_doc_paths)
        if missing_in_omc:
            other_Lookup = {i["path"]: i["reason"] for i in omc_payload["other_changed_files"]}
            details = "; ".join(f"{p}: {other_Lookup.get(p, '')}" for p in missing_in_omc)
            if STRICT_OMC_PARITY:
                self.fail(f"--parser omc diverged from --parser python on: {details}")
            else:
                print(
                    f"\n[QA NOTE] --parser omc conservative false-negative(s) vs --parser python "
                    f"({len(missing_in_omc)} file(s)): {details}",
                    file=sys.stderr,
                )

    def test_python_library_api(self) -> None:
        scripts_dir = str(SCRIPT_PATH.parent)
        if scripts_dir not in sys.path:
            sys.path.insert(0, scripts_dir)
        from filter_doc_changes import ParseOptions, compare_modelica_contents  # type: ignore

        old_text = (V1_DIR / "HtmlInfoAndRevisions.mo").read_text(encoding="utf-8")
        new_text = (V2_DIR / "HtmlInfoAndRevisions.mo").read_text(encoding="utf-8")
        opts = ParseOptions(include_class_comments=False, allow_code_comments=True)
        res = compare_modelica_contents("HtmlInfoAndRevisions.mo", old_text, new_text, opts)
        self.assertTrue(res.documentation_only)
        self.assertIn("html_info", res.doc_change_kinds)
        self.assertIn("html_revisions", res.doc_change_kinds)

    def test_strip_within_header_and_redos_resilience(self) -> None:
        """Verify linear-time within-header parsing and immunity to CodeQL py/redos inputs."""
        scripts_dir = str(SCRIPT_PATH.parent)
        if scripts_dir not in sys.path:
            sys.path.insert(0, scripts_dir)
        from filter_doc_changes import _strip_within_header  # type: ignore

        # Standard and edge-case `within` headers
        pkg, rewritten = _strip_within_header("within Buildings.Controls;\nmodel M\nend M;\n")
        self.assertEqual(pkg, "Buildings.Controls")
        self.assertEqual(rewritten, "within;\nmodel M\nend M;\n")

        pkg, rewritten = _strip_within_header("within ;\nmodel M\nend M;\n")
        self.assertEqual(pkg, "")
        self.assertEqual(rewritten, "within;\nmodel M\nend M;\n")

        pkg, rewritten = _strip_within_header(
            "\ufeff// header\n/* block */\nwithin /* c1 */ Buildings.'2026 Models'.Controls /* c2 */ ;\nmodel M\nend M;\n"
        )
        self.assertEqual(pkg, "Buildings.'2026 Models'.Controls")
        self.assertEqual(
            rewritten,
            "\ufeff// header\n/* block */\nwithin;\nmodel M\nend M;\n",
        )

        pkg, rewritten = _strip_within_header("model NoWithin\nend NoWithin;\n")
        self.assertEqual(pkg, "")
        self.assertEqual(rewritten, "within;\nmodel NoWithin\nend NoWithin;\n")

        pkg, rewritten = _strip_within_header("withinFoo;\nmodel M\nend M;\n")
        self.assertEqual(pkg, "")
        self.assertEqual(rewritten, "within;\nwithinFoo;\nmodel M\nend M;\n")

        # ReDoS adversarial payloads: '/*' followed by many '*//*' repetitions
        adversarial_unclosed = "/*" + "*//*" * 50_000 + "\nmodel M\nend M;\n"
        adversarial_no_within = "/*" + "*//*" * 50_000 + "*/\nmodel M\nend M;\n"
        adversarial_with_within = (
            "/*" + "*//*" * 50_000 + "*/\nwithin Buildings.Controls;\nmodel M\nend M;\n"
        )

        t0 = time.perf_counter()
        pkg1, _ = _strip_within_header(adversarial_unclosed)
        pkg2, _ = _strip_within_header(adversarial_no_within)
        pkg3, out3 = _strip_within_header(adversarial_with_within)
        elapsed = time.perf_counter() - t0

        self.assertEqual(pkg1, "")
        self.assertEqual(pkg2, "")
        self.assertEqual(pkg3, "Buildings.Controls")
        self.assertTrue(out3.endswith("\nwithin;\nmodel M\nend M;\n"))
        self.assertLess(
            elapsed,
            1.0,
            msg=f"_strip_within_header took {elapsed:.3f}s on *//* repetition payload",
        )

    def test_added_and_removed_files_across_all_modes(self) -> None:
        """Ensure files added in v2 or removed in v2 never raise exceptions in any CLI mode."""
        # 1. Single-file pair mode: file added in v2 (missing in v1, and /dev/null in v1)
        for old_arg in (str(V1_DIR / "NewHeatRecovery.mo"), os.devnull):
            add_proc = run_cli(
                "--old",
                old_arg,
                "--new",
                str(V2_DIR / "NewHeatRecovery.mo"),
                "--json",
            )
            self.assertEqual(add_proc.returncode, 0, msg=add_proc.stderr)
            add_payload = json.loads(add_proc.stdout)
            self.assertEqual(add_payload["summary"]["documentation_only_count"], 0)
            self.assertEqual(add_payload["summary"]["non_documentation_count"], 1)
            item = add_payload["other_changed_files"][0]
            self.assertEqual(item["status"], "A")
            self.assertFalse(item["documentation_only"])

        # 2. Single-file pair mode: file removed in v2 (missing in v2, and /dev/null in v2)
        for new_arg in (str(V2_DIR / "DeprecatedPump.mo"), os.devnull):
            del_proc = run_cli(
                "--old",
                str(V1_DIR / "DeprecatedPump.mo"),
                "--new",
                new_arg,
                "--json",
            )
            self.assertEqual(del_proc.returncode, 0, msg=del_proc.stderr)
            del_payload = json.loads(del_proc.stdout)
            self.assertEqual(del_payload["summary"]["documentation_only_count"], 0)
            self.assertEqual(del_payload["summary"]["non_documentation_count"], 1)
            item = del_payload["other_changed_files"][0]
            self.assertEqual(item["status"], "D")
            self.assertFalse(item["documentation_only"])

        # 3. Git branch mode + unstaged working-tree deletion & addition
        with tempfile.TemporaryDirectory(prefix="doc_filter_add_del_test_") as tmp:
            repo = build_temp_git_repo(Path(tmp))

            # Verify branch diff handles committed addition (NewHeatRecovery.mo)
            # and committed deletion (DeprecatedPump.mo)
            br_proc = run_cli(
                "--repo",
                str(repo),
                "--base",
                "main",
                "--target",
                "doc-and-code-updates",
                "--merge-base",
                "--json",
            )
            self.assertEqual(br_proc.returncode, 0, msg=br_proc.stderr)
            br_other = {
                i["path"]: i for i in json.loads(br_proc.stdout)["other_changed_files"]
            }
            self.assertEqual(br_other["NewHeatRecovery.mo"]["status"], "A")
            self.assertFalse(br_other["NewHeatRecovery.mo"]["documentation_only"])
            self.assertEqual(br_other["DeprecatedPump.mo"]["status"], "D")
            self.assertFalse(br_other["DeprecatedPump.mo"]["documentation_only"])

            # Delete a tracked .mo file directly on disk (without git rm) and add an untracked .mo file
            (repo / "StandardComponentDocs.mo").unlink()
            (repo / "UnstagedNewModel.mo").write_text(
                'within Buildings.Examples.DocFilterDemo;\nmodel UnstagedNewModel "Added"\nend UnstagedNewModel;\n',
                encoding="utf-8",
            )
            wt_proc = run_cli(
                "--repo",
                str(repo),
                "--base",
                "HEAD",
                "--include-untracked",
                "--json",
            )
            self.assertEqual(wt_proc.returncode, 0, msg=wt_proc.stderr)
            wt_payload = json.loads(wt_proc.stdout)
            self.assertEqual(wt_payload["summary"]["documentation_only_count"], 0)
            wt_other = {i["path"]: i for i in wt_payload["other_changed_files"]}
            self.assertEqual(wt_other["StandardComponentDocs.mo"]["status"], "D")
            self.assertFalse(wt_other["StandardComponentDocs.mo"]["documentation_only"])
            self.assertEqual(wt_other["UnstagedNewModel.mo"]["status"], "A")
            self.assertFalse(wt_other["UnstagedNewModel.mo"]["documentation_only"])


def main() -> int:
    global STRICT_OMC_PARITY
    parser = argparse.ArgumentParser(
        description="Run demonstrations and verification tests for filter_doc_changes.py."
    )
    parser.add_argument(
        "--no-demo",
        action="store_true",
        help="Skip human-readable demo output and run unittest assertions only.",
    )
    parser.add_argument(
        "--strict-omc-parity",
        action="store_true",
        help="Fail if Tier 3 (--parser omc) diverges from Tier 1 (--parser python) on edge cases.",
    )
    args, unittest_args = parser.parse_known_args()
    STRICT_OMC_PARITY = args.strict_omc_parity

    if not args.no_demo:
        run_demo()

    print("=" * 78)
    print("RUNNING AUTOMATED VERIFICATION SUITE")
    print("=" * 78)
    suite = unittest.defaultTestLoader.loadTestsFromModule(sys.modules[__name__])
    runner = unittest.TextTestRunner(verbosity=2)
    result = runner.run(suite)
    return 0 if result.wasSuccessful() else 1


if __name__ == "__main__":
    sys.exit(main())
