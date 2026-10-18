"""The house style, for the Python a Quarto document runs.

This module ships inside the extension, so it travels with every project that
installs the kit. A project does not import it directly. Each keeps a thin
local module (``bookstyle.py``, ``paperstyle.py``, or ``style.py`` in a note)
which puts this directory on ``sys.path``, derived from its own ``__file__``,
imports ``house``, and adds only what is genuinely local.

``aggregate`` is imported lazily, inside the functions that need it, so a
project that does not use the package does not need it installed.
"""
from IPython.display import Markdown, display

__all__ = ['show']


def show(program, label=None):
    """Display a DecL program as a ``decl`` code block, colored as aLL colors it.

    The program reaches the page as a fenced ```` ```decl ```` block, published
    through ``display(Markdown(...))``. Quarto then colors it with the kit's
    ``decl.xml`` and ``house.theme``, exactly as it colors a fence typed into
    the document, in PDF, on a slide and on the web. No Pygments, and no ``\\PY``
    macros in the preamble.

    Parameters
    ----------
    program : str or object
        A program string, shown exactly as written, or an object built from
        DecL (``Aggregate``, ``Portfolio``, ``Distortion`` and the rest), whose
        canonical program is shown together with its ``hints{}`` clause.
    label : str, optional
        A short plain-text caption, set bold above the program.

    Raises
    ------
    ValueError
        If the program is empty, which for an object means it was constructed
        through its class rather than built from DecL.

    Notes
    -----
    A string is shown as authored, without a parse. The canonical form a parse
    writes back differs in places (``reinstatements 3 free`` comes back as a
    vector of charges, percentages resolve to decimals), and where the
    language as written is the point, canonicalizing it loses the point. The
    object form shows what the parser understood. Its ``trailer`` keeps
    ``hints{}``, which the library's default drops, so a page that says the
    grid inputs ride inside the program shows them doing so.
    """
    if isinstance(program, str):
        text = program.strip('\n').rstrip()
    else:
        text = program.format_program(fmt='text', trailer=('hints',)).strip('\n').rstrip()
    if not text.strip():
        name = getattr(program, 'name', '')
        raise ValueError(
            f'{type(program).__name__} {name!r} has no program to show; it was not '
            'built from DecL. Pass the program text, or drop the display.')
    head = f'**{label}**\n\n' if label else ''
    display(Markdown(f'{head}```decl\n{text}\n```'))
