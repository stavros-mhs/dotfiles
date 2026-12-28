# install.ps1: installs my apps with winget and puts their configs in place.
#
# Run from an admin PowerShell, in the repo folder:
#   powershell -ExecutionPolicy Bypass -File .\windows\install.ps1
#
#   -Plan            show what it would do, change nothing (no admin needed)
#   -With kanata,keepassxc  also install optional apps from apps.txt (comma-separated names);
#                    kanata's Colemak files are copied only with -With kanata
#   -ConfigsOnly     skip the apps, only copy the configs (no admin needed)
#
# Apps already installed are left alone. Each config the script replaces is backed up
# first to %LOCALAPPDATA%\dotfiles\backup\<date-time>\. Everything else is in README.md.
param([switch]$Plan, [string[]]$With, [switch]$ConfigsOnly)

$here = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
$With = @($With | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim().ToLower() } | Where-Object { $_ })
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole('Administrators')
if (-not $Plan -and -not $ConfigsOnly -and -not $isAdmin) {
    Write-Host 'Run this from an admin PowerShell (or add -Plan or -ConfigsOnly).' -ForegroundColor Red; exit 1
}

# Repo folder (relative to windows\)  ->  where the app reads it
$configs = [ordered]@{
    'git-bash\.minttyrc'            = "$env:USERPROFILE\.minttyrc"
    'git-bash\.bashrc'              = "$env:USERPROFILE\.bashrc"
    'git-bash\.bash_profile'        = "$env:USERPROFILE\.bash_profile"
    'git-bash\.inputrc'             = "$env:USERPROFILE\.inputrc"
    'git-bash\git-prompt.sh'        = "$env:USERPROFILE\.config\git\git-prompt.sh"
    'windows-terminal\settings.json' = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"
    'glazewm\config.yaml'           = "$env:USERPROFILE\.glzr\glazewm\config.yaml"
    'zebar\settings.json'           = "$env:USERPROFILE\.glzr\zebar\settings.json"
    'zebar\stavros-bar'             = "$env:USERPROFILE\.glzr\zebar\stavros-bar"
    'kanata\kanata.kbd'             = "$env:APPDATA\kanata\kanata.kbd"
    'kanata\colemak-on.ps1'         = "$env:APPDATA\kanata\colemak-on.ps1"
    'herdr\config.toml'             = "$env:APPDATA\herdr\config.toml"
    'fastfetch\config.jsonc'        = "$env:USERPROFILE\.config\fastfetch\config.jsonc"
}

$failed = 0

if (-not $ConfigsOnly) {
    Write-Host "`nApps" -ForegroundColor Cyan
    foreach ($line in Get-Content (Join-Path $here 'apps.txt')) {
        $words = @(($line -replace '#.*$', '').Trim() -split '\s+' | Where-Object { $_ })
        if (-not $words) { continue }
        $id = $words[0]
        $opt = $words | Where-Object { $_ -like 'optional:*' } | ForEach-Object { $_.Substring(9).ToLower() }
        if ($opt -and $With -notcontains $opt) { Write-Host "  ~ ${id}: optional, skipped (add -With $opt)"; continue }
        if (winget list --id $id -e --accept-source-agreements 2>$null | Select-String -SimpleMatch $id) { Write-Host "  = ${id}: already installed"; continue }
        if ($Plan) { Write-Host "  + ${id}: would install"; continue }
        $wargs = @('install', '--id', $id, '-e', '--silent', '--accept-source-agreements', '--accept-package-agreements')
        if ($words -contains 'arm64') { winget @wargs --architecture arm64 | Out-Null }
        if ($words -notcontains 'arm64' -or $LASTEXITCODE -ne 0) { winget @wargs | Out-Null }
        if ($LASTEXITCODE -eq 0) { Write-Host "  + ${id}: installed" -ForegroundColor Green }
        else { Write-Host "  ! ${id}: winget failed (exit code $LASTEXITCODE)" -ForegroundColor Red; $failed++ }
    }
}

Write-Host "`nConfigs" -ForegroundColor Cyan
$backup = Join-Path $env:LOCALAPPDATA ("dotfiles\backup\" + (Get-Date -Format 'yyyyMMdd-HHmmss'))
foreach ($src in $configs.Keys) {
    # kanata's files only come with kanata, so its Colemak remap never lands on a PC that didn't ask for it.
    if ($src -like 'kanata\*' -and $With -notcontains 'kanata') { continue }
    $from = Join-Path $here $src
    # A folder is copied file by file, so each file is compared and backed up on its own.
    $files = if (Test-Path $from -PathType Container) { Get-ChildItem $from -Recurse -File } else { Get-Item $from }
    foreach ($f in $files) {
        $to = $configs[$src] + $f.FullName.Substring($from.Length)
        if ((Test-Path $to) -and ((Get-FileHash $to).Hash -eq (Get-FileHash $f.FullName).Hash)) { Write-Host "  = ${to}: up to date"; continue }
        if ($Plan) { Write-Host "  + ${to}: would copy"; continue }
        try {
            if (Test-Path $to) {
                $keep = Join-Path $backup ($to -replace '^[A-Za-z]:\\', '')
                New-Item -ItemType Directory -Force -Path (Split-Path $keep) | Out-Null
                Copy-Item $to $keep
            }
            New-Item -ItemType Directory -Force -Path (Split-Path $to) | Out-Null
            Copy-Item $f.FullName $to -Force
            Write-Host "  + ${to}: copied" -ForegroundColor Green
        } catch { Write-Host "  ! ${to}: $($_.Exception.Message)" -ForegroundColor Red; $failed++ }
    }
}
if (Test-Path $backup) { Write-Host "`nReplaced configs were backed up to $backup" }

Write-Host ''
if ($failed) { Write-Host "DONE WITH $failed FAILURES" -ForegroundColor Red } else { Write-Host 'DONE' -ForegroundColor Green }
Write-Host 'Next: the manual steps in README.md.'
