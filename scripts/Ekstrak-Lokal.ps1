# Ekstrak-Lokal.ps1 v2 - Kingdom Come: Deliverance 1 (GOG)
# Translate By Muhammad Akbar | Ig: MhmmdAkbar22
# Fixed v2: pure ASCII, no multi-arg -f format operator (parse error on user PC).
# Run: powershell -ExecutionPolicy Bypass -File .\Ekstrak-Lokal.ps1
# Output: folder KCD_ID_Work next to this script (english_original, chunks, LAPORAN.txt)
[CmdletBinding()]
param([string]$GamePath = "D:\Game Pc\Kingdom Come Deliverance")

$ErrorActionPreference = "Stop"
$Here = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$Work = Join-Path $Here "KCD_ID_Work"
$Dest = Join-Path $Work "english_original"
$ChunkDir = Join-Path $Work "chunks"
$Pak = Join-Path $GamePath "Localization\english_xml.pak"

Write-Host "GamePath : $GamePath"
Write-Host "Pak exists: $(Test-Path $Pak)"
if (-not (Test-Path $Pak)) { throw "english_xml.pak not found. Check -GamePath." }

$cmd7z = Get-Command 7z.exe -ErrorAction SilentlyContinue
$seven = $null
if ($cmd7z) { $seven = $cmd7z.Source }
if (-not $seven -and (Test-Path "$env:ProgramFiles\7-Zip\7z.exe")) { $seven = "$env:ProgramFiles\7-Zip\7z.exe" }
if (-not $seven -and (Test-Path "${env:ProgramFiles(x86)}\7-Zip\7z.exe")) { $seven = "${env:ProgramFiles(x86)}\7-Zip\7z.exe" }
if (-not $seven) { throw "7z.exe not found. Extract manually: copy english_xml.pak to .zip, Extract to $Dest" }
Write-Host "7-Zip : $seven"

New-Item -ItemType Directory -Force $Dest | Out-Null
New-Item -ItemType Directory -Force $ChunkDir | Out-Null
$tmpZip = Join-Path $env:TEMP "kcd_english_xml_copy.zip"
Copy-Item $Pak $tmpZip -Force
& $seven x $tmpZip "-o$Dest" -y | Out-Null
if ($LASTEXITCODE -ne 0) { throw "7-Zip failed (exit $LASTEXITCODE)." }

$xmls = @(Get-ChildItem $Dest -Recurse -Filter *.xml)
$report = @()
$report += "=== KCD1 english_xml.pak - XML list ==="
$report += "File count: $($xmls.Count)"
$report += ""
foreach ($f in ($xmls | Sort-Object Name)) {
  $raw = Get-Content $f.FullName -Raw
  $rowCount = ([regex]::Matches($raw, "<Row[\s>]")).Count
  $kb = [math]::Round($f.Length / 1024)
  $rel = $f.FullName.Substring($Dest.Length).TrimStart("\")
  $report += "$rel | $kb KB | $rowCount Row"
}
$reportPath = Join-Path $Work "LAPORAN.txt"
$report | Out-File $reportPath -Encoding UTF8
foreach ($line in $report) { Write-Host $line }

function Escape-Tsv([string]$s) {
  if ($null -eq $s) { return "" }
  $t = $s.Replace("\", "\\")
  $t = $t.Replace("`t", "\t")
  $t = $t.Replace("`r`n", "\n")
  $t = $t.Replace("`n", "\n")
  $t = $t.Replace("`r", "\n")
  return $t
}

$menus = $null
foreach ($f in $xmls) {
  if ($f.Name -ieq "text_ui_menus.xml") { $menus = $f; break }
}
if ($menus) {
  [xml]$doc = Get-Content $menus.FullName -Raw -Encoding UTF8
  $rows = $doc.SelectNodes("//Row")
  $per = 60
  $chunkNo = 0
  $start = 0
  while ($start -lt $rows.Count) {
    $chunkNo++
    $end = $start + $per
    if ($end -gt $rows.Count) { $end = $rows.Count }
    $lines = @()
    $lines += (@("No", "Key", "EN") -join "`t")
    for ($i = $start; $i -lt $end; $i++) {
      $cells = $rows[$i].SelectNodes("Cell")
      $key = ""
      $en = ""
      if ($cells.Count -gt 0) { $key = [string]$cells[0].InnerText }
      if ($cells.Count -gt 1) { $en = [string]$cells[1].InnerText }
      $safeEn = Escape-Tsv $en
      $num = [string]($i + 1)
      $lines += (@($num, $key, $safeEn) -join "`t")
    }
    $suffix = $chunkNo.ToString("D2")
    $out = Join-Path $ChunkDir "text_ui_menus.chunk$suffix.tsv"
    $lines | Out-File $out -Encoding UTF8
    Write-Host "Chunk created: $out"
    $start = $end
  }
} else {
  Write-Host "text_ui_menus.xml not found. Check LAPORAN.txt and report the file names."
}
Write-Host ""
Write-Host "DONE. Copy LAPORAN.txt content and paste it in chat (no upload needed)."
