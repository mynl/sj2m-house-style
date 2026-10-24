# Plan: house-html sets text in STIX Two and headings in Lato

Status: drafted 2026-10-24, at Steve's request, from the question of why house figures are serif
on a sans-serif web page. Reviewed and approved 2026-10-24 11:31:05. One step, `[html-fonts]`, after a probe,
`[html-fonts-probe]`, that settles how Quarto merges an extension's `css` with a project's.

## Goal

A `house-html` page sets its text in the house faces: STIX Two Text for body text, Lato for
headings and navigation. The web page then matches the PDF of the same document and the figures
on it. This holds whatever Bootstrap theme the project chooses (cosmo, litera, the default, or
`none`), and a project's own stylesheet still overrides it.

## Current behavior (kit 1.19.0)

`house-html` sets no theme and no fonts (`_extensions/house/_extension.yml`, the `html` block).
The comment there gives the reason: fonts stay with each project, so a note headed for the blog
keeps the blog's look. The face of a page therefore depends on the theme the project picks, and
of Quarto's 25 bundled Bootswatch themes none is serif throughout. Litera comes closest: it sets
`p` in Georgia and leaves headings, lists, tables and captions in a sans-serif system face. The
projects on `house-html` as of 2026-10-24 fall into four groups.

| Theme | Projects | Text face today |
|---|---|---|
| `cosmo` | education, monograph, gallery book and note, penn-tables, insurable-risk-portfolios captive summary | Source Sans Pro |
| none named (Quarto default) | most of `aggregate/notes`, secondary-uncertainty, HIG-Q3-2008-Call, eltq explorations | system sans-serif (Segoe UI on Windows) |
| `litera` plus `site.css` | reproductions and recitations site profiles | Georgia paragraphs, sans-serif elsewhere; `site.css` sets only the navbar |
| `none` plus `article.css` | insurable-risk-portfolios index | Georgia body, system-ui headings, all from `article.css` |

