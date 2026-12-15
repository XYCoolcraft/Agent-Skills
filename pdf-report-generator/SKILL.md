---
name: pdf-report-generator
title: Pembuatan Dokumen PDF Profesional & Print Layout
category: office
weight: 3
summary: Desain HTML→PDF (@page, margin, header/footer, pagination), ReportLab/WeasyPrint, tabel rapi, cek visual.
triggers: buat pdf, bikin pdf, generate pdf, laporan pdf, export pdf, ekspor pdf, invoice pdf, proposal pdf, weasyprint, reportlab, html to pdf, print css
---
# Pembuatan Dokumen PDF Profesional (Layout Cetak & Paginasi Bersih)

Hasilkan PDF siap cetak maupun dibagikan secara digital dengan tipografi tajam, hierarki warna terkendali, margin lega, dan nol tabel terpotong canggung di tengah halaman.

## 1. Standar Layout Cetak & Paginasi
- **Ukuran & Margin**: A4 (`210mm × 297mm`) atau Letter dengan margin nyaman `18–22mm` di semua sisi.
- **CSS `@page`** (untuk HTML → Chromium/WeasyPrint): definisikan ukuran kertas, nomor halaman berjalan (`counter(page) " / " counter(pages)`), serta `thead { display: table-header-group; }` agar header tabel otomatis berulang saat tabel melintas halaman.
- **Kontrol Pemutusan Halaman**:
  - `break-after: avoid` pada seluruh heading (`h1, h2, h3`) agar tidak ada judul yatim di dasar halaman.
  - `break-inside: avoid` pada kartu ringkasan, kotak kutipan, figur grafik, dan baris tabel (`tr`).
  - Jangan membungkus seluruh seksi raksasa dengan `break-inside: avoid` (bisa meninggalkan setengah halaman kosong!).

## 2. Tipografi, Tabel & Verifikasi Wajib
- Body `10.5–11pt` (`line-height: 1.45`), tabel minimal `9.5–10pt`, angka rata kanan (`tabular-nums`), dan pastikan warna latar mencetak (`print-color-adjust: exact`).
- Render halaman ke PNG (`pdftoppm -png -r 150`) dan periksa secara visual bahwa tidak ada teks terpotong, overlap, atau halaman kosong di akhir sebelum menyerahkan.
