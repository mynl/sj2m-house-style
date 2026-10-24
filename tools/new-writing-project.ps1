<#
.SYNOPSIS
Start a standalone note in the projects tree, or reinstall the house kit in the
current folder.

.DESCRIPTION
The create form, new-writing-project <folder>, sets up a standalone note as the
tree rules describe: the folder, the house kit by `quarto add`, a starter
document with the date stamp, render.ps1, style.py, pyproject.toml with
.python-version, a .gitignore carrying the data firewall, a CLAUDE.md stub, the
Python environment on the dev drive linked as .venv, and a git repository with
its first commit. Every check runs before anything is created. A failing step
stops the script with what was done so far and the commands that undo it;
there is no automatic rollback.

The create form refuses a folder that exists, whose parent does not, that lies
outside the tree, inside a Quarto project (a _quarto.yml in its parent or any
ancestor up to the tree) or inside a git repository, and an environment name
already taken.

The update form, new-writing-project -Update, reinstalls the kit by
`quarto add` in the current folder, which must already hold
_extensions\house\. It prints the installed and the kit's versions and the next
steps, a fresh render and a commit, and does neither.

The kit is the parent of this script's directory and the tree is the parent of
the kit. The environment root is the parent of the kit's own .venv link target,
as in check-house.ps1.

With no arguments, or with no folder, the script prints a short help.

.PARAMETER Path
The note's folder, relative to the current directory or absolute. Its last
component is the note's name, and names the document, <name>.qmd.

.PARAMETER Python
The Python version, default 3.14: the pin in .python-version and the floor in
requires-python.

.PARAMETER VenvName
The environment's folder name under the environment root, default the note's
name.

.PARAMETER Update
Reinstall the house kit in the current folder.

.PARAMETER DryRun
Run the checks and print every step and every derived value, changing nothing.

.EXAMPLE
new-writing-project notes\tail-dependence -DryRun

.EXAMPLE
new-writing-project D:\Projects\aggregate\notes\ruin-bounds -Python 3.13

