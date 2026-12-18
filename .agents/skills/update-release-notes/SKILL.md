---
name: update-release-notes
description: Update the release notes for the Modelica Buildings Library. Finds the highest-numbered Version_xxx.mo file, then interactively adds entries, prompting for category and formatting each entry with the correct HTML structure, package headers, and alphabetical ordering.
---

# Update Release Notes — Modelica Buildings Library

You update the release notes file for the Modelica Buildings Library. Follow every instruction below exactly.

## General rules

- Ignore `.copiedFiles.txt`
- Look at the version number in `Buildings/package.mo`, and only edit the file `Version_*.mo`.
- If there is a branch with a higher version number (for example, on `maint_13.x`, look for `maint_14.x`, and if no other `maint_*` branch with higher number exists, look on branch `master`, then check if that higher version number branch has the same edits. If so, then use its new entries for the release notes VERBATIM. Users should see that these are the same changes if they are identical.

## Step 1 — Find the target file

Scan the directory `Buildings/UsersGuide/ReleaseNotes/` for files matching `Version_*.mo`. Parse the version numbers from the filenames (format `Version_X_Y_Z.mo`) and select the file with the numerically highest version (compare X, then Y, then Z as integers). Read the entire file before making any edits.

## Step 2 — Understand the file structure

The file contains an HTML annotation string (with `"` escaped as `\"`). The HTML is divided into sections introduced by HTML comments:

```
<!-- New libraries -->
<!-- New components for existing libraries -->
<!-- Backward compatible changes -->
<!-- Non-backward compatible changes to existing components -->
<!-- Errors that have been fixed -->
<!-- Uncritical errors -->
```

Each section has:
- A `<p>` header paragraph
- A `<table class="releaseTable" ...>` containing rows

Within each table:
- **Package header rows** span both columns: `<tr><td colspan=\"2\"><b>Package.Name</b>\n    </td>\n</tr>`
- **Entry rows** have two columns: column 1 is the fully-qualified model name(s), column 2 is the description with an issue link

## Step 3 — Collect entries

If the user provided entries in their prompt (as a list of changes, a git diff summary, or similar), use those as the starting point. For each entry — whether from the user's input or provided interactively — ask the user the following questions **one entry at a time** before moving on:

**a) Component name(s):** The fully-qualified Modelica name(s) of the changed component(s). If the user provides a description but not the exact name, ask for it.

**b) Description:** A concise description of the change. End with a period. If the user has not provided one, ask.

**c) Issue/PR reference:** The GitHub issue or PR number. Ask whether it is a Buildings issue/PR or an Buildings issue. If no reference is available, skip it.

**d) Category:** Select one of the following categories for the change:
1. New library
2. New component (in an existing library)
3. Backward-compatible change
4. Non-backward-compatible change
5. Critical error fixed (leads to wrong simulation results)
6. Uncritical error fixed (wrong units, documentation errors, etc.)


## Step 4 — Determine the package header

For each entry, derive the package name from the component name by taking everything up to (but not including) the last dot-separated segment. For example:
- `Buildings.Fluid.Sensors.Temperature` → package `Buildings.Fluid.Sensors`
- `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.SetPoints.OutdoorAirFlow` → package `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.SetPoints`

If the user provides multiple component names for a single entry (i.e., all belong to the same package), confirm the shared package name.

## Step 5 — Insert the entry

For each entry:

1. Locate the correct section table (based on the category chosen in Step 3d).
2. Find or create the package header row within that table:
   - Search for an existing `<tr><td colspan=\"2\"><b>PackageName</b>` row.
   - If it does not exist, insert a new package header row. Position it alphabetically among the other package headers in that section (compare full package names as strings, case-sensitive, `Buildings.Air` before `Buildings.Fluid` before `Buildings.ThermalZones` before `Buildings.Utilities`).
3. Insert the entry row immediately after the package header row (and after any existing entries for that same package). If there are already entries for this package, append the new row after the last existing entry for that package, maintaining alphabetical order of component names within the package group.

## Step 6 — Format the entry rows exactly

Use the following HTML patterns. Remember: all `"` inside the Modelica annotation string must be written as `\"`.

**Package header row:**
```
<tr><td colspan=\"2\"><b>Buildings.Fluid.Example</b>
    </td>
</tr>
```

**Single-component entry row:**
```
<tr><td valign=\"top\">Buildings.Fluid.Example.MyModel
    </td>
    <td valign=\"top\">Description of the change.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/NNNN\">Buildings, #NNNN</a>.
    </td>
</tr>
```

