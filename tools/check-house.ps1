<#
.SYNOPSIS
Report how every Quarto project in the projects tree stands against the house kit.

.DESCRIPTION
Read only. Walks the tree that holds this repository (the parent of
house-style) and reports three things:

  1. Every Quarto project and standalone note, with the house version it has
     installed against the kit's own version: current, behind, ahead, or none.
     A project is a directory holding a _quarto.yml; a standalone note is a
     directory holding .qmd files with no _quarto.yml in it or above it.
  2. Every .venv that is not a symbolic link into the shared environment root.
     The root is derived from this repository's own .venv link, whose target
     sits in it; pass -VenvRoot where that link is missing.
  3. Every live reference to a retired preamble (prefob*.tex, agg-beamer.tex,
     beamer-style.tex) in a _quarto*.yml, .qmd or .tex file, and every .tex
     file still carrying a Pygments \PY macro block. A .tex file beside a
     .qmd of the same name is rendered output and is not read.

It never descends into Websites\, KOG-blog\, sell-sheet\, art-manufacturing\,
Hacks\ or DOOB-setup\, which the house does not govern, nor into build
output, caches, .git or an environment.
Exits 1 when anything is behind, stray or still referenced, and 0 otherwise.

.PARAMETER Root
The tree to walk. Defaults to the directory that holds this repository.

.PARAMETER VenvRoot
The directory every .venv link should point into. Defaults to the parent of
this repository's own .venv link target.

.EXAMPLE
.\tools\check-house.ps1
#>
param(
    [string]$Root,
    [string]$VenvRoot
)

$ErrorActionPreference = 'Stop'
$kit = Split-Path $PSScriptRoot -Parent
if (-not $Root) { $Root = Split-Path $kit -Parent }
$Root = (Resolve-Path $Root).Path

function Get-HouseVersion([string]$extensionDirectory) {
    $yml = Join-Path $extensionDirectory '_extension.yml'
    if (-not (Test-Path $yml)) { return $null }
    $line = Select-String -Path $yml -Pattern '^version:\s*(\S+)' | Select-Object -First 1
    if ($line) { [version]$line.Matches[0].Groups[1].Value } else { $null }
}

$kitVersion = Get-HouseVersion (Join-Path $kit '_extensions\house')

