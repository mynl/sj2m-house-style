# Changelog

All notable changes to the house style kit. The format follows Keep a Changelog, and the version
follows SemVer; it lives in `_extensions\house\_extension.yml`.

## [Unreleased]

### Added

- `tools\new-writing-project.ps1` starts a standalone note: the folder, the kit, a starter document
  with the date stamp, `style.py`, a `.gitignore` carrying the data firewall, a `CLAUDE.md` stub,
  the environment on the dev drive linked as `.venv`, and a git repository with its first commit.
  It is called as `new-writing-project <folder>` through a function in the PowerShell profile.
- Every check runs before anything is created: it refuses a folder that exists, lies outside the
  tree, or sits inside a Quarto project or a git repository, and an environment name already taken.
  `-DryRun` prints every step and changes nothing.
- `new-writing-project -Update` reinstalls the kit in the current folder and prints the installed
  and the kit's versions. The fresh render and the commit stay manual, printed as next steps.

## [1.21.0] - 2027-01-01

### Added

- `LICENSE`: the kit is MIT licensed. `house.csl` stays CC BY-SA 3.0, as its header and the README
  state.

### Changed

- `decl.xml` is regenerated from aggregate 1.11.0, so a `decl` fence colors four more keywords:
  `aad`, `agglimit`, `disappearing` and `franchise`. No word is removed.
- The README is rewritten for a reader outside the author's machine, with a quick start and a
  Python example of a table and figures.
- The kit is public on GitHub as `mynl/sj2m-house-style`. The extension is still `house`.

## [1.20.0] - 2026-10-24

### Changed

- `house-html` sets text in STIX Two Text and headings, the title, navigation and the table of
  contents in Lato, over any Bootstrap theme, `none` included. A page now matches its PDF and its
  figures; it was in the theme's sans-serif face (Source Sans Pro under `cosmo`).
- Headings on the web are Lato Bold where the PDF's are Semibold: Google Fonts serves no Lato
  Semibold.
- The faces load from Google Fonts when the page is viewed, so a render fetches nothing. Code keeps
  the theme's monospace face and mathematics MathJax's own.
- A project's own `css` loads after the kit's `house.css`, so its rules still win. A project takes
  the change on its next `quarto add`.

## [1.19.0] - 2026-10-23

### Changed

- In `house-pdf` (and `house-latex`), citations are links to their entries in the references,
  colored in the blue Quarto gives section, table and figure references. They were plain text.

## [1.18.0] - 2026-10-22

### Fixed

- `GT` measures TikZ column widths in STIX Two, the house text face, through greater_tables'
  `tikz_font`. Measured in Times, the default, a short label could get exactly its Times width
  and break in STIX Two: "Figure 6" set on two lines. Column widths move by a fraction of an em.
- Needs greater_tables 7.2.0 or later, the first release with `tikz_font`; the floor in
  `pyproject.toml` follows, and `uv.lock` holds 8.1.0.

## [1.17.0] - 2026-10-19

### Changed

- Deck bullets are small squares in the house red, in place of the themes' round ones, with a
  smaller square below the top level.

## [1.16.0] - 2026-10-19

### Fixed

- The title frame of every deck no longer overflows. It ran 32pt past the frame on any canvas,
  which beamer reported as an overfull box on each render. The title block now sits within 3pt of
  the middle of the page, where it sat 6pt low.

## [1.15.0] - 2026-10-19

### Fixed

- A float column holding `inf`, or a value beyond the int64 range, printed as
  -9,223,372,036,854,775,808 in `GT`, because the integer rule took it for a
  whole number. Such a column now keeps its float format, and `inf` prints as
  `inf`.

## [1.14.0] - 2026-10-19

### Added

- `house-latex` writes the LaTeX a `house-pdf` render compiles, with the same settings, without
  compiling it. A book cannot keep its `.tex`, so its `-Latex` render adds this format through a
  profile; a plain `latex` format would lose the house preamble and fonts.

## [1.13.0] - 2026-10-19

### Changed

- DecL is colored from aggregate's own word list (`aggregate.decl_words`, 1.6.0), the list aLL and
  aSP read, so a program colors the same everywhere. It was the union of two hand lists that
  disagreed.
- 25 words that are neither DecL words nor distortion names are no longer colored, such as
  `mean`, `shape`, `in` and `blend`. aLL drops them too.
