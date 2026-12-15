---
name: technical-writing
title: Penulisan teknis (README, dokumentasi, panduan)
category: writing
weight: 3
summary: README yang bisa dijalankan, tutorial, referensi API, changelog, ADR, gaya jelas.
triggers: readme, dokumentasi, documentation, dokumentasi teknis, tutorial, panduan penggunaan, user guide, changelog, how-to, sop, runbook, spesifikasi, proposal teknis, buat dokumen teknis
---
# Penulisan Teknis: README, Dokumentasi, Runbook & ADR

Tulis dokumentasi teknis yang akurat, mudah dipindai, langsung dapat dijalankan (*copy-pasteable*), dan benar-benar membantu pembaca menyelesaikan tugasnya dalam hitungan menit.

## 1. Prinsip Diátaxis (Pilih Jenis Dokumen yang Tepat)
Jangan mencampur semua hal dalam satu dinding teks—sesuaikan struktur dengan kebutuhan pembaca:
- **Tutorial (Belajar)**: panduan langkah demi langkah dari nol sampai hasil pertama berjalan.
- **How-To / Runbook (Menyelesaikan masalah)**: langkah langsung, prasyarat jelas, perintah persis, verifikasi hasil, dan langkah *rollback*.
- **Reference (Melihat detail)**: daftar lengkap endpoint, parameter, tipe data, default, dan kode error dalam tabel rapi.
- **Explanation / ADR (Memahami mengapa)**: konteks masalah, opsi yang dipertimbangkan, keputusan yang diambil, dan konsekuensinya.

## 2. Standar README Proyek yang Baik
1. **Judul + 1–2 kalimat tajam** menjelaskan apa proyek ini dan masalah apa yang diselesaikannya.
2. **Quickstart (≤ 5 menit)**: prasyarat versi runtime, perintah install, konfigurasi `.env.example`, dan perintah menjalankan + memverifikasi bahwa aplikasi benar-benar hidup.
3. **Fitur Utama & Arsitektur Singkat** (peta folder penting atau diagram Mermaid ringkas).
4. **Konfigurasi / Environment Variables** (tabel: Nama, Wajib/Opsional, Default, Deskripsi).
5. **Pengujian, Troubleshooting (2–3 error tersering) & Lisensi**.

## 3. Gaya Penulisan & Verifikasi
- Gunakan kalimat aktif, instruksi imperatif langsung (*"Jalankan `npm test`"*, bukan *"Pengguna dapat mencoba menjalankan..."*), dan istilah yang konsisten di seluruh dokumen.
- Setiap blok perintah dan potongan kode WAJIB valid, lengkap, dan sesuai dengan struktur berkas nyata proyek—jangan mendokumentasikan flag atau endpoint yang tidak ada.
