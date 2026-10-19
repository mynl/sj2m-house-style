# Plan: one house style for every Quarto document

Status: approved and executing (2026-10-18). Stopped at [house-review] until Steve's "go" on
2026-10-19; [rules] and the migrations then ran, the education decks back at 28:17, except
`presentations`, PMIR's execution and three notes, which wait on Steve (execution log, "Execution
resumed"). Originally: final 2026-10-15,
awaiting approval. Revised the same day with Steve's rulings
on the notes directories, relayed from the archivum session (rulings 14 to 16), which approval of
this plan confirms. Revised 2026-10-18 with rulings 17 to 19: a review pause after the kit, and two
housekeeping fixes run first. The survey was rechecked that day and nothing in it had moved.

## Goal

Every document under `D:\Projects` that Quarto renders should look like every other one, apart from
what its target requires: an article, a book, a slide deck, or a web page. The same fonts, page,
code treatment, DecL coloring, tables, figures and citation style apply throughout. A reader moving
from a paper to a book to a deck should see one house.

The means is a single Quarto extension, `house`, kept in its own repository at
`D:\Projects\house-style` and installed into each project with `quarto add`. Each project commits
its installed copy, so it still builds from a clone. The extension's version number, together with
a check script, keeps the copies in step. A project can still override any house setting where it
must.

## Rulings (Steve, 2026-10-15 and 2026-10-18)

1. **Paper: A4.**
2. **Body: 11pt.** Twelve point and double spacing, where a journal demands them, live in a
   per-paper submission profile and are not part of the house look.
3. **Formats.** PDF is the primary reading format. The two monographs and the notes headed for the
   blog render both PDF and HTML; the papers render PDF only. Turning HTML on or off for a project
   is a one-line change to its `_quarto.yml`.
4. **greater_tables.** Install it editable from `V:\dev\greatest-tables` by hand now, never
   committed. Once 7.x is on PyPI, every project requires the published release.
5. **DecL follows aggregate Loss Lab (aLL) exactly**, in its palette and in how words are classed.
   Distribution names such as `lognorm` and `poisson` are keywords in bold steelblue, as aLL shows
   them.
6. **Fonts.** They must look good, work on any machine, and not be Latin Modern, the TeX default.
   Claude was asked to recommend; the choice is under "Fonts".
7. **Scope: every Quarto document in the tree, including `education` and the existing notes.**
8. **Out of scope, and not touched in any way:** everything under `D:\Projects\Websites\`,
   `KOG-blog`, and `sell-sheet`.
9. **All PDFs agree.** In HTML the house sets only the code, DecL, table and figure treatment. Body
   fonts and the Bootstrap theme stay with each project, so that a note headed for the blog does not
   drift away from the blog.
10. **No irreversible steps.** Tables that `qd` prints as text stay as text. Nothing is deleted from
    a directory that is not under git.
11. **Environments.** A project that gets its own environment gets it as a `.venv` symbolic link to
    `V:\uv\venvs\<project>`, per `D:\Projects\CLAUDE.md`. **No environment directory ever sits on
    D:.**
12. **The house citation style ships in the extension**, and any project can override it.
13. **`PMIR` has two parts, `Python` and `monograph`.** `PMIR\monograph` becomes a git repository
    before it is migrated. `PMIR\Python` is not touched.
14. **`D:\Projects\notes` and `D:\Projects\aggregate\notes` are containers, not projects.** Each
    subdirectory is a separate project: one note, with its own scope, files and environment. The
    rule "Every project builds from a clone" covers each note, as far as a note can satisfy it. The
    instruction files only imply this today, so [rules] states it.
15. **`notes\HIG-Q3-2008-Call` moves to the current protocol.** Its `CLAUDE.md` still warns that the
    directory says Q2, which is no longer true, and its `.venv` links to
    `V:\uv\venvs\HIG-Q2-2008-Call`, the old name. Steve renamed its Claude project folder under
    `~\.claude\projects` to the Q3 name by 2026-10-18.
16. **`notes\insurable-risk-portfolios` is in scope.** Another agent worked on it without knowing
    the house rules. It has no `CLAUDE.md`, is not under git, and carries its own `prefob.tex` copy.
    That agent was shut down by 2026-10-18, so the note migrates in its turn with no wait.
17. **One pause, after the kit.** Execution stops at [house-review], once the kit and its gallery
    are built. No project is migrated, and no instruction file is edited, until Steve has looked at
    the gallery and said go. The figure faces are chosen there.
18. **`aggregate\recitations\.venv` is fixed first**, ahead of the kit, rather than at
    [migrate-books].
19. **`education` drops "Laboratory".** Every use that names the front end becomes "aggregate Loss
    Lab" or aLL, as `D:\Projects\aggregate\CLAUDE.md` requires. This is a naming fix, not part of
    the house look, and it is its own commit.

## Where it lives, and why it is an extension

The kit lives at `D:\Projects\house-style`, not under `D:\Projects\aggregate`, because it governs
every writing project in the tree. The second-largest Quarto book here, `PMIR\monograph`, has
nothing to do with the `aggregate` family. The pointer to the kit belongs in
`D:\Projects\CLAUDE.md`.

The kit cannot be a directory of shared files that each project references by path. The rule "Every
project builds from a clone", adopted 2026-10-15 in `D:\Projects\aggregate\CLAUDE.md`, forbids a
build from reading anything outside its repository. A Quarto extension is copied into the project's
`_extensions\` directory and committed with it, which is what that rule needs. The copies can drift.
The defense is the version every copy carries in `_extension.yml`, and `check-house.ps1`, which
reports any copy that is behind.

### What the spike verified

These were tested on 2026-10-15 in scratch projects with Quarto 1.10.18 and tectonic 0.17.0. Nothing
was written into any real project.

- **Custom formats work in books and articles.** An extension contributing `house-pdf` and
  `house-html` rendered a two-chapter book in both formats and a standalone article. Its
  `include-in-header` file loaded, and so did a `highlight-style` theme, a `syntax-definitions` file
  and a `csl` file placed under the extension's `common` key.
- **The extension must name a KOMA class.** A standalone article with no `documentclass` falls back
  to `article`, and the house preamble's `\addtokomafont` then fails as an undefined control
  sequence. The extension therefore sets `scrartcl` by default.
- **Overrides work.** A document that set `papersize: letter`, `fontsize: 12pt` and its own `csl`
  got exactly those, while one that set nothing got A4 and the house style. Project and profile
  settings take precedence over the extension in the same way.
- **`quarto add <local directory>` installs the extension** into `_extensions\house\`. Running it
  again updates the copy.
- **A standalone `.qmd`** with no `_quarto.yml` finds `_extensions\` only in its own directory, not
  in a parent directory (`inputExtensionDirs` in `quarto.js`). Each note directory therefore needs
  its own copy.
- **The fonts come from tectonic's bundle, with no system font.** STIX Two Text (four faces), STIX
  Two Math, Fira Sans, Fira Math and DejaVu Sans Mono were all embedded, as `pdffonts` confirmed.
- **DecL is colored natively in PDF and HTML.** A ```` ```decl ```` fence was colored by a `decl.xml`
  syntax file together with a theme in the aLL palette. The syntax file was the one already
  generated for the blog. A Python cell running `display(Markdown("```decl\n...\n```"))` got exactly
  the same coloring. Displaying a program therefore needs neither Pygments nor `\PY` macros.
- **One bundle carrying both HTML and LaTeX resolves correctly for each format.** In a single
  two-format render, an object that published `text/html`, `text/latex` and `text/plain` came out
  as LaTeX in the PDF and as HTML in the web page. This matches `displayDataMimeType` in
  `quarto.js`. The stale `QUARTO_FIG_FORMAT` problem described in `D:\Projects\CLAUDE.md` therefore
  disappears for tables once GT publishes all three. The module docstring of
  `greater_tables/render/notebook.py` says such a bundle renders nothing. That is wrong for current
  Quarto, and it should be corrected in greater_tables, outside this plan.

## Current state, surveyed 2026-10-15, rechecked 2026-10-18

| Project | Git | Target | Page | Preamble and style module | Tables | Code and DecL | Mono |
|---|---|---|---|---|---|---|---|
| `aggregate\reproductions` (1.20.0) | yes | book, PDF | scrreprt 11pt letter 1in | `prefob.tex` copy, `bookstyle.py` | GT, house rules 1–2 | Pygments `friendly` | Consolas |
| `aggregate\recitations` (1.6.2) | yes | book, PDF | same | identical copies | mostly `qd` text (106 calls) | same | Consolas |
| `aggregate\aas-2` | yes | article, PDF | scrartcl 11pt letter 1in | merged `prefob.tex`, `paperstyle.py` (rules 1–4, `receipt`) | GT 6.0 (worktree `.venv`) | same | Consolas |
| `aggregate\fourier`, `fft`, `manifesto` | yes | article, PDF + HTML | scrartcl 12pt, A4 by KOMA default | `notes\prefob.tex` by relative path | none yet | none yet | Latin Modern |
| `aggregate\monograph` | yes | book, PDF + HTML | scrbook 11pt A4 2.5cm | its own lineage | `qd` text (257), GT (9) | DecL inside Python strings | Consolas |
| `aggregate\education` | yes | report, PDF + HTML | scrreprt 11pt letter | none | none | plain fences | default |
| `aggregate\education\_slides` | yes | beamer | default theme | `beamer-style.tex` | none | none | default |
| `aggregate\presentations` | yes | beamer | metropolis, orchid, 11pt | `agg-beamer.tex`, `bold-table-headers.lua` | GT 7 dev | none | Consolas |
| `aggregate\notes\*` (12 directories) | 1 of 12 | standalone `.qmd`, mixed | KOMA default, mostly A4 | `..\prefob.tex`, an inline header, or nothing | GT with inline budgets of 46em and 39.6em | none | Latin Modern |
| `aggregate\secondary-uncertainty` | no | HTML note | | | | | |
| `PMIR\monograph` | **no** | book, PDF + HTML | scrreprt 12pt A4 twoside 1in, **lualatex** | `prefobnicate-new.tex`, `pmir-gt-format.yaml`, `pmir.format.qd` | GT | | |
| `notes\penn-tables` | yes | PDF + HTML | scrartcl 10pt 0.7in | inline header | GT | | |
| `notes\HIG-Q3-2008-Call` | no | HTML; the chart is drawn by `make-chart.py`, outside Quarto | | | | | |
| `notes\insurable-risk-portfolios` | no | PDF + LaTeX + HTML, `execute: enabled: false`; `pentagon_lab.py` writes `figures\` and `tables\` outside Quarto | scrreprt 10pt A4 22mm | own 217-line `prefob.tex`, `figure-formats.lua`, `article.css`, `render_article.py` | static, from `tables\` | `highlight-style: none` | default |

Some things are already common to every project. Every one renders through tectonic, except
`PMIR\monograph`. The body font is Latin Modern everywhere. No project sets `highlight-style`, so
Python gets Quarto's default `arrow`. `greater_tables` is split between two emitters: 7.0 dev, which
emits `tabular`, in the books, the decks and `tails-and-mixing`; and the 6.0 release, which emits a
tikz `matrix`, in the worktree `.venv` and in `education`. The worktree `.venv` is the environment
`aas-2`, `monograph` and the three papers run on.

Environments on D: are links to `V:\uv\venvs\` (education, presentations, reproductions,
`tails-and-mixing`, `HIG-Q3-2008-Call`), with one exception. **`aggregate\recitations\.venv` is a
real directory**: 168 KB, created 2026-10-15 at 13:21, prompt `aggregate-recitations`, ignored by
git. It holds an interpreter stub, the activation scripts and no packages. Recitations has no `.venv`
link and reaches `V:\uv\venvs\aggregate-recitations` only through `UV_PROJECT_ENVIRONMENT`, which
`render.ps1` sets, so any `uv` command run in the directory without the variable creates a fresh
environment on D:. That is almost certainly what happened. It is fixed first, in
[recitations-venv].

## The house

### Fonts

| Role | Documents | Slides | HTML |
|---|---|---|---|
| text | STIX Two Text | STIX Two Text | the project's theme |
| math | STIX Two Math | STIX Two Math | MathJax |
| headings | Lato Semibold (KOMA `disposition`, sans) | Lato Semibold (title, frame titles, section pages, block titles) | the project's theme |
| code | DejaVu Sans Mono, matched to the lowercase height | DejaVu Sans Mono, 6pt | the project's theme |
| figures | STIXGeneral, from matplotlib (see "Figures") | STIXGeneral | |

This table was revised at review round 3 (2026-10-19). Until 1.11.0, slides were Fira Sans and Fira
Math throughout and document headings were STIX Two bold; the paragraph below gives the original
reasoning for STIX Two and DejaVu Sans Mono, which stands.

STIX Two is designed for scientific publishing, with text and math drawn as a matched pair. It is
the successor to the STIX fonts that publishers such as Wiley set books in. Fira Sans is the face
the metropolis beamer theme was drawn for, and Fira Math matches it. DejaVu Sans Mono is already the
family standard: on `recitations` every glyph was present and the page count was unchanged. All
these faces are in tectonic's bundle, so none depends on the machine.

The Greek letters in text that forced `newunicodechar` maps in `aas-2` and `monograph` (κ, ϕ) are
present in both STIX Two Text and DejaVu Sans Mono. A map entry survives only if a render log shows
`Missing character` without it.

### Page

- Documents use A4 paper, an 11pt body and 2.5cm margins all round, one-sided. That gives a text
  block 16.0cm, or 455pt, wide.
- Articles use `scrartcl`, the extension's default. Books use `scrreprt`, because a one-sided report
  has no blank pages before chapters on screen; a book sets `documentclass: scrreprt` in its
  `_quarto.yml`.
- Figures and tables do not float away from the code that makes them. The house takes the
  placement setting the books already use in `reproductions\prefob.tex`.
- Any house setting can be overridden in a project's `_quarto.yml` or in a document's front matter.
  A journal's demands (12pt, double spacing, its CSL file) go in a submission profile,
  `_quarto-submission.yml`, rendered with `quarto render --profile submission`.

### Code

- Code is set at `\footnotesize` in documents, and through the existing `\codesize` dial in slides.
  Long lines break (`fvextra`, `breaklines`). This applies equally to source and to printed output,
  including `qd` tables.
- The `verbatim` redefinition is deferred with `\AtBeginDocument`, because Quarto's tcolorbox
  callouts undo it otherwise. Only the newer preambles do this today.
- One theme, `house.theme`, colors every language, so Python and DecL share aLL's palette. The
  colors come from `V:\dev\aggregate-api\web\src\styles\cm6.css` and `site.css`:

  | Token | DecL (as aLL classes it) | Python | Style |
  |---|---|---|---|
  | keyword | every word in aLL's pool except distortion names: `agg`, `sev`, `claims`, `xs`, `lognorm`, `poisson` | `def`, `import`, `for` | `#1f4e8a`, bold |
  | atom | distortion names: `wang`, `ph`, `tvar` | functions, builtins | `#6a3eaf` |
  | number | `10`, `1.5` | numbers | `#b87333` |
  | string | `'gamma'` | strings | `#2e7d32` |
  | comment | `# ...` | comments | `#8a8f99`, italic |
  | brackets, operators | | | `#555555` |
  | everything else | names | names | `#1a1a1a` |

