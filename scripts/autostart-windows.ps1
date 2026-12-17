param(
  [switch]$Install,
  [switch]$Uninstall
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$startupDir = [Environment]::GetFolderPath('Startup')
$vbsPath = Join-Path $startupDir 'Aris.vbs'

if ($Uninstall) {
  if (Test-Path $vbsPath) {
    Remove-Item -Force $vbsPath
    Write-Output "Removed Aris startup entry: $vbsPath"
  } else {
    Write-Output "No Aris startup entry found."
  }
  exit 0
}

if ($Install) {
  if (-not (Test-Path (Join-Path $root 'node_modules'))) {
    Write-Error "node_modules not found. Run 'npm ci' in $root first."
  }
  $escapedRoot = $root.Replace('"', '""')
  $vbs = @"
Set shell = CreateObject("WScript.Shell")
shell.CurrentDirectory = "$escapedRoot"
shell.Run "cmd /c npm start", 0, False
"@
  Set-Content -Path $vbsPath -Value $vbs -Encoding ASCII
  Write-Output "Installed Aris startup entry: $vbsPath"
  Write-Output "Aris will now start automatically when you log in to Windows."
  exit 0
}

Write-Output "Usage: powershell -File scripts/autostart-windows.ps1 -Install | -Uninstall"
