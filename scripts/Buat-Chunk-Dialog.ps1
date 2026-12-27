# Buat-Chunk-Dialog.ps1 v1 - Kingdom Come: Deliverance 1 (GOG)
# Translate By Muhammad Akbar | Ig: MhmmdAkbar22
# Run in the same folder as Ekstrak-Lokal.ps1 (Downloads\KCD 1).
# Reads KCD_ID_Work\english_original, chunks the dialogue/subtitle XML into
# KCD_ID_Work\chunks_dialog\*.tsv (60 rows per chunk, global row numbers).
# Pure ASCII, no multi-arg format operator (safe for Windows PowerShell 5.1).
[CmdletBinding()]
param([int]$ChunkRows = 60)

$ErrorActionPreference = "Stop"
$Here = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$Work = Join-Path $Here "KCD_ID_Work"
$Dest = Join-Path $Work "english_original"
$ChunkDir = Join-Path $Work "chunks_dialog"

if (-not (Test-Path $Dest)) { throw "Folder $Dest not found. Run Ekstrak-Lokal.ps1 first." }
New-Item -ItemType Directory -Force $ChunkDir | Out-Null

$xmls = @(Get-ChildItem $Dest -Recurse -Filter *.xml)
$dialog = $null
foreach ($f in $xmls) {
  if ($f.Name -ieq "text_ui_dialog.xml") { $dialog = $f; break }
}
if (-not $dialog) {
  foreach ($f in $xmls) {
    if ($f.Name -like "*dialog*.xml") { $dialog = $f; break }
  }
}
if (-not $dialog) {
  Write-Host "Dialogue XML not found. XML files in english_original:"
  foreach ($f in ($xmls | Sort-Object Name)) { Write-Host "  $($f.Name)" }
  throw "Rename/copy a *dialog*.xml file or tell the assistant the exact filename above."
}
Write-Host "Dialogue file: $($dialog.FullName)"

function Escape-Tsv([string]$s) {
  if ($null -eq $s) { return "" }
  $t = $s.Replace("\", "\\")
  $t = $t.Replace("`t", "\t")
  $t = $t.Replace("`r`n", "\n")
  $t = $t.Replace("`n", "\n")
  $t = $t.Replace("`r", "\n")
  return $t
}

[xml]$doc = Get-Content $dialog.FullName -Raw -Encoding UTF8
$rows = $doc.SelectNodes("//Row")
Write-Host "Total rows: $($rows.Count) | Chunk size: $ChunkRows"

$chunkNo = 0
$start = 0
while ($start -lt $rows.Count) {
  $chunkNo++
  $end = $start + $ChunkRows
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
  if ($chunkNo -ge 100) { $suffix = $chunkNo.ToString("D3") }
  $out = Join-Path $ChunkDir "text_ui_dialog.chunk$suffix.tsv"
  $lines | Out-File $out -Encoding UTF8
  if ($chunkNo -le 3) { Write-Host "Chunk created: $out" }
  $start = $end
}
Write-Host "DONE. Total chunks: $chunkNo in $ChunkDir"
Write-Host "Next: open text_ui_dialog.chunk01.tsv, copy all, paste in chat."
