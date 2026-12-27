# Kingdom Come: Deliverance 1 — Terjemahan Indonesia (Fan Mod)

Translate By Muhammad Akbar | Ig: MhmmdAkbar22

![Banner](assets/banner-1920x1080.png)

Lokalisasi fan tidak resmi (Inggris → Indonesia) untuk *Kingdom Come: Deliverance* (GOG/Steam, CryEngine).
Paket ini hanya berisi tabel teks terjemahan. **Tidak berisi file game asli.**

## Instalasi untuk pemain
1. Ekstrak `KCD1_ID_Release.zip` ke folder game (sejajar `Localization\` dan `Mods\`).
2. Jalankan: `powershell -ExecutionPolicy Bypass -File .\Pasang-ID.ps1`
   Script otomatis membackup `english_xml.pak` asli menjadi `english_xml.pak.bak-TIMESTAMP`.
3. Jalankan game normal (bahasa teks: English). Menu dan subtitle tampil dalam bahasa Indonesia.
4. Uninstall/restore: `powershell -ExecutionPolicy Bypass -File .\Pasang-ID.ps1 -Restore`

Alternatif folder mod: salin folder `Mods\KCD_ID_Translate` ke folder game.
Pada sebagian setup, metode ini membutuhkan argumen `-devmode` saat menjalankan game;
metode pak langsung di atas adalah yang terverifikasi berhasil oleh penulis.

## Status terjemahan
- **Bulk draft MT (Google, placeholder-safe): 10 tabel teks, 60.134 baris, fallback 0.**
  (`text_ui_dialog`, `text_ui_menus`, `text_ui_items`, `text_ui_quest`,
  `text_ui_soul`, `text_ui_ingame`, `text_ui_tutorials`, `text_ui_misc`,
  `text_ui_HUD`, `text_rich_presence`)
- **Poles manual penulis:** `text_ui_menus` chunk 1–16 (960 baris) dan
  `text_ui_dialog` chunk 1–2 (120 baris) — baris-baris ini menimpa draft MT.
- Placeholder/tag (`%s`, `{VAR}`, `@label`, `<tag>`, `[link]`, `\n`) dilindungi script
  dan divalidasi; baris yang gagal divalidasi otomatis kembali ke teks Inggris.
- Watermark translator ditambahkan di blok legal layar Kredit oleh `Tambah-Watermark.ps1`.
  Baris legal/hak cipta asli dipertahankan persis (hanya ditambah baris kredit translator di atasnya).
- Font Latin bawaan game terbukti menampilkan teks Indonesia dengan benar (menu utama terverifikasi).

## Cara build dari sumber (untuk kontributor)
Semua script di folder `scripts\`, dijalankan dari folder kerja berisi `KCD_ID_Work\`:
1. `Ekstrak-Lokal.ps1` — ekstrak hanya `english_xml.pak` (ZIP) via 7-Zip ke `english_original\`.
2. `Terapkan-Chunk.ps1` — terapkan chunk poles manual `*.ID.tsv` ke `english_id_work\`.
3. `Bulk-MT-Draft.py` — draft MT lokal/online ke `english_id_bulk\` (`pip install translators`).
4. `Gabung-Final.py` — gabung draft + poles manual ke `english_id_final\`.
5. `Build-Mod.ps1` — bangun `english_xml.pak` dan pasang ke `Mods\KCD_ID_Translate\` (ada `-DryRun`).
6. `Tambah-Watermark.ps1` — sisipkan watermark di layar Kredit lalu pasang ulang pak.
7. `Paket-Rilis.ps1` — rakit `KCD1_ID_Release.zip` (README + installer + manifest + pak).

## Dikenal bermasalah / belum sempurna
- Label DLC di menu utama tampil sebagai `@ui_DLCs` — itu cacat label bawaan game aslinya.
- Kualitas draft MT bersifat mesin; dialog quest utama adalah prioritas poles manual berikutnya.
- Belum semua script PowerShell terverifikasi di semua versi Windows; laporkan error bila ada.

## Lisensi & kredit
*Kingdom Come: Deliverance* adalah merek dagang Warhorse Studios / Deep Silver.
Proyek fan ini tidak berafiliasi dan tidak menghapus hak cipta/kredit asli game.

## Tentang Penerjemah

Proyek ini dikerjakan dan dipoles oleh **Muhammad Akbar** — dari ekstraksi file,
pipeline terjemahan, sampai penyaringan rasa bahasa per adegan.
Cerita dan contoh keputusan penerjemahannya ada di
[CATATAN_PENERJEMAH.md](CATATAN_PENERJEMAH.md).

Translate By Muhammad Akbar | Ig: MhmmdAkbar22