- DecL is highlighted by `decl.xml`, a skylighting syntax definition, which `tools\gen_decl_xml.py`
  generates from `aggregate.decl_pygments.AggLexer`. The generator is copied from `KOG-blog\dev\`;
  the blog is not touched and keeps its own copy. It is then changed to class words as aLL does:
  distortion names (aLL's `distortions` group in `web\src\decl-keywords.json`) are atoms, and every
  other DecL word, distribution names included, is a keyword.
- Programs are displayed with `house.show(program)`, which emits a ```` ```decl ```` fence through
  `display(Markdown(...))`. This replaces the Pygments `\PY` macro block in every preamble.
  Documents that build DecL inside Python strings, as `aggregate\monograph` does, are left as they
  are; that is how those chapters present their programs, and changing it would be content work.

### Tables

- `house.GT` is `greater_tables.GT` with the house style, and it publishes all three types:
  `mimes=('text/html', 'text/latex', 'text/plain')`. Quarto picks the right one for each format, as
  the spike verified, so no document needs to pin or detect its target.
- The width budget is the text width: 41.4em for documents (455pt at 11pt), and the measured frame
  width for slides, each with a `tikz_scale` of 0.9. A project picks one with
  `house.configure(target=...)`. The inline budgets in the notes go.
- Mechanical rules 1 to 4 of `gt-house-style.md` are implemented once, in `house.py`, ported from
  `paperstyle.py` together with `receipt()`.
- **`qd` is unchanged.** Frames that `aggregate.qd` (or `pmir.format.qd`) prints as text stay as
  text. They pick up the house code font and size, and nothing else changes.
- Markdown pipe tables get bold headers through `bold-table-headers.lua`, copied from
  `presentations` into the extension as a filter.
- The preamble loads what the `tabular` emitter needs: `booktabs`, `array`, `tikz` and `xcolor`.
  greater_tables 7 defines the `\I` strut itself.

### Figures

Matching figure text to the body face is usual in mathematical and statistical work typeset in
LaTeX: pgfplots does it by default, and Tufte's books use their serif text face in every graphic.
Sans figure text is usual in commercial and journalistic graphics, where it reads better at small
sizes, and it is what the `aggregate` style uses now. Both are respectable. What looks wrong is
mixing the two inside one document.

- `house.mplstyle` is the print style. It starts from `aggregate`'s `data\aggregate.mplstyle`, which
  remains the screen style for the library and aLL, and replaces its machine-dependent fonts (Segoe
  UI first) with faces that ship inside matplotlib.
- **Recommended, to be confirmed by eye at [house-review]:** documents use STIXGeneral with stix
  mathtext, to match the STIX Two text; slides use DejaVu Sans, a sans to sit under Fira Sans. The
  gallery renders the same figure both ways on a document page and on a slide. Switching either
  target afterwards is one line in `house.py`.
- The style carries no `figure.figsize`. Size comes from `fig-width` and `fig-height` in each
  format: 6.3 × 3.9 inches in documents, set by the frame in slides.
- `house.figures()` applies the style. Each project's setup calls it in place of
  `aggregate.style.use()`.

### Citations

The house CSL file, `journal-of-risk-and-uncertainty.csl`, ships in the extension and is set under
`common`. A project or document overrides it with its own `csl:`, which the spike verified. The
build-from-clone rule as written has each project copy the CSL file beside its `references.bib`;
that copy is no longer needed, and only the `.bib` extract stays per project.

### HTML

`house-html` sets the highlight theme, `decl.xml`, the GT behavior and the figure style. It sets no
Bootstrap theme and no fonts, which stay with each project (ruling 9).

### Python

