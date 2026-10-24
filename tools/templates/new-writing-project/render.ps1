# Render one note in this folder with its build in the title block.
#
#   .\render.ps1 {{name}}.qmd
#
# The date line carries the render time and the aggregate version. When the
# environment imports aggregate from a git checkout rather than a release, the
# line adds the short commit, with `+` when that tree is dirty; pyproject.toml
# installs the release from PyPI, so the version alone identifies a printout.
#
# The note sets `date: now` and lists _stamp.yml under metadata-files. Quarto
# formats the date from `date-format` before pandoc runs, so `-M date-format`
# and `-M date` on the command line have no effect (tested 2026-10-22, Quarto
# 1.10.18); the format has to arrive through a metadata file, as in the
# reproductions book. A standalone note fails to render when a listed metadata
# file is missing, so _stamp.yml always exists: this script writes the build
# stamp into it for the render and restores the resting copy afterwards.
# Square brackets are dayjs's escape for literal text.
#
# The environment is this folder's own, defined by pyproject.toml. .venv is a
# link to it on the dev drive; `uv sync` builds or refreshes it.
param([Parameter(Mandatory = $true)][string]$File)

$python = Join-Path $PSScriptRoot '.venv\Scripts\python.exe'
if (-not (Test-Path $python)) {
    Write-Error "No environment at $python. Run uv sync in $PSScriptRoot."
    exit 1
}
$env:QUARTO_PYTHON = $python

$version, $source = & $python -c @'
import pathlib, aggregate
print(aggregate.__version__)
print(pathlib.Path(aggregate.__file__).resolve().parent)
'@
$build = "aggregate $version"
$hash = git -C $source rev-parse --short HEAD 2>$null
if ($hash) {
    if (git -C $source status --porcelain) { $hash = "$hash+" }
    $build = "$build, commit $hash"
}

$stamp = Join-Path $PSScriptRoot '_stamp.yml'
$resting = Get-Content -Raw $stamp
Push-Location $PSScriptRoot
try {
    Set-Content -Path $stamp -Encoding utf8 -NoNewline `
        -Value "date-format: `"YYYY-MM-DD HH:mm [$build]`"`n"
    quarto render $File
}
finally {
    Set-Content -Path $stamp -Encoding utf8 -NoNewline -Value $resting
    Pop-Location
}
