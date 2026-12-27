# Paket-Rilis.ps1 v1 - Kingdom Come: Deliverance 1 (GOG)
# Translate By Muhammad Akbar | Ig: MhmmdAkbar22
# Builds KCD1_ID_Release.zip next to this script:
#   README.md, Pasang-ID.ps1, Mods\KCD_ID_Translate\mod.manifest,
#   Mods\KCD_ID_Translate\Localization\english_xml.pak  (built from english_id_final)
# Original game files are not modified by this script.
[CmdletBinding()]
param()
$ErrorActionPreference = "Stop"
$Here = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$Work = Join-Path $Here "KCD_ID_Work"
$FinalDir = Join-Path $Work "english_id_final"
$Staging = Join-Path $Work "release_staging"
$ZipPath = Join-Path $Here "KCD1_ID_Release.zip"
$ModLoc = Join-Path $Staging "Mods\KCD_ID_Translate\Localization"
$ModRoot = Join-Path $Staging "Mods\KCD_ID_Translate"

$xmls = @(Get-ChildItem $FinalDir -Recurse -Filter *.xml -ErrorAction SilentlyContinue)
if ($xmls.Count -eq 0) { throw "No XML in $FinalDir. Run Gabung-Final.py first." }

if (Test-Path $Staging) { Remove-Item $Staging -Recurse -Force }
New-Item -ItemType Directory -Force $ModLoc | Out-Null

Add-Type -AssemblyName System.IO.Compression.FileSystem
$pakPath = Join-Path $ModLoc "english_xml.pak"
[System.IO.Compression.ZipFile]::CreateFromDirectory($FinalDir, $pakPath)
Write-Host "Pak built: $pakPath ($((Get-Item $pakPath).Length) bytes, $($xmls.Count) XML files)"

$readme = @'
# Kingdom Come: Deliverance 1 - Terjemahan Indonesia (Fan Mod)

Translate By Muhammad Akbar | Ig: MhmmdAkbar22

Fan localization (EN to ID) for Kingdom Come: Deliverance 1 (GOG/Steam, CryEngine).
This package contains translated text tables only. It does NOT contain original game files.

## Install (recommended, proven method)
1. Run: powershell -ExecutionPolicy Bypass -File .\Pasang-ID.ps1
   (the script backs up the original english_xml.pak to english_xml.pak.bak-TIMESTAMP first)
2. Launch the game normally with text language English. Menu and subtitles show Indonesian.
3. To uninstall/restore: powershell -ExecutionPolicy Bypass -File .\Pasang-ID.ps1 -Restore

Alternative mod-folder method: copy the Mods folder next to the game exe
(GameFolder\Mods\KCD_ID_Translate). Some setups may need the -devmode launch argument.

## Status
- Bulk machine-translation draft (Google) for all 10 text tables, placeholder-safe.
- Manual polishing: main-system messages and part of the dialogue (see project repo).
- Font: original Latin font renders Indonesian text fine in testing so far.
- Known cosmetic issue in the original game: one DLC menu label shows @ui_DLCs.

Kingdom Come: Deliverance is a trademark of Warhorse Studios / Deep Silver.
Unofficial fan project, not affiliated. Original copyright notices are preserved.
'@
$readme | Out-File (Join-Path $Staging "README.md") -Encoding UTF8

$pasangLines = @(
'# Pasang-ID.ps1 - installer (direct pak method with automatic backup)',
'# Translate By Muhammad Akbar | Ig: MhmmdAkbar22',
'[CmdletBinding()]',
'param([string]$GamePath = "", [switch]$Restore)',
'$ErrorActionPreference = "Stop"',
'if (-not $GamePath) { $GamePath = $PSScriptRoot }',
'$Dst = Join-Path $GamePath "Localization\english_xml.pak"',
'$Src = Join-Path $PSScriptRoot "Mods\KCD_ID_Translate\Localization\english_xml.pak"',
'if ($Restore) {',
'  $bak = Get-ChildItem "$Dst.bak-*" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1',
'  if (-not $bak) { throw "No backup found next to $Dst" }',
'  Copy-Item $bak.FullName $Dst -Force',
'  Write-Host "Restored original pak from $($bak.Name)"',
'  exit 0',
'}',
'if (-not (Test-Path $Src)) { throw "Pak not found: $Src" }',
'$stamp = Get-Date -Format "yyyyMMdd-HHmmss"',
'Copy-Item $Dst "$Dst.bak-$stamp"',
'Copy-Item $Src $Dst -Force',
'Write-Host "Installed Indonesian pak. Original backed up as english_xml.pak.bak-$stamp"',
'Write-Host "Restore anytime with: Pasang-ID.ps1 -Restore"'
)
$pasangLines | Out-File (Join-Path $Staging "Pasang-ID.ps1") -Encoding UTF8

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
) | Out-File (Join-Path $ModRoot "mod.manifest") -Encoding UTF8

Remove-Item $ZipPath -ErrorAction SilentlyContinue
[System.IO.Compression.ZipFile]::CreateFromDirectory($Staging, $ZipPath)
Write-Host "Release zip: $ZipPath ($((Get-Item $ZipPath).Length) bytes)"
$zip = [System.IO.Compression.ZipFile]::OpenRead($ZipPath)
foreach ($e in $zip.Entries) { Write-Host "  $($e.FullName) ($($e.Length) bytes)" }
$zip.Dispose()
Write-Host "DONE. Upload KCD1_ID_Release.zip to GitHub/Nexus as the release file."