`house.py` ships inside the extension, so it travels with the project. Each project keeps a thin
local module (`bookstyle.py`, `paperstyle.py`, or `style.py` in a note). That module puts the
extension directory on `sys.path`, using a path derived from its own `__file__`, imports `house`,
and adds only what is genuinely local, such as the books' recording `build`. A project whose
chapters sit in subdirectories (`PMIR\monograph\posts\`) derives the root from
`QUARTO_PROJECT_ROOT`, which Quarto sets for the kernel. `house.py` imports `aggregate` lazily, so
a project that does not use the package does not need it.

## The repository

```
D:\Projects\house-style\
  README.md            what the house is; installing, updating and overriding it in a project
  CHANGELOG.md
  pyproject.toml       uv; aggregate, greater_tables, jupyter, matplotlib, pandas
  .venv                link to V:\uv\venvs\house-style
  _extensions\house\
    _extension.yml     the version; formats house-pdf, house-html, house-beamer; common keys
    house-common.tex   shared by documents and slides: code, tables, deferred verbatim
    house.tex          documents: KOMA headings, float placement
    house-beamer.tex   slides: the agg-beamer.tex look, minus what is now in house-common.tex
    house.theme        highlight theme, aLL palette
    decl.xml           generated; never edited by hand
    house.py           GT, show, receipt, figures, configure
    house.mplstyle
    bold-table-headers.lua
    journal-of-risk-and-uncertainty.csl
  tools\
    gen_decl_xml.py    writes _extensions\house\decl.xml from aggregate's AggLexer
    check-house.ps1    see [check]
  gallery\             four sample projects (article, book, deck, HTML note): the acceptance test
  tmp\                 gitignored; pre-migration archives of directories not under git
  dev\                 plans
```

The version is single-sourced in `_extension.yml`, which is what `quarto add` and Quarto read. It
starts at 1.0.0, and each step that changes the look bumps the minor version.

## Steps

**kit** steps are commits in `house-style`. **migrate** steps are commits in the project concerned:
with a version bump where the project is versioned, and as a checkpoint commit where it is not. The
two housekeeping steps are unversioned commits in `recitations` and `education`. Once the plan is
approved, steps run without further asking, except that execution stops once, at [house-review]
(ruling 17).

### Housekeeping, first

Two small fixes, folded in on 2026-10-18. Neither changes how anything looks.

- **[recitations-venv]** In `aggregate\recitations` (ruling 18):
  - Delete the stray `.venv` directory. It holds no packages and git ignores it, so nothing is lost.
  - Create the link in its place:
    `New-Item -ItemType SymbolicLink -Path .venv -Target V:\uv\venvs\aggregate-recitations`. The
    environment already exists there, and Developer Mode is on, so no elevated shell is needed.
  - The link is the actual fix. Once it exists, a bare `uv` command in the directory uses the right
    environment instead of creating a new one on D:. `render.ps1` still sets
    `UV_PROJECT_ENVIRONMENT` to the same place, so the render is unaffected.
  - In `recitations\CLAUDE.md`, the environment bullet says there is no `.venv` link; it now says
    there is one, beside the variable. In `dev\plan-build-from-clone.md`, the [deps] item that
    creates the link is marked done by this step, so that plan does not repeat it.
  - Acceptance: `dir /AL` lists `.venv` as a link to `V:\uv\venvs\aggregate-recitations`; with
    `UV_PROJECT_ENVIRONMENT` unset, `uv run --no-sync python -c "import os, sys;
    print(os.path.realpath(sys.prefix))"` prints that path.
  - One commit, of the two instruction and plan edits: `record the .venv link to the V: environment`.
- **[education-name]** In `aggregate\education` (ruling 19). Outside `dev\` and `proposal\`, there
  are 80 uses in 33 files (counted 2026-10-18):
  - "aggregate Loss Laboratory" (32 uses) becomes "aggregate Loss Lab".
  - "the Laboratory" and the other capitalized short forms (29) become aLL: "paste each into aLL
    and press Build", "aLL's grid controls".
  - Lowercase "laboratory" (19) names the front end in every instance found. The ten headings "The
    laboratory illustration" become "The aLL illustration", and their `sec-mN-all` anchors are left
    alone, so no cross-reference moves. The slide titled "The laboratory" in `_slides\cover.qmd`
    becomes "The aggregate Loss Lab". Prose uses become aLL.
  - The full name is used where a document first introduces the front end, and aLL after that.
  - `dev\` and `proposal\` are not touched, because they record decisions as they were made.
  - `AGENTS.md` says that the modules "as submitted" use the old wording. That note is rewritten to
    name the last commit carrying the old wording, so the submitted text stays one checkout away.
  - Acceptance: `rg "[Ll]aborator"` outside `dev\` and `proposal\` finds only that note; a render
    in both formats shows no new warnings.
  - One commit: `rename aggregate Loss Laboratory to aggregate Loss Lab throughout`.

### Building the kit

- **[kit]** `git init` the repository. Add the skeleton, `pyproject.toml`, the `.venv` link,
  README, CHANGELOG, `.gitignore` (including `tmp\`) and the gallery projects. The extension
  starts with the format keys only. 1.0.0.
- **[fonts-page]** Fonts, page, classes, headings, float placement, the citation style, and the
  submission profile pattern demonstrated in the gallery article. Remove the `newunicodechar` map
  except for characters a gallery render log reports missing. 1.1.0.
- **[code]** `house-common.tex`, with the deferred verbatim, footnote-size code and line breaking;
  and `house.theme`. 1.2.0.
- **[decl]** Copy `gen_decl_xml.py` from `KOG-blog\dev\` and change it to class words as aLL does
  (ruling 5). Generate `decl.xml` and add `house.show`. Acceptance: the gallery shows a fenced
  program and a `show()` program colored identically in PDF, HTML and beamer, matching the same
  program in aLL. 1.3.0.
- **[tables]** `house.py`: `GT`, `configure`, rules 1 to 4, `receipt`; and the lua filter.
  Acceptance: the gallery book, rendered in both formats with the jupyter daemon left on, shows a
  typeset `tabular` table in the PDF and an HTML table in the web page, and a `qd` frame as
  footnote-size text in both. 1.4.0.
- **[figures]** `house.mplstyle`, `house.figures`, and the figure sizes in the formats. The gallery
  shows the same figure in the serif and the sans variant, on a document page and on a slide, for
  the choice at [house-review]. Until then documents use serif and slides sans. 1.5.0.
- **[html]** `house-html`. 1.6.0.
- **[beamer]** `house-beamer` and `house-beamer.tex`, built from `presentations\agg-beamer.tex`
  with Fira fonts. The gallery deck has a title, a section, code, a DecL program, a GT table and a
  figure. 1.7.0.
- **[check]** `tools\check-house.ps1`, tooling only and without a bump. It lists every installed
  copy under `D:\Projects` with its version against the kit. It flags any `.venv` under
  `D:\Projects` that is not a symbolic link into `V:\uv\venvs\`. It reports any remaining
  `prefob*.tex` reference or `\PY` block. It never descends into `Websites\`, `KOG-blog\` or
  `sell-sheet\`.
- **[house-review] Execution stops here** (ruling 17). Claude reports, then waits. Steve looks at
  the gallery: the article and the book in PDF, the book's web page, and the deck; a DecL program
  beside the same program in aLL; and the serif and sans figure variants. Steve chooses the figure
  face for each target and names anything else to change. Changes are made in the kit, with a bump
  where they change the look. No project is migrated, and [rules] does not start, until Steve says
  go.
- **[rules]** Instruction files, each an unversioned commit where the file is under git:
  - `D:\Projects\CLAUDE.md`: a new section on the house extension: every Quarto project uses it,
    updates it with `quarto add D:\Projects\house-style`, and overrides it where needed. The
    "greater_tables under PDF" section is rewritten. Its tikz `matrix` text and 46em budget are out
    of date, and the three-type bundle replaces its rule about stale `QUARTO_FIG_FORMAT`.
  - `D:\Projects\aggregate\CLAUDE.md`: the font block under "Every project builds from a clone"
    becomes a pointer to the extension, and the CSL copy is dropped from the bibliography bullet.
  - `~\.claude\gt-house-style.md`: the mechanical rules now live in `house.py`, and rule 1
    describes the three-type bundle.
  - The notes containers (ruling 14):
    - In the tree table of `D:\Projects\CLAUDE.md`, the `notes/` row says it is a container whose
      subdirectories are separate notes, each with its own scope. The `aggregate/` row says the
      same of its `notes\`.
    - `D:\Projects\notes\CLAUDE.md`, after the introduction, says: each subdirectory is a separate
      project, one note with its own scope and files; work within one note, and do not move
      material between notes or treat the directory as one body of work unless asked. It also gains
      the two missing table rows. `HIG-Q3-2008-Call`: a note on The Hartford's Q3 2008 earnings
      call, with an HIG versus SPY price chart, likely headed for the blog on 2026-10-29.
      `insurable-risk-portfolios`: *When insurance works: keeping A²E² in balance*, a working
      article plus a Python lab for economically workable insurance portfolios (the insurance
      pentagon).
    - `D:\Projects\aggregate\CLAUDE.md` says that `notes\` is a container, not a project, and that
      each subdirectory is a separate note covered by "Every project builds from a clone". After
      [migrate-notes] the notes share nothing, so the sentence does not mention `prefob.tex`.

### Migrating the projects

Every migration does the same things:

- run `quarto add D:\Projects\house-style`;
- change `format: pdf` to `house-pdf`, and likewise for `html` and `beamer`, keeping only
  target-specific keys and any deliberate overrides;
- stop referencing the local preamble, the Pygments block, the font keys, `highlight-style` and any
  inline GT budget;
- reduce the local style module to the thin layer;
- switch `show` to the house version. `qd` calls are left alone.

**Inside a git repository**, files the project no longer references are deleted in the same commit,
which is reversible. **In a directory not under git** (11 of the 12 `aggregate\notes` directories,
`aggregate\secondary-uncertainty`, `notes\HIG-Q3-2008-Call` and `notes\insurable-risk-portfolios`),
the directory is first archived as a dated zip in `house-style\tmp\pre-migration\`, and nothing is
deleted. Files that are no longer
referenced, chief among them `aggregate\notes\prefob.tex`, are listed in the execution log for
Steve to remove by hand.

**Environments (YELL accepted).** A project that executes code needs `greater_tables` 7 and the
house's dependencies in an environment of its own, always as a `.venv` link to
`V:\uv\venvs\<project>` (ruling 11). It is set up the way the build-from-clone rule prescribes, so
that its later plan has nothing to undo: a `pyproject.toml` with dependencies from PyPI, and
`greater_tables` 7 installed editable by hand for now (ruling 4). The environments created here
are:

- `aas-2` and `aggregate\monograph`, which leave the worktree's `.venv`;
- one per note that executes Python and has none, since each note is its own project (ruling 14):
  `cao-wang`, `credit-impact-of-reinsurance`, `picks`, `ruin-probabilities` and `technical-notes`
  under `aggregate\notes`. `sparre-andersen` has a `pyproject.toml` but no link, and gets the link.
  `tails-and-mixing` already complies. A note renders with `uv run quarto render` from its own
  directory;
- `PMIR\monograph`.

The three papers get theirs when they first execute code. Each migration is accepted on the same
checks: `pdffonts` lists only the house faces; the render log has no `Missing character`;
`check-house.ps1` shows the current version and no stray environment; and a look at the first
chapter beside the gallery shows nothing different.

In order:

1. **[migrate-papers]** `fourier`, `fft`, `manifesto`: format only, since they have no code yet.
   PDF only, with a submission profile each (for NAAJ: 12pt, double spacing). Each project's
   `plan\plan.md` decision log records that its earlier decision on 12pt "across the family" now
   lives in that profile.
2. **[migrate-books]** `recitations`, then `reproductions`.
   - The `recitations\.venv` link is already in place, from [recitations-venv].
   - Coordinate with `recitations\dev\plan-build-from-clone.md`. If that plan has landed, delete
     its font block and its CSL copy. If it has not, its [font] step and its CSL copy are dropped
     from it.
   - `render.ps1` adds the installed house version to the environment fingerprint, so updating the
     extension forces a fresh render.
   - Recitations 1.7.0 and Reproductions 1.21.0, or the next free minor.
3. **[migrate-aas-2]** `paperstyle.py` shrinks to the thin layer, since `house.py` was ported from
   it.
4. **[migrate-monograph]** `aggregate\monograph`: `scrbook` becomes `scrreprt`. Its `qd` text
   tables and its DecL in Python strings stay as they are.
5. **[migrate-decks]** `presentations`, then `education\_slides`. `agg-beamer.tex` and
   `beamer-style.tex` are deleted, since both are under git.
6. **[migrate-education]** The report and the handouts. The naming fix has already landed, at
   [education-name].
7. **[migrate-pmir]** `PMIR\monograph`:
   - Extend the existing `.gitignore` to cover the built output and caches: `docs\`, which is the
     `output-dir`; `*_files\`; `.jupyter_cache\`; `.quarto\`; `.venv`; and the LaTeX byproducts,
     including the generated `Pricing-Multi-period-Insurance-Risk.tex`.
   - Check the staged list for data, then `git init` and commit the current state unchanged, so
     that everything after it is reversible.
   - Then migrate. lualatex becomes tectonic. The book's environment installs `pmir` editable from
     `..\Python\pmir_package`, which is read and never modified. Retire `prefobnicate-new.tex` and
     `pmir-gt-format.yaml` after checking what they carry. Per the tree rules, the local
     `uber-library.bib` and `style.csl` give way to the shared library and the house style. Chapters
     in `posts\` find `house.py` through `QUARTO_PROJECT_ROOT`.
   - If the book is ever published from `docs\` through GitHub Pages, that decision reverses the
     ignore rule for `docs\`, and Steve makes it.
8. **[migrate-notes]** Every directory under `aggregate\notes\`, `aggregate\secondary-uncertainty`,
   and under `notes\`: `penn-tables`, `HIG-Q3-2008-Call` and `insurable-risk-portfolios`. Each note
   is its own project and gets its own extension copy, because standalone files do not search
   parent directories. That also makes each note self-contained, since nothing it renders reaches
   into `..\prefob.tex` any more. That is the part of the clone rule a note can meet even before it
   has a repository.
   - `HIG-Q3-2008-Call` (ruling 15): rebuild its environment as `V:\uv\venvs\HIG-Q3-2008-Call` with
     `uv sync`, and point the link there. List the old `HIG-Q2-2008-Call` environment for Steve to
     remove. Rewrite its `CLAUDE.md` to drop the stale Q2 caution and name the new environment.
   - `insurable-risk-portfolios` (ruling 16): the agent that worked here has been shut down, so the
     note migrates in turn. Its `prefob.tex`, `highlight-style: none` and the 10pt, 22mm page give
     way to the house. The render does not execute code, so the note needs no environment for this
     plan; `pentagon_lab.py`, which writes its figures and tables, runs outside Quarto, and giving
     it an environment of its own is outside this plan. Its `figure-formats.lua`, which swaps an SVG for its PDF companion, and
     its `article.css` are the note's own business and stay. Rendered output written beside the
     source (`index.html`, `index.pdf`, `index.tex`) is listed for Steve, not deleted. Bringing
     that agent under the house rules (a `CLAUDE.md`, or an `AGENTS.md` for a non-Claude tool, per
     the tree's rule on other agents) is separate work, outside this plan.

## Acceptance for the plan as a whole

1. `check-house.ps1` lists every Quarto project in scope at the current version, reports no `.venv`
   on D: that is not a link, and finds no live reference to a `prefob*.tex`, `agg-beamer.tex` or
   `beamer-style.tex`, and no `\PY` block.
2. `pdffonts` on every PDF lists only STIX Two Text, STIX Two Math, Lato (Semibold, and any other
   Lato face the headings call for), DejaVu Sans Mono, and the figure face STIXGeneral (DejaVu Sans
   where a figure asks for the sans face): no Latin Modern, no Fira and no Consolas. Revised at
   review round 3 to admit the figure faces and the heading face.
3. A DecL program looks the same in a paper, a book, a deck, a web page and aLL.
4. One page of each kind (article, book chapter, slide), printed side by side, reads as one house.
5. Nothing under `Websites\`, `KOG-blog\`, `sell-sheet\` or `PMIR\Python\` has changed.

## Risks

- **DecL has two tokenizers.** `decl.xml` is generated from `AggLexer` and classed by aLL's
  `distortions` group, so a new keyword means regenerating `decl.xml` and bumping the kit. The
  blog's copy of the generator goes stale until the blog is brought in, which is Steve's call.
- **The freeze cache does not know the extension changed.** The books' fingerprint covers it after
  [migrate-books]. Every other project needs a fresh render after a kit update, which the README
  must say.
- **Font metrics move pages.** STIX Two sets tighter than Latin Modern, and A4 changes the measure.
  Page numbers quoted in plans and CHANGELOGs will go stale. That is expected, not a regression.
- **Shared formats can surprise.** A setting changed in the kit changes every project at its next
  `quarto add`. That is the point of the kit, and it is also why each update is a deliberate act in
  each project rather than an automatic one.

## Execution log

Execution started 2026-10-18 on Steve's `/execute-plan`, which approves the plan.

### Review findings and divergences

- **Ruling 4's condition has already been met.** `greater_tables` 7.0.0 has been on PyPI since 2026-10-15, and it is identical to `V:\dev\greatest-tables` at HEAD (`fe22956`, the 7.0.0 commit, with only untracked notes beside it). By the ruling's own second sentence, the kit requires `greater_tables>=7.0.0` from PyPI, and nothing is installed editable. `aggregate` 1.2.0, which PyPI serves, carries everything the kit uses: `decl_pygments.AggLexer`, `style`, `qd`, and `format_program(trailer=...)`. The "Environments" paragraph under "Migrating the projects" should therefore read "from PyPI", not "editable by hand".
- **Ruling 20 (Steve, 2026-10-18): the DecL word set is the union.** AggLexer does not know the distortion names: `wang`, `ph`, `tvar` and the rest of aLL's `distortions` group appear in none of its states. The two pools also differ. aLL colors 20 words that AggLexer lacks (`mean`, `shape`, `scale`, `share`, `in`, `wt`, ...), and AggLexer has 139 that aLL lacks (`reinstatements`, `exposure`, `prem`, about 100 scipy names). Ruled: keywords are AggLexer's words together with aLL's pool, and atoms are aLL's `distortions` group. `gen_decl_xml.py` reads aLL's `decl-keywords.json` from a path given as an argument. aLL's lexical rules govern everything else: `agg.X` is a plain name, operators are plain, brackets are `#555555`, `inf` is a keyword, and any `{...}` is a string.
- **A finding for aLL, outside this plan.** `decl-mode.js` lowercases a word before looking it up, but the pool lists `biTVaR` in mixed case, so aLL never colors it. `decl.xml` matches case-insensitively, so it colors `biTVaR` as an atom.
- **A conflict for [house-review]: acceptance 2 and the figure faces.** Matplotlib embeds its own faces in every PDF figure. These are STIXGeneral for the serif variant and DejaVu Sans for the sans variant, and neither one is STIX Two. Matplotlib cannot reach the copies of STIX Two in tectonic's bundle on another machine. Acceptance 2 therefore needs to admit the figure face that is chosen.

### Steps

- **[recitations-venv]** Done, recitations `4e20bee`. The first attempt ran `New-Item` under Windows PowerShell 5.1, which refuses a symbolic link without elevation even in Developer Mode. The bare `uv run` that followed then built a fresh `.venv` on D:, which demonstrates the defect this step fixes. That `.venv` was removed, and the link was made from PowerShell 7. Both acceptance checks pass: `dir /AL` shows `<SYMLINKD> .venv [V:\uv\venvs\aggregate-recitations]`, and the `realpath` check prints `V:\uv\venvs\aggregate-recitations` with the variable unset.
- **[education-name]** Done, education `83d31c0`: 78 replacements in 32 files, and the AGENTS.md note rewritten to name `cfcb7bd` as the last commit carrying the old wording. Rule 1 (the full name becomes "aggregate Loss Lab") and rule 4 (the full name first, aLL after) were reconciled like this. Every one of the 32 full-name uses keeps the full name, now "aggregate Loss Lab". Each `.qmd` is treated as its own document. Where a document's first mention was a short form (four answer keys, the m09 and notation decks, the annotated bibliography), it now carries the full name, and "(aLL)" is added at the first mention wherever a short form follows in the same file or the section heading uses aLL. Acceptance: `rg "[Ll]aborator"` outside `dev\` and `proposal\` finds only the AGENTS.md note. The book (both formats) and the five touched decks all exit 0. After normalizing temporary paths and TeX line numbers, every warning matches the baseline. The only additions are kernel startup notices (Quarto's `jupyter.py` asyncio deprecation, ipykernel's TCP notice), because the edits invalidated the freeze cache for 20 chapter passes.
- **[kit]** Done, house-style `354c6a0`, 1.0.0. Divergences:
  - `tools\render-gallery.ps1` is added. It runs `quarto add` of the working kit into each gallery project and renders it. Each gallery project needs its own copy (a standalone note cannot see a parent's `_extensions\`), so the copies in the gallery are gitignored as churn rather than committed four times over.
  - `pyproject.toml` carries `version = "0.0.0"`, because uv refuses a `[project]` table without one. A dynamic version makes uv write `egg-info` into the repository. The comment there says the kit's version lives in `_extension.yml`.
- **[fonts-page]** Done, 1.1.0. Divergences and findings:
  - **`\mathsf{P}` leaked Latin Modern Sans** into every document. unicode-math sets `\mathsf` in the text sans family, and the house names no sans for documents. `house.tex` now runs `\unimathsetup{mathsf=sym}`, which takes the P from STIX Two Math's sans alphabet. Every gallery PDF then lists only STIX Two Text, STIX Two Math and DejaVu Sans Mono. Any `\textsf` in a migrated project will still pull Latin Modern Sans, and `pdffonts` will show it.
  - KOMA's `descriptionlabel`, which is sans and bold by default, is set to the text face, bold, together with the `disposition` change. Both are guarded so that a standard class does not fail.
  - The house formats carry `pdf-engine-opts: [--print, -Zcontinue-on-errors]`, the tree's usual pair.
  - **No `newunicodechar` map.** κ (U+03BA) and ϕ (U+03D5) in running text both come out in STIX Two Text, which PyMuPDF confirms span by span. The code font is checked at [code].
  - The submission profile sets `fontsize: 12pt` and `linestretch: 2` at the top level, and they override the extension's format defaults. Measured: body 12.0pt against 10.9pt, and 3 pages against 2.
  - **A finding: the house CSL is a dependent style.** `journal-of-risk-and-uncertainty.csl` carries no formatting of its own. It names `springer-socpsych-author-date` as its independent parent, which citeproc fetches from zotero.org at render time, so a render with no network loses its citation style. This is true of every project in the tree today and is not new. Shipping the parent's contents under the house name would fix it, and that is Steve's call at [house-review].
  - **Confirmed on 2026-10-18:** with the network blocked by a dead proxy, `quarto pandoc --citeproc` on the house CSL fails outright with a connection error. It does not merely lose the style.
- **[code]** Done, 1.2.0. Notes:
  - The theme maps skylighting's classes as the plan's table does. `Keyword`, `ControlFlow` and `Import` are bold steelblue. `Function`, `BuiltIn` and `Attribute` (decorators) are violet. Numbers and `Constant` are copper. Every string class is green, and comments and docstrings are gray italic. `Operator` is `#555555`. Classes the plan does not name were placed by judgment. Python's `Variable` class (`None`, `True`, `self`) is plain steelblue, since these are keywords in the language. `Alert` and `Error` take aLL's house red, `#a81313`. Everything else is `#1a1a1a`. The theme's `#f6f6f6` ground is aLL's `--soft`, and the shaded box uses it in PDF. In HTML the code ground stays with the project's Bootstrap theme, as ruling 9 leaves it.
  - A break inside an unbroken token is marked with fvextra's default `⌋`, as in the books today.
  - DejaVu Sans Mono carries κ and ϕ in a code comment (oblique), checked span by span.
- **[decl]** Done, 1.3.0.
  - `gen_decl_xml.py` follows ruling 20. It takes aLL's `decl-keywords.json` as its one argument and derives its output path from its own location. The result has 219 keywords and 9 atoms. The lexical rules are aLL's, listed in the generator's docstring. The blog's extra classes (Builtin for `agg.X`, Preprocessor for `note{`, Operator, the `//` comment) are gone, because aLL has none of them.
  - **`show` accepts a string or a built object.** A string is shown as written, and an object shows its canonical program with `hints{}`. This merges the old `show(obj)` and `show_program(text)` pair of `paperstyle.py` and `bookstyle.py` into the one name the plan gives. A migration therefore replaces `show_program(text, label)` with `show(text, label)`.
  - **Acceptance, checked mechanically.** aLL's `decl-mode.js` tokenizer was ported to a scratch script and compared, character by character, with the span classes skylighting gave the same text on the rendered web page. On the gallery book's three `decl` blocks (479 characters), there were 0 mismatches. On every program in `recitations.agg` and `reproductions.agg` (82,978 characters), the only differences were the ones ruling 20 accepts: 220 uses of 23 grammar words absent from aLL's pool, the commonest being `claim` (74), `lr`, `deposit`, `as` and `lomax`. The one exception is listed under the aLL findings below. The PDF was inspected by eye: fenced and `show()` programs are colored identically.
  - **Findings for aLL, outside this plan.** (1) aLL's pool lacks `claim`, the singular of `claims`, and 22 other grammar words, so `1 claim` is plain in aLL. (2) `decl-mode.js` excludes `_` from identifiers, against the grammar's `ID` terminal, so in a name like `Klugman2019.kpw_9_40` aLL colors the `9` and the `40` as numbers. `decl.xml` takes the name whole and does not copy this. (3) The `biTVaR` case bug noted above.
  - Lookup ignores case, as in aLL, so a program named `Slide` or `Corridor` has its name colored as a keyword. aLL does the same with any name that matches a word in its pool.
- **[tables]** Done, 1.4.0.
  - Acceptance. The gallery book (`execute: daemon: 300`, both formats) has the computed table as a typeset `tabular` in the PDF and as GT's own HTML (`<div class="gt">`) on the web page. The `qd` frame is code-face text in both. A stronger case was added: the standalone note renders html, then pdf, through **one daemon kernel**. Its log shows a single kernel start, which is the stale `QUARTO_FIG_FORMAT` situation, and the PDF still carries a typeset GT table with rules and right-aligned numbers.
  - `house.py` silences the `greater_tables` logger, as `paperstyle.py` did, because a scale step is not news. It leaves the `aggregate` logger alone. `paperstyle.py` also silenced that one, which is an editorial choice for the document, so it stays in the thin local layer.
  - `TARGETS` holds only `document` (41.4em) until [beamer] measures the frame.
  - `\I` is not defined in the preamble, because the 7.0 `tabular` emitter provides it. A project that selects `tikz_engine='matrix'` would need it back.
  - A tectonic bundle warning, `lineno.sty:296: Invalid UTF-8 byte`, now appears in renders that load the table packages. It comes from the bundle's own file and is harmless.
- **[figures]** Done, 1.5.0.
  - `figures(face=None)` takes an optional face so that the gallery can draw one figure in both faces. A project should not need it. `FACES` and the target's `figure_face` are the one line each that [house-review] may change.
  - **The title weight is bold, not aggregate's semibold.** Neither STIXGeneral nor DejaVu Sans has a semibold, and in the sans face matplotlib printed `findfont: Failed to find font weight semibold` into the cell, where it appeared on the page.
  - `pdf.fonttype: 42` embeds TrueType outlines rather than Type 3, so figure text stays sharp and searchable.
  - **For [house-review]: figure text is small at full text width.** aggregate's 8.5pt base was drawn for a 3.5 × 2.45 inch screen figure. At 6.3 × 3.9 it gives axis labels and ticks of about 7pt and a legend of about 5pt, against an 11pt body. The plan keeps aggregate's sizes, so they are unchanged. Raising `font.size` is one line if the gallery reads too small.
  - `pdffonts` on the article now lists STIXGeneral (regular, bold, italic) and DejaVu Sans (regular, bold, oblique) from the two figures, which bears out the conflict with acceptance 2 noted above.
- **[html]** Done, 1.6.0. `house-html` adds `fig-width`/`fig-height` (6.3 × 3.9) and `code-overflow: wrap`. The first is the plan's figure style for the web page. The second matches the PDF's line breaking, and its effect was verified in the compiled CSS (`pre>code.sourceCode{white-space:pre-wrap}`). The note's figure comes out 909 × 563 px at 144 dpi, which is 6.3 × 3.9 in. The theme's `#f6f6f6` code ground does not reach HTML: Quarto takes the code background from the Bootstrap theme, and ruling 9 leaves that alone.
- **[beamer]** Done, 1.7.0.
  - `house-beamer.tex` was derived by script from the **working-tree** copy of `presentations\agg-beamer.tex`, which included the then-uncommitted QR-card section. It drops what `house-common.tex` now carries (fvextra, `\fvset`, the verbatim size hook, the `\I` strut) and redefines `\codesize` (5.5/6.6pt) rather than defining it. Everything else (palette, footline, section pages, list rhythm, block code bleed, page coordinates, full-bleed images, callouts, QR cards) is carried over unchanged. The diff against the source was read line by line.
  - The format keys carry the deck setup from `presentations\_quarto.yml`: `t` and `aspectratio=2817`, 11pt, the metropolis, orchid and structurebold themes, `slide-level: 2`, the link colors, `link-bibliography: false` and `columns: 120`. **The 28:17 canvas is presentations' canvas.** `education\_slides` uses 16:9 and the default theme, so at [migrate-decks] it either takes the house canvas and reflows, or overrides `aspectratio`. That is Steve's call at review.
  - Fonts: Fira Sans (main and sans, four faces), Fira Math, and DejaVu Sans Mono. `pdffonts` on the deck lists only those, plus the two figure faces.
  - Measured on the canvas: the frame text is 381.6pt (5.3in) wide on a 449.9 × 273.1pt page, so the slide table budget is 34.7em. Slide figures are 5.3 × 2.4in. 2.9in overfilled the frame under its title by 31pt.
  - **The title frame is 32.6pt overfull**, which is invisible. A deck holding only a title shows it too, so it comes from metropolis with `t` on this canvas, as in presentations, not from the kit. The 22.8pt overfull hboxes on code frames are the deliberate 8mm code bleed.
  - Quarto's beamer default is `echo: false`, so a deck that shows code says `echo: true` on the cell, as the gallery does.
  - **A finding for greater_tables, outside this plan.** On a slide, GT wraps `-1.95e-05` at its hyphen even in a narrow table, with `unbreakable` set or not. GT appears to size its columns with metrics nearer STIX than Fira Sans, whose digits are wider, so the allotted width falls a little short and LaTeX breaks at the hyphen. The same table in a document does not wrap. The gallery deck keeps the table, so that Steve sees it at review.
- **[check]** Done, unversioned. `tools\check-house.ps1` walks the parent of the kit (2 seconds over `D:\Projects`). A project is a directory with `_quarto.yml`; a note is a directory of `.qmd` files with no `_quarto.yml` in it or above it. It derives the environment root from the kit's own `.venv` link target (`V:\uv\venvs`), so no drive letter is written into it, and `-VenvRoot` overrides the root. TeX `%` comments and YAML `#` comments are ignored, so a file named in a comment does not count as a reference, and pandoc's own `.tex` output is skipped. It exits 1 while anything is outstanding. First run, before any migration: 31 projects and notes at `none`, no stray `.venv`, and 35 references and `\PY` blocks.
  - **A scope finding.** The tree holds Quarto documents the survey does not list: `art-manufacturing` (three note directories, one naming `prefob.tex`), `Hacks\aggregate`, `Hacks\archivum` and `notes\DOOB-setup`. Ruling 7 brings every Quarto document into scope, and ruling 8 excludes none of these. Steve rules at [house-review] whether they migrate.
  - The HIG note's `.venv` links into `V:\uv\venvs` (under its old Q2 name), so the check does not flag it. Ruling 15 fixes the name at [migrate-notes].
- **[house-review] Execution stopped here, 2026-10-18** (ruling 17), with the kit at 1.7.0 and the whole gallery rendering cleanly from `tools\render-gallery.ps1`. No project has been migrated and no instruction file edited. The questions for Steve are the findings marked "for [house-review]" above, together with the figure faces.

### Review round 1, 2026-10-18

Steve's rulings on the [house-review] questions, and the changes made from them. Execution is still stopped short of [rules]: no project is migrated until Steve says go.

- **Rulings.**
  - The figure face is serif.
  - The house owns its citation style.
  - The out-of-survey documents (`art-manufacturing`, `Hacks`, `notes\DOOB-setup`) do not migrate.
  - The "Environments" correction stands as noted.
  - Figure size, figure text size, and the slide fonts are open. Claude prepares samples and advice.
- **[own-csl]** 1.8.0. The kit ships `house.csl`, an independent style: the body of `springer-socpsych-author-date.csl` as zotero.org served it on 2026-10-18, with a new `<info>` block and the dependent's `default-locale="en-US"`. `journal-of-risk-and-uncertainty.csl` is removed from the kit.
  - Equivalence: 94 bibliography keys spread across ten entry types, together with in-text, locator, multi-cite and suppressed-author citations, render byte-identically under the old and new styles, both to plain text and to LaTeX.
  - Offline: with the network blocked by a dead proxy, pandoc fails on the old style with `Could not fetch http://www.zotero.org/styles/springer-socpsych-author-date` and succeeds on the new one with identical output. The gallery article renders under the same block.
  - The plan's Citations paragraph and its repository listing still name the old file; this entry supersedes them.
- **[slide-face-and-columns]** 1.9.0.
  - Slides take the serif figure face, by Steve's ruling. `FACES['sans']` stays for a figure that asks for it.
  - **A finding: beamer's default columns do not line up with the text block.** On the house canvas, a pair of 48% columns overhung a full-width block by about 6.5pt on each side. `columns-text-width.lua` adds pandoc's `onlytextwidth` class to every columns div on a slide, unless the div sets `totalwidth` or the class itself. The filter sits under `common`, beside `bold-table-headers.lua`, and acts only on beamer. Verified by eye on the gallery deck: the column edges fall on the full-width block's edges.
  - The gallery deck gains six slides: level-three headings as blocks, alert and example blocks, two columns under a full-width block, a figure beside text, and a row of two figures. The sans and serif comparison slides are gone. The gallery article now calls serif the house face.
  - **A finding: under Jupyter, a cell's `fig-width` never reaches matplotlib.** A test cell with `fig-width: 2.95` printed `fig.get_size_inches()` as `[6.3 3.9]`. Quarto shrinks the finished image to fit, and the type shrinks with it, which is how the first render of the column figure came out with 3pt type. A figure that is not the format's default size is sized in code, with `figsize=`. This bears directly on the figure-size decision.
- **Specimens for the open decisions** sit in the gitignored `tmp\`. They are scratch for the review, not kit.
  - `tmp\figure-sizes\figure-sizes.pdf` holds the figure sizes. It shows today's figure, aggregate's own 1 × 3 size shrunk to 60%, and one figure at full, three-quarter and half width. Half width appears at 7, 8, 9 and 10pt type, and rows of 1 × 2, 1 × 3 and 2 × 2 at 8 and 9pt. Two separate figures sit side by side, once at panel size and once shrunk.
  - `tmp\slide-fonts\*.pdf` and `slide-faces.png` hold the slide faces: Fira Sans, Source Sans Pro, IBM Plex Sans, Noto Sans, Lato, Atkinson Hyperlegible, and Fira Sans with STIX Two Math.
  - `tmp\heading-fonts\*.pdf` and `heading-faces.png` hold the document headings in STIX Two bold, against each sans.
  - Every face was confirmed present in tectonic's bundle by a probe. Each x-height was read from `\fontdimen5`, per em: STIX Two Text 0.473, Source Sans Pro 0.486, Atkinson Hyperlegible 0.496, Lato 0.507, IBM Plex Sans 0.516, Fira Sans 0.527, Noto Sans 0.536.
- **Findings for Steve from this round.**
  - **Line length.** The house page sets about 90 characters to a line of body text, measured on the gallery article. Bringhurst gives 45 to 75, with 66 as the ideal.
  - **Code size on slides.** Code is set at 5.5pt, which on the 6.2 × 3.8 inch frame is about 11pt on PowerPoint's 13.3 × 7.5 inch slide. Body text is about 22pt there. University accessibility guides put the floor at 18pt.
  - **The Klugman edition.** It prints as "(Fifth.)" because the library's `edition` field holds the word. The style prints `5` as "5th ed.". That is a fix in the library, through archivum, and not in the style.
- **[check]** Steve's ruling keeps `art-manufacturing`, `Hacks` and `notes\DOOB-setup` out of the house, so `check-house.ps1` no longer descends into them. It would otherwise report them as `none` forever and never exit 0. This is tooling, unversioned.

### Review round 2, 2026-10-18

- **Rulings.**
  - **Figures.** Half or full width, three-quarter when a figure needs more room. Labels and titles are 9pt, ticks 8pt, and legend entries sit tighter (as in Figure 12 of the size specimen).
  - **aggregate's style may change**; it was not locked in with 1.0.
  - **Slides.** The colors, blocks and columns stand. Sans is for headings, titles and block titles only. Body text and bullets are serif, and math is serif, never sans. Lato is the one sans Steve liked; the others read as too bold.
  - **Page.** The line length stays.
  - **DecL.** The single word list lives in `aggregate`.
- **[figure-sizes]** 1.10.0.
  - `house.mplstyle` sets absolute sizes: 9pt for labels and titles, 8pt for ticks and legend. Its legend is tighter: labelspacing 0.25, borderpad 0.3, handlelength 1.6, handletextpad 0.5.
  - `house.figsize()` and `house.figure()` give half (48% of the text width), three-quarter and full width for any grid of panels. Each row is the panel width over an aspect of 1.4, or 1.6 for a panel wider than 4in, never under 2in, and capped at the target's height: 8in in a document, 2.4in on a slide.
  - Documents and the web default to the half size, 3.02 × 2.16in. Slides keep the full frame.
  - Half is 48% rather than the specimen's 3.1in, so that two halves match two 48% columns on a slide.
  - The gallery article now shows a half-width figure and a full row of three, and drops the sans comparison. The deck sizes its figures with `figure`.
  - On the book's web page the half figure shows at 437 × 313 CSS pixels. The style's 144 dpi puts its labels at about body-text size there.
- **Specimens for round 2**, in the gitignored `tmp\`, not committed:
  - `tmp\slide-serif\slide-bodies.png` shows six serif bodies, each with its own math and Lato headings: STIX Two, XCharter, TeX Gyre Schola, TeX Gyre Pagella, Erewhon and Libertinus Serif.
  - `tmp\slide-serif\slide-heads-1.png` and `slide-heads-2.png` show twelve heading faces over a STIX Two body.
  - `tmp\slide-serif\slide-code.png` shows code at 5.5, 7 and 9pt.
  - `tmp\three-up\three-up.png` shows an article page, a book chapter page and a slide, headed in Lato Bold against Cabin SemiBold.
- **Findings from building them.**
  - **Font option lists merge with the kit's; they do not replace them.** A deck that set `mainfontoptions` produced `\setmainfont[BoldFont=FiraSans-Bold.otf,...,BoldFont=STIXTwoText-Bold.otf,...]`. fontspec takes the last value for each key, so an override works only when it names every key the kit names. `include-in-header` adds to the kit's files the same way.
  - **A document's top-level `header-includes` never reached the LaTeX under `house-beamer`.** The same lines worked through `include-in-header` in the format block.
  - **Quarto's beamer template emits `\usefonttheme{serif}` itself when `mainfont` is set**, so slide text is in the main font. Beamer heading fonts set in the preamble are reset by the theme. They hold only from `\AtBeginDocument`.
  - **Under tectonic, Quarto runs pandoc straight to PDF, so `keep-tex` keeps nothing.** `quarto render x.qmd -o x.tex` writes the LaTeX.
  - **greater_tables sizes TikZ columns from one fixed table of serif (Times-like) glyph widths** (`render/textlength.py`). That is why a table set in Fira Sans, whose digits are wider, wraps a number at its minus sign.

### Review round 3, 2026-10-19

- **Rulings.**
  - **Slide text and math are STIX Two**, the documents' face, so the house has one serif.
  - **Headings everywhere are Lato Semibold**: document headings and titles, and on slides the title, frame titles, section pages and block titles.
  - **Slide code is 6pt**, to be tried, and its box keeps the same left and right margins as the rest of the slide.
  - **greater_tables gets a plan**, written in its own repository (below).
  - **The aggregate plans are not yet approved.** Steve asked what they would do; Claude explains before writing anything in the aggregate worktree.
- **[house-faces]** 1.11.0.
  - Both PDF formats name `sansfont: Lato-Regular.ttf` with `BoldFont=Lato-Semibold.ttf`, `ItalicFont=Lato-Italic.ttf` and `BoldItalicFont=Lato-SemiboldItalic.ttf`, all confirmed in tectonic's bundle by probe. Headings are bold (KOMA's `disposition`, beamer's `structurebold`), so the Semibold is what shows.
  - `house.tex` sets `disposition` to `\sffamily` where it was `\rmfamily`. Description labels stay in the text face, bold.
  - `house-beamer.tex` states `\usefonttheme{serif}` and, from `\AtBeginDocument`, sets the title, subtitle, frame title, section title, part title and block title in the sans. This is the specimen's `heads-sans.tex` with `part title` added.
  - `\unimathsetup{mathsf=sym}` moves from `house.tex` to `house-common.tex`. Without it a slide's `\mathsf{P}` would come out in Lato.
  - `\codesize` on slides is 6/7.2pt. `\codebleed` and `\codeshift` default to `-\fboxsep`, so the shaded box spans the text block exactly. Measured on the gallery deck with PyMuPDF: the code boxes run from x = 34.0 to 414.2pt, the same as the block grounds and the text margins, and the code starts 3pt inside. Before this they ran 8mm past the text on each side.
  - `pdffonts` on all four gallery PDFs lists STIX Two Text (four faces), STIX Two Math, Lato-Semibold, DejaVu Sans Mono and the STIXGeneral figure faces, and nothing else. Lato Regular is named but never used, so it is not embedded.
  - The Fonts table and acceptance 2 above are revised to match.
  - Review sheet, gitignored: `tmp\house-1.11.0.png`, with an article page, a book chapter page and five slides.
- **[gt-plan]** `V:\dev\greatest-tables\dev\plan-font-metrics.md`, uncommitted there. The plan measures table text in the face the document uses and stops numbers breaking. Advance widths read from the bundle's font files with fontTools, against GT's glyph table:

  | Text | GT table | STIX Two Text | Latin Modern | Lato | Fira Sans |
  |---|---|---|---|---|---|
  | `-1.95e-05` | 3860 | 3814 | 3888 | 4408 | 4108 |
  | a to z | 11943 | 12502 | 12706 | 12823 | 13120 |

  Under STIX Two, numbers measure 1% under the table and lowercase 5% over it, so the house's tables are close to right today. The Fira deck broke numbers because Fira's set 6% wider.
- **Rulings, later on 2026-10-19.** aggregate's own figure face is STIXGeneral, to match the house; aLL is unaffected, since it renders charts from the chart IR. The GT plan stays a started draft until Steve's own list is ready. The aggregate plans and their consumer plans are written, all uncommitted:
  - `[Library-Figures]`: `V:\worktrees\aggregate_REFACTOR\dev\plan-library-figures.md`, with this repository's `dev\plan-library-figures.md`.
  - `[DecL-Word-List]`: `V:\worktrees\aggregate_REFACTOR\dev\plan-decl-word-list.md`, with plans of the same name in `V:\dev\aggregate-api\dev\`, `V:\dev\aggregate-asp\dev\` and this repository's `dev\`.
- **Rulings on the aggregate plans (Steve, 2026-10-19).** `fit_page` is accepted, despite the 2026 rejection of plotting settings in aggregate. The 25 words aLL colors outside the grammar and the registry stop being colored. LIB (the aggregate session) is executing both library plans. Steve committed them as `9adf65c`, and the rulings were passed to LIB rather than written into files it is working on.
- **aggregate 1.6.0 landed on `dev`** (`309cbab`), not yet pushed or on PyPI: the DecL word list (1.6.0a1), `fit_page` (1.6.0a2) and the house type in library figures (1.6.0a3). LIB recorded the rulings and retired both library plans to `dev\done\`. The two house-side plans now carry the 1.6.0 facts and wait for the PyPI release and Steve's go. aLL's session reviewed its own half and also waits for PyPI.

### Execution resumed, 2026-10-19

Steve, once aggregate 1.6.0 was on PyPI: "go!!". That approves the two kit plans written from review round 3 and lifts the stop before [rules]. Order: the two kit plans, one bump each, then [rules], then the migrations, so each project migrates once onto `aggregate>=1.6.0`.

- **[library-figures]** 1.12.0, by `dev\plan-library-figures.md`, whose execution log has the detail. `figures()` and `configure()` hand aggregate the target's page through `fit_page`, so `Aggregate.plot()` is 6.30in wide at 9 and 8pt in the gallery article and 5.28 × 2.00in on the deck. `Aggregate.plot()` returns its figure, so a cell ending in the call shows it twice unless the call ends in `;`, which every migration must watch for.
- **[decl-word-list]** 1.13.0, by `dev\plan-decl-word-list.md`. `decl.xml` is generated from `aggregate.decl_words()` and ruling 20's union is retired, together with the AggLexer source named under "Code" and the first risk listed above. 202 keywords and 11 atoms. The comparison with a port of aLL's new tokenizer finds 0 mismatches over the gallery book and both `.agg` corpora, where ruling 20 accepted 220.
- **[rules]** Done, uncommitted: none of the four files is under git (`gt-house-style.md` is a link into `D:\Settings\Claude`, which is not a repository either).
  - `D:\Projects\CLAUDE.md` gains "The house style" under "Quarto and rendering": scope and exclusions (ruling 8 and the round 1 ruling on `art-manufacturing`, `Hacks` and `notes\DOOB-setup`), `quarto add`, the three formats, overriding with the two traps from round 2 (merged font option lists, `header-includes` under beamer), the Python layer, and `check-house.ps1`. "greater_tables under PDF" is rewritten for GT 7 and the three-type bundle. **Checked before writing it:** under the default `tabular` emitter a GT table with `|phi(u)|` as a header and `a|b` as a label rendered to PDF with the bars printed as written, so the vertical-bar warning now applies only to the `matrix` emitter.
  - **Divergences in the tree file, beyond the plan's list.** The tectonic bullet now says the house formats carry `pdf-engine`, so only a document still on plain `pdf` or `beamer` needs the key. The Bibliography section's CSL bullet told every document to set `csl:` to `journal-of-risk-and-uncertainty.csl`, which would override `house.csl` and fetch its parent from zotero.org; it now says the style comes with the kit and `csl:` is an override. Of the four CSL files in `D:\archivum\Biblio`, two are dependent (`journal-of-risk-and-uncertainty`, `inventiones-mathematicae`), checked by file. The tree table gains `house-style/`, and its `PMIR/` and `KOG-blog/` rows, which said "empty, awaiting migration", now describe them: PMIR's two parts per ruling 13, and the blog as outside the house (the [decl] generator was copied from it, so it is not empty).
  - `D:\Projects\aggregate\CLAUDE.md`: the DejaVu font block becomes a pointer to the extension, the CSL copy leaves the bibliography bullet, the "Deltas" bullet no longer pairs the CSL files with the extract source, and a paragraph says `notes\` is a container whose notes each build from their own directory.
  - `D:\Projects\notes\CLAUDE.md`: the container paragraph after the introduction, and the rows for `HIG-Q3-2008-Call` and `insurable-risk-portfolios`.
  - `~\.claude\gt-house-style.md`: the mechanical rules live in `house.GT`, rule 1 is the three-type bundle, and rule 2 names the two budgets.
- **[migrate-papers]** Done at kit 1.13.0: fourier `2c63370`, fft `5c9f9f7`, manifesto `c8bb1d4`, each an unversioned commit. Each `docs\_quarto.yml` is on `house-pdf` alone, and the `html` format, `prefob.tex`, 12pt, 1in margins, `pdf-engine`, `documentclass` and the `csl:` line pointing at the dependent JRU style are gone. Each has `docs\_quarto-submission.yml` at 12pt, and manifesto's also double spaced, for the NAAJ. Each `plan\plan.md` decision log and each `CLAUDE.md` Building section records the change; fft's `CLAUDE.md` also said `docs\` did not exist yet, which was stale, and now gives the layout.
  - **Divergence: the profile renders into `docs\_submission\`.** A book render clears its output directory, so a submission render into `_book\` deleted the reading copy. The profile sets `project: output-dir: _submission` and its own `output-file`, and `.gitignore` covers it. Both copies now sit side by side.
  - Acceptance: both renders exit 0 in all three, with no `Missing character`. Reading copies are A4 with a 10.9pt STIX Two body (21, 20 and 21 pp); submission copies are 12.0pt (24, 23 and 43 pp). Pages 1 and 3 of fourier and page 3 of manifesto's manuscript were read by eye.
  - **Divergence from acceptance 2: FontAwesome.** All three PDFs embed `FontAwesome5Free-Solid`, the icon on each callout box. Quarto loads `fontawesome5` whenever a document has a callout, and the papers carry draft-status callouts; the gallery has none, so the kit never showed it. It comes from tectonic's bundle and sets no text. Recommendation: admit it in acceptance 2 as the callout icon face.
  - The papers' `docs\_environment` still points `QUARTO_PYTHON` at the worktree's `.venv`, as each `CLAUDE.md` declares in its Deltas. The papers run no code, so nothing reads it; it is left for when they first execute code, as planned.
- **[house-latex]** 1.14.0, a kit change [migrate-books] could not land without. Both books' `render.ps1 -Latex` adds a plain `latex` format through `_quarto-latex.yml`, to write the book's LaTeX for chasing an error, since a book cannot `keep-tex`. On a house format that plain `latex` would lose the house preamble and fonts, so its LaTeX would not be what the PDF compiles. The kit now contributes `house-latex`, the `pdf` block by YAML anchor (`pdf: &house-pdf`, `latex: *house-pdf`), so the two cannot drift. Tested in a scratch book first: the profile wrote `_book\book-latex\T.tex` with A4, 2.5cm, STIX Two, Lato and `house-common.tex`. The gallery article and book render as before, exit 0.
- **[migrate-books] recitations** 1.7.0, `22d0c20`, at kit 1.14.0.
  - `_quarto.yml` names `house-pdf`; `csl:`, `papersize`, `geometry`, `monofont: Consolas`, `fig-pos`, `pdf-engine`, its options and `include-in-header: prefob.tex` go, and `documentclass: scrreprt` stays. `prefob.tex` is deleted: everything the book used from it is in the kit, and the rest (`pdflscape`, the tikz drawing libraries, `\set`, `multirow`) is used nowhere in the book. `_quarto-latex.yml` adds `house-latex`.
  - `bookstyle.py` is the thin layer: `GT`, `show` and `figures()` from the kit, called at import so every chapter's setup cell applies the figure style, and the recording `build`, `read_programs` and the store kept. The appendix's `show_program(program)` becomes `show(program)`. Recitations' chapters print their tables with `qd` and import only `build`, so nothing else changes in them.
  - `provenance.py` fingerprints the installed kit (`house 1.14.0 <hash of its files>`), so a `quarto add` of a newer kit discards the freeze cache, as [migrate-books] asked of `render.ps1`; the script reads the fingerprint from there.
  - `Klugman2019.qmd`: the two cells ending in `kpw_9_36.plot()` and `kpw_9_14.plot()` end in `;`, since aggregate 1.6.0 returns the figure.
  - `dev\plan-build-from-clone.md` had not run, so its [font] step is marked dropped and its [bibliography] step loses the CSL copy, as [migrate-books] directs. A note under [deps] recommends `aggregate>=1.6.0` rather than D2's 1.2.0, for the library figures; that is Steve's to rule.
  - Acceptance. `render.ps1` discarded the cache for the new fingerprint and rendered the whole book in 0.8 minutes, exit 0, no `Missing character`, no `Citeproc` warning. 98 pages A4, against 103 on letter. Fonts: STIX Two Text and Math, Lato-Semibold, DejaVu Sans Mono, STIXGeneral, and the FontAwesome callout icon, which the old PDF also carried. The two library figures are 6.30 × 2.22in, one each. A word-count comparison with the 1.6.2 PDF loses no content: the differences are figure axis text, `𝖤`/`𝖯`/`𝖵𝖺𝗋` now from STIX Two Math's sans alphabet, ligatures, the two `;`, and the stamps. Pages 9, 13 and 90 were read by eye. `render.ps1 -Latex` writes `_book\book-latex\Recitations.tex` with the house settings.
  - A cell's warning prints a temporary file path into the book, as it did before; that is the clone plan's [warnings] step.
- **[gt-integer-overflow]** 1.15.0, a fix found at [migrate-books] reproductions. `house.GT`'s rule 3 converted any float column whose values equal their rounding, and `inf` equals its own rounding, so Wilson2016a's relative-error columns, which overflow to `inf`, printed as -9,223,372,036,854,775,808, the smallest int64. A float past the int64 range does the same. The rule now converts only when every value is below 2**53 in magnitude, where floats hold integers exactly; NaN, `inf` and huge values keep their float format. The rule came from `aas-2`'s `paperstyle.py`, which carried the same defect. Checked on a frame with `inf`, `1e300`, NaN and fractional columns, and on a MultiIndex level holding `inf`. The gallery article and book render, exit 0.
- **[migrate-aas-2]** Done, `cb42c91`, unversioned, at kit 1.15.0.
  - **Environment.** The paper leaves the worktree: `pyproject.toml` (`aggregate>=1.6.0`, `greater_tables>=7.0.0`, from PyPI), `uv.lock`, and `.venv` linked to `V:\uv\venvs\aggregate-aas-2`. `docs\render.ps1` derives its interpreter from that `.venv`, or `UV_PROJECT_ENVIRONMENT`.
  - `docs\_quarto.yml` names `house-pdf`. `csl:`, `papersize`, `geometry`, `monofont: Consolas`, `fig-pos`, `documentclass`, the engine keys, `fig-width: 6.5` and `fig-height: 4` go; the custom `prg` float and `toc: false` stay. `prefob.tex` gives way to `preamble.tex`, which keeps only the paper's own block: emergency stretch, tighter display skips, and the Program float's `H` placement. **The κ map is gone.** STIX Two Text has κ, and the render reports no `Missing character` without it, as the [fonts-page] rule requires.
  - `paperstyle.py` is the thin layer: `GT`, `receipt`, `show` and `figures()` from the kit, plus `VERSION` and the quieted `aggregate` logger. `figures()` replaces `aggregate.style.use(pandas=False)` in the setup cell. Twenty `show_program(...)` calls in six section files become `show(...)`, and each still sits inside its numbered Program float.
  - `_quarto-latex.yml` adds `house-latex`; `render.ps1 -Latex` writes `aas-2.tex`.
  - Acceptance. Exit 0 and no `Missing character`; 34 pp A4, against 36 on letter; house faces only, with the FontAwesome callout icon. Overfull boxes fall from 36 to 12. `Citeproc` reports `REF-FFT` and `REF-FOURIER`, the placeholders for the two unpublished papers, as before. A word comparison with a fresh render of the old setup loses no content.
  - **Finding: the correlated sd sentence is random.** `_04-pricing.qmd` calls `iman_conover` without a seed, so "changes the standard deviation of the total from 1,874 to X" read 1,852, 1,893 and 1,875 on three renders. The sentence carries the author's `EDIT«` marker. It is unrelated to the migration and left alone.
  - **Finding for greater_tables.** In the exact-arithmetic table, `-8.32e+07` and `-1.00e+00` in the `rel_err` column break at the minus sign under STIX Two, where Latin Modern kept them whole. This is the defect that `V:\dev\greatest-tables\dev\plan-font-metrics.md` [numbers-hold] fixes; no call-site workaround was added.
  - The ledger table's last two columns swapped which one prints as integers. That comes from the library version (the worktree before, PyPI 1.6.0 now) and is the same on repeated renders.
  - **Left for Steve.** `docs\_01-introduction.qmd` acquired uncommitted edits at 11:55 during the migration, not made here; they are left unstaged and untouched. `docs\make_class_diagram.py`, run by hand, still names the worktree path.
  - **A slip in this commit.** The `aas-2` session was rewriting the sections at the same time (the voice pass). `cb42c91` staged `_02` to `_06` whole for the `show_program` change, and so also carries that session's uncommitted rewrites of those five files. The session confirmed it and builds on `cb42c91`. From here, each file's diff is read before it is staged, not only the file list. That session also found that `Portfolio.create_from_sample` appears to lose the Iman-Conover dependence: about 1,870 against about 2,420 in the reordered sample. That needs a package-side check.
- **[migrate-books] reproductions** 1.21.0, `06cab88`, at kit 1.15.0.
  - The same changes as recitations: `house-pdf`, `house-latex` in the profile, `bookstyle.py` replaced by recitations' new copy (the two old ones were byte-identical), `provenance.py` likewise, and `prefob.tex` deleted.
  - **Unlike recitations, the preface needs `pdflscape`** for its two landscape chapter tables, so `preamble.tex` holds that one package and both formats name it. The landscape budget becomes 64.2em: A4's portrait text height, 247mm = 702.8pt, at 10.95pt to the em. It was 59.4em, measured on letter. The two tables fill the landscape line on pages 11 and 12. The preface imports `house_style` from the kit in place of `bookstyle.HOUSE`.
  - `show_program` gives way to `show` in the appendix, the ten minute summary's treaty slips, and Pittarello2024.
  - Acceptance. Two full renders, 5.9 and 6.0 minutes, exit 0; no `Missing character`, no `Citeproc` warning. 332 pp A4 against 357 on letter. House faces only, with the FontAwesome callout icon. The word comparison with the 1.20.0 PDF loses no content. The number changes are rules 3 and 4 taking effect: reproductions' old `GT` lacked them, so `1.000M` is now `1,000,000` and error columns print as `.2e`. That comparison is what found the integer overflow fixed in kit 1.15.0, and the second render, on 1.15.0, has no overflowed cell.
  - `-Latex` was not rerun here, since it is a second six-minute execution pass. The same profile shape was tested on recitations and on `aas-2`.
- **[migrate-education]** Done, `926ce97`, unversioned, at kit 1.15.0. Taken before [migrate-decks], which waits on Steve (below); it touches only the book and the handouts.
  - The book: `house-html` (cosmo, toc depth and hover settings kept, by ruling 9) and `house-pdf`; `csl:`, letter, 1in margins, Consolas and `fig-pos` go, and `documentclass: scrreprt` stays. 110 pp A4. Rendered from its freeze cache in 0.6 minutes, exit 0, no `Missing character`.
  - The four handouts in `_slides\` (cover, notation, DecL reference, annotated bibliography): `house-pdf`, keeping their 12pt and their margins (1in, and 0.85in on the two reference cards) as deliberate overrides, on A4. Page counts: cover 4 to 3; DecL reference 3, notation 2 and the bibliography 4, unchanged. The kit is installed in `_slides\` too, so it is in place when the decks move. The DecL reference card was read by eye.
  - **Divergence: the figures keep matplotlib's own style.** `education` has no style module and no render script, so nothing calls `house.figures()`. Its chapters draw with plain matplotlib and its tables are pandas frames, so the PDF still embeds DejaVu Sans (acceptance 2 admits it, as the sans figure face). Giving them the house figure face means one line in each chapter's setup cell (about 30) importing a thin module through `QUARTO_PROJECT_ROOT`. That is Steve's call; recommended, done together with the decks.
- **[migrate-pmir] Stopped, for Steve.** Done so far:
  - `.gitignore` extended per the plan: `docs/`, `*_files/`, `.jupyter_cache/`, `.venv`, `/tmp/`, the LaTeX byproducts, and the generated `Pricing-Multi-period-Insurance-Risk.tex`.
  - The staged list was checked: 150 files, no data. `git init` and the unchanged state committed as `e4b99cf`.
  - The environment is built, `pyproject.toml` with `.venv` linked to `V:\uv\venvs\pmir-monograph`, but not committed.

  Two things stop the rest:
  - **`pmir.format.qd` cannot run on this machine, house or no house.** `pmir/format.py` (in `PMIR\Python\pmir_package`, untouchable by ruling 13) hard-codes `config_path` as `\s\telos\PMIR_studynote\pmir\pmir-gt-format.yaml`, a path on the previous machine. Every `qd` call raises `FileNotFoundError` under greater_tables 7's compat layer, and nearly every table in the book goes through `qd`. With `error: true` the book would render as a wall of tracebacks, which says nothing about the house.
  - **An editable install of `pmir` modifies that repository.** It tracks `src/pmir.egg-info/`, so `uv sync` rewrote `SOURCES.txt` (seven new modules listed). The change was restored with `git checkout` and the package repository is clean again, but every future `uv sync` repeats it.
  - Questions for Steve: may `pmir/format.py` take its config path relative to the package, or from the book, and may the tracked `egg-info` leave that repository? Or should PMIR migrate its format and preamble now and wait for the package to be fixed before executing? `AGENTS.md`'s "Working Roots" still name `C:\S\TELOS\...` paths.
- **[migrate-notes] D:\Projects\notes** At kit 1.15.0, uncommitted (no repository has a commit to build on), by a forked session. All three were archived first in `house-style\tmp\pre-migration\`, dated 2026-10-19, `penn-tables` included because its repository has no commit.
  - `HIG-Q3-2008-Call` (ruling 15): `.venv` now links to the rebuilt `V:\uv\venvs\HIG-Q3-2008-Call`. `index.qmd` names `house-html`, without `csl:`. `CLAUDE.md` drops the stale Q2 caution and names the new environment. `make-chart.py` is untouched. Renders exit 0, with the citations unchanged.
  - `insurable-risk-portfolios` (ruling 16): `index.qmd` is on `house-html`, `house-pdf` and `house-latex`. Gone: `prefob.tex` (nothing in it was used), `highlight-style: none`, 10pt, 22mm, `fig-pos`, figure sizes (inert with execution off), the engine keys. Kept: `theme: none`, `article.css`, MathML, `scrreprt` with chapters, `keep-tex`, `figure-formats.lua`. `render_article.py` passes `--to house-{target}`, and `captive-insurance-summary.qmd` is on `house-html`. Four renders exit 0, no `Missing character`; the PDF stays at 17 pp, now A4. The only DejaVu Sans is in the static figures `pentagon_lab.py` writes.
  - `penn-tables`: `_quarto.yml` is on `house-html` (cosmo kept) and `house-pdf`, keeping `placeins[section]` and dropping 10pt, 0.7in, the tikz header and the engine keys; `quarto inspect` resolves both. `AGENTS.md` and `CLAUDE.md` give the `house-` render commands. **Not rendered:** R lacks dplyr, tidyr, readr, stringr and reticulate, and the note has no `.venv`; packages are not installed without Steve.
  - For Steve: remove `V:\uv\venvs\HIG-Q2-2008-Call` and `insurable-risk-portfolios\prefob.tex`, and the rendered output beside that note's source. Rule on the R packages and on a first commit of `penn-tables`, whose `pwt-aging-productivity.qmd` still cites `C:/s/TELOS/Biblio/uber-library.bib` and whose `AGENTS.md` names `V:\dev\venvs\penn-tables`. Its tables build their own `GT` through reticulate, with no width budget; moving them to `house.GT` is content work.
- **[migrate-notes] distortions, gini, palm-distributions, tails-and-mixing, secondary-uncertainty, sparre-andersen** At kit 1.15.0, by a forked session; nothing committed, since only sparre-andersen is under git and none of its changes are this plan's to commit. Each directory not under git was archived whole first, as `house-style\tmp\pre-migration\<name>-2026-10-19.zip`.
  - **html-only notes.** distortions, the four palm-distributions documents and secondary-uncertainty (no front matter, html by default) are on `house-html`; `toc` and `embed-resources` kept, `csl:` gone. All six render, exit 0. Their text matches the old pages word for word, with two exceptions: palm-method's source changed after its last render, and palm-impl's "Willmott" is now "Willmot" from the shared library.
  - **gini** had no format key; its last output was a 19-page letter PDF. It now names `house-pdf` and the shared bibliography, which it cites (every citation printed as `@key` without it): 17 pp A4, house faces only.
  - **tails-and-mixing.** On `house-html` and `house-pdf`; figure sizes, `documentclass`, the engine keys and the prefob include go. Its three `GT` cells take `house.GT` through a new `style.py`, in place of an inline 38em budget. `daemon: false` is kept, commented. `pyproject.toml` is on PyPI (`aggregate>=1.6.0`, `greater_tables>=7.0.0`), relocked and synced. Both formats exit 0; 13 pp against 16, house faces only.
  - **sparre-andersen** gets its `.venv` link to `V:\uv\venvs\sparre-andersen`: `uv sync` passes, and pytest passes 15. Its `.gitignore` gains `.venv`, left uncommitted as tidying. **Not migrated:** its one document, `peel-example.qmd`, has been untracked since 2026-07-21, and its `CLAUDE.md` carries an uncommitted rewrite; both are Steve's. `peel-example` also names a stale `wd-python: C:/Users/steve/miniconda3/...`, and the project lacks ipykernel. Once those are ruled on, the migration is two lines of front matter.
  - Findings: gini's old output had an author line, date and numbered contents that its current front matter does not ask for; tails-and-mixing writes E[...] for expectation in prose, which is content and left alone.
- **[migrate-monograph]** Done, `8fa9f4d`, unversioned (the monograph's commits carry no version), at kit 1.15.0.
  - **Environment.** The book leaves the worktree: `pyproject.toml` takes `aggregate>=1.6.0` and `greater_tables>=7.0.0` from PyPI with no `[tool.uv.sources]`, `uv.lock` is relocked (aggregate 1.0.0a229 to 1.6.0), and `.venv` links to `V:\uv\venvs\aggregate-monograph`. `render.ps1` derives the interpreter from it. The ambient `UV_PROJECT_ENVIRONMENT=.doc-venv` its help warned of is set nowhere on DOOB.
  - **Formats.** `scrbook` becomes `scrreprt`. `house-html` keeps cosmo and the book's options. `house-pdf` keeps `toc-depth` and `df-print`. `geometry`, `csl:`, the engine keys and both formats' figure sizes go, and `monograph.bib` stays.
  - **Preamble.** `prefob.tex` gives way to `preamble.tex`: `MaxMatrixCols`, `secnumdepth` and the `\titlehead` cover art. Consolas, tipa, mathrsfs, the tikz libraries and 21 of the old `newunicodechar` maps go. The first house render reported 864 missing characters in STIX Two Text (∞, ∝, →, bold ≤, ᵇ, ᵏ), so those six are mapped; the next render reports none.
  - **Divergence: the figure style comes from an IPython startup file.** The book has no style module. `render.ps1` already points `IPYTHONDIR` at `tools\ipython-profile`, so `startup\00-house.py` puts the kit on `sys.path` and calls `figures()` as each chapter's kernel starts. A library figure in the HTML came out at the fitted 6.3 × 2.2in, which only `fit_page` sets. The pnls chapter's two `aggregate.style.use()` calls go.
  - **A trap found and fixed.** `render.ps1 -To pdf` passed `--to pdf`, which selects Quarto's base format and skips `house-pdf`: the first PDF attempt ran MiKTeX's lualatex with no house preamble, and was stopped. The script now maps html, pdf and all to the house formats. The tree file and the kit README now say a one-format render names the house format.
  - Acceptance. HTML 3.5 minutes and PDF 3.6, exit 0, through `house-html` and `house-pdf`. **25 failed cells in 7 chapters, the same set the worktree baseline shows** (render with `error: true`; `dev\errors.md`), so PyPI 1.6.0 breaks nothing new. PDF 474 pp A4 with house faces, plus FontAwesome (callouts) and Arial. Arial comes from two static figures, `assets\figures\NMNvsOtherFreq*.pdf`, made long ago; that is content, left alone.
  - **Finding for aggregate.** About ten figures appear twice, from cells ending in a bare `.plot()`, the 1.6.0 return-the-figure behavior; the worktree baseline already showed eight. Fixed better in the library than by semicolons across the book.
- **[migrate-notes] cao-wang, credit-impact-of-reinsurance, picks, ruin-probabilities, technical-notes.** At kit 1.15.0, by a forked session; uncommitted, since none is under git. Each was archived whole first as `house-style\tmp\pre-migration\<name>-2026-10-19.zip`, with entry counts checked against the source.
  - **What each note got:**
    - the kit, and a `style.py` from the gallery note;
    - a dependencies-only `pyproject.toml` on PyPI (`aggregate>=1.6.0`, `greater_tables>=7.0.0`), with `uv.lock`;
    - `.venv` linked to `V:\uv\venvs\<name>`.
  - **Front matter.** Every note is on `house-pdf` or `house-html`. The `prefob.tex` includes, `csl`, class, paper, engine keys and inline `GT` budgets go. `figures()` replaces `aggregate.style.use()`, and cao-wang's rcParams override with it. `cao-wang\render.ps1` uses the note's `.venv`.
  - **Divergences:**
    - `ruin-probabilities` imports neither aggregate nor greater_tables, so its environment carries neither.
    - `ruin.qmd` had no front matter; it gains `format: house-html`, as it rendered before.
    - The eight `picks` and `technical-notes` documents came from `presentations`, whose project supplied author, date and bibliography. They now name these themselves, and their stale `fvextra` block goes.
    - credit-impact keeps its HTML `figure.dpi = 72` branch.
    - Build notes made false by the move were corrected.
  - **Acceptance:**
    - 14 of 15 documents exit 0, with no `Missing character` and no `Citeproc` warning, and PDFs carry house faces only.
    - Page counts: ag-pgf-fft 41 to 34, cliff-notes 26 to 20, credit 2 24 to 20, picks 13 to 11. credit 1 went from 18 to 26, but its old PDF predated source edits.
    - Number changes are rounding below 1e-12, timings, and the integer rule. ag-pgf-fft's tilt rows at βx_max 30 and 40 swing widely, a regime its text calls unstable.
    - Two columns that ran off ag-pgf-fft's page now fit.
  - **Failure, predating the migration.** `picks-mix-exp` stops at `build.recipe('LayerPicks')` with `RecipeNotFound`. The library split that recipe into `LayerPicks.Uniform` and three siblings, and it fails on the worktree too.
  - **For Steve:**
    - which `LayerPicks.*` recipe `picks-mix-exp` should show;
    - `level_0` headers in limit-profile, ph-distortion and split-limit (a `rename_axis` at the call site);
    - "Section" with no number in cliff-notes and ag-pgf-fft (`number-sections: true`?);
    - `ruin` shows every figure twice, since its cells end in the bare figure;
    - several figures set `figsize` at 7.2 to 9in with 6pt legends, so their type prints below the house sizes.
  - **To remove by hand:** `aggregate\notes\prefob.tex` (now unreferenced by every migrated note), `cao-wang\tmp\`, and the stale `picks\picks-mix-exp.pdf`.
- **Steve's rulings, 2026-10-19, on the report above.** The education decks keep 16:9 ("ed 16:9"). `presentations` waits: its uncommitted CAE deck work in `_quarto.yml` and `agg-beamer.tex` is his, and he renders the CAE deck himself as the test of the house deck. The education figure styling is declined ("No - that's old"), so the [migrate-education] divergence on figures is the end state. PMIR waits for Steve; penn-tables and sparre-andersen wait on him as reported.
- **[migrate-decks] education\_slides** Done, `a9b4282`, unversioned, at kit 1.15.0. `presentations` is not done; see the rulings above.
  - The ten module decks name `house-beamer`. `theme`, `fontsize`, `classoption: t`, `navigation`, `pdf-engine`, `monofont: Consolas` and `include-in-header: beamer-style.tex` go, and `beamer-style.tex` is deleted. The house carries what it set: the same red, A81313, on `structure`; a muted frame number alone in the footline; no navigation symbols. What differs is the house look: round metropolis bullets where it drew small squares, the frame number as `2 / 5` and none on the title page, STIX Two in place of Latin Modern Sans, and DecL listings at the house's 6pt.
  - **The canvas override needs no kit change.** The kit sets its canvas in the `classoption` list, `[t, aspectratio=2817]`. Pandoc's scalar `aspectratio: 169` does not win: pandoc writes it ahead of the class options and beamer takes the last, so the page stayed 28:17, 448 × 272pt. A project `classoption: [aspectratio=169]` does win and keeps `t`: the class options come out as `t, aspectratio=169`, checked in the LaTeX from front matter and from a project `_quarto.yml`. `_quarto.yml` says so.
  - `_quarto-notes.yml` puts `\setbeameroption{show notes}` in `include-in-header`, inside `house-beamer`, where it adds to the kit's preamble files.
  - Acceptance. The plain render (twice, since the notes profile removes the plain PDFs) and the notes render exit 0, with no `Missing character`. Every deck is 5 pp at 160 × 90mm, as before, and each notes copy 9 pp, as before, with every note on its own page. Fonts: STIX Two Text and Math, Lato Semibold, DejaVu Sans Mono, and DejaVu Sans inside the figures, which keep matplotlib's style. `combine-package.py` rebuilt both package PDFs, 62 and 102 pp. Every slide was looked at on two contact sheets.
  - **Five slides overrun the frame, all on text, none on a figure.** The 16:9 page is 16pt shorter than the house 28:17 one, and the house deck sets text with more leading and more space between items than beamer's default theme did. Overfull by 10.6pt: m03's experiment and answers slides, m04's answers. m06's experiment slide by 8.8pt, m08's by 1.0pt. On the m03 and m06 experiment slides the last line of the left text column reaches the page's bottom edge; on the answers slides the last line sits level with the frame number. The text column overruns beside the figure, so no figure height would help, and nothing in the decks was changed. Steve's choice: widen those text columns from 42 and 44%, put `{.shrink}` on the five frames, or trim.
  - Also seen: every title frame reports a 32pt overfull `\vbox`, from the kit's title page; the gallery deck shows the same box. `926ce97` committed `_slides\_extensions\house\__pycache__\house.cpython-314.pyc`, since that `.gitignore` lacks `__pycache__`; untracking it is tidying, left for Steve.
- **Steve's rulings, 2026-10-19, second round.** The title page fix goes in if it is easy ("kit fix -> yes if that is easy"). The education decks go back to the house 28:17 canvas as the easy fix for the five overruns ("we can easily change aspect in the header yaml right, so that's an easy fix. i'm pretty relaxed"). `__pycache__` is ignored in education ("3 yes add").
- **[deck-title-page]** Done, 1.16.0, `1d31767`. Metropolis sets the title block in a minipage `\paperheight` tall, which fits the plain frame its own `\maketitle` opens. Pandoc opens an ordinary frame, `\frame{\titlepage}`, whose text area is `\textheight` (the page less the 9.9pt footline) less the `t` top skip of 0.2cm, so the block overran by 32.2pt on every canvas, the same at 28:17 and 16:9. `house-beamer.tex` redefines `title page` as the same body in a `\vbox` sized `\textheight - \beamer@frametopskip`, set in vertical mode so no `\parskip` comes with it. A first try at `\beamer@frametextheight` overran by 111.8pt, since that length is not yet the frame's own when the title page is set. Measured on the CAE title at 16:9: the block sat 6pt below the middle of the page and now sits 2.7pt above it, with the spacing inside it unchanged; the same at 28:17. The gallery deck renders with no overfull box and its title page was looked at.
- **[migrate-decks] education\_slides, back to 28:17** Done, `cbec982`, unversioned, at kit 1.16.0. `_quarto.yml` names `house-beamer: default` and says how to get 16:9 back. Before, at 16:9 on 1.15.0: 15 overfull `\vbox` warnings, the five content overruns above and ten title frames. After: none, in the plain render, the notes render and the plain render again, all exit 0, with no `Missing character`. Every deck is 5 pp at 448.2 × 272.1pt and each notes copy 9 pp, as before; the fonts are unchanged. `combine-package.py` rebuilt both package PDFs, 62 and 102 pp. The five slides and a title page were looked at, and each now clears the frame. One 1.85pt overfull `\hbox` in `notation.qmd`, a handout untouched here.
- **[education-pycache]** Done, `f3500e8`, unversioned. `.gitignore` gains `__pycache__/`, and both tracked copies of the compiled kit module, the book's and the slides', are untracked. No other repository on the house tracks one; `quarto add` copies the kit's own `__pycache__` with the kit, so a project whose `.gitignore` lacks the rule picks it up.
