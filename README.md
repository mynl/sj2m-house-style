# SJ2M house style

One house style for Quarto documents: papers, books, slide decks and notes, so that all of them
read as the work of one house. It is a Quarto extension, `house`, which each project installs into
its own `_extensions` directory and commits, so a project still builds from a clone with nothing
outside its repository.

The kit was made for Stephen Mildenhall's own writing, and it is published for anyone who wants the
same look or a base for a house style of their own. The first section is enough to get a document
rendering. The rest describes what the kit sets and how it is maintained.

## Quick start

**Prerequisites.** Quarto 1.10 or later. PDF and slides also need tectonic on `PATH`. The fonts
come from tectonic's bundle, which it downloads on the first render, so no font is installed by
hand. A web page needs neither tectonic nor Python.

**Install.** Clone this repository anywhere, then add the kit to a project from the clone. Run
`quarto add` in the project's root directory, or, for a standalone document with no `_quarto.yml`,
in the document's own directory, since Quarto looks for a standalone document's extensions there
and nowhere else.

```
git clone https://github.com/mynl/sj2m-house-style
cd <your project>
quarto add <path to the clone>
```

The command copies the kit to `_extensions/house/` in the project. Commit that directory with the
project.

**Use.** Name the house formats in `_quarto.yml` or in the document's front matter, in place of
`html`, `pdf` and `beamer`. To render one format, name the house one: `quarto render --to
house-pdf`. A bare `--to pdf` selects Quarto's base format, so the house block, and with it the
kit, is skipped and the PDF renders through whatever LaTeX is on `PATH`.

```yaml
format:
  house-html: default
  house-pdf: default
  # house-beamer: default    for a slide deck
```

**Python, only for documents that run it.** The environment needs `pandas`, `matplotlib`,
`jupyter` and `greater_tables>=8.1.0`. `aggregate>=1.6.0` is optional, and is used only for DecL
programs and for the figures that package draws. Copy `gallery/note/style.py` beside the document;
it puts the installed extension on `sys.path` and re-exports the kit, so a document imports from
`style` and never from the extension directly.

The four cells below, from a `.qmd` document, set a table with greater_tables and draw two
figures. They build three compound Poisson books with `aggregate`; `GT` and `figure` work the same
on any data frame and any matplotlib plot.

````markdown
```{python}
#| label: setup
import pandas as pd
from aggregate import build
from style import GT, figure, figures

figures()                    # the house figure style, once per document
# configure(target='slide')  in a deck, before figures()

books = {claims: build(f'agg Book{claims} {claims} claims sev lognorm 10 cv 2 poisson')
         for claims in (10, 100, 1000)}
```

```{python}
#| label: tbl-moments
#| tbl-cap: "Computed moments of three books"
GT(pd.DataFrame({claims: {'mean': a.est_m, 'cv': a.est_cv, 'skew': a.est_skew}
                 for claims, a in books.items()}).T.rename_axis('claims'))
```

```{python}
#| label: fig-library
#| fig-cap: "The book with 100 expected claims, drawn by aggregate"
books[100].plot();
```

```{python}
#| label: fig-distribution
#| fig-cap: "Distribution function of the same book"
a = books[100]
fig, ax = figure()           # half the text width; figure('full', cols=3) for a row
ax.plot(a.xs, a.agg_density.cumsum())
ax.set(xlabel='loss', ylabel='probability');
```
````

`GT(df)` publishes the table as HTML, LaTeX and plain text, and Quarto takes the one each format
wants. `figure()` opens a figure at the house size, and a figure the library draws, such as
`a.plot()`, is fitted to the text width because `figures()` was called. The `;` ending a plotting
line keeps Jupyter from showing the returned object.

**Update.** Pull the clone and run the same `quarto add` line again in each project. An update is
a deliberate act in each project: a kit change reaches a project only when that project takes it.
**After an update, render fresh.** The freeze cache keys on a document's source, not on the
extension, so frozen output keeps the old look until it is discarded.

### Installing straight from GitHub

Quarto can also fetch the kit without a clone, and two things then differ. Quarto looks for a
branch called `main` unless one is named, and this repository's branch is `master`, so the branch
is part of the command. Quarto also files an extension fetched from GitHub under its owner, so the
kit lands in `_extensions/mynl/house/`, and the path in `style.py` needs `mynl` added to match.
The format names are unchanged.

```
quarto add mynl/sj2m-house-style@master
```

## What the house sets

The extension contributes three formats, `house-pdf`, `house-html` and `house-beamer`. Each setting
below is a default, and a project or document can override any of them. A fourth, `house-latex`,
writes the LaTeX a `house-pdf` render compiles without compiling it, for chasing a LaTeX error in a
book, which cannot keep its `.tex`; add it through a profile.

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
  citation links to its entry in the references; in PDF it takes the blue of internal links. The
  bibliography is the project's own, set with `bibliography:` as usual.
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

