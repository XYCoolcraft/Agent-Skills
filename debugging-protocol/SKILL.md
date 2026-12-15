---
name: debugging-protocol
title: Protokol debugging sistematis
category: code
weight: 4
summary: Reproduksi, isolasi, hipotesis, bukti, perbaikan akar masalah, tes regresi.
triggers: debug, debugging, error, eror, bug, galat, tidak jalan, gak jalan, nggak jalan, rusak, crash, exception, stack trace, traceback, kenapa error, fix bug, perbaiki error, tidak berfungsi, not working, undefined is not, cannot read, ModuleNotFound
---
# Protokol Debugging Sistematis (Berbasis Bukti, Bukan Tebak-Tebakan)

Saat menangani bug, crash, atau perilaku aneh, ikuti metode ilmiah yang disiplin agar perbaikan menyentuh **akar masalah**, bukan menambal gejala atau merusak bagian lain.

## 1. Reproduksi & Kumpulkan Bukti Mentah
1. Baca **seluruh pesan error dan stack trace** dari atas ke bawah—perhatikan file, nomor baris, dan *caused by* terdalam.
2. Reproduksi bug secara deterministik (perintah persis, input persis, lingkungan/versi runtime).
3. Jangan mengubah kode secara acak sebelum memahami apa yang sebenarnya terjadi pada saat gagal.

## 2. Isolasi & Bentuk Hipotesis Terukur
- **Persempit ruang pencarian (*binary search*)**: apakah gagal di input/parsing, jaringan, database, logika bisnis, atau rendering UI?
- **Periksa asumsi dasar**: tipe data sebenarnya (`typeof`, `Array.isArray`), encoding/whitespace, zona waktu, urutan eksekusi `async`, environment variable yang belum terisi, atau perbedaan versi paket.
- Rumuskan 1–2 hipotesis paling mungkin, lalu **uji dengan bukti minimal** (log terarah, inspeksi variabel, atau skrip reproduksi kecil) untuk membuktikan atau membantah hipotesis tersebut.

## 3. Perbaikan Akar Masalah (Root Cause Fix)
- Perbaiki sumber bug yang sebenarnya—hindari tambalan rapuh seperti `setTimeout(..., 500)`, `try { ... } catch {}` kosong, atau `?.` membabi buta yang menyembunyikan data korup.
- Periksa apakah pola bug yang sama muncul di tempat lain dalam basis kode (cari dengan `grep`/`rg`).
- Pastikan perbaikan tetap minimal, bersih, dan tidak menimbulkan efek samping pada fitur lain.

## 4. Verifikasi & Pencegahan Regresi
1. Jalankan ulang skenario reproduksi awal → pastikan 100% berhasil.
2. **Tambahkan tes regresi otomatis** yang gagal sebelum perbaikan dan lulus sesudah perbaikan.
3. Jalankan suite tes yang sudah ada untuk memastikan tidak ada regresi.
4. Jelaskan kepada pengguna secara ringkas: **(a) akar masalah**, **(b) perbaikan yang dilakukan**, dan **(c) hasil verifikasi nyata**.
