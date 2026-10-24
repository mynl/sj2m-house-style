# Plan: new-writing-project, a script to start a note and reinstall the house kit

Status: drafted 2026-10-24 from Steve's outline, with his rulings of the same day: notes only; the date stamp ships as all three of its pieces; aggregate and the usual numerical packages are in the default dependencies; the starter document names both house formats; the script makes an initial commit. Later the same day: the kit stays a copy in each project, not a link (the reasons are under "Why the kit is copied"); the script gains `-Update`, which reinstalls the kit in the current folder; and with no arguments it prints a short help. One decision is open, under Versioning. Not yet reviewed.

## Goal

One command, `new-writing-project <folder>`, sets up a standalone note under `D:\Projects` exactly as the house rules describe: the folder, the kit, a starter document with the date stamp, the Python environment on the dev drive, `style.py`, a `.gitignore` carrying the data firewall, a `CLAUDE.md` stub, and a git repository with its first commit. A second form, `new-writing-project -Update`, reinstalls the kit in the current folder of any project or note that already has it. `-DryRun` shows every step of either form and changes nothing, and the bare command prints a short help. The script is chatty: it says what it derived, what it is doing, and what to do next.

## Why the kit is copied

Steve asked (2026-10-24) why each project holds a copy of the kit rather than a symbolic link to `D:\Projects\house-style\_extensions\house`, which would update itself. The copy stays, for reasons already behind the original kit design (`dev/done/plan-house-style.md`: "each update is a deliberate act in each project rather than an automatic one"):