Figures are serif on every target. `house.py` (`TARGETS`, `FACES`) sets STIXGeneral with stix
mathtext for documents and slides alike, chosen by eye at review, and `house.mplstyle` defaults
to the same. A figure cannot switch face by output format, because one Jupyter kernel serves
both the HTML and the PDF pass, and the format set in its environment is stale (the
`QUARTO_FIG_FORMAT` problem described in the `house.py` docstring). On a sans-serif page every figure therefore sits in
a different face from the text around it. `GT` tables in HTML set no font family of their own
(greater_tables' `gt.css` sets weights only), so they take the page's sans face, while in the
PDF they are STIX Two.

The blog is serif only because its own `styles.css` sets `body { font-family: STIX Two Text,
Calisto MT, serif }` over litera. It loads no web font, so a reader without STIX Two installed
sees Calisto MT or the browser's default serif. The blog is outside the house style and outside
this plan; see Not in scope.

## The change

**[html-fonts-probe]** Before writing anything into the kit, settle three facts in a scratch
project under `tmp/` with the kit installed by `quarto add`, and record the answers in the
execution log. The design below depends on all three.

1. A `css:` entry in the extension's `html` format resolves relative to `_extensions/house/`
   and the file is copied into the render's output.
2. A project that sets its own `css:`, as a string (`css: site.css`) and as a list, keeps the
   extension's file as well, and the extension's `<link>` comes before the project's in the
   page head, so the project's rules win a conflict. Quarto's config merge is expected to
   concatenate the two, but this has not been checked.
3. A document with `theme: none` still receives the extension's `css`.

If any of the three fails, stop and report to Steve before going further. The obvious
fallbacks (`include-in-header`, or a `theme:` entry with an scss layer) meet the same merge
question or a worse one: an extension `theme: [cosmo, house.scss]` merged with a project's
`theme: litera` would put two base themes in one list.

**[html-fonts]** Add `_extensions/house/house.css` and list it in the `html` format.

- The file begins with one `@import` of the Google Fonts stylesheet for STIX Two Text (the
  variable font, weights 400 to 700, roman and italic) and Lato (400 and 700, roman and
  italic), with `display=swap`:

  ```css
  @import url("https://fonts.googleapis.com/css2?family=STIX+Two+Text:ital,wght@0,400..700;1,400..700&family=Lato:ital,wght@0,400;0,700;1,400;1,700&display=swap");
  ```

  One `@import` keeps the change to a single key, `css`, so it meets the merge question once.
  A `<link>` through `include-in-header` would load a little sooner, at the cost of a second
  key with its own merge behavior.
- Body text in STIX Two Text, falling back to Georgia and then `serif`. The rule sets
  Bootstrap's `--bs-body-font-family` and also `body` and `p` directly, because litera sets
  `p` in Georgia by name and a rule on `body` alone does not reach it.
- Headings `h1` to `h6`, the title block (`.title`, `.subtitle`), the navbar, the sidebar and
  the table of contents in Lato, falling back to `sans-serif`, with headings at weight 700.
  Google serves Lato in its first release, which has no Semibold, so HTML headings are Lato
  Bold where the PDF's are Lato Semibold. At 400 or 500 a browser would pick Lato Regular,
  which is too light for a heading. Putting navigation in Lato rather than the text face is a
  choice, not a constraint; moving it to the text face is one selector list.
- Captions, lists, table cells and `GT` tables inherit the body face, as they do in the PDF.
  STIX Two Text is a variable font, so `GT`'s weight 600 is a true weight and not a
  synthesized bold.
- No `font-size` change. STIX Two Text has a smaller x-height than Source Sans Pro, so a page
  may look a touch small at the theme's base size; Steve judges that by eye at the tire kick,
  and a size rule is a tweak if wanted.
- Code and mathematics are untouched: code keeps the theme's monospace face and MathJax keeps
  its own TeX fonts. See Not in scope.

`_extension.yml`, `html` block: add `css: [house.css]` (a list, whatever the probe shows works
best) and rewrite the comment above it. The current comment gives the old reason, that fonts
stay with each project; the replacement explains that the page takes the house text and heading faces over any theme, that a
project's own `css` overrides them because it loads later, and that the faces come from Google
Fonts at view time, so a render fetches nothing.

Documentation:

- `README.md`: the **Fonts** bullet gains the web page (STIX Two Text and Lato from Google
  Fonts; Lato Bold for headings; code and math as the theme and MathJax set them). In the
  **HTML** bullet, "It sets no Bootstrap theme and no fonts" becomes a sentence that the theme
  stays with the project and the fonts come from the kit.
- `CHANGELOG.md`: one entry, in the house form, at the version bump.
- `D:\Projects\CLAUDE.md`, The house style section: the sentence listing the fonts the house
  formats include becomes true of `house-html` for text and headings. Add that HTML headings
  are Lato Bold and that code and mathematics on the web keep the theme's and MathJax's faces.
  That directory is not under git, so the edit is a plain file edit.

Version: the next free minor at execution (1.20.0 if nothing else lands first). The probe works
in the gitignored `tmp/` and commits nothing; the step and its bump are one commit, pushed.

Projects take the change on their next `quarto add D:\Projects\house-style`, which stays a
deliberate act in each project. No project file changes in this plan. When a project updates,
the effect by group is: cosmo and default-theme pages turn from sans-serif to STIX Two text
with Lato headings; the litera sites turn from Georgia to STIX Two, keeping their own navbar
face from `site.css`; insurable-risk-portfolios is unchanged, because `article.css` sets body
and headings itself and loads after the kit's file.

## Files

- `_extensions/house/house.css` (new)
- `_extensions/house/_extension.yml` (`html` block, version)
- `README.md`, `CHANGELOG.md`
- `gallery/*/_extensions/house/` (refreshed by `quarto add` in each gallery project, so the
  gallery renders the new version)
- `D:\Projects\CLAUDE.md` (outside this repository)

## Not in scope

- **Self-hosting the fonts.** Shipping woff2 files in the extension would make a page
  independent of Google and readable offline, and would let `embed-resources: true` work
  without the network. It needs the font files copied beside each render's output, which the
  extension `css` mechanism does not obviously do, so it is more machinery than the gain
  warrants today. No `house-html` document sets `embed-resources` or `self-contained` as of
  2026-10-24. Revisit if one does, or if the Lato Bold headings look too heavy beside the PDF's
  Semibold.
- **Mathematics in STIX Two.** MathJax 4 includes a STIX Two font; whether Quarto's bundled
  MathJax can use it is a separate question for a separate plan.
- **Code in DejaVu Sans Mono.** It is not on Google Fonts; the theme's monospace stays.
- **Switching figure faces by format.** Ruled out above: one kernel serves both passes.
- **The blog.** `KOG-blog/styles.css` lists STIX Two Text first but loads no web font. Adding the
  same `@import` line to the top of that file fixes it for every reader. That is a change in
  another repository, outside the house style, and the blog is published on push, so it is
  Steve's call.

## Acceptance

- The probe's three answers are in the execution log.
- `tools\render-gallery.ps1` renders the whole gallery, exit 0.
- In the gallery note's HTML (cosmo), opened in Chrome: `getComputedStyle` of a body paragraph
  gives a `font-family` beginning `"STIX Two Text"`, an `h2` gives one beginning `Lato` at
  weight 700, and `document.fonts.check('16px "STIX Two Text"')` and
  `document.fonts.check('700 16px Lato')` are both true once the page has loaded.
- The same checks hold on scratch documents with `theme: litera` (on a `p`) and with no theme.
- A scratch document whose own `css` sets `body { font-family: Georgia }` computes Georgia for
  body text, so a project override still wins.
- The gallery PDFs are unaffected: `house-pdf` is not touched, and `pdffonts` on the gallery
  article lists the same faces as before the change.
- Steve looks at the gallery note in HTML beside its PDF and is content with the text size and
  the heading weight.

## Execution log

2026-10-24, kit 1.19.0 to 1.20.0, Quarto 1.10.18.

**[html-fonts-probe]** Scratch documents in `tmp/html-fonts-probe/`, the kit installed by `quarto add` with `house.css` and its `css` entry already in place. All three facts hold, so the design stands as written.

1. The extension's `css: [house.css]` resolves inside the extension. The page links `_extensions/house/house.css`, which for an in-place render is the installed file itself; in a project with `output-dir: _output` Quarto copies it to `_output/_extensions/house/house.css`.
2. A project's own `css` is concatenated after the extension's, never in place of it. Checked as a string (`css: override.css`) and as a list in document front matter, and as a string at project level under `format: house-html:` (the form the reproductions and recitations site profiles use). In every case the page head has the Bootstrap link, then `_extensions/house/house.css`, then the project's file, so the project's rules win a conflict.
3. `theme: none` still receives the link: the page has no Bootstrap stylesheet and `house.css` is its only stylesheet link.

**[html-fonts]** Divergences from the plan:

- **Selectors weakened so a project's css wins.** The first draft followed the plan's wording, setting `body` and `p` to STIX Two Text and `.title` and `#TOC` to Lato. The override check failed: a scratch document with its own `body { font-family: Georgia }` still computed STIX Two Text on paragraphs, because a direct rule on `p` outranks a value inherited from `body`, whatever the load order. The same draft would have changed insurable-risk-portfolios against the plan's prediction: its `article.css` sets text with `body { font: ... Georgia }` and headings and `nav` by element name, so the kit's `p`, `.title` and `#TOC` rules would have outranked it. Paragraphs, title and table of contents would all have moved. `house.css` now sets `body`, sets `p { font-family: inherit }` (which still beats litera's `p` by load order, and returns paragraphs to `body`), and drops `.title` and `#TOC`: the title is an `h1`, and the table of contents sits inside `.sidebar` in every Bootstrap layout except `toc-location: body`, where it takes the text face. A scratch copy of the insurable-risk-portfolios setup (`theme: none`, `toc: true`, the same `body` and heading rules) renders entirely in its own faces. Its `h4` to `h6`, which `article.css` does not set, would take Lato.
- Quarto's navigation labels keep Quarto's weight: the table of contents title ("On this page", or "Table of contents" in the book) and the "Other Formats" heading are `h2` at 500 through ID selectors, so they show Lato Regular. Content headings are 700. Left as is, since they are navigation and not headings.
- In a book Quarto copies the file to `site_libs/quarto-contrib/quarto-project/house/house.css`, and on Windows writes that one `href` with backslashes, where every other `site_libs` link has forward slashes. Browsers read `\` as `/` in http and file URLs, and Chrome loads it, so nothing is done about it. Worth knowing if a published book ever shows the theme's faces.
- The gallery note (`gallery/note/note.qmd`) and the gallery book's preface (`gallery/book/index.qmd`) each said the house leaves the fonts to the project. Both sentences now say the house sets the text and heading faces and leaves the theme. Not listed in the plan's files.
- `gallery/*/_extensions/house/` is gitignored, as it was before this plan: `tools\render-gallery.ps1` refreshes each copy by `quarto add` before rendering, so the refreshed copies are not committed.

**Acceptance**, measured in Chrome over `http://127.0.0.1` from `getComputedStyle` and `document.fonts`, with each frame checked to hold the final `house.css`:

- `tools\render-gallery.ps1`: exit 0, "Gallery rendered."
- Gallery note (cosmo) and gallery book (cosmo, index and exhibits chapter): body paragraphs, captions and `GT` cells `"STIX Two Text"` 400; content `h2` and title Lato 700; book sidebar and table of contents Lato; code the theme's monospace (`SFMono-Regular` first); MathJax its own fonts. `document.fonts.check('16px "STIX Two Text"')` and `check('700 16px Lato')` both true, and the loaded faces include STIX Two Text roman and italic and Lato 400 and 700.
- Scratch documents with `theme: litera` (on a `p`), no theme, and `theme: none`: the same.
- Scratch documents whose own css sets `body { font-family: Georgia }`, as a string, as a list, and at project level over litera: paragraphs and list items compute Georgia. The insurable-risk-portfolios copy computes Georgia text and system-ui headings, title, subtitle and table of contents.
- `pdffonts` on the gallery article lists the same faces before and after (`tmp/pdffonts-article-before.txt`, `-after.txt`).
- Steve's look at the gallery note in HTML beside its PDF, for text size and heading weight, is open.
