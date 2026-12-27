# Terapkan-Chunk.ps1 v2 - Kingdom Come: Deliverance 1 (GOG)
# Fix v2: only *.ID.tsv files are processed; ".ID" is stripped BEFORE ".chunkNN".
# Translate By Muhammad Akbar | Ig: MhmmdAkbar22
# Applies polished ID TSV chunks (KCD_ID_Work\chunks and chunks_dialog)
# into copies of the original XMLs -> KCD_ID_Work\english_id_work\
# Originals in english_original are NEVER modified. Matching is by global row number (No).
# Run: powershell -ExecutionPolicy Bypass -File .\Terapkan-Chunk.ps1
[CmdletBinding()]
param()
$ErrorActionPreference = "Stop"
$Here = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$Work = Join-Path $Here "KCD_ID_Work"
$SrcDir = Join-Path $Work "english_original"
$OutDir = Join-Path $Work "english_id_work"
$ChunkDirs = @((Join-Path $Work "chunks"), (Join-Path $Work "chunks_dialog"))
if (-not (Test-Path $SrcDir)) { throw "Folder $SrcDir not found. Run Ekstrak-Lokal.ps1 first." }
New-Item -ItemType Directory -Force $OutDir | Out-Null

function Unescape-Tsv([string]$s) {
  if ($null -eq $s) { return "" }
  $t = $s.Replace("\n", "`n")
  $t = $t.Replace("\t", "`t")
  $t = $t.Replace("\\", "\")
  return $t
}

# Collect chunk files grouped by target xml name (strip ".chunkNN" and ".ID")
$byTarget = @{}
foreach ($dir in $ChunkDirs) {
  if (-not (Test-Path $dir)) { continue }
  foreach ($f in (Get-ChildItem $dir -Filter *.ID.tsv)) {
    $base = $f.BaseName
    if ($base.EndsWith(".ID")) { $base = $base.Substring(0, $base.Length - 3) }
    $base = $base -replace "\.chunk\d+$", ""
    $target = "$base.xml"
    if (-not $byTarget.ContainsKey($target)) { $byTarget[$target] = @() }
    $byTarget[$target] += $f
  }
}
if ($byTarget.Count -eq 0) { throw "No ID TSV chunks found in $($ChunkDirs -join ', ')" }

foreach ($target in ($byTarget.Keys | Sort-Object)) {
  $src = Get-ChildItem $SrcDir -Recurse -Filter $target | Select-Object -First 1
  if (-not $src) { Write-Host "SKIP $target : original XML not found"; continue }
  $doc = New-Object System.Xml.XmlDocument
  $doc.PreserveWhitespace = $true
  $doc.Load($src.FullName)
  $rows = $doc.SelectNodes("//Row")
  $applied = 0; $skipped = 0
  foreach ($chunk in ($byTarget[$target] | Sort-Object Name)) {
    foreach ($line in (Get-Content $chunk.FullName -Encoding UTF8)) {
      if ($line.StartsWith("No`t")) { continue }
      if ([string]::IsNullOrWhiteSpace($line)) { continue }
      $parts = $line -split "`t"
      if ($parts.Count -lt 4) { $skipped++; continue }
      $no = 0
      if (-not [int]::TryParse($parts[0], [ref]$no)) { $skipped++; continue }
      if ($no -lt 1 -or $no -gt $rows.Count) { $skipped++; continue }
      $idText = Unescape-Tsv (($parts[3..($parts.Count - 1)]) -join "`t")
      $cells = $rows[$no - 1].SelectNodes("Cell")
      if ($cells.Count -ge 3) { $cells[2].InnerText = $idText; $applied++ } else { $skipped++ }
    }
  }
  $out = Join-Path $OutDir $target
  $doc.Save($out)
  Write-Host "OK $target : applied=$applied skipped=$skipped rows=$($rows.Count) -> $out"
}
Write-Host "DONE. Polished XMLs are in $OutDir"
