#!/usr/bin/env python3
"""Bandingkan XML asli vs terjemahan KCD1: jumlah Row/Cell dan placeholder per baris.
Pakai: python Validate-Tags.py <folder_asli> <folder_id>
Exit 1 bila ada kerusakan tag/variabel."""
import re, sys
from collections import Counter
from pathlib import Path
import xml.etree.ElementTree as ET

TOKEN = re.compile(r"%[sdif]|\{[^{}]+\}|@[A-Za-z0-9_]+|\\n|<[^>]+>|\[[^\[\]]+\]")

def rows(path):
    root = ET.parse(path).getroot()
    out = []
    for row in root.iter("Row"):
        cells = [(c.text or "") for c in row.findall("Cell")]
        out.append(cells)
    return out

def main():
    if len(sys.argv) != 3:
        print(__doc__); return 2
    orig_dir, id_dir = Path(sys.argv[1]), Path(sys.argv[2])
    errors = 0
    for op in sorted(orig_dir.glob("*.xml")):
        ip = id_dir / op.name
        if not ip.exists():
            print(f"[BELUM ADA] {op.name}"); errors += 1; continue
        try:
            o, t = rows(op), rows(ip)
        except Exception as e:
            print(f"[XML RUSAK] {op.name}: {e}"); errors += 1; continue
        if len(o) != len(t):
            print(f"[JUMLAH ROW] {op.name}: asli={len(o)} id={len(t)}"); errors += 1
        for i, (orow, trow) in enumerate(zip(o, t)):
            if len(orow) != len(trow) or (orow and trow and orow[0] != trow[0]):
                print(f"[KEY] {op.name} baris {i+1}: key/jumlah Cell berubah"); errors += 1
            if len(trow) >= 3 and Counter(TOKEN.findall(orow[2] if len(orow)>2 else "")) != Counter(TOKEN.findall(trow[2])):
                print(f"[TAG] {op.name} baris {i+1}: placeholder beda | EN={orow[2]!r} ID={trow[2]!r}"); errors += 1
        print(f"[OK dicek] {op.name}: {len(o)} baris")
    print("HASIL:", "GAGAL" if errors else "LULUS")
    return 1 if errors else 0

if __name__ == "__main__":
    raise SystemExit(main())