- Every registered distortion is colored as one: `ccoc`, `dual`, `lep`, `ly`, `cll`, `clin` and
  `wtdtvar` join `wang`, `ph`, `tvar` and `bitvar`. `beta` stays a keyword.
- `hints`, `tags`, `gibrat`, `sichel.gamma` and `sichel.ig` are now keywords; `gilbrat` and
  `trapz`, which scipy dropped, are not.

### Added

- `tools\check_decl_xml.py` reports any word where `decl.xml` and the installed aggregate disagree.

## [1.12.0] - 2026-10-19

### Changed

- A figure `aggregate` draws, such as `Aggregate.plot()`, now fits the page: `figures()` and
  `configure()` give the library the target's text width and height cap, so the figure is drawn
  at the text width with 9 and 8pt type. A two-panel plot is 6.3 × 2.2in in a document and
  5.3 × 2.0in on a slide; it was 7.0in wide and shrunk, type and all.
- Needs aggregate 1.6.0 or later. With an older aggregate, or none, library figures keep their
  own size, as before.
- The kit's own environment requires `aggregate>=1.6.0`.

### Added

- The gallery article and deck each show a library figure beside the house figures.

## [1.11.0] - 2026-10-19

### Changed

- Headings and titles are Lato Semibold in articles, books and decks, so the three read as one
  house. Document headings were STIX Two bold.
- Slide text and mathematics are STIX Two, as in documents; slide headings, frame titles,
  section pages and block titles are Lato. Slides were Fira Sans and Fira Math throughout.
- Slide code is 6pt, up from 5.5pt, and its shaded box spans the text width, flush with a block
  or a pair of columns. It ran 8mm past the text on each side.
- `\mathsf{P}` on a slide takes STIX Two Math's sans P, as documents already did.
- Rebuilt documents and decks change: page breaks move with the new heading face, and a deck
  reflows under the serif text.

## [1.10.0] - 2026-10-18

### Changed

- Figure type is set in absolute sizes and prints at them: labels and titles 9pt, ticks and
  legend 8pt, in every figure. It was 7.1pt and 5.9pt.
- Legend entries sit closer together, so a legend takes less of a small panel.
- A single figure in a document or on the web is half the text width, 3.0 × 2.2 inches. It was
  the full width, 6.3 × 3.9.

### Added

- `figure(width, rows, cols)` makes a figure at the house size, half, three-quarter or full
  width, with any grid of panels. `figsize()` gives the same size as a tuple. A row of three at
  full width is 6.3 × 2.0 inches; on a slide the sizes follow the frame.
- The gallery article shows a half-width figure and a full-width row of three; the deck sizes its
  figures with `figure`.

## [1.9.0] - 2026-10-18

### Changed

- Slide figures use the serif face, STIXGeneral with stix math, as documents do. DejaVu Sans stays
  available as `figures(face='sans')`.
- On slides, two columns span exactly the text width, so they line up with a full-width block
  above them. Beamer's default overhung it by about 6.5pt on each side. `columns-text-width.lua`
  adds pandoc's `onlytextwidth` to every columns div unless the div sets its own width.

### Added

- The gallery deck shows level-three headings as blocks, alert and example blocks, two columns
  under a full-width block, a figure beside text, and a row of two figures.

## [1.8.0] - 2026-10-18

### Changed

- The citation style is now `house.csl`, a complete style the kit owns, in place of
  `journal-of-risk-and-uncertainty.csl`. The old file held no formatting and fetched its parent
  from zotero.org on every render, so a render with no network failed.
- Citations and references come out exactly as before: 94 references of every entry type format
  identically under both, in text and in LaTeX.

## [1.7.0] - 2026-10-18

### Added

- `house-beamer`, the slide format, with the look of `aggregate\presentations`: the 28:17 canvas,
  metropolis themes, orchid colors and the house red. Text is set in Fira Sans and Fira Math, and
  code in DecL colors at the small `\codesize`. It also brings the full-bleed image, red callout
  and QR card macros.
- `house-beamer.tex`, built from `presentations\agg-beamer.tex` without the parts
  `house-common.tex` now carries for every format.
- `configure(target='slide')`: tables get the measured frame width (381.6pt, 34.7em) as their
  budget, and figures the sans face. Slide figures are 5.3 × 2.4 inches.
- The gallery deck has a title, sections, code, a DecL program, a GT table, the figure in both
  faces, and a reference.

