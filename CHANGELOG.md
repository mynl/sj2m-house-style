# Changelog

All notable changes to the house style kit. The format follows Keep a Changelog, and the version
follows SemVer; it lives in `_extensions\house\_extension.yml`.

## [1.0.0] - 2026-10-18

### Added

- The `house` Quarto extension, contributing the formats `house-pdf`, `house-html` and
  `house-beamer`. They set only the tectonic engine so far, and otherwise render as Quarto's defaults.
- The gallery: an article, a two-format book, a beamer deck and a standalone note, rendered by
  `tools\render-gallery.ps1` through a fresh `quarto add` of the kit.
- The Python environment for the gallery and the tools (`aggregate`, `greater_tables`, from PyPI).