1. A link points at the house-style working tree, not a release, so every render anywhere would take the kit as it stands that minute, half-finished edits included. A finished paper or a published book would change on re-render (1.18.0 moved `GT` column widths; 1.20.0 changed every web page's face), and one kit bug would break every project at once.
2. A frozen chunk keeps its old figures and tables while the rest of the page takes the new kit, so a document would mix two looks unnoticed. The copy pairs each update with a fresh render.
3. With copies, each project's history records when it took which kit, and `check-house.ps1` can say who is behind.
4. Git stores a link as its absolute target, which dangles in a clone elsewhere (and on Windows with `core.symlinks` off checks out as a text file). Documents render only on DOOB, so this one is mostly theoretical.

`-Update` is the answer to the real cost of copying, which is the manual `quarto add`: one short command, run deliberately, in the folder being updated.

## Current behavior

Every note is set up by hand, copying from a sibling. The copies drift:

- `aggregate\notes\albrecher` (set up 2026-10-24 morning) carried `name = "individual-pieces"` in its `pyproject.toml`, copied from `Hacks\individual-pieces`, and a four-line `.gitignore` with no Quarto build output and no data firewall. Steve fixed the name; the `.gitignore` was extended in albrecher commits `e3220af` and `0561bcf`.
- The first version of that `.gitignore` ignored `*.tex`, which also matches the kit's own `_extensions/house/house.tex`, `house-common.tex` and `house-beamer.tex`. In albrecher they were already tracked, so nothing broke; in a fresh repository the first `git add` would have skipped them, and the note would not build from a clone. Rendered output is therefore ignored only in the note's own folder (`/*.tex`).
- `aggregate\notes\case-study-xol-aad` links its `.venv` to the `individual-pieces` environment, shared with another folder.

## Facts the design rests on (checked 2026-10-24)

- **`uv sync` cannot build an environment through a link whose target does not exist.** With `.venv` linked to a missing directory, uv fails: "Cannot create a file when that file already exists (os error 183)". Building first with `UV_PROJECT_ENVIRONMENT` set to the target, then creating the link, works: a later `uv sync` and `uv run` go through the link and leave it a link. Tested in a scratch directory with uv 0.12.7 and CPython 3.14.7.
- **Environment names for notes are the folder name.** Every `.venv` link under `notes\` and `aggregate\notes\` points to `V:\uv\venvs\<folder>` (`cao-wang`, `picks`, `tails-and-mixing`, `HIG-Q3-2008-Call`, ...), except albrecher's `aggregate-albrecher` and the shared `individual-pieces`. Projects outside the note containers carry a prefix (`aggregate-monograph`, `pmir-monograph`, `hacks-eltq`); they are out of scope here.
- **Symbolic links need no elevation on DOOB**: Developer Mode is on (`AllowDevelopmentWithoutDevLicense` is 1).
- **`_stamp.yml` works only with its partners.** It holds a resting `date-format`. A note lists it under `metadata-files` and sets `date: now`, and the note's `render.ps1` replaces the file for the length of a render with one that adds the aggregate version and commit, then restores it. Quarto formats the date before pandoc runs, so the format must arrive through a metadata file (albrecher's `render.ps1` records the test). A standalone note fails to render if a listed metadata file is missing, so `_stamp.yml` always exists.
- **`style.py` needs packages.** `house.py` imports pandas and IPython when it loads, `GT` needs greater_tables, `figures()` matplotlib, and Quarto needs jupyter to run a Python cell. aggregate 1.6.0 or later lets `figures()` fit aggregate's own plots to the page.
- **Quarto treats a folder under a `_quarto.yml` as part of that project**, so a note created inside a book or site would be swallowed by it. `check-house.ps1` uses the same rule to tell a note from a project.
- Python 3.14.7 is installed through uv. `git config init.defaultBranch` is unset, so `git init` makes `master`, as in albrecher.
- `$PROFILE` is `C:\Users\steve\Documents\PowerShell\Microsoft.PowerShell_profile.ps1`, a plain file (not a link), which already defines one-line wrapper functions such as `function g2 { uv run --project V:\dev\GREAT2 g @args }`.

## The change

One step, **[new-writing-project]**: the templates, the script, the profile line and the documentation, in one commit.

### Usage

```
new-writing-project                                                   short help
new-writing-project <Path> [-Python 3.14] [-VenvName <name>] [-DryRun]   create a note
new-writing-project -Update [-DryRun]                                  reinstall the kit here
```

Two parameter sets, `Create` (the default) and `Update`, so PowerShell itself rejects a `Path` given with `-Update`. `Path` is optional in `Create`: a mandatory parameter would make PowerShell prompt for it, where the bare command should print the help.

- `Path` (first position): the note's folder, relative to the current directory or absolute. Its last component is the note's name.
- `-Python`: the Python version, default `3.14`. Written to `.python-version` (uv's pin) and as the floor `requires-python = ">=3.14"`. Named `-Python` rather than `-Version`, which would read as the script's own version.
- `-VenvName`: the environment's folder name under the environment root, default the note's name.
- `-Update`: reinstall the kit in the current folder. See "The update form".
- `-DryRun`: run the checks, print every step with what it would do and every derived value, and change nothing. PowerShell parameters take one dash, so `--dry-run` would arrive as a stray positional string.

The script carries comment-based help (`.SYNOPSIS`, `.DESCRIPTION`, `.PARAMETER`, `.EXAMPLE`), as `check-house.ps1` and `render-gallery.ps1` do, so `Get-Help <script> -Full` gives the long form.

### The short help

With no arguments the script prints this and exits 0, creating nothing. The last line gives the script's own path, from `$PSCommandPath`, because `Get-Help` on the profile function finds no help.

```
new-writing-project: start a standalone note in the projects tree, or reinstall its house kit.

  new-writing-project <folder> [-Python 3.14] [-VenvName <name>] [-DryRun]
      Create <folder> as a note: house kit, starter document with the date stamp,
      environment on the dev drive linked as .venv, style.py, .gitignore, CLAUDE.md,
      and a git repository with its first commit.

  new-writing-project -Update [-DryRun]
      Reinstall the house kit in the current folder, which must already have one.

  -DryRun shows every step and changes nothing.
  Full help: Get-Help D:\Projects\house-style\tools\new-writing-project.ps1 -Full
```

### Derived, never hard-coded

- The kit: the parent of the script's own directory (`$PSScriptRoot`), as `render-gallery.ps1` does.
- The tree: the parent of the kit, as `check-house.ps1` does.
- The environment root: the parent of the kit's own `.venv` link target, as `check-house.ps1` does; an error names the problem if that link is missing.
- The templates: `$PSScriptRoot\templates\new-writing-project\`.

The only hard-coded paths are in the profile line (machine configuration) and in the starter document's `bibliography:`, which the tree rules allow in front matter.

### The create form

1. **Checks**, all before anything is created: `quarto`, `uv` and `git` are on `PATH`; the name matches `^[A-Za-z0-9][A-Za-z0-9._-]*$`; the folder does not exist and its parent does (a typo guard; the script does not create parents); the folder lies under the tree; no `_quarto.yml` sits in the parent or any ancestor up to the tree; the environment directory does not exist; symbolic links are allowed (Developer Mode on, or an elevated shell).
2. **Folder**: create it.
3. **Kit**: `quarto add <kit> --no-prompt --quiet` in the folder, and report the installed version from `_extensions\house\_extension.yml`.
4. **Files**: copy each template to the folder, replacing `{{name}}`, `{{python}}`, `{{venv}}` (the environment's full path), `{{kit}}` (the kit's path) and `{{date}}` (today, ISO). Written as UTF-8 without a byte order mark.
5. **Environment**: with `UV_PROJECT_ENVIRONMENT` set to the environment directory, `uv sync`, which resolves, writes `uv.lock` and builds the environment; then restore `UV_PROJECT_ENVIRONMENT` to whatever it was (it may be set in Steve's session) and link `.venv` to the environment.
6. **Smoke test**: `uv run python -c "import style, aggregate; print(aggregate.__version__)"` in the folder, which proves the link, the kit's import path and the packages, and reports the aggregate version.
7. **Git**: `git init`, `git add .`, and one commit, subject `create <name> from the house scaffold, kit <version>`, with no trailer (the commit is Steve's). Then a guard: no file under `_extensions\house\` other than `__pycache__` may be ignored (`git ls-files --others --ignored --exclude-standard _extensions/house`), so the kit is whole in the repository. No remote, so no push.
8. **Summary**: the folder, the document, the environment and its Python, the kit and aggregate versions, and the next steps.

Every step prints a numbered line saying what it does, in the form below. A failing step stops the script with what was done so far and the two commands that undo it (remove the folder, remove the environment directory). There is no automatic rollback.

```
new-writing-project notes\tail-dependence
  house kit    1.20.0 at D:\Projects\house-style
  note         D:\Projects\notes\tail-dependence
  document     tail-dependence.qmd
  environment  V:\uv\venvs\tail-dependence, Python 3.14
[1/8] checks: quarto 1.10.18, uv 0.12.7, git 2.x; folder is new; not inside a Quarto project; environment name free; links allowed
[2/8] creating D:\Projects\notes\tail-dependence
...
Done. Next:
  cd D:\Projects\notes\tail-dependence
  set the title in tail-dependence.qmd
  .\render.ps1 tail-dependence.qmd
  uv add <package> for anything more
```

### The update form

`new-writing-project -Update` works in the current folder, the root of any project or note, whatever made it.

1. **Check**: `quarto` is on `PATH`, and `_extensions\house\_extension.yml` exists in the current folder. Otherwise it stops with exit 1: "No house kit in <folder>: -Update reinstalls an existing kit. Run it in the folder that holds _extensions\house\, or create a note with new-writing-project <folder>." The check is on `_extensions\house\`, not only `_extensions\`: a folder holding some other extension but not the kit would be a first install, which is not what `-Update` is for.
2. **Report**: the installed version and the kit's, as "house kit 1.19.0 here, 1.20.0 at D:\Projects\house-style". When they match it says so and reinstalls anyway, since a reinstall of the same version is harmless and repairs a damaged copy.
3. **Reinstall**: `quarto add <kit> --no-prompt --quiet`, then report the version now installed.
4. **Next steps**, printed, not done: render fresh, because the freeze cache keys on a document's source and not on the kit; then commit `_extensions\house\` (suggested subject `update the house kit to 1.20.0`). The script does not render and does not commit: the update stays a deliberate act, checked by eye before it is recorded.

`-DryRun` runs the check and the report and prints the `quarto add` it would run.

### Templates

In `tools\templates\new-writing-project\`. Three are stored under other names, because their real names would act on the house-style repository itself: a `.gitignore` there would apply its rules to the templates directory, a `CLAUDE.md` would load into any Claude session reading files there, and a `pyproject.toml` would look like a project to uv and other Python tools.

| Template | Becomes |
|---|---|
| `note.qmd` | `<name>.qmd` |
| `style.py` | `style.py` |
| `_stamp.yml` | `_stamp.yml` |
| `render.ps1` | `render.ps1` |
| `pyproject.template.toml` | `pyproject.toml` |
| `python-version` | `.python-version` |
| `gitignore` | `.gitignore` |
| `CLAUDE.template.md` | `CLAUDE.md` |

`note.qmd`:

````
---
title: "{{name}}"
author: Stephen J. Mildenhall
date: now
metadata-files:
  - _stamp.yml
bibliography: D:/Projects/Biblio/uber-library.bib
format:
  house-pdf: default
  house-html: default
---

```{python}
#| label: setup
#| echo: false
import numpy as np
import pandas as pd
from aggregate import build
from style import GT, figures, show
figures()
```

## Introduction
````

`style.py`: the gallery note's module (`gallery\note\style.py`), with the docstring's first line reading "Style for this note: the house kit, with nothing local yet." and the rest unchanged.

`_stamp.yml`: albrecher's file verbatim (the comment and `date-format: "YYYY-MM-DD HH:mm"`).

`render.ps1`: albrecher's script (`D:\Projects\aggregate\notes\albrecher\render.ps1`), with the usage line naming `{{name}}.qmd` in place of `albrecher2022.qmd`, and otherwise unchanged.

`pyproject.template.toml`:

```toml
# Dependencies only: this note is a document, not a Python package. The
# environment lives at {{venv}}, linked here as .venv, and `uv sync` rebuilds
# it. uv requires a version field, and this one means nothing.
[project]
name = "{{name}}"
version = "0.0.0"
requires-python = ">={{python}}"
dependencies = [
    "aggregate>=1.6.0",
    "greater_tables>=8.1.0",
    "jupyter",
    "matplotlib",
    "numpy",
    "pandas",
    "scipy",
]

[tool.uv]
package = false
```

The floors are the kit's own needs (greater_tables 8.1.0, aggregate 1.6.0); `uv.lock` holds the actual versions and is committed.

`python-version`: one line, `{{python}}`.

`gitignore`: albrecher's `.gitignore` as committed in `0561bcf`, with `{{venv}}` in the first comment: `.venv` and `__pycache__/`; Quarto build output (`.quarto/`, `_output/`, `_book/`, `_site/`, `_freeze/`, `*_files/`, `*.quarto_ipynb`); rendered output in the note's own folder only (`/*.html`, `/*.pdf`, `/*.tex`) and `*.log`; `tmp/`; and the data firewall (`*.csv` with `!fixtures/*.csv`, `*.parquet`, `*.feather`, `*.db`, `*.sqlite`, `*.sqlite3`, `.env`, `*.local.yaml`).

`CLAUDE.template.md`:

```markdown
# {{name}}

A standalone note, started {{date}} by `{{kit}}\tools\new-writing-project.ps1`.

- **Environment.** `.venv` is a link to `{{venv}}`; `uv sync` rebuilds it.
- **Render** with `.\render.ps1 {{name}}.qmd`, which stamps the date line with the aggregate
  version and commit.

## Deltas from house rules

None.
```

### Profile

Add beside the `g2` line in `$PROFILE`:

```powershell
function new-writing-project { & D:\Projects\house-style\tools\new-writing-project.ps1 @args }
```

The script runs its work inside `Push-Location`/`Pop-Location` with `try`/`finally`, so the caller's directory is unchanged whatever happens.

### Documentation

- `README.md`: a short section, "Starting a new note", after "Using it in a project": the command, `-DryRun`, what it creates, and that it refuses a folder inside a Quarto project. "Using it in a project" gains one sentence: `new-writing-project -Update`, run in the project's root, does the same as the `quarto add` line and reports the versions.
- `D:\Projects\CLAUDE.md`, The house style section: one bullet saying a new note starts with `new-writing-project <folder>`, which sets up everything the tree rules require; and the "Install and update with `quarto add`" bullet gains that `new-writing-project -Update` in the project's root does the same. That directory is not under git, so the edit is a plain file edit.

### Versioning (decision for Steve)

The kit's version lives in `_extensions\house\_extension.yml`, and `check-house.ps1` flags every project whose installed kit is older. This change touches nothing in the extension, so a bump would mark every project "behind" for a tool it does not use. `check-house.ps1` itself landed with no bump and no CHANGELOG entry.

Recommendation: no bump. Record the script in `CHANGELOG.md` under a `## [Unreleased]` heading, `### Added`, which the next kit bump absorbs into its own entry. The alternative is a 1.21.0 bump with an empty kit change, which costs a `quarto add` in every project to quiet `check-house`.

## Files

- `tools\new-writing-project.ps1` (new)
- `tools\templates\new-writing-project\` (new, eight files)
- `README.md`, `CHANGELOG.md`
- `C:\Users\steve\Documents\PowerShell\Microsoft.PowerShell_profile.ps1` (outside this repository)
- `D:\Projects\CLAUDE.md` (outside this repository, not under git)

## Not in scope

- **Articles, books and decks.** Notes only, by Steve's ruling. A `-Kind` parameter can add them later, with the gallery projects as the natural templates.
- **Sharing an existing environment**, as `case-study-xol-aad` shares `individual-pieces`. The script refuses an environment name that exists.
- **A GitHub remote.** The script makes a local repository; adding a remote is Steve's call per note.
- **Rendering the starter document** as part of the script. It needs a kernel start and a tectonic run; the summary names the command instead.
- **Retrofitting existing notes.** The script creates notes and reinstalls the kit; it does not add an environment, a stamp or a `.gitignore` to a note that lacks them.
- **Linking the kit instead of copying it.** Ruled out; see "Why the kit is copied".
- **Updating many projects at once**, for example an `-Update` switch on `check-house.ps1` running `quarto add` in every project that is behind. `-Update` here works on one folder, the current one, by Steve's ruling.
- **Rendering or committing after `-Update`.** Printed as next steps, left to Steve.

## Acceptance

The test note is `D:\Projects\notes\zz-scaffold-test`, in the real container so that `check-house.ps1` (which prunes `tmp\`) can see it. It and `V:\uv\venvs\zz-scaffold-test` are deleted at the end.

- `new-writing-project` with no arguments prints the short help above, exits 0, and creates nothing; it does not prompt for a path.
- `new-writing-project D:\Projects\notes\zz-scaffold-test -DryRun` prints every step and the derived values, exits 0, and leaves neither the folder nor the environment behind.
- The refusals, each under `-DryRun` and each exiting non-zero with a message naming the problem: an existing folder (`D:\Projects\notes\zz-scaffold-test` after the real run); a folder inside a Quarto project (`D:\Projects\aggregate\reproductions\zz`); a missing parent (`D:\Projects\notes\no-such\zz`); a folder outside the tree (a scratch directory on `C:`); an environment name already taken (`-VenvName house-style`); a name with a space.
- The real run exits 0, and the folder holds the eight files plus `_extensions\house\`, `uv.lock` and `.venv`, which is a link to `V:\uv\venvs\zz-scaffold-test`.
- `git log --oneline` shows one commit with the subject above. `git ls-files _extensions/house` lists every kit file, the three `.tex` files included. `git ls-files -ci --exclude-standard` is empty. `git status --short` is empty.
- `.\render.ps1 zz-scaffold-test.qmd` renders both formats, exit 0, and the PDF's date line carries the aggregate version.
- `tools\check-house.ps1` lists `notes\zz-scaffold-test` as a current note and reports no stray `.venv` for it.
- `-Update`, in the test note:
  - `new-writing-project -Update -DryRun` reports both versions and the `quarto add` it would run, and changes nothing (`git status --short` empty).
  - With the test note's `_extensions\house\_extension.yml` edited to `version: 1.0.0`, `new-writing-project -Update` reports "1.0.0 here, <kit version> at ...", reinstalls, reports the kit's version installed, and prints the render and commit reminders. Afterwards `git status --short` is empty: the reinstall restored the committed copy exactly.
  - Run again at the same version, it says the versions match, reinstalls, and exits 0.
- `-Update` refusals, each exiting non-zero: in `D:\Projects\notes` (no `_extensions\house\`), with the message above; and `new-writing-project zz -Update`, which PowerShell rejects because the parameter sets do not mix.
- A new PowerShell session finds `new-writing-project` through the profile, with and without arguments.
- Cleanup: the test folder and its environment are removed, and `check-house.ps1` no longer lists the note.

## Execution log

**2026-10-24, review.** The facts above held on the day: uv 0.12.7, Quarto 1.10.18, CPython 3.14.7, Developer Mode on, `init.defaultBranch` unset, `UV_PROJECT_ENVIRONMENT` unset at every scope, no `_quarto.yml` and no git repository at `D:\Projects`, `notes` or `aggregate\notes`, and no existing command named `new-writing-project`.

**Rulings at review (Steve, 2026-10-24).** Versioning: no bump; the script is recorded under `## [Unreleased]` in `CHANGELOG.md` for the next kit bump to absorb, and the commit subject carries no version, as `check-house.ps1`'s did. Four additions, each accepted:

- **[uv-environment]** `UV_PROJECT_ENVIRONMENT` stays cleared through the smoke test and is restored only at the end, in `finally`. Restored before step 6, a value set in the session would send `uv run` to that environment, past the `.venv` link the test is meant to prove.
- **[update-in-kit]** `-Update` refuses to run in the kit's own folder, where `quarto add` would copy the kit onto itself.
- **[inside-git]** The create form refuses a folder whose parent lies inside a git repository, where `git init` would nest one repository in another. This also keeps notes out of the kit's own repository.
- **[help-without-folder]** The create form with no folder (`-DryRun` or `-Python` alone) prints the short help, as the bare command does.

A slip in the review: `PMIR\Python`, offered as an example of a git repository without a `_quarto.yml`, is not under git. The [inside-git] refusal was shown instead on `aggregate\reproductions\zz` and `house-style\zz`.

**Divergences during execution.**

- **[input-checks]** Two refusals beyond the plan's list: `-Python` must look like a version (`3.14`, `3.14.7`), and `-VenvName` must match the same pattern as the name. Both are cheap, and an unchecked value would fail only at `uv sync`, after the folder and the kit exist. Every failing check is listed at once, not only the first.
- **[kit-guard-order]** The guard that no kit file is ignored runs between `git add` and `git commit`, not after the commit, so a partial kit never lands in a commit. It returns the same answer either way.
- **[crlf-warnings]** `git add` runs as `git -c core.safecrlf=false add .`. Under the global `core.autocrlf`, the first real run printed 21 lines of "LF will be replaced by CRLF", one per file. The setting silences the warnings; what git stores is unchanged.
- **[uv-quiet]** `uv sync --quiet`, so uv's list of about a hundred installed packages does not bury the numbered steps; step 5 prints the environment's Python version instead.
- **[pyproject-comment]** The comment in `pyproject.template.toml` is re-wrapped one clause to a line: with the environment path substituted, the plan's wrapping gave a 98-character line.
- **[parameter-set-message]** `new-writing-project zz -Update` is rejected by PowerShell, as the plan requires, but with "A positional parameter cannot be found that accepts argument 'zz'" rather than a message about parameter sets: once `-Update` selects its set, `zz` has no position to bind to.

**Acceptance, 2026-10-24.** Every item passed.

- Bare command: the short help, exit 0, no prompt, nothing created. `-DryRun` with no folder: the same help.
- `D:\Projects\notes\zz-scaffold-test -DryRun`: the derived values and steps 1 to 8, exit 0, neither the folder nor the environment left behind.
- Refusals under `-DryRun`, each exit 1 with the problem named: inside a Quarto project (`aggregate\reproductions\zz`, which also reported the git repository there); missing parent (`notes\no-such\zz`); outside the tree (the session scratchpad on `C:`); environment taken (`-VenvName house-style`); a name with a space; inside a git repository (`house-style\zz`); `-Python latest`. The existing folder refusal was implied by the second run, made only after the first note was deleted, and not run separately.
- Real run: exit 0 in about a minute; aggregate 1.11.0 resolved, Python 3.14.7. The folder held the eight files, `_extensions\house\`, `uv.lock` and `.venv`, a link to `V:\uv\venvs\zz-scaffold-test`. One commit, `create zz-scaffold-test from the house scaffold, kit 1.20.0`, on `master`; `git ls-files _extensions/house` listed all 12 kit files, the three `.tex` files included; `git ls-files -ci --exclude-standard` and `git status --short` empty.
- `.\render.ps1 zz-scaffold-test.qmd`: both formats, exit 0; the PDF's date line read "2026-10-24 15:42 aggregate 1.11.0"; `_stamp.yml` restored and `git status --short` empty afterwards.
- `check-house.ps1`: `notes\zz-scaffold-test  note  1.20.0  current`, no stray `.venv`.
- `-Update -DryRun`: both versions and the `quarto add`, nothing changed. With `_extension.yml` edited to 1.0.0: "house kit 1.0.0 here, 1.20.0 at D:\Projects\house-style", reinstalled, "installed 1.20.0", the render and commit reminders, and `git status --short` empty. Again at 1.20.0: "the versions match", reinstalled, exit 0.
- `-Update` refusals, exit 1: in `D:\Projects\notes` with the plan's message; in `D:\Projects\house-style`, the kit itself ([update-in-kit]); and `zz -Update`, rejected by PowerShell ([parameter-set-message]).
- A new `pwsh` session found `new-writing-project` through the profile: bare help, `-DryRun`, a second real create (which confirmed [crlf-warnings] and [pyproject-comment]), and `-Update -DryRun` in the note, all exit 0.
- Cleanup: the `.venv` link removed on its own, then the folder and `V:\uv\venvs\zz-scaffold-test`; `check-house.ps1` no longer lists the note.

**Outside the repository.** The profile line was added beside `g2` in `$PROFILE`, and the two edits were made to `D:\Projects\CLAUDE.md` (not under git).