if (-not $VenvRoot) {
    $own = Get-Item (Join-Path $kit '.venv') -ErrorAction SilentlyContinue
    if ($own -and $own.LinkType) { $VenvRoot = Split-Path ([string]$own.Target) -Parent }
}
if (-not $VenvRoot) { Write-Error "No .venv link in $kit to derive the environment root from; pass -VenvRoot." }
$VenvRoot = $VenvRoot.TrimEnd('\', '/')

# Never governed by the house: ruling 8 of dev\done\plan-house-style.md, and the
# documents Steve kept out at review (2026-10-18).
$outOfScope = @('Websites', 'KOG-blog', 'sell-sheet', 'art-manufacturing', 'Hacks', 'DOOB-setup')
# Never worth reading: build output, caches, version control, environments.
$pruned = @('.git', '.ipynb_checkpoints', '.quarto', '.venv', '_book', '_extensions', '_freeze',
            '_output', '_site', '__pycache__', 'node_modules', 'site_libs', 'tmp')

$projects = [System.Collections.Generic.List[object]]::new()
$strays = [System.Collections.Generic.List[string]]::new()
$references = [System.Collections.Generic.List[string]]::new()
$retired = 'prefob[\w-]*\.tex|agg-beamer\.tex|beamer-style\.tex'

function Visit([System.IO.DirectoryInfo]$directory, [bool]$insideProject) {
    $files = @($directory.GetFiles())
    $isProject = [bool]($files | Where-Object Name -eq '_quarto.yml')
    $hasQmd = [bool]($files | Where-Object Extension -eq '.qmd')
    $isNote = $hasQmd -and -not $isProject -and -not $insideProject

    if (($isProject -or $isNote) -and $directory.FullName -notlike "$kit*") {
        $installed = Get-HouseVersion (Join-Path $directory.FullName '_extensions\house')
        $status = if (-not $installed) { 'none' }
                  elseif ($installed -lt $kitVersion) { 'behind' }
                  elseif ($installed -gt $kitVersion) { 'ahead' }
                  else { 'current' }
        $projects.Add([pscustomobject]@{
            Project = $directory.FullName.Substring($Root.Length).TrimStart('\')
            Kind    = if ($isProject) { 'project' } else { 'note' }
            House   = if ($installed) { "$installed" } else { '' }
            Status  = $status
        })
    }

    $venv = Join-Path $directory.FullName '.venv'
    if (Test-Path $venv) {
        $item = Get-Item $venv -Force
        $target = if ($item.LinkType) { [string]$item.Target } else { '' }
        if (-not $item.LinkType -or -not $target.StartsWith("$VenvRoot\", [StringComparison]::OrdinalIgnoreCase)) {
            $what = if ($item.LinkType) { "links to $target" } else { 'is a real directory' }
            $strays.Add("$venv $what")
        }
    }

    foreach ($file in $files) {
        $name = $file.Name
        $live = $name -like '_quarto*.yml' -or $file.Extension -in '.qmd', '.tex'
        if (-not $live) { continue }
        # A .tex beside a .qmd of the same name is rendered output, not source.
        if ($file.Extension -eq '.tex' -and (Test-Path (Join-Path $directory.FullName "$($file.BaseName).qmd"))) { continue }
        $text = [System.IO.File]::ReadAllText($file.FullName)
        # Pandoc's own LaTeX output, kept by keep-tex or a book's latex
        # format, opens with this line; it is output, not source.
        if ($file.Extension -eq '.tex' -and $text.StartsWith('% Options for packages loaded elsewhere')) { continue }
        # A file named in a comment is history, not a reference: strip TeX
        # comments (an unescaped % to the end of the line) and YAML ones.
        $code = switch ($file.Extension) {
            '.tex' { [regex]::Replace($text, '(?m)(?<!\\)%.*$', '') }
            '.yml' { [regex]::Replace($text, '(?m)(^|\s)#.*$', '') }
            default { $text }
        }
        $relative = $file.FullName.Substring($Root.Length).TrimStart('\')
        foreach ($m in [regex]::Matches($code, $retired) | Select-Object -ExpandProperty Value -Unique) {
            if ($m -ne $name) { $references.Add("$relative names $m") }
        }
        if ($file.Extension -eq '.tex' -and $code -match '\\def\\PY#1#2') {
            $references.Add("$relative carries a \PY macro block")
        }
    }

    foreach ($sub in $directory.GetDirectories()) {
        if ($sub.Name -in $outOfScope -or $sub.Name -in $pruned -or $sub.Name -like '*_files') { continue }
        if ($sub.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
        Visit $sub ($insideProject -or $isProject)
    }
}

Visit (Get-Item $Root) $false

Write-Host "house kit $kitVersion at $kit"
Write-Host "environment root $VenvRoot"
Write-Host ''
Write-Host "== Quarto projects and notes under $Root"
$projects | Sort-Object Project | Format-Table -AutoSize | Out-String -Width 200 | Write-Host
Write-Host '== .venv that is not a link into the environment root'
if ($strays.Count) { $strays | ForEach-Object { Write-Host "  $_" } } else { Write-Host '  none' }
Write-Host ''
Write-Host '== retired preambles still referenced, and \PY macro blocks'
if ($references.Count) { $references | Sort-Object | ForEach-Object { Write-Host "  $_" } } else { Write-Host '  none' }

$problems = @($projects | Where-Object Status -in 'behind', 'none').Count + $strays.Count + $references.Count
exit [int]($problems -gt 0)
