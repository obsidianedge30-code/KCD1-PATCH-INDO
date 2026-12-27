# Glosarium Wajib — Kingdom Come: Deliverance 1 (EN -> ID)

> Translate By Muhammad Akbar | Ig: MhmmdAkbar22
> Acuan wajib semua tahap. Jangan ubah key/label XML, hanya nilai teks (Cell ke-3).

| Istilah asli | Terjemahan ID | Catatan |
|---|---|---|
| Henry, Skalitz, Rattay/Rataje, Pribyslavitz, Pebbles | Tetap | Nama orang/tempat/kuda |
| Groschen | Groschen | Mata uang, ikonik — jangan jadi Rupiah |
| Sir Radzig Kobyla | Sir Radzig Kobyla | Gelar Sir dipertahankan |
| my lord / Lord | Tuan | Dialog ke bangsawan |
| King Wenceslaus IV | Raja Wenceslaus IV | |
| Cuman(s) | Cuman | Suku/bangsa, tetap |
| bandit | bandit | Kata serapan natural |
| Quest | Misi | UI singkat |
| Health | Kesehatan | UI |
| Stamina / Energy | Stamina / Energi | UI |
| Reputation | Reputasi | UI |
| Charisma | Karisma | UI |
| Speech (skill) | Bicara | UI singkat (bukan Diplomasi) |
| Strength / Vitality / Agility | Kekuatan / Vitalitas / Ketangkasan | Atribut |
| Sword / Longsword | Pedang / Pedang Panjang | Item |
| Axe / Mace / Bow | Kapak / Gada / Busur | Item |
| Lockpicking | Membuka Kunci | Skill; alternatif divoting saat validasi |
| Alchemy / Herbalism | Alkimia / Herbalisme | Skill |
| Save & Exit | Simpan & Keluar | Menu |
| New Game / Continue / Load Game | Game Baru / Lanjutkan / Muat Game | Menu |
| Settings | Pengaturan | Menu, tanpa slang |

## Konvensi Kredit (chunk menus)
- Nama orang/band/institusi: tetap persis (termasuk aksen/diaktrik).
- Bulan: March=Maret, May=Mei, June=Juni, August=Agustus, October=Oktober, December=Desember (Des); April/July->Juli/November/September tetap.
- Art Director=Direktur Artistik; Associate Producer=Produser Pendamping; Backers=Para Pendukung; Production babies=Bayi Tim Produksi.
- Instrumen lama: lute/shawm/vielle/recorder dipertahankan; Harp=Harpa; Percussions=Perkusi.
- Father (imam) = Pastor; Captain = Kapten; quest item = item misi.
- Bible = Alkitab; Cast = Pemeran; Conductor = Dirigen; Catering = Katering.
- Jabatan lokalisasi: Project Manager = Manajer Proyek; Voice Talents = Pengisi Suara; Translator = Penerjemah; Editor (teks) = Penyunting; Copy Editing = Penyuntingan Teks; Directed by = Disutradarai oleh. Nama resmi universitas/perusahaan tetap.
- Singkatan industri QA dan PR dipertahankan (Insinyur QA, Manajer PR); Localization Manager = Manajer Lokalisasi; Senior = Senior di akhir frasa jabatan.
- Deep Silver roles: Quality Assurance = Penjaminan Kualitas; Head of X = Kepala X; Managing Director = Direktur Pelaksana; Chief Operating Officer = Direktur Operasional; France/Italy = Prancis/Italia; singkatan wilayah GSA & L-QA dipertahankan.
- Negara/wilayah: United Kingdom = Britania Raya; North America = Amerika Utara; Spain = Spanyol; Nordic = Nordik. Production/Release = Produksi/Rilis; Special Thanks = Terima Kasih Khusus; Executive Producer = Produser Eksekutif.
- Lead X = X Utama (Lead Programmer = Programmer Utama); Chief Executive Officer = Direktur Utama; Cinematic Director = Direktur Sinematik.
- Dialog: Master Huntsman = Kepala Pemburu; Huntsman (jabatan) = Pemburu; chamberlain dipertahankan; lad (Robard ke Henry) = Nak.
- June->Juni already set; bulan lain mengikuti konvensi kredit di atas.
- PENGECUALIAN: baris legal/hak cipta (cr_content_legal_*) dipertahankan persis dalam bahasa Inggris — jangan diterjemahkan/diubah agar notice hukum asli tidak rusak.

## Prinsip Kontekstual (WAJIB — disetujui pengguna)
- Prioritas: makna + kejelasan dibaca > literal/urut kata Inggris.
- Sesuaikan: siapa bicara, ke siapa, situasi (resmi/santai/ancam/bercanda), dan baris sebelum-sesudahnya.
- Boleh mengubah struktur kalimat dan menegaskan subjek/objek yang implisit di Inggris, agar tidak membingungkan.
- Kata ambigu: pilih makna dari konteks adegan; bila istilah berulang, tetapkan di glosarium ini.
- Tes akhir: baca hasil sebagai pemain Indonesia tanpa melihat teks EN — jika harus mikir dua kali, revisi lagi. UI tetap ringkas.

## Gaya
- Henry ke teman/tak resmi: "aku" + boleh "nggak, udah". Henry ke lord: "saya" implisit + "Tuan".
- Penjaga/resmi/narator/tutorial: rapi, tanpa slang.
- UI: singkat, jelas, tanpa slang. Teks ID 20-30% lebih panjang -> ringkas bila mentok layout.
- JANGAN sentuh: key Cell ke-1, teks Inggris Cell ke-2, `%s`, `{VAR}`, `\n`, `@ui_...`, tag `<...>`, `[E]`.