## [1.6.0] - 2026-10-18

### Added

- `house-html` sets figures at 6.3 × 3.9 inches, as in documents, and wraps long code lines, as
  they break in PDF. The highlight theme, `decl.xml` and the citation style already reached the web
  page through the shared settings.
- `house-html` sets no Bootstrap theme and no fonts, so a project keeps its own, and a note headed
  for the blog keeps the blog's look.

## [1.5.0] - 2026-10-18

### Added

- `house.mplstyle`, the print style for figures. It is aggregate's style with every face drawn from
  inside matplotlib, so a figure looks the same on any machine, and with no size of its own.
- `house.figures()` applies it in place of `aggregate.style.use()`. Documents get STIXGeneral with
  stix math, to sit beside STIX Two; slides will get DejaVu Sans. Each target's face is one line in
  `house.py`, pending the choice at review.
- Documents set figures at 6.3 × 3.9 inches, the full text width.

## [1.4.0] - 2026-10-18

### Added

- `house.GT`: `greater_tables.GT` with the house style. It publishes HTML, LaTeX and plain text
  together, and Quarto takes LaTeX for a PDF and HTML for the web. No document pins or detects its
  target, so a jupyter daemon's stale `QUARTO_FIG_FORMAT` no longer matters.
- The mechanical rules of `gt-house-style.md` are implemented once: the width budget is the text
  width (41.4em in documents) with `tikz_scale` 0.9 as a ceiling, integer-valued floats print as
  integers, and `err` and `resid` columns print in scientific notation.
- `house.configure(target=...)` chooses the target, and `house.receipt` formats a mixed-type
  receipt.
- Markdown pipe tables get bold headers in PDF and on slides (`bold-table-headers.lua`, from
  `presentations`). The preamble loads what the `tabular` emitter needs.

## [1.3.0] - 2026-10-18

### Added

- DecL is colored as aLL colors it, in PDF and HTML, through a ```` ```decl ```` fence and the
  generated syntax definition `decl.xml`. Keywords and distribution names are bold steelblue,
  distortion names violet, numbers copper, `note{...}` and strings green, and brackets dark gray.
- `house.show(program, label=None)` displays a program string as written, or a built object's
  canonical program with its `hints{}`, as a `decl` fence. It needs neither Pygments nor `\PY` macros.
- `tools\gen_decl_xml.py` writes `decl.xml` from `aggregate`'s AggLexer and aLL's
  `decl-keywords.json`. The keywords are the union of the two pools, and aLL's distortions are the
  atoms.

## [1.2.0] - 2026-10-18

### Added

- One highlight theme, `house.theme`, colors every language in the aggregate Loss Lab palette:
  keywords bold steelblue, builtins violet, numbers copper, strings green, comments gray italic.
  It applies in PDF, on slides and on the web.
- Code and printed output are set at `\footnotesize` on a `#f6f6f6` ground in documents, and long
  lines break, anywhere if they must. Output arrives through the same settings as code, including
  the text tables `qd` prints. One macro, `\codesize`, sizes both.

## [1.1.0] - 2026-10-18

### Added

- The document page: A4, 11pt, 2.5cm margins, one sided, with `scrartcl` as the default class.
  Figures and tables stay where they are written (`H`).
- STIX Two Text and STIX Two Math for text and mathematics, and DejaVu Sans Mono scaled to the
  lowercase height for code, all from tectonic's bundle. Headings and the title are set in the text
  face, bold, rather than KOMA's sans.
- `\mathsf{P}` takes its P from STIX Two Math's sans alphabet. Without this it came out in Latin
  Modern Sans, the one TeX default face left on the page.
- The house citation style, `journal-of-risk-and-uncertainty.csl`, for every format.
- The gallery article demonstrates a submission profile (12pt, double spaced) in
  `_quarto-submission.yml`.

## [1.0.0] - 2026-10-18

### Added

- The `house` Quarto extension, contributing the formats `house-pdf`, `house-html` and
  `house-beamer`. They set only the tectonic engine so far, and otherwise render as Quarto's defaults.
- The gallery: an article, a two-format book, a beamer deck and a standalone note, rendered by
  `tools\render-gallery.ps1` through a fresh `quarto add` of the kit.
- The Python environment for the gallery and the tools (`aggregate`, `greater_tables`, from PyPI).
