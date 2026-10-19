"""Check that decl.xml lists exactly aggregate's DecL words, classed as aLL classes them.

Usage::

    uv run python tools/check_decl_xml.py

Reads the keyword and atom lists from ``_extensions/house/decl.xml`` and
compares them with ``aggregate.decl_words.decl_words()`` from the installed
aggregate. A word belongs in ``atoms`` when it is found only in the
``distortions`` group, and in ``keywords`` otherwise. Prints any difference
and exits 1, so a ``decl.xml`` left behind by an aggregate upgrade shows up
here. The rule is restated rather than imported from ``gen_decl_xml.py``, so
the check does not share a mistake with the generator.
"""
import re
import sys
from pathlib import Path

from aggregate.decl_words import decl_words

XML = Path(__file__).resolve().parent.parent / '_extensions' / 'house' / 'decl.xml'


def xml_lists(path=XML):
    """The keyword and atom lists in decl.xml, as sets."""
    text = path.read_text(encoding='utf-8')
    return tuple(set(re.findall(r'<item>(.*?)</item>',
                                re.search(rf'<list name="{name}">(.*?)</list>', text, re.S)[1]))
                 for name in ('keywords', 'atoms'))


def expected_lists():
    """The keyword and atom lists decl_words() implies."""
    groups = decl_words()
    others = {w for name, words in groups.items() if name != 'distortions' for w in words}
    return others, set(groups['distortions']) - others


def main():
    """Compare, print what differs, and return the exit code."""
    import aggregate
    bad = 0
    for name, have, want in zip(('keywords', 'atoms'), xml_lists(), expected_lists()):
        for label, words in (('missing', want - have), ('extra', have - want)):
            if words:
                bad += len(words)
                print(f'{name} {label}: {" ".join(sorted(words, key=str.lower))}')
        print(f'{name}: {len(have)} in decl.xml, {len(want)} from aggregate {aggregate.__version__}')
    print('decl.xml matches.' if not bad else
          f'decl.xml is out of date by {bad} word{"s" * (bad > 1)}: run tools/gen_decl_xml.py.')
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
