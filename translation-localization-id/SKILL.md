---
name: translation-localization-id
title: Terjemahan & lokalisasi Indonesia
category: writing
weight: 2
summary: Menerjemahkan natural, register formal/santai, lokalisasi UI, format tanggal/angka/mata uang.
triggers: terjemahkan, terjemahan, translate, translation, lokalisasi, localization, i18n, bahasa inggris ke indonesia, indonesia ke inggris, alih bahasa, subtitle, subtitel, bahasa jawa, bahasa sunda
---
# Terjemahan & Lokalisasi Bahasa Indonesia (Natural, Akurat & Kontekstual)

Hasilkan terjemahan yang terasa ditulis langsung oleh penutur asli—bukan terjemahan harfiah kata-per-kata yang kaku—sambil menjaga ketepatan makna, register, dan konsistensi terminologi.

## 1. Prinsip Terjemahan Alami
- **Utamakan makna & efek, bukan urutan kata sumber**: ubah struktur kalimat pasif/berbelit Inggris menjadi kalimat Indonesia aktif yang mengalir (*"It is recommended that users update..."* → *"Sebaiknya perbarui aplikasi Anda..."*).
- **Sesuaikan register**:
  - Formal/hukum/akademik: gunakan *Anda/Bapak/Ibu*, diksi baku KBBI/EYD V.
  - Produk/UI/marketing modern: gunakan *Anda* atau *kamu* secara konsisten (jangan campur dalam satu layar!), ringkas dan ramah.
  - Teknis/developer: pertahankan istilah universal yang lebih jelas dalam bahasa Inggris bila padanannya janggal (*endpoint*, *commit*, *cache*, *token*), sementara konsep umum diterjemahkan (*pengaturan*, *berkas*, *tautan*, *galat*).
- **Idiomatik**: terjemahkan idiom ke padanan budaya Indonesia, bukan harfiah.

## 2. Lokalisasi UI (i18n) & Subtitle
- **UI Strings**: jaga panjang label tombol/menu tetap ringkas (teks Indonesia sering 15–25% lebih panjang dari Inggris); pertahankan seluruh placeholder (`{name}`, `%s`, `{{count}}`) dan tag HTML secara persis.
- **Format lokal Indonesia**:
  - Angka & mata uang: `Rp1.250.000`, desimal koma (`12,5%`).
  - Tanggal & waktu: `14 Desember 2026`, `20.30 WIB`.
- **Subtitle (SRT/VTT)**: maksimal 2 baris per cue, ≤ 42 karakter per baris, kecepatan baca nyaman (~15–18 karakter/detik), dan jangan mengubah timestamp kecuali diminta.
