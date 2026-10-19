# Plan: figures that aggregate draws take the house size

Status: drafted 2026-10-19, at Steve's request. Ruled and executed 2026-10-19 as kit 1.12.0, on
Steve's "go" once aggregate 1.6.0 was on PyPI; see the execution log. This is the house-style half
of a pair. The library half is `V:\worktrees\aggregate_REFACTOR\dev\plan-library-figures.md`
(`[Library-Figures]`). Both of its steps, `[Library-Figures-Fit-Page]` and
`[Library-Figures-House-Type]`, land first and must be on PyPI before this plan executes.

**The library side landed in aggregate 1.6.0** (`309cbab` on `dev`, 2026-10-19), released to
PyPI the same day. `aggregate.plots.fit_page(width=None, max_height=None)` takes inches;
`fit_page()` clears it; a width or cap that is not positive raises `ValueError`; it only shrinks,
with a 2in height floor (1.6.0a2). `aggregate.mplstyle` matches `house.mplstyle` on type and face,
and library code reads every type size from the active style (1.6.0a3). The floor below is
therefore `aggregate>=1.6.0`.

## Goal

A figure that a house document draws itself already prints at the house size: half, three-quarter
or full text width, with labels and titles at 9pt and ticks and legend at 8pt (kit 1.10.0). A
figure that `aggregate` draws for the document, such as `a.plot()` or `port.plot()`, does not.
After this plan it does: it is as wide as the text, and its type is the house type.

## Current behavior (kit 1.11.0)

- `house.figures()` applies `house.mplstyle` and the target's face (STIXGeneral). It sets
  absolute type sizes and no figure size.
- `house.figure()` and `house.figsize()` size a figure the document makes.
- A library figure is sized by aggregate: 3.5 × 2.45in per panel, so `Aggregate.plot()` with two
  panels is 7.0in wide and Quarto shrinks it to the 6.3in text, type and all. aggregate also fixes
  some type sizes in code, which override any style, so some labels come out near 5pt. The
  library plan has the inventory.

## The change

- **[library-figures]** `figures()` tells aggregate the page, when aggregate is installed:

  ```python
  try:
      from aggregate.plots import fit_page
  except ImportError:      # the kit does not require aggregate, or an older one
      pass
  else:
      fit_page(width=target['text_width'], max_height=target['max_height'])
  ```

  `configure(target=...)` makes the same call when the target changes, so a deck gets the frame
  (5.3in wide, 2.4in high) and a document the page (6.3in wide, 8in high). `fit_page` is the
  library plan's name, open to review there; if it changes, this call changes with it.
- What aggregate then does, by its plan: a library figure wider than the page is fitted to it,
  never below 2in high and never above the cap, and is drawn at that size; a narrower one keeps its
  size. A two-panel `Aggregate.plot()` becomes 6.3 × 2.2in in a document and 5.3 × 2.0in on a
  slide. With the library's fixed type sizes gone, its text takes `house.mplstyle`'s 9 and 8pt.
- The kit does not floor `aggregate`, because a project without aggregate still uses the kit.
  An aggregate older than the library plan's release has no `fit_page`, and the import guard
  leaves it as it is today.
- The gallery article and the deck each add one library figure, `Aggregate.plot()` of the
  gallery's compound Poisson, beside a house figure. The repository's `pyproject.toml`, whose
  environment renders the gallery, raises its `aggregate>=1.2.0` floor to the library plan's
  release.
- README Figures bullet: one sentence saying library figures follow the page. CHANGELOG entry.
- Version: the next free minor at execution.

## Not in scope

`house.mplstyle` stays the kit's own file. After the library plan, `aggregate.mplstyle` carries
the same type sizes, legend spacing and face, so the two files nearly agree. The kit keeps its
copy so that the house look does not move when aggregate's style does.

## Acceptance

- In the gallery article, the `Aggregate.plot()` figure is 6.3in wide, the text width, measured
  from the PDF. Its axis labels are 9pt and its ticks 8pt, read with PyMuPDF from the embedded
  figure's spans, and `pdffonts` shows STIXGeneral for it.
- On the gallery deck the same call gives a figure 5.3in wide and no taller than 2.4in.
- With an aggregate that lacks `fit_page`, every gallery render still exits 0.

## Execution log

**2026-10-19, kit 1.12.0.** Steve: "LIB 1.6 now on pypi. go!!" PyPI serves aggregate 1.0.1, 1.2.0 and 1.6.0.

- `house.py` gains `_fit_library_figures()`, called at the end of `figures()` and of `configure()`, with the import guard as planned. `pyproject.toml` floors `aggregate>=1.6.0`, and `uv.lock` moves from 1.2.0 to 1.6.0.
- **Acceptance, document.** The gallery article's `Aggregate.plot()` is 6.30 × 2.22in on the page, the text width. Its spans, read with PyMuPDF, are STIXGeneral at 9pt (axis labels, bold panel titles) and 8pt (ticks).
- **Acceptance, slide.** The deck's is 5.28 × 2.00in, under the 2.4in cap. Its type reads 8.9 and 7.9pt, the 0.996 scale every slide figure carries from the 5.3in frame.
- **Acceptance, older aggregate.** aggregate 1.5.3 was never released to PyPI, so the check ran against 1.2.0, installed into a scratch environment on C:. The whole gallery rendered, exit 0. The library figure then came out 7.0in wide and shrunk, with type at 7.2, 8.1 and 4.7pt, which is the defect this plan fixes.
- **Divergence: the call ends in `;`.** `Aggregate.plot()` returns its figure, so as a cell's last line Jupyter shows it twice: once as the cell's value and once as the open figure. The gallery writes `books[100].plot();`, and the README says so. A finding for aggregate below.
- **Finding for Steve: figure titles.** A library figure's overall title, `L100` above the two panels, is 10.8pt. Neither `aggregate.mplstyle` nor `house.mplstyle` sets `figure.titlesize`, so it takes matplotlib's `large`, 1.2 times the 9pt base. The ruling says titles are 9pt. Setting `figure.titlesize: 9` in both styles makes it so, but the overall title would then match the bold 9pt panel titles in size, at regular weight. Recommendation: leave it larger, as the one title that heads a whole figure.
- **Finding for aggregate (LIB).** Returning the figure from `plot()` doubles it in any notebook or Quarto cell that ends with the call. Every migrated document that ends a cell with `.plot()` needs the `;` until the library decides whether to keep returning it.
- **Tooling.** `tools\render-gallery.ps1 -Only article,deck`, run through `pwsh -File`, receives one string, `"article,deck"`, matches no project, and reports success having rendered nothing. The script now splits `-Only` on commas.
