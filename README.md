# house-style

One house style for every Quarto document under `D:\Projects`: papers, books, slide decks and notes.
It is a Quarto extension, `house`, which each project installs into its own `_extensions\` directory
and commits, so a project still builds from a clone with nothing outside its repository.

## Installing from GitHub

Most of this file is written for the author's own machine, so it cites `D:\Projects` paths and a
shared environment drive. The extension itself depends on neither, and a reader outside that tree
needs only this section to get a document rendering.

**Prerequisites.** Quarto 1.10 or later. PDF and slides also need tectonic on `PATH`; the fonts
come from tectonic's bundle, which it downloads on the first render, so no font is installed by
hand. A web page needs neither tectonic nor Python.

**Install.** In the project's root, or for a standalone document with no `_quarto.yml` in the
document's own directory, run the line below. It copies `_extensions/house/` into the project;
commit that directory. Running the line again updates it, and a fresh render should follow, since
Quarto's freeze cache does not notice a changed extension.

```
quarto add mynl/house-style
```

**Use.** Name the house formats in `_quarto.yml` or in the document's front matter, in place of
`html`, `pdf` and `beamer`. To render one format, write `quarto render --to house-pdf`; a bare
`--to pdf` selects Quarto's base format and skips the extension.

```yaml
format:
  house-html: default
  house-pdf: default
  # house-beamer: default    for a slide deck
```

**Python, only for documents that run it.** The environment needs `pandas`, `matplotlib`,
`jupyter` and `greater_tables>=8.1.0`. `aggregate>=1.6.0` is optional, and is used only for DecL
programs and for figures that package draws. Copy `gallery/note/style.py` beside the document; it
puts the installed extension on `sys.path` and re-exports the kit. A setup cell is then:

```python
from style import GT, figure, figures
figures()                    # the house matplotlib style
# configure(target='slide')  in a deck, before figures()
```

`GT(df)` sets a data frame as a house table in every format, and `fig, ax = figure()` opens a
figure at the house size. "What the house sets" below describes each piece.

**Examples.** `gallery/` holds four small working projects, an article, a two-format book, a deck
and a standalone note, and each is a pattern to copy. Install the extension into one with
`quarto add` before rendering it, because the installed copies are not committed there.

**What to skip.** The scripts in `tools/`, and the sections "Starting a new note", "Checking the
tree", "Regenerating decl.xml" and "Updating", assume the author's directory layout and are not
needed to use the style. A bibliography is the project's own: set `bibliography:` as usual, and
the house citation style applies by itself. `house.csl` is licensed CC BY-SA 3.0, as its Springer
source is.

## What the house sets

The extension contributes three formats, `house-pdf`, `house-html` and `house-beamer`. Each setting
below is a default, and a project or document can override any of them. A fourth, `house-latex`,
writes the LaTeX a `house-pdf` render compiles without compiling it, for chasing a LaTeX error in a
book, which cannot keep its `.tex`; add it through a profile, as the books' `-Latex` switch does.

- **Page.** A4, 11pt, 2.5cm margins, one sided: a text block 16.0cm (455pt) wide. Articles use
  `scrartcl`, the default; a book sets `documentclass: scrreprt` in its `_quarto.yml`. Figures and
  tables stay where they are written.
- **Fonts.** STIX Two Text and STIX Two Math for text and mathematics, on the page and on a slide;
  headings and titles in Lato Semibold; DejaVu Sans Mono for code, scaled to the lowercase height.
  Every PDF face comes from tectonic's bundle, so a render does not depend on the fonts installed
  on the machine. `\mathsf{P}` takes the math font's sans P. On the web page, text is STIX Two Text
  and headings, the title, navigation and the table of contents are Lato, both loaded from Google
  Fonts when the page is viewed. Headings there are Lato Bold, because Google serves no Lato
  Semibold. Code keeps the theme's monospace face and mathematics MathJax's own.
- **Citations.** `house.csl`, author-date in the Springer form the Journal of Risk and Uncertainty
  uses. The kit owns it outright, so a render needs no network, and house changes to the citation
  style are made there. A project overrides it with its own `csl:`. In PDF and on slides a
  citation links to its entry in the references; in PDF it takes the blue of internal links.
- **Code.** `house.theme` colors every language in the aggregate Loss Lab palette. In PDF, code and
  printed output are set at `\codesize` (`\footnotesize` in documents) and long lines break.
- **DecL.** A ```` ```decl ```` fence is colored as the aggregate Loss Lab colors it, by `decl.xml`.
  From Python, `show(program)` displays a program string, or a built object's canonical program, as
  the same fence.
