# Pipeline Bulk — KCD1 ID Fan Translation

Translate By Muhammad Akbar | Ig: MhmmdAkbar22

Semua script ditaruh di `C:\Users\mhmmd\Downloads\KCD 1\` (folder yang sama dengan
`Ekstrak-Lokal.ps1`). Tidak ada file game asli yang diubah; semua hasil di
`KCD_ID_Work\` dan folder mod `Mods\KCD_ID_Translate\`.

## Urutan jalan
1. **Ekstrak** (sudah): `Ekstrak-Lokal.ps1` → `english_original\`
2. **Poles manual** (sudah jalan): chunk TSV `*.ID.tsv` di `chunks\` + `chunks_dialog\`
3. **Terapkan poles ke XML**: 
   `powershell -ExecutionPolicy Bypass -File .\Terapkan-Chunk.ps1` → `english_id_work\`
4. **Draft bulk MT lokal** (sekali internet untuk pasang): 
   `pip install argostranslate`
   lalu `python Bulk-MT-Draft.py` → `english_id_bulk\` (coba dulu: `--limit-files 1`)
5. **Gabung**: `python Gabung-Final.py` → `english_id_final\` (poles manual menimpa draft per baris)
6. **Build & pasang**: `powershell -ExecutionPolicy Bypass -File .\Build-Mod.ps1 -DryRun`
   lalu tanpa `-DryRun`. Hasil: `Mods\KCD_ID_Translate\Localization\english_xml.pak`
   (pak lama otomatis di-backup `.bak-timestamp`). Uninstall = hapus folder mod.

## Status uji (jujur)
- `Bulk-MT-Draft.py --selftest`: teruji di sandbox (proteksi placeholder + XML) dengan translator palsu.
- `Gabung-Final.py`: teruji di sandbox dengan XML contoh.
- Argos model asli + semua script PowerShell: **belum teruji di Windows** — laporkan error persis bila muncul.
- Kualitas draft MT = mesin, bukan terjemahan manual. Pakai untuk kelengkapan;
  bagian terpenting (menu inti, quest utama) dipoles manual menyusul.
