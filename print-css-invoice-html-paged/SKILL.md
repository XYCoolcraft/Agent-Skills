---
name: print-css-invoice-html-paged
title: Print CSS, Paged Media & Production Invoice HTML
category: code
weight: 3
summary: Engineering dokumen cetak & invoice HTML-to-PDF presisi: @page margins/running headers, break-inside avoid, thead repeat, print-color-adjust, dan Paged.js/WeasyPrint.
triggers: print css, @media print, @page css, invoice html pdf, paged.js, weasyprint css, break-inside avoid, print-color-adjust
---
# Print CSS, Paged Media & Production Invoice HTML

Rancang dokumen cetak produksi (invoice pajak/faktur, laporan keuangan, surat resmi, tiket, katalog PDF) berbasis HTML + CSS Paged Media yang tajam, halaman terpotong rapi di setiap halaman, dan konsisten baik saat dicetak dari browser maupun dirender lewat Chromium/Playwright/WeasyPrint.

## 1. Kontrol Halaman dengan `@page` & Margin Boxes
- Tetapkan ukuran kertas dan margin fisik dalam satuan nyata (`mm` atau `in`, bukan `px`):
```css
@page {
  size: A4 portrait;
  margin: 18mm 15mm 20mm 15mm;
  @bottom-left {
    content: "PT Contoh Nusantara — Dokumen Resmi";
    font-size: 8pt;
    color: #555;
  }
  @bottom-right {
    content: "Halaman " counter(page) " dari " counter(pages);
    font-size: 8pt;
    color: #555;
  }
}
@page :first {
  margin-top: 12mm; /* ruang lebih lega untuk kop surat halaman 1 */
}
```
- Catatan kompatibilitas: Margin Boxes (`@bottom-right`, `counter(pages)`) didukung penuh oleh **WeasyPrint**, **PrinceXML**, **Paged.js**, dan Chromium modern; jika memakai Puppeteer/Playwright `page.pdf()`, Anda juga bisa memakai `displayHeaderFooter: true` + `footerTemplate` dengan kelas `.pageNumber`/`.totalPages`.

## 2. Paginasi Anti-Potong & Tabel Multi-Halaman
- **Header & Footer Tabel Berulang Otomatis**: gunakan struktur semantik `<thead>`, `<tbody>`, dan `<tfoot>` agar saat tabel invoice memiliki 80 baris melintasi 3 halaman, header kolom `<thead>` otomatis muncul kembali di puncak halaman 2 dan 3 (`thead { display: table-header-group; }`).
- **Mencegah Baris & Blok Terbelah**:
  - `tr, .summary-box, .signature-block { break-inside: avoid; page-break-inside: avoid; }`
  - `h1, h2, h3 { break-after: avoid; }` agar judul bagian tidak pernah tertinggal sendirian di dasar halaman.
  - `p { orphans: 3; widows: 3; }` untuk mencegah 1–2 baris yatim di awal/akhir halaman.
- **Hindari `display: flex` / `grid` pada Kontainer Multi-Halaman**: Chromium memiliki bug klasik saat memecah kontainer `flex`/`grid` besar melintasi batas halaman (konten bisa terpotong atau hilang). Gunakan `display: block` atau `display: table` untuk wrapper utama yang membentang banyak halaman!

## 3. Warna, Tipografi Cetak & Integritas Numerik
- **Preservasi Warna Latar & Badge**: secara default browser menghapus background untuk menghemat tinta. Aktifkan `-webkit-print-color-adjust: exact; print-color-adjust: exact;` pada elemen yang butuh warna solid (header tabel, status "LUNAS", grafik).
- **Sembunyikan Chrome UI**: bungkus tombol cetak, navbar, sidebar, dan toast dalam `.no-print { display: none !important; }` di `@media print`.
- **Ketajaman & Angka Invoice**: gunakan `pt` untuk ukuran teks cetak (`9pt–10pt` body, `8pt` catatan kaki), `font-variant-numeric: tabular-nums` + `text-align: right` untuk seluruh kolom nominal Rupiah/mata uang, dan SVG murni untuk logo serta QR Code (jangan PNG resolusi rendah 72 DPI).

## 4. Standar Output
- Sertakan stylesheet `@page` + `@media print` lengkap, struktur HTML semantik `<thead>`/`<tbody>` dengan `break-inside: avoid`, dan verifikasi bahwa blok tanda tangan/total tidak pernah terbelah di antara dua halaman.
