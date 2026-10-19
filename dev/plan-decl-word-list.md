# Plan: decl.xml from aggregate's word list

Status: drafted 2026-10-19 at kit 1.11.0, at Steve's request. Ruled and executed 2026-10-19 as kit 1.13.0, on Steve's "go" once aggregate 1.6.0 was on PyPI; see the execution log.

This is house-style's side of a set of four plans with the same file name. The library side,
`V:\worktrees\aggregate_REFACTOR\dev\plan-decl-word-list.md`, adds `aggregate.decl_words()` and
must be on PyPI first. aLL's side (`V:\dev\aggregate-api\dev\plan-decl-word-list.md`) is
independent of this one, but the acceptance check below is exact only once both have landed.

**The library side landed in aggregate 1.6.0** (`309cbab` on `dev`, 2026-10-19), released to PyPI
the same day. What this plan relies on, checked against the worktree:

- `from aggregate.decl_words import decl_words`, a submodule, not re-exported from `aggregate`.
- Groups, in order: `reserved` (90), `frequencies` (11), `declarations` (5), `clauses` (3),
  `constants` (1), `severities` (102), `mixing` (8), `distortions` (12). Each is a sorted tuple,
  except `severities`, a dict of name to shape count, whose keys are the words.
- `mixing` holds dotted words, `sichel.gamma` and `sichel.ig`. The generator's identifier rule
  already takes a dotted name whole, so these color as single words.
- `beta` is the only word in `distortions` and another group.
- `python -m aggregate.decl_words` prints `{"version": ..., "groups": {...}}`.

## Goal

The kit's DecL coloring takes its words from aggregate alone, the same list aLL and aSP will read,
so a program is colored identically in a paper, a book, a deck, a web page, aLL and aSP. Ruling
20's union of two disagreeing hand lists is retired.

## Current behavior (kit 1.11.0)

- `tools/gen_decl_xml.py` writes `_extensions/house/decl.xml`, a skylighting syntax definition.
  It takes one argument, the path to aLL's `decl-keywords.json`, and imports
  `aggregate.decl_pygments.AggLexer`.
- **Ruling 20** (plan-house-style.md, execution log): keywords are AggLexer's words together with
  aLL's pool, less the distortions; atoms are aLL's `distortions` group. That union colors every
  word either list knows. It includes 25 words the grammar does not reserve (`mean`, `shape`,
  `share`, `in`, ...), which aLL's plan stops coloring.
- Lexical rules copy aLL's `decl-mode.js` and stay as they are: `#` comments, any `{...}` a
  string, whole identifiers `[A-Za-z][A-Za-z0-9._:~-]*`, case-insensitive lookup.

## The change

- **`gen_decl_xml.py` reads `aggregate.decl_words()`** from the installed aggregate and takes no
  argument. Keywords are every group except `distortions`; atoms are the words found only in
  `distortions`. A word in both, which today is only `beta`, is a keyword, by the library plan's
  rule. Distortion names come from aggregate's registry: `ccoc ph wang dual tvar bitvar wtdtvar
  cll clin lep ly`, with `beta` a keyword. Today's list is aLL's nine.
- The docstring's Notes replace the ruling 20 paragraph with the one-source rule. The AggLexer
  import and the path argument go.
- `decl.xml` is regenerated, and its diff is read word by word before the commit.
- `pyproject.toml` raises its `aggregate>=1.2.0` floor to `aggregate>=1.6.0`, once 1.6.0 is on
  PyPI.
- README, "Regenerating decl.xml": the command loses its argument. When aggregate gains a DecL
  word, `uv lock --upgrade-package aggregate`, regenerate, and bump.
- CHANGELOG entry, and a kit bump, the next free minor.

## Acceptance

- `decl.xml` holds exactly the words of `decl_words()`, classed by the rule above. A short script
  compares the two, and the script lives in `tools\`.
- **Once aLL's plan has landed:** the mechanical check from [decl] in `plan-house-style.md` is
  rerun. aLL's `decl-mode.js` tokenizer is ported to a script and compared, character by
  character, with skylighting's classes on the rendered web page, over the gallery book's `decl`
  blocks and every program in `recitations.agg` and `reproductions.agg`. The result is 0
  mismatches, where ruling 20 accepted 220.
- Every gallery project renders, exit 0.

## Execution log

**2026-10-19, kit 1.13.0.** Steve: "LIB 1.6 now on pypi. go!!"

- `gen_decl_xml.py` reads `decl_words()` and takes no argument; the AggLexer import and the path argument are gone. `pyproject.toml` already floors `aggregate>=1.6.0`, from kit 1.12.0, so that bullet of the change had nothing left to do.
- **The regenerated word lists, read word by word.** Keywords 219 to 202, atoms 9 to 11.
  - Keywords removed: the 20 aLL-only words that were keywords (`between build fast in infinity kurtosis loc mean p0 p1 phasefit samples scale shape share skewness slow update weibull wt`), and two that only AggLexer had: `gilbrat`, which scipy renamed `gibrat`, and `trapz`, which scipy dropped for `trapezoid` (already listed).
  - Keywords added: `gibrat hints sichel.gamma sichel.ig tags`.
  - Atoms removed: the five aLL-only words (`blend constant convex linear proportional`) and `biTVaR`, now spelled `bitvar` as the registry spells it. Atoms added: `bitvar ccoc clin cll dual lep ly wtdtvar`.
  - All 25 words of the ruled list are gone, and nothing else outside that list and the two scipy names.
- **Acceptance 1.** `tools\check_decl_xml.py` restates the rule independently of the generator and compares: 202 keywords and 11 atoms, matching. With `agg` deleted from `decl.xml` by hand it reports `keywords missing: agg` and exits 1; restored, it exits 0.
- **Acceptance 2, run ahead of aLL.** aLL's plan has not landed; its session is executing it, uncommitted. Its new `web\src\decl-tokens.js` (`wordClasses`, `makeTokenizer`) was read, not changed, and the scratch port of aLL's tokenizer from [decl] was brought into line with it: the 1.6.0 word list, lowercased sets, atoms only for words solely in `distortions`, and the underscore in identifiers. Against the rendered pages: the gallery book's three `decl` blocks, 479 characters, 0 mismatches; every program in `recitations.agg` and `reproductions.agg`, 82,978 characters, 0 mismatches, where ruling 20 accepted 220. To rerun on aLL's committed `decl-words.json` once it lands.
- **Acceptance 3.** Every gallery project renders, exit 0, and `pdffonts` on every gallery PDF lists only the house faces.
- **A note on the grammar's identifier.** `decl.lark`'s `ID` is `[a-zA-Z][\._:~a-zA-Z0-9\-]*`, so the underscore is part of a name. The kit's identifier rule and aLL's `ID_BODY` both include it. The [decl] finding that aLL excluded it described the tokenizer of that day.
