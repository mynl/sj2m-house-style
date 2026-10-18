# Changelog

All notable changes to the house style kit. The format follows Keep a Changelog, and the version
follows SemVer; it lives in `_extensions\house\_extension.yml`.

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