- **Tables.** `GT` is `greater_tables.GT` with the house style. It publishes HTML, LaTeX and plain
  text, and Quarto takes the right one for each format. The width budget is the text width, set by
  `configure(target=...)`, and column widths are measured in STIX Two, which needs greater_tables
  8.1.0 or later. Integer-valued floats print as integers, and error columns print in
  scientific notation. `receipt` formats a mixed-type audit record. Frames that `qd` prints stay as
  text. Pipe tables get bold headers in PDF.
- **Figures.** `figures()` applies `house.mplstyle`, with figure text in STIXGeneral and stix
  math, in documents and on slides alike; DejaVu Sans is the alternative. Both ship inside
  matplotlib. Every figure is drawn at the size it is printed, so its type prints at the size
  the style names: labels and titles 9pt, ticks and legend 8pt. A single figure is half the text
  width, 3.0 × 2.2 inches in documents, the format's default. `figure('three-quarter')` gives one
  that needs more room, and `figure('full', cols=3)` a row of panels; `figsize()` gives the same
  sizes as a tuple. Size a figure in code: under Jupyter a cell's `fig-width` only scales the
  finished image, and the type shrinks with it. A figure `aggregate` draws, such as `a.plot()`,
  follows the page: with aggregate 1.6.0 or later, `figures()` fits it to the text width and the
  house type. End such a call with `;`, since the method returns its figure and Jupyter would
  otherwise show it twice.
- **HTML.** `house-html` carries the code, DecL, table and figure treatment, and wraps long code
  lines. The Bootstrap theme stays with the project, and the text and heading faces come from the
  kit's `house.css`, over any theme. A project's own `css` loads after it, so the project's rules
  win.
- **Slides.** `house-beamer` uses the 28:17 canvas, metropolis themes, orchid colors and the house
  red, with small square bullets. The faces are the documents': serif text and mathematics, with
  the title, frame titles, section pages and block titles in Lato. Code is 6pt, and its shaded
  box spans the text width, as a block does. The deck macros (full-bleed images, red callouts, QR
  cards) come with it. Two columns span exactly the width of one, so what their widths leave over
  is the gap between them: write 48% and 48% for a 4% gap, since 50% and 50% touch. A deck's setup
  calls `configure(target='slide')`, which sets the table budget to the frame width.

## Python

`house.py` ships inside the extension. A project keeps a thin local module (`bookstyle.py`,
`paperstyle.py`, or `style.py` in a note) that puts the installed extension on `sys.path`, derived
from its own location, and imports the kit; the gallery's `style.py` is the pattern. A project whose
chapters sit in subdirectories derives the root from `QUARTO_PROJECT_ROOT`, which Quarto sets for the
kernel.

## Regenerating decl.xml

`decl.xml` is generated, never edited. Its words come from the installed `aggregate`
(`aggregate.decl_words`), the same list aLL reads: distortion names are atoms, and every other DecL
word is a keyword. When aggregate gains a DecL word, upgrade it here, regenerate, check, and bump the
kit:

```powershell
uv lock --upgrade-package aggregate --refresh; uv sync   # pull the newest aggregate from PyPI
uv run python tools\gen_decl_xml.py                      # rewrite _extensions\house\decl.xml
uv run python tools\check_decl_xml.py                    # confirm it matches; exits 1 if not
```

