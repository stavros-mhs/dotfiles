# Colemak on: starts kanata (Colemak-DH on the laptop keyboard).
#   -SignIn  quiet mode for sign-in: no messages.
# Never starts a second copy, and never starts while the Chocofi is plugged in,
# because kanata would remap the Chocofi's letters a second time.
# Off switch: hold Left Ctrl + Space + Esc.
param([switch]$SignIn)
$ErrorActionPreference = 'SilentlyContinue'
$dir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
$cfg = Join-Path $dir 'kanata.kbd'
$kdir = Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Packages\jtroo.kanata_gui_Microsoft.Winget.Source_8wekyb3d8bbwe'
$arch = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'arm64' } else { 'x64' }
$exe = Join-Path $kdir "kanata_windows_gui_winIOv2_$arch.exe"
$chocofiId = 'VID_4653&PID_0001'   # Chocofi (shows as "Corne" in Windows)
$log = Join-Path $dir 'colemak-on.log'

function Say($text) {
    if (-not $SignIn) { (New-Object -ComObject WScript.Shell).Popup($text, 4, 'Colemak', 64) | Out-Null }
}
function Note($text) {
    "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') $text" | Add-Content $log
    # keep the log short
    $lines = Get-Content $log; if ($lines.Count -gt 200) { $lines | Select-Object -Last 100 | Set-Content $log }
}

if (Get-Process -Name 'kanata*') { Note 'already running'; Say 'Colemak is already on.'; exit 0 }

$chocofi = Get-CimInstance Win32_PnPEntity -Filter "PNPClass='Keyboard'" | Where-Object { $_.PNPDeviceID -like "*$chocofiId*" }
if ($chocofi) { Note 'Chocofi connected - not started'; Say 'The Chocofi is plugged in, so Colemak stays off.'; exit 0 }

if (-not (Test-Path $exe)) { Note "kanata not found: $exe"; Say 'Kanata was not found.'; exit 0 }
Start-Process -FilePath $exe -ArgumentList @('-c', "`"$cfg`"") -WorkingDirectory $dir
Note ($(if ($SignIn) { 'started at sign-in' } else { 'started' }))
exit 0
