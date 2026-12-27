# Kingdom Come: Deliverance 1 — Master Installer Terjemahan Indonesia
# Translate By Muhammad Akbar | Ig: MhmmdAkbar22
# Mode: Build | Install | Uninstall | Validate   Tambah -DryRun untuk simulasi.
# File asli game di Localization\ TIDAK ditimpa; hasil masuk Mods\KCD_ID_Translate\
[CmdletBinding()]
param(
  [string]$GamePath = "D:\Game Pc\Kingdom Come Deliverance",
  [ValidateSet("Build","Install","Uninstall","Validate")][string]$Mode = "Validate",
  [string]$SourceXml = "",
  [switch]$DryRun
)
$ErrorActionPreference = "Stop"
$ModName  = "KCD_ID_Translate"
$PakName  = "english_xml.pak"
$Root     = Split-Path $PSScriptRoot -Parent
if (-not $SourceXml) { $SourceXml = Join-Path $Root "source_xml\english_id" }
$ModRoot  = Join-Path $GamePath "Mods\$ModName"
$DestPak  = Join-Path $ModRoot "Localization\$PakName"
$BuiltPak = Join-Path $Root "build\$PakName"
$Stamp    = Get-Date -Format "yyyyMMdd-HHmmss"

function Plan([string]$msg) { if ($DryRun) { Write-Host "[DRY-RUN] $msg" } else { Write-Host $msg } }
function Backup-IfExists([string]$path) {
  if (Test-Path $path) {
    $bak = "$path.bak-$Stamp"
    if ($DryRun) { Plan "backup: $path -> $bak" } else { Copy-Item $path $bak; Write-Host "Backup: $bak" }
  }
}

switch ($Mode) {
  "Validate" {
    $origPak = Join-Path $GamePath "Localization\$PakName"
    Write-Host "GamePath : $GamePath"
    Write-Host "Pak asli : $origPak  (ada: $(Test-Path $origPak))"
    $xmls = @(Get-ChildItem $SourceXml -Filter *.xml -ErrorAction SilentlyContinue)
    Write-Host "XML ID   : $($xmls.Count) file di $SourceXml"
    foreach ($f in $xmls) {
      try { [xml](Get-Content $f.FullName -Raw -Encoding UTF8) | Out-Null; Write-Host "  OK XML: $($f.Name)" }
      catch { Write-Host "  RUSAK : $($f.Name) - $($_.Exception.Message)" }
    }
    Write-Host "Lanjut cek tag: python scripts\Validate-Tags.py source_xml\english_original source_xml\english_id"
  }
  "Build" {
    $xmls = @(Get-ChildItem $SourceXml -Filter *.xml)
    if ($xmls.Count -eq 0) { throw "Tidak ada .xml di $SourceXml" }
    Plan "Build $PakName dari $($xmls.Count) XML -> $BuiltPak"
    if (-not $DryRun) {
      New-Item -ItemType Directory -Force (Split-Path $BuiltPak -Parent) | Out-Null
      $tmpZip = "$BuiltPak.zip"; Remove-Item $tmpZip -ErrorAction SilentlyContinue
      Compress-Archive -Path $xmls.FullName -DestinationPath $tmpZip
      Move-Item $tmpZip $BuiltPak -Force
      Write-Host "Build selesai: $BuiltPak"
    }
  }
  "Install" {
    if (-not (Test-Path $BuiltPak)) { throw "Belum ada build. Jalankan dulu: -Mode Build" }
    Plan "Install $BuiltPak -> $DestPak"
    if (-not $DryRun) {
      New-Item -ItemType Directory -Force (Split-Path $DestPak -Parent) | Out-Null
      Backup-IfExists $DestPak
      Copy-Item $BuiltPak $DestPak -Force
      foreach ($extra in @("mod.manifest","README.md")) {
        $src = Join-Path $Root "Mods\$ModName\$extra"
        if (Test-Path $src) { Copy-Item $src (Join-Path $ModRoot $extra) -Force }
      }
      Write-Host "Terpasang. Jalankan game, bahasa teks: English (isi pak diganti ID)."
    }
  }
  "Uninstall" {
    if ((Split-Path $ModRoot -Leaf) -ne $ModName) { throw "Path tidak aman, batal." }
    Plan "Hapus folder mod: $ModRoot"
    if (-not $DryRun -and (Test-Path $ModRoot)) { Remove-Item $ModRoot -Recurse -Force; Write-Host "Mod dihapus." }
  }
}
