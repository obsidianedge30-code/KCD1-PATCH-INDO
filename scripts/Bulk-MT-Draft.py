#!/usr/bin/env python3
"""Bulk MT draft EN->ID for KCD1 XML localization.

Translate By Muhammad Akbar | Ig: MhmmdAkbar22

Default engine: Google via translators library (internet, batched 20 lines/request).
Optional engine: Argos offline (--engine argos, known broken on some Windows installs).

Reads KCD_ID_Work/english_original/*.xml, writes KCD_ID_Work/english_id_bulk/*.xml
Cell3 = machine draft. Cell1 (key) and Cell2 (EN) untouched. Placeholders
(%s, {VAR}, @tags, <tags>, [brackets], markdown links, literal \\n) are protected;
rows whose placeholders do not survive MT fall back to EN.

Setup once:  pip install translators
Usage:
  python Bulk-MT-Draft.py                 # all files (Google, batched)
  python Bulk-MT-Draft.py --limit-files 1 # trial
  python Bulk-MT-Draft.py --selftest      # no internet/library needed
Resume after interruption: add --skip-existing
"""
import argparse, re, time
import xml.etree.ElementTree as ET
from collections import Counter
from pathlib import Path

TOKEN_RE = re.compile(r"\[[^\]]*\]\([^)]*\)|%[sdif]|\{[^{}]+\}|@[A-Za-z0-9_]+|<[^>]+>|\[[^\]]+\]|\\n")

def protect(text):
    store = []
    def repl(m):
        store.append(m.group(0))
        return f"__PH{len(store)-1}__"
    return TOKEN_RE.sub(repl, text), store

def restore(text, store):
    for i, orig in enumerate(store):
        text = text.replace(f"__PH{i}__", orig)
    return text

def tokens(text):
    return Counter(TOKEN_RE.findall(text or ""))

def gloss_fix(t):
    if not t:
        return t
    t = re.sub(r"\bMaster Huntsman\b", "Kepala Pemburu", t, flags=re.I)
    t = re.sub(r"\bFather (?=[A-Z])", "Pastor ", t)
    t = re.sub(r"\bCaptain (?=[A-Z])", "Kapten ", t)
    t = re.sub(r"\bquest items?\b", lambda m: "Item misi" if m.group(0)[0].isupper() else "item misi", t, flags=re.I)
    t = re.sub(r"\bHuntsman\b", "Pemburu", t)
    return t

class GoogleTranslatorBatch:
    """deep-translator Google; fn(text)->text, handles >4500 char inputs by sentence chunks."""
    def __init__(self):
        try:
            from deep_translator import GoogleTranslator
        except ImportError:
            raise SystemExit("deep-translator belum terpasang. Jalankan: pip install deep-translator")
        self.tr = GoogleTranslator(source="en", target="id")
    def _one(self, text):
        last = None
        for attempt in range(4):
            try:
                return self.tr.translate(text)
            except Exception as e:  # rate-limit / network hiccup: wait and retry
                last = e
                time.sleep(2 * (attempt + 1))
        raise last
    def __call__(self, text):
        if len(text) <= 4500:
            return self._one(text)
        parts = re.split(r"(?<=[.!?])\s+", text)
        out, buf = [], ""
        for p in parts:
            if len(buf) + len(p) + 1 > 4000 and buf:
                out.append(self._one(buf)); buf = p
            else:
                buf = (buf + " " + p) if buf else p
        if buf:
            out.append(self._one(buf))
        return " ".join(out)


class TranslatorsGoogleBatch:
    """translators library, Google web endpoint (tested OK); long inputs split by sentence."""
    def __init__(self):
        try:
            import translators as ts
        except ImportError:
            raise SystemExit("translators belum terpasang. Jalankan: pip install translators")
        self.ts = ts
    def _one(self, text):
        last = None
        for attempt in range(4):
            try:
                return self.ts.translate_text(text, translator="google", from_language="en", to_language="id")
            except Exception as e:
                last = e
                time.sleep(2 * (attempt + 1))
        raise last
    def __call__(self, text):
        if len(text) <= 4500:
            return self._one(text)
        parts = re.split(r"(?<=[.!?])\s+", text)
        out, buf = [], ""
        for part in parts:
            if len(buf) + len(part) + 1 > 4000 and buf:
                out.append(self._one(buf)); buf = part
            else:
                buf = (buf + " " + part) if buf else part
        if buf:
            out.append(self._one(buf))
        return " ".join(out)

class ArgosTranslator:
    def __init__(self):
        try:
            import argostranslate.translate as at
        except ImportError:
            raise SystemExit("argostranslate belum terpasang. Jalankan: pip install argostranslate")
        self.at = at
    def __call__(self, text):
        return self.at.translate(text, "en", "id")

