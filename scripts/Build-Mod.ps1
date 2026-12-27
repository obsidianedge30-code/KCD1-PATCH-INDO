# Build-Mod.ps1 v1 - Kingdom Come: Deliverance 1 (GOG)
# Translate By Muhammad Akbar | Ig: MhmmdAkbar22
# Packs KCD_ID_Work\english_id_final\*.xml into english_xml.pak (ZIP)
# and installs to <GamePath>\Mods\KCD_ID_Translate\Localization\
# Original game files in Localization\ are NEVER touched. Existing mod pak is backed up (.bak-timestamp).
# Run: powershell -ExecutionPolicy Bypass -File .\Build-Mod.ps1 -DryRun   (simulation first)
[CmdletBinding()]
param(
  [string]$GamePath = "D:\Game Pc\Kingdom Come Deliverance",
  [switch]$DryRun
)
$ErrorActionPreference = "Stop"
$Here = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$FinalDir = Join-Path $Here "KCD_ID_Work\english_id_final"
$ModRoot = Join-Path $GamePath "Mods\KCD_ID_Translate"
$LocDir = Join-Path $ModRoot "Localization"
$DestPak = Join-Path $LocDir "english_xml.pak"
$Stamp = Get-Date -Format "yyyyMMdd-HHmmss"

function Plan([string]$m) { if ($DryRun) { Write-Host "[DRY-RUN] $m" } else { Write-Host $m } }

$xmls = @(Get-ChildItem $FinalDir -Recurse -Filter *.xml -ErrorAction SilentlyContinue)
if ($xmls.Count -eq 0) { throw "No XML in $FinalDir. Run Gabung-Final.py first." }
Write-Host "Final XML files: $($xmls.Count)"
Plan "Build pak from $FinalDir -> $DestPak"

$tmpPak = Join-Path $env:TEMP "kcd_id_english_xml.pak"
if (-not $DryRun) {
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  Remove-Item $tmpPak -ErrorAction SilentlyContinue
  [System.IO.Compression.ZipFile]::CreateFromDirectory($FinalDir, $tmpPak)
  Write-Host "Built: $tmpPak ($((Get-Item $tmpPak).Length) bytes)"
  New-Item -ItemType Directory -Force $LocDir | Out-Null
  if (Test-Path $DestPak) {
    $bak = "$DestPak.bak-$Stamp"
    Copy-Item $DestPak $bak
    Write-Host "Backup old mod pak: $bak"
  }
  Copy-Item $tmpPak $DestPak -Force
  Write-Host "Installed: $DestPak"
}

$manifest = Join-Path $ModRoot "mod.manifest"
if (-not (Test-Path $manifest)) {
  Plan "Create mod.manifest in $ModRoot"
  if (-not $DryRun) {
    New-Item -ItemType Directory -Force $ModRoot | Out-Null
    @(
      '<?xml version="1.0" encoding="UTF-8"?>',
      '<kcd_mod>',
      '  <info>',
      '    <name>KCD Indonesian Translation</name>',
      '    <description>Translate By Muhammad Akbar | Ig: MhmmdAkbar22 - fan localization EN to ID</description>',
      '    <author>Muhammad Akbar</author>',
      '    <version>0.1.0</version>',
      '  </info>',
      '</kcd_mod>'
    ) | Out-File $manifest -Encoding UTF8
  }
} else {
  Plan "mod.manifest already exists, kept."
}
Write-Host "DONE. Launch the game with English text language (pak content is Indonesian)."
Write-Host "Uninstall: delete folder $ModRoot"
