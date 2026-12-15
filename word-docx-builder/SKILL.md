---
name: word-docx-builder
title: Pembuatan Dokumen Word (.docx) Profesional
category: office
weight: 3
summary: python-docx / docx.js, heading styles asli, tabel terformat, header/footer nomor halaman, daftar isi.
triggers: buat word, bikin word, file docx, .docx, dokumen word, python-docx, microsoft word, proposal word, makalah docx, laporan word
---
# Pembuatan Dokumen Microsoft Word (.docx) Berstandar Publikasi

Bangun berkas `.docx` yang rapi saat dibuka di Microsoft Word, LibreOffice, maupun Google Docs—menggunakan style asli Word agar mudah diedit ulang oleh pengguna.

## 1. Tipografi & Struktur Style Asli
- Gunakan **Heading 1 / Heading 2 / Heading 3** asli Word (bukan teks biasa yang hanya di-bold!) agar *Navigation Pane* dan *Table of Contents (Daftar Isi)* bekerja otomatis.
- Font bersih universal (`Calibri`, `Segoe UI`, `Arial`, `Inter`, atau `Georgia`), ukuran body minimal **11pt**, tabel minimal **10pt**, spasi baris `1.15–1.3`, dan `space_after` antar paragraf yang konsisten (jangan menekan Enter kosong berkali-kali!).
- Aktifkan `keep_with_next = True` pada semua heading agar judul tidak pernah terpisah dari paragraf pertamanya.

## 2. Tabel, Header/Footer & Verifikasi
- Set lebar kolom eksplisit, padding sel cukup (`top/bottom 80–120 dxa`, `left/right 120–160 dxa`), header tabel berlatar warna merek dengan teks kontras tinggi, `cantSplit` pada baris, dan `tblHeader` agar baris header berulang lintas halaman.
- Tambahkan Header (judul dokumen ringkas) dan Footer (nomor halaman otomatis) dengan opsi `different_first_page_header_footer = True` bila memiliki halaman sampul.
- Verifikasi dengan mengonversi `.docx` ke PDF lewat LibreOffice headless lalu memeriksa tampilan halamannya.