## Updating

To update the kit for changes in installed packages, run the three steps above to
regenerate the decl.xml. Then

1. Bump version: in _extensions\house\_extension.yml, which is the only place the version is kept.
2. Add a CHANGELOG entry listing the words added and removed.
3. Commit and push.
4. Refresh documents that use it with `quarto add D:\Projects\house-style` in each project folder.

## Using it in a project

Install or update the kit from the project's root directory, or, for a standalone note with no
`_quarto.yml`, from the note's own directory, since Quarto looks for a standalone document's
extensions there and nowhere else:

```powershell
quarto add D:\Projects\house-style
```

Then name the house formats in `_quarto.yml` or the front matter:

```yaml
format:
  house-pdf: default
  house-html: default
```

To render one format, name the house one: `quarto render --to house-pdf`. A bare `--to pdf`
selects Quarto's base format, so the house block, and with it the kit, is skipped and the PDF
renders through whatever LaTeX is on `PATH`.

Commit the installed `_extensions\house\` with the project. Updating is the same command, run
deliberately in each project: a kit change reaches a project only when that project takes it.
`new-writing-project -Update`, run in the same folder, does the same as the `quarto add` line and
prints the installed and the kit's versions. **After an update, render fresh.** The freeze cache
keys on a document's source, not on the extension, so frozen output keeps the old look until it is
discarded.

### Overriding

A setting in a project's `_quarto.yml`, in a profile, or in a document's front matter beats the
house. A journal's demands go in a submission profile, `_quarto-submission.yml`, rendered with
`quarto render --profile submission`.

## Starting a new note

`tools\new-writing-project.ps1`, called as `new-writing-project` through a one-line function in the
PowerShell profile, sets up a standalone note as the tree rules describe:

```powershell
new-writing-project notes\tail-dependence
```

It creates the folder, installs the kit, and writes a starter document, `tail-dependence.qmd`, with
the date stamp (`_stamp.yml` and `render.ps1`), `style.py`, `pyproject.toml` with `.python-version`,
a `.gitignore` carrying the data firewall, and a `CLAUDE.md` stub. It builds the environment in the
shared environment root, `V:\uv\venvs\tail-dependence`, links it as `.venv`, imports `style` and
`aggregate` through the link as a smoke test, and makes the first commit in a new git repository.
`-Python` sets the version (default 3.14) and `-VenvName` the environment's name (default the
folder's). It makes notes only; an article, a book or a deck is still set up by hand.

Every check runs before anything is created. The script refuses a folder that exists, whose parent
does not, that lies outside the tree, or inside a Quarto project or a git repository, and an
environment name already taken. `-DryRun` runs the checks and prints every step, changing nothing.
With no arguments the script prints a short help; `Get-Help tools\new-writing-project.ps1 -Full`
shows the long one.

## The gallery

`gallery\` holds four sample projects: an article, a two-format book, a slide deck, and a standalone
note. They are the kit's acceptance test. `tools\render-gallery.ps1` installs the working kit into
each with `quarto add` and renders it; the installed copies and the output are gitignored.

## Checking the tree

`tools\check-house.ps1` is read only. It lists every Quarto project and standalone note in the tree,
with its installed house version against the kit's, and flags any `.venv` that is not a link into
the shared environment root. It also reports any live reference to a retired preamble
(`prefob*.tex`, `agg-beamer.tex`, `beamer-style.tex`) or a leftover `\PY` macro block. It does not
enter `Websites\`, `KOG-blog\`, `sell-sheet\`, `art-manufacturing\`, `Hacks\` or `DOOB-setup\`, and
it exits 1 while anything is outstanding.

## Prerequisites

Quarto 1.10 or later, tectonic, uv, and PowerShell 7. `uv sync` builds the Python environment the
gallery and the tools run in.

## Versions

The version is single-sourced in `_extensions\house\_extension.yml`. Each change to the look bumps
the minor version, and `CHANGELOG.md` records what changed.
