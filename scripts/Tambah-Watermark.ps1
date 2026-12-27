# Tambah-Watermark.ps1 v1 - Kingdom Come: Deliverance 1 (GOG)
# Translate By Muhammad Akbar | Ig: MhmmdAkbar22
# Prepends the translator watermark to the credits legal block in
# english_id_final\text_ui_menus.xml, rebuilds english_xml.pak, backs up and
# installs it to both Mods\KCD_ID_Translate\Localization\ and game Localization\.
# Game original Localization pak is backed up first (.bak-timestamp). Legal text itself is unchanged.
[CmdletBinding()]
param([string]$GamePath = "D:\Game Pc\Kingdom Come Deliverance")
$ErrorActionPreference = "Stop"
$Here = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$FinalDir = Join-Path $Here "KCD_ID_Work\english_id_final"
$MenusXml = Join-Path $FinalDir "text_ui_menus.xml"
$Watermark = "Translate By Muhammad Akbar | Ig: MhmmdAkbar22"
$Stamp = Get-Date -Format "yyyyMMdd-HHmmss"
if (-not (Test-Path $MenusXml)) { throw "Not found: $MenusXml (run Gabung-Final.py first)" }

$doc = New-Object System.Xml.XmlDocument
$doc.PreserveWhitespace = $true
$doc.Load($MenusXml)
$rows = $doc.SelectNodes("//Row")
$patched = $false
foreach ($row in $rows) {
  $cells = $row.SelectNodes("Cell")
  if ($cells.Count -lt 3) { continue }
  $key = $cells[0].InnerText
  $en = $cells[1].InnerText
  if ($key -eq "cr_content_legal_only_pc_xbox" -or $en.StartsWith("Published 2018 by Deep Silver")) {
    if (-not $cells[2].InnerText.StartsWith($Watermark)) {
      $cells[2].InnerText = $Watermark + "`n`n" + $cells[2].InnerText
    }
    $patched = $true
    break
  }
}
if (-not $patched) { throw "Credits legal row not found in text_ui_menus.xml" }
$doc.Save($MenusXml)
Write-Host "Watermark patched into credits legal block."

Add-Type -AssemblyName System.IO.Compression.FileSystem
$tmpPak = Join-Path $env:TEMP "kcd_id_english_xml.pak"
Remove-Item $tmpPak -ErrorAction SilentlyContinue
[System.IO.Compression.ZipFile]::CreateFromDirectory($FinalDir, $tmpPak)

$gamePak = Join-Path $GamePath "Localization\english_xml.pak"
Copy-Item $gamePak "$gamePak.bak-$Stamp"
Copy-Item $tmpPak $gamePak -Force
Write-Host "Installed to game Localization (backup: english_xml.pak.bak-$Stamp)"

$modLoc = Join-Path $GamePath "Mods\KCD_ID_Translate\Localization"
New-Item -ItemType Directory -Force $modLoc | Out-Null
Copy-Item $tmpPak (Join-Path $modLoc "english_xml.pak") -Force
Write-Host "Installed to Mods\KCD_ID_Translate\Localization"
Write-Host "DONE. Launch the game, open Kredit, scroll to the legal block at the end."
