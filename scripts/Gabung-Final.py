#!/usr/bin/env python3
"""Gabung draft bulk + poles manual -> english_id_final.

Translate By Muhammad Akbar | Ig: MhmmdAkbar22
Base = KCD_ID_Work/english_id_bulk/*.xml (MT draft)
Overlay = KCD_ID_Work/english_id_work/*.xml (hasil Terapkan-Chunk.ps1, poles manual)
Baris yang sama nomor urut & key-nya -> Cell3 diganti versi poles manual.
Tidak butuh library tambahan. Pemakaian:
  python Gabung-Final.py [--bulk DIR] [--work DIR] [--out DIR]
"""
import argparse
import xml.etree.ElementTree as ET
from pathlib import Path

def cells(row):
    return row.findall("Cell")

def process(bulk_path, work_path, out_path):
    tree = ET.parse(bulk_path)
    rows = list(tree.getroot().iter("Row"))
    overlaid = 0
    mismatches = 0
    if work_path and work_path.exists():
        wrows = list(ET.parse(work_path).getroot().iter("Row"))
        if len(wrows) != len(rows):
            print(f"  PERINGATAN jumlah Row beda ({work_path.name}): bulk={len(rows)} work={len(wrows)}")
        for brow, wrow in zip(rows, wrows):
            bc, wc = cells(brow), cells(wrow)
            if len(bc) < 3 or len(wc) < 3:
                continue
            if (bc[0].text or "") != (wc[0].text or ""):
                mismatches += 1
                continue
            # Safeguard: only overlay rows actually polished (Cell3 changed from EN).
            # Protects against a stale english_id_work copy from a failed Terapkan run.
            if (wc[2].text or "") == (wc[1].text or ""):
                continue
            bc[2].text = wc[2].text
            overlaid += 1
    out_path.parent.mkdir(parents=True, exist_ok=True)
    tree.write(out_path, encoding="UTF-8", xml_declaration=True)
    return len(rows), overlaid, mismatches

def main():
    here = Path(__file__).resolve().parent
    work_root = here / "KCD_ID_Work"
    if not work_root.exists():
        work_root = Path.cwd() / "KCD_ID_Work"
    ap = argparse.ArgumentParser()
    ap.add_argument("--bulk", default=str(work_root / "english_id_bulk"))
    ap.add_argument("--work", default=str(work_root / "english_id_work"))
    ap.add_argument("--out", default=str(work_root / "english_id_final"))
    args = ap.parse_args()
    bulk_dir, work_dir, out_dir = Path(args.bulk), Path(args.work), Path(args.out)
    files = sorted(bulk_dir.rglob("*.xml"))
    if not files:
        raise SystemExit(f"Tidak ada XML bulk di {bulk_dir} — jalankan Bulk-MT-Draft.py dulu.")
    total_over = total_mis = 0
    for src in files:
        rel = src.relative_to(bulk_dir)
        n, ov, mis = process(src, work_dir / rel, out_dir / rel)
        total_over += ov; total_mis += mis
        print(f"{rel} rows={n} tertimpa_poles={ov} key_beda={mis}")
    print(f"SELESAI. Total baris poles manual terpasang: {total_over}, key mismatch dilewati: {total_mis}")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