def process_file(src, out, fn, max_rows=None):
    tree = ET.parse(src)
    rows = list(tree.getroot().iter("Row"))
    fallbacks = 0
    pending = []  # (cell, en, protected, store)

    def flush():
        nonlocal fallbacks
        if not pending:
            return
        joined = "\n".join(p[2] for p in pending)
        lines = None
        try:
            draft = fn(joined)
            cand = draft.split("\n")
            if len(cand) == len(pending):
                lines = cand
        except Exception:
            lines = None
        for idx, (cell, en, protected, store) in enumerate(pending):
            restored = None
            if lines is not None:
                restored = restore(lines[idx], store)
            else:
                # batch failed/misaligned: try this single line on its own
                try:
                    restored = restore(fn(protected), store)
                except Exception:
                    restored = None
            if restored is None or tokens(restored) != tokens(en):
                cell.text = en
                fallbacks += 1
            else:
                cell.text = gloss_fix(restored)
        pending.clear()

    for idx, row in enumerate(rows):
        if max_rows is not None and idx >= max_rows:
            break
        cells = row.findall("Cell")
        if len(cells) < 3:
            continue
        en = cells[1].text or ""
        if not en.strip() or en.strip().isdigit():
            cells[2].text = en
            continue
        protected, store = protect(en)
        pending.append((cells[2], en, protected, store))
        joined_len = sum(len(p[2]) + 1 for p in pending)
        if len(pending) >= 20 or joined_len > 3000:
            flush()
    flush()
    out.parent.mkdir(parents=True, exist_ok=True)
    tree.write(out, encoding="UTF-8", xml_declaration=True)
    return len(rows), fallbacks

def selftest():
    en = "Hello %s, see [Amazon.com](http://Amazon.com) {name} @ui_x \\n done"
    protected, store = protect(en)
    assert "__PH0__" in protected and len(store) == 5, (protected, store)
    fake = lambda s: "HALO " + s
    restored = restore(fake(protected), store)
    assert tokens(restored) == tokens(en), (restored, tokens(en))
    import tempfile
    with tempfile.TemporaryDirectory() as td:
        src = Path(td) / "t.xml"; dst = Path(td) / "o.xml"
        rows = "".join(
            f"<Row><Cell>k{i}</Cell><Cell>Hello {i} %s</Cell><Cell>Hello {i} %s</Cell></Row>" for i in range(25)
        )
        src.write_text(f'<?xml version="1.0" encoding="UTF-8"?><Table>{rows}</Table>', encoding="utf-8")
        n, fb = process_file(src, dst, fake)
        root = ET.parse(dst).getroot()
        vals = [r.findall("Cell")[2].text for r in root.iter("Row")]
        assert n == 25 and fb == 0 and all("%s" in v for v in vals), (n, fb, vals[:3])
    print("SELFTEST OK (placeholder + batching 20 + XML roundtrip, fake translator)")

def main():
    here = Path(__file__).resolve().parent
    work = here / "KCD_ID_Work"
    if not work.exists():
        work = Path.cwd() / "KCD_ID_Work"
    ap = argparse.ArgumentParser()
    ap.add_argument("--engine", choices=["google", "argos"], default="google")
    ap.add_argument("--src", default=str(work / "english_original"))
    ap.add_argument("--out", default=str(work / "english_id_bulk"))
    ap.add_argument("--limit-files", type=int, default=None)
    ap.add_argument("--max-rows-per-file", type=int, default=None)
    ap.add_argument("--skip-existing", action="store_true")
    ap.add_argument("--selftest", action="store_true")
    args = ap.parse_args()
    if args.selftest:
        selftest(); return 0
    src_dir, out_dir = Path(args.src), Path(args.out)
    files = sorted(src_dir.rglob("*.xml"))
    if not files:
        raise SystemExit(f"Tidak ada XML di {src_dir} — jalankan Ekstrak-Lokal.ps1 dulu.")
    if args.limit_files:
        files = files[:args.limit_files]
    fn = TranslatorsGoogleBatch() if args.engine == "google" else ArgosTranslator()
    print(f"Engine: {args.engine} | Files: {len(files)}")
    total_fallback = 0
    for i, src in enumerate(files, 1):
        rel = src.relative_to(src_dir)
        out = out_dir / rel
        if args.skip_existing and out.exists():
            continue
        n, fb = process_file(src, out, fn, args.max_rows_per_file)
        total_fallback += fb
        print(f"[{i}/{len(files)}] {rel} rows={n} fallback={fb}", flush=True)
    print(f"SELESAI. Fallback (placeholder rusak/gagal, tetap EN): {total_fallback}")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