.EXAMPLE
new-writing-project -Update
#>
[CmdletBinding(DefaultParameterSetName = 'Create')]
param(
    [Parameter(ParameterSetName = 'Create', Position = 0)]
    [string]$Path,
    [Parameter(ParameterSetName = 'Create')]
    [string]$Python = '3.14',
    [Parameter(ParameterSetName = 'Create')]
    [string]$VenvName,
    [Parameter(ParameterSetName = 'Update')]
    [switch]$Update,
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
$kit = Split-Path $PSScriptRoot -Parent
$tree = Split-Path $kit -Parent
$templates = Join-Path $PSScriptRoot 'templates\new-writing-project'

function Get-HouseVersion([string]$folder) {
    $yml = Join-Path $folder '_extensions\house\_extension.yml'
    if (-not (Test-Path -LiteralPath $yml)) { return $null }
    $line = Select-String -LiteralPath $yml -Pattern '^version:\s*(\S+)' | Select-Object -First 1
    if ($line) { $line.Matches[0].Groups[1].Value } else { $null }
}

# A native command reports failure only through its exit code.
function Invoke-Native([string]$what, [scriptblock]$command) {
    & $command
    if ($LASTEXITCODE) { throw "$what failed with exit code $LASTEXITCODE" }
}

$kitVersion = Get-HouseVersion $kit
$dry = if ($DryRun) { ' (dry run: nothing is changed)' } else { '' }

# ---------------------------------------------------------------- short help
if ($PSCmdlet.ParameterSetName -eq 'Create' -and -not $Path) {
    Write-Host @"
new-writing-project: start a standalone note in the projects tree, or reinstall its house kit.

  new-writing-project <folder> [-Python 3.14] [-VenvName <name>] [-DryRun]
      Create <folder> as a note: house kit, starter document with the date stamp,
      environment on the dev drive linked as .venv, style.py, .gitignore, CLAUDE.md,
      and a git repository with its first commit.

  new-writing-project -Update [-DryRun]
      Reinstall the house kit in the current folder, which must already have one.

  -DryRun shows every step and changes nothing.
  Full help: Get-Help $PSCommandPath -Full
"@
    exit 0
}

# --------------------------------------------------------------- update form
if ($Update) {
    $here = (Get-Location).ProviderPath.TrimEnd('\')
    Write-Host "new-writing-project -Update: reinstall the house kit in $here$dry"
    if (-not (Get-Command quarto -ErrorAction SilentlyContinue)) {
        Write-Host 'quarto is not on PATH.'
        exit 1
    }
    if ($here -eq $kit) {
        Write-Host "$here is the kit itself: -Update would copy the kit onto itself. Run it in a project or note."
        exit 1
    }
    $installed = Get-HouseVersion $here
    if (-not $installed) {
        Write-Host "No house kit in ${here}: -Update reinstalls an existing kit. Run it in the folder that holds _extensions\house\, or create a note with new-writing-project <folder>."
        exit 1
    }
    Write-Host "  house kit $installed here, $kitVersion at $kit"
    if ($installed -eq $kitVersion) {
        Write-Host '  the versions match; reinstalling anyway, which repairs a damaged copy'
    }
    if ($DryRun) {
        Write-Host "  would run: quarto add $kit --no-prompt --quiet"
        Write-Host 'Dry run: nothing was changed.'
        exit 0
    }
    Write-Host "  quarto add $kit --no-prompt --quiet"
    quarto add $kit --no-prompt --quiet
    if ($LASTEXITCODE) {
        Write-Host "quarto add failed with exit code $LASTEXITCODE."
        exit 1
    }
    $now = Get-HouseVersion $here
    Write-Host "  installed $now"
    Write-Host 'Done. Next:'
    Write-Host '  render fresh: the freeze cache keys on a document''s source, not on the kit'
    Write-Host "  check the output, then commit _extensions\house\, for example"
    Write-Host "    git add _extensions/house; git commit -m `"update the house kit to $now`""
    exit 0
}

# --------------------------------------------------------------- create form
$note = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path).TrimEnd('\', '/')
$name = Split-Path $note -Leaf
$parent = Split-Path $note -Parent
if (-not $VenvName) { $VenvName = $name }
$document = "$name.qmd"

$problems = [System.Collections.Generic.List[string]]::new()
$validName = '^[A-Za-z0-9][A-Za-z0-9._-]*$'

$own = Get-Item (Join-Path $kit '.venv') -Force -ErrorAction SilentlyContinue
if ($own -and $own.LinkType) {
    $venvRoot = Split-Path ([string]$own.Target) -Parent
    $venv = Join-Path $venvRoot $VenvName
}
else {
    $venv = "<environment root>\$VenvName"
    $problems.Add("no .venv link in $kit to derive the environment root from")
}

Write-Host "new-writing-project: create a note$dry"
Write-Host "  house kit    $kitVersion at $kit"
Write-Host "  note         $note"
Write-Host "  document     $document"
Write-Host "  environment  $venv, Python $Python"

$tools = foreach ($tool in 'quarto', 'uv', 'git') {
    if (Get-Command $tool -ErrorAction SilentlyContinue) { $tool }
    else { $problems.Add("$tool is not on PATH") }
}
$versions = @()
if ('quarto' -in $tools) { $versions += "quarto $(quarto --version)" }
if ('uv' -in $tools) { $versions += "uv $((uv --version) -split ' ' | Select-Object -Index 1)" }
if ('git' -in $tools) { $versions += "git $((git --version) -replace '^git version ', '')" }

if ($name -notmatch $validName) { $problems.Add("the name '$name' must match $validName") }
if ($VenvName -notmatch $validName) { $problems.Add("the environment name '$VenvName' must match $validName") }
if ($Python -notmatch '^\d+\.\d+(\.\d+)?$') { $problems.Add("-Python '$Python' is not a version such as 3.14") }
if (Test-Path -LiteralPath $note) { $problems.Add("$note already exists") }
$parentExists = Test-Path -LiteralPath $parent -PathType Container
if (-not $parentExists) { $problems.Add("the parent $parent does not exist; the script does not create parents") }
$underTree = $note.StartsWith("$tree\", [StringComparison]::OrdinalIgnoreCase)
if (-not $underTree) { $problems.Add("$note is outside the tree $tree") }
if ($underTree) {
    # Quarto treats a folder under a _quarto.yml as part of that project, so
    # a note there would be rendered as one of its pages.
    $ancestor = $parent
    while ($ancestor -and $ancestor.StartsWith($tree, [StringComparison]::OrdinalIgnoreCase)) {
        $project = Join-Path $ancestor '_quarto.yml'
        if (Test-Path -LiteralPath $project) { $problems.Add("$note would sit inside the Quarto project at $project") }
        $ancestor = Split-Path $ancestor -Parent
    }
}
if ($parentExists -and 'git' -in $tools) {
    $repository = git -C $parent rev-parse --show-toplevel 2>$null
    if (-not $LASTEXITCODE) { $problems.Add("$parent is inside the git repository at $($repository -replace '/', '\'); git init would nest one in it") }
}
if ($venvRoot -and (Test-Path -LiteralPath $venv)) { $problems.Add("the environment $venv already exists; pass -VenvName") }
$developerMode = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock' `
    -Name AllowDevelopmentWithoutDevLicense -ErrorAction SilentlyContinue).AllowDevelopmentWithoutDevLicense -eq 1
$elevated = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not ($developerMode -or $elevated)) { $problems.Add('symbolic links need Developer Mode or an elevated shell') }

if ($problems.Count) {
    Write-Host '[1/8] checks failed; nothing was created:'
    $problems | ForEach-Object { Write-Host "  $_" }
    exit 1
}
Write-Host "[1/8] checks: $($versions -join ', '); folder is new; not inside a Quarto project or a git repository; environment name free; links allowed"

# Template, then the file it becomes. Three carry other names in the kit,
# where their real names would act on the house-style repository itself.
$files = [ordered]@{
    'note.qmd'                = $document
    'style.py'                = 'style.py'
    '_stamp.yml'              = '_stamp.yml'
    'render.ps1'              = 'render.ps1'
    'pyproject.template.toml' = 'pyproject.toml'
    'python-version'          = '.python-version'
    'gitignore'               = '.gitignore'
    'CLAUDE.template.md'      = 'CLAUDE.md'
}
$values = [ordered]@{
    '{{name}}'   = $name
    '{{python}}' = $Python
    '{{venv}}'   = $venv
    '{{kit}}'    = $kit
    '{{date}}'   = Get-Date -Format 'yyyy-MM-dd'
}
$smokeTest = 'import style, aggregate; print(aggregate.__version__)'
$subject = "create $name from the house scaffold, kit $kitVersion"

if ($DryRun) {
    Write-Host "[2/8] would create $note"
    Write-Host "[3/8] would run quarto add $kit --no-prompt --quiet, installing $kitVersion"
    Write-Host '[4/8] would write, from the templates:'
    foreach ($template in $files.Keys) { Write-Host ('  {0,-24} -> {1}' -f $template, $files[$template]) }
    Write-Host "[5/8] would run uv sync with UV_PROJECT_ENVIRONMENT=$venv, then link .venv to it"
    Write-Host "[6/8] would run uv run python -c `"$smokeTest`""
    Write-Host "[7/8] would run git init, git add ., git commit -m `"$subject`""
    Write-Host '[8/8] would print the summary and the next steps'
    Write-Host 'Dry run: nothing was changed.'
    exit 0
}

$done = [System.Collections.Generic.List[string]]::new()
$savedEnvironment = $env:UV_PROJECT_ENVIRONMENT
Push-Location -LiteralPath $parent
try {
    Write-Host "[2/8] creating $note"
    New-Item -ItemType Directory -Path $note | Out-Null
    Set-Location -LiteralPath $note
    $done.Add("created $note")

    Write-Host "[3/8] installing the house kit: quarto add $kit --no-prompt --quiet"
    Invoke-Native 'quarto add' { quarto add $kit --no-prompt --quiet }
    $installed = Get-HouseVersion $note
    Write-Host "  installed $installed"
    $done.Add("installed the kit $installed")
    $subject = "create $name from the house scaffold, kit $installed"

    Write-Host '[4/8] writing the files'
    $utf8 = [System.Text.UTF8Encoding]::new($false)
    foreach ($template in $files.Keys) {
        $text = [System.IO.File]::ReadAllText((Join-Path $templates $template))
        foreach ($key in $values.Keys) { $text = $text.Replace($key, $values[$key]) }
        [System.IO.File]::WriteAllText((Join-Path $note $files[$template]), $text, $utf8)
        Write-Host "  $($files[$template])"
    }
    $done.Add('wrote the files')

    # uv cannot build an environment through a link whose target does not
    # exist, so it builds at the target first and the link follows.
    Write-Host "[5/8] building the environment at $venv (uv sync), then linking .venv to it"
    $env:UV_PROJECT_ENVIRONMENT = $venv
    Invoke-Native 'uv sync' { uv sync --quiet }
    $done.Add("built the environment $venv")
    # Cleared, not restored, until the end: a value set in the session would
    # send the smoke test's uv run past the link it is meant to prove.
    Remove-Item Env:UV_PROJECT_ENVIRONMENT
    New-Item -ItemType SymbolicLink -Path (Join-Path $note '.venv') -Target $venv | Out-Null
    $pythonVersion = (& (Join-Path $venv 'Scripts\python.exe') --version) -replace '^Python ', ''
    Write-Host "  Python $pythonVersion"
    $done.Add('linked .venv')

    Write-Host "[6/8] smoke test through the link: uv run python -c `"$smokeTest`""
    $aggregateVersion = uv run --quiet python -c $smokeTest
    if ($LASTEXITCODE) { throw "the smoke test failed with exit code $LASTEXITCODE" }
    Write-Host "  style imports the kit; aggregate $aggregateVersion"

    Write-Host "[7/8] git init, git add ., git commit -m `"$subject`""
    Invoke-Native 'git init' { git init --quiet }
    # Under core.autocrlf, git warns once per file that its LF line endings
    # will become CRLF; safecrlf off drops the warnings and stores the same.
    Invoke-Native 'git add' { git -c core.safecrlf=false add . }
    # The kit must be whole in the repository, or the note does not build from
    # a clone; only its __pycache__ may be ignored.
    $ignored = @(git ls-files --others --ignored --exclude-standard _extensions/house |
        Where-Object { $_ -notmatch '(^|/)__pycache__/' })
    if ($ignored.Count) { throw ".gitignore excludes part of the kit: $($ignored -join ', ')" }
    Invoke-Native 'git commit' { git commit --quiet -m $subject }
    $done.Add('made the first commit')

    Write-Host '[8/8] summary'
    Write-Host "  note         $note"
    Write-Host "  document     $document"
    Write-Host "  environment  $venv, linked as .venv, Python $pythonVersion"
    Write-Host "  house kit    $installed"
    Write-Host "  aggregate    $aggregateVersion"
    Write-Host "  git          $(git log --oneline -1)"
    Write-Host 'Done. Next:'
    Write-Host "  cd $note"
    Write-Host "  set the title in $document"
    Write-Host "  .\render.ps1 $document"
    Write-Host '  uv add <package> for anything more'
}
catch {
    Write-Host ''
    Write-Host "Stopped: $($_.Exception.Message)"
    Write-Host "Done so far: $(if ($done.Count) { $done -join '; ' } else { 'nothing' })"
    Write-Host 'To undo:'
    Write-Host "  Remove-Item -Recurse -Force '$venv'"
    Write-Host "  Remove-Item -Recurse -Force '$note'"
    exit 1
}
finally {
    if ($null -eq $savedEnvironment) { Remove-Item Env:UV_PROJECT_ENVIRONMENT -ErrorAction SilentlyContinue }
    else { $env:UV_PROJECT_ENVIRONMENT = $savedEnvironment }
    Pop-Location
}
