<#
.SYNOPSIS
Install the working kit into each gallery project and render it.

.DESCRIPTION
The gallery is the kit's acceptance test: an article, a book, a deck and a
note, each rendered through the kit exactly as a project in the tree would be.
Each one first receives a fresh copy of the kit by `quarto add`, the same route
a real project takes, so a render always shows the kit as it stands in the
working tree. The copies are gitignored.

Python runs in this repository's environment: the `.venv` link beside
pyproject.toml, or UV_PROJECT_ENVIRONMENT when it is set.

.PARAMETER Only
Render only the named gallery projects (article, book, deck, note).

.EXAMPLE
.\tools\render-gallery.ps1
.\tools\render-gallery.ps1 -Only deck
#>
param([string[]]$Only)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent

$environment = if ($env:UV_PROJECT_ENVIRONMENT) { $env:UV_PROJECT_ENVIRONMENT } else { Join-Path $root '.venv' }
$python = if ($IsWindows) { Join-Path $environment 'Scripts\python.exe' } else { Join-Path $environment 'bin/python' }
if (-not (Test-Path $python)) {
    Write-Error "No environment at $environment. Run 'uv sync' in $root first."
}
$env:QUARTO_PYTHON = $python

$projects = Get-ChildItem (Join-Path $root 'gallery') -Directory
# Under `pwsh -File`, `-Only article,deck` arrives as one string, not a list.
if ($Only) {
    $Only = $Only -split ','
    $projects = $projects | Where-Object Name -in $Only
    if (-not $projects) { Write-Error "No gallery project named $($Only -join ', ')." }
}

$failed = @()
foreach ($project in $projects) {
    Push-Location $project.FullName
    try {
        Write-Host "== $($project.Name): installing the kit"
        quarto add $root --no-prompt --quiet
        if ($LASTEXITCODE) { throw "quarto add failed in $($project.Name)" }
        Write-Host "== $($project.Name): rendering"
        # A directory with a _quarto.yml is a project and renders whole. One
        # without is a standalone note, and each document renders on its own.
        if (Test-Path '_quarto.yml') {
            quarto render
            if ($LASTEXITCODE) { $failed += $project.Name }
        }
        else {
            foreach ($document in Get-ChildItem *.qmd) {
                quarto render $document.Name
                if ($LASTEXITCODE) { $failed += "$($project.Name)/$($document.Name)" }
            }
        }
    }
    finally { Pop-Location }
}
if ($failed) { Write-Error "Render failed: $($failed -join ', ')" }
Write-Host 'Gallery rendered.'
