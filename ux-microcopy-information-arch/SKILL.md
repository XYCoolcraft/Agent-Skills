---
name: ux-microcopy-information-arch
title: UX Writing, Microcopy & Information Architecture
category: design
weight: 3
summary: Merancang arsitektur informasi (navigasi, taksonomi) dan UX microcopy yang jernih: pesan error yang membantu, empty state, onboarding, dan CTA bebas ambigu.
triggers: ux writing, microcopy, information architecture, pesan error ux, empty state, arsitektur informasi, label tombol
---

# UX Writing, Microcopy & Information Architecture

Pengguna tidak membaca antarmuka seperti novel—mereka memindai sambil terburu-buru. UX microcopy yang buruk (*"Error 500: Invalid input"*, *"Apakah Anda yakin ingin membatalkan pembatalan? [OK] [Cancel]"*) langsung menurunkan konversi dan menaikkan tiket CS.

## 1. Formula Microcopy Kritis
- **Pesan Error yang Menyelesaikan Masalah (3 Bagian)**: (1) Jelaskan apa yang terjadi dalam bahasa manusia, (2) Tanpa menyalahkan pengguna, (3) Beri langkah perbaikan instan.
  - *Buruk*: `"Invalid phone format."`
  - *Baik*: `"Nomor HP perlu diawali 08 atau +62 dengan 10–13 digit."`
- **Tombol & Konfirmasi Destruktif**: Jangan gunakan pasangan `Ya / Tidak` atau `OK / Batal` pada dialog konfirmasi! Selalu pakai **kata kerja spesifik** (`Hapus 3 proyek permanen` vs `Tetap simpan`) agar pengguna tahu pasti konsekuensinya tanpa membaca ulang paragraf.
- **Empty States sebagai Pintu Aktivasi**: Jangan biarkan layar kosong bertuliskan *"Tidak ada data"*. Jelaskan manfaat fitur itu dalam 1 kalimat + 1 tombol CTA primer untuk membuat item pertama (atau muat contoh data).

## 2. Information Architecture (IA) & Navigasi
- Batasi navigasi tingkat atas maksimal **5–7 item** yang saling eksklusif (*MECE*) memakai istilah mental pengguna—bukan nama struktur organisasi/departemen internal!
- Validasi struktur menu dengan **Tree Testing** (uji apakah pengguna menemukan fitur target dalam <= 2 klik tanpa melihat desain visual) dan **Card Sorting** untuk kategori besar.
- Gunakan **Progressive Disclosure**: tampilkan opsi paling umum di permukaan, sembunyikan pengaturan lanjutan di akordeon/tab sekunder agar pemula tidak kewalahan.

## 3. Standar Output
- Sajikan tabel *Before vs After* untuk microcopy (CTA, label form, helper text, error, empty state, toast), peta situs/hierarki navigasi, dan panduan *Voice & Tone Matrix* per situasi (sukses, peringatan, krisis).