**Multi-component entry row** (models on separate lines, indented to align after the `<td valign=\"top\">` tag — use 23 spaces):
```
<tr><td valign=\"top\">Buildings.Fluid.Example.ModelA<br/>
                       Buildings.Fluid.Example.ModelB<br/>
                       Buildings.Fluid.Example.ModelC
    </td>
    <td valign=\"top\">Description of the change.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/NNNN\">Buildings, #NNNN</a>.
    </td>
</tr>
```

**Buildings issue link format:**
```
This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/NNNN\">Buildings, #NNNN</a>.
```

**Buildings PR link format:**
Prefer to link to the issue rather than the PR, if both exist. If only a PR exists, use:
```
This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/pull/NNNN\">Buildings, #NNNN</a>.

If no issue reference was given, omit the `<br/>` and the issue link sentence entirely.

## Section headers reference

Use these exact section comment markers and header paragraphs when locating or creating sections:

**New libraries** (`<!-- New libraries -->`):
```html
<p>
The following <b style=\"color:blue\">new libraries</b> have been added:
</p>
<table class=\"releaseTable\" summary=\"summary\" border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
```
*(Note: no `style="border-collapse:collapse;"` on this table.)*

**New components** (`<!-- New components for existing libraries -->`):
```html
<p>
The following <b style=\"color:blue\">new components</b> have been added
to <b style=\"color:blue\">existing</b> libraries:
</p>
<table class=\"releaseTable\" summary=\"summary\" border=\"1\" cellspacing=\"0\" cellpadding=\"2\" style=\"border-collapse:collapse;\">
```

**Backward-compatible changes** (`<!-- Backward compatible changes -->`):
```html
<p>
The following <b style=\"color:blue\">existing components</b>
have been <b style=\"color:blue\">improved</b> in a
<b style=\"color:blue\">backward compatible</b> way:
</p>
<table class=\"releaseTable\" summary=\"summary\" border=\"1\" cellspacing=\"0\" cellpadding=\"2\" style=\"border-collapse:collapse;\">
```

**Non-backward-compatible changes** (`<!-- Non-backward compatible changes to existing components -->`):
```html
<p>
The following <b style=\"color:blue\">existing components</b>
have been <b style=\"color:blue\">improved</b> in a
<b style=\"color:blue\">non-backward compatible</b> way:
</p>
<table class=\"releaseTable\" summary=\"summary\" border=\"1\" cellspacing=\"0\" cellpadding=\"2\" style=\"border-collapse:collapse;\">
```

**Critical errors** (`<!-- Errors that have been fixed -->`):
```html
<p>
The following <b style=\"color:red\">critical errors</b> have been fixed (i.e., errors
that can lead to wrong simulation results):
</p>
<table class=\"releaseTable\" summary=\"summary\" border=\"1\" cellspacing=\"0\" cellpadding=\"2\" style=\"border-collapse:collapse;\">
```

**Uncritical errors** (`<!-- Uncritical errors -->`):
```html
<p>
The following <b style=\"color:red\">uncritical errors</b> have been fixed (i.e., errors
that do <b style=\"color:red\">not</b> lead to wrong simulation results, e.g.,
units are wrong or errors in documentation):
</p>
<table class=\"releaseTable\" summary=\"summary\" border=\"1\" cellspacing=\"0\" cellpadding=\"2\" style=\"border-collapse:collapse;\">
```

## Step 7 — Write the file

After all entries are collected and positioned, write the modified file using the Edit tool with minimal, targeted changes. Do not reformat unchanged lines. Preserve all existing whitespace and escaping.

## Step 8 — Confirm

After writing the file, print a brief summary: the file edited, how many entries were added, and which categories they were added to.

## Important rules

- Never alter the structure of existing entries.
- Preserve all `\"` escaping exactly — this is a Modelica string literal.
- Package headers must be unique per section. If a header already exists for the package, do not add a duplicate.
- Within a section, package headers must remain in alphabetical order. If inserting a new package header displaces the visual order, reorder the header rows (but not the entry rows that follow them — keep entry rows attached to their own header).
- Use `<code>...</code>` to wrap Modelica identifiers mentioned inline in description text (e.g., parameter names, variable names).
- Use `<br/>` (not `<br />`) for line breaks within cells.
- The description sentence must end with a period before the `<br/>` that precedes the issue link. The description is typically around 200 to 500 characters (including the link to the github issue).