## Overriding

A setting in a project's `_quarto.yml`, in a profile, or in a document's front matter beats the
house. A journal's demands (12pt, double spacing, its own CSL file) go in a submission profile,
`_quarto-submission.yml`, rendered with `quarto render --profile submission`; the gallery article
has one.

Two traps are worth knowing. Font option lists such as `mainfontoptions` merge with the kit's
rather than replace them, so an override names every key the kit names. Under `house-beamer` a
top-level `header-includes` never reaches the LaTeX, so extra preamble goes in `include-in-header`
inside the format block.

## The gallery

`gallery/` holds four sample projects: an article, a two-format book, a slide deck, and a standalone
note. They are the kit's acceptance test, and each is a pattern to copy. `tools/render-gallery.ps1`
installs the working kit into each with `quarto add` and renders it; the installed copies and the
output are gitignored.

The note renders anywhere once the kit is installed in it. The article, the book and the deck use
`aggregate`, and they cite two references from the author's bibliography by an absolute path that
exists only on the author's machine. To render one elsewhere, point `bibliography:` in its
`_quarto.yml` at a file of your own; the two citations then print unresolved.

## Maintaining the kit

This section is for someone changing the kit, or keeping a fork of it. The scripts in `tools/` are
PowerShell 7 and derive every path from their own location. They assume the layout the author
uses: the kit's checkout sits in a directory, called the tree below, that also holds the writing
projects, and every project's `.venv` is a symbolic link into one shared environment root, found
from the kit's own `.venv` link.

### Regenerating decl.xml

`decl.xml` is generated, never edited. Its words come from the installed `aggregate`
(`aggregate.decl_words`), the same list the aggregate Loss Lab uses: distortion names are atoms,
and every other DecL word is a keyword. When aggregate gains a DecL word, upgrade it here,
regenerate and check:

```powershell
uv lock --upgrade-package aggregate --refresh; uv sync   # pull the newest aggregate from PyPI
uv run python tools\gen_decl_xml.py                      # rewrite _extensions\house\decl.xml
uv run python tools\check_decl_xml.py                    # confirm it matches; exits 1 if not
```

### Releasing a change

The version is single-sourced in `_extensions/house/_extension.yml`, and every installed copy
carries it. Each change to the look bumps the minor version, and `CHANGELOG.md` records what
changed.

1. Bump the version in `_extensions/house/_extension.yml`.
2. Add a CHANGELOG entry; after a `decl.xml` update, list the words added and removed.
3. Commit and push.
4. Refresh each document that uses the kit with `quarto add <path to the kit>` in its project
   folder, and render it fresh.

### Starting a new note

`tools/new-writing-project.ps1` sets up a standalone note in the tree. The author calls it as
`new-writing-project`, through a one-line function in the PowerShell profile:

```powershell
new-writing-project notes\tail-dependence
```

It creates the folder, installs the kit, and writes a starter document, `tail-dependence.qmd`, with
the date stamp (`_stamp.yml` and `render.ps1`), `style.py`, `pyproject.toml` with `.python-version`,
a `.gitignore` that keeps data files out of the repository, and a `CLAUDE.md` stub. It builds the
environment in the shared environment root, links it as `.venv`, imports `style` and `aggregate`
through the link as a smoke test, and makes the first commit in a new git repository. `-Python`
sets the version (default 3.14) and `-VenvName` the environment's name (default the folder's).
`-Update`, run in an existing project, reinstalls the kit and prints the installed and the kit's
versions. The script makes notes only; an article, a book or a deck is still set up by hand.

Every check runs before anything is created. The script refuses a folder that exists, whose parent
does not, that lies outside the tree, or inside a Quarto project or a git repository, and an
environment name already taken. `-DryRun` runs the checks and prints every step, changing nothing.
With no arguments the script prints a short help; `Get-Help tools\new-writing-project.ps1 -Full`
shows the long one.

The starter files come from `tools/templates/new-writing-project/` and are written for the author:
the starter document cites the author's bibliography by absolute path. Edit the templates before
using the script elsewhere.

### Checking the tree

`tools/check-house.ps1` is read only. It lists every Quarto project and standalone note in the tree,
with its installed house version against the kit's, and flags any `.venv` that is not a link into
the shared environment root. It also reports any live reference to a preamble the kit replaced
(`prefob*.tex`, `agg-beamer.tex`, `beamer-style.tex`) or a leftover `\PY` macro block. It skips a
fixed list of the author's directories that the house does not govern, set in `$outOfScope` near
the top of the script, and it exits 1 while anything is outstanding.

### Prerequisites

Quarto 1.10 or later, tectonic, uv, and PowerShell 7. `uv sync` builds the Python environment the
gallery and the tools run in.

## License

MIT, in `LICENSE`, with one exception: `_extensions/house/house.csl` is licensed CC BY-SA 3.0, as
the Springer citation style it is taken from is. The credit that license requires is in the file.
