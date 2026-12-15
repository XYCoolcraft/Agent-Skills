---
name: landing-page-pro
title: Landing page konversi tinggi
category: design
weight: 3
summary: Struktur halaman, salinan, hierarki CTA, bukti sosial jujur, performa, SEO dasar.
triggers: landing page, halaman penjualan, halaman promosi, sales page, one page, company profile, halaman produk, waitlist, halaman pendaftaran, hero section, /(buat|bikin|buatkan)[^.!?
]*?landing/i
always_with: web
---
# Arsitektur Landing Page Konversi Tinggi & Anti-Generik

Rancang landing page yang jelas nilainya dalam 5 detik pertama, membangun kepercayaan secara jujur, cepat dimuat di HP, dan mengarahkan pengunjung ke satu tindakan utama tanpa gangguan.

## 1. Struktur Alur Cerita 7 Seksi yang Teruji
1. **Navbar Minimal**: logo, 3–4 tautan jangkar penting, dan 1 tombol CTA kontras tinggi (jangan menaruh 10 menu yang memecah fokus).
2. **Hero Above-the-Fold**:
   - **Headline berbasis manfaat konkret** (maks. 10–12 kata) + subheadline 1–2 kalimat yang menjelaskan *untuk siapa* dan *bagaimana cara kerjanya*.
   - **1 CTA primer** (*"Coba Gratis 14 Hari"*, *"Pesan Sekarang"*) + opsional 1 CTA sekunder ringan (*"Lihat Demo"*).
   - **Visual produk nyata** (pratinjau UI interaktif, ilustrasi SVG tajam, atau diagram alur—bukan kotak gradien kosong).
3. **Masalah → Solusi / Cara Kerja (3 Langkah)**: tunjukkan betapa mudahnya mulai dari nol sampai hasil.
4. **Fitur Berbasis Manfaat (Bento / Alternating Layout)**: hindari 3 kartu identik klise; beri sorotan lebih besar pada fitur unggulan beserta contoh konkretnya.
5. **Bukti Sosial Jujur**: studi kasus nyata, metrik terverifikasi, atau kutipan pengguna; bila proyek masih baru/contoh, gunakan label transparan (*"[Contoh Testimoni]"*) tanpa mengarang logo perusahaan besar.
6. **Harga / Paket (jika relevan)** + **FAQ (4–6 keberatan paling sering)**: jawab keraguan soal harga, garansi, dukungan, dan keamanan data.
7. **CTA Penutup + Footer Rapi**: ulangi proposisi nilai singkat + tombol aksi + info kontak/tautan legal nyata.

## 2. Performa, SEO & Konversi Mobile
- **Mobile-first**: tombol CTA mudah dijangkau ibu jari, teks ≥ 16px, tanpa scroll horizontal di 360px.
- **SEO Dasar wajib**: `<title>` deskriptif, `<meta name="description">`, OpenGraph (`og:title`, `og:description`, `og:image`), satu `<h1>`, heading berurutan, dan semantic HTML.
- **Kecepatan**: CSS/SVG inline ringan, `loading="lazy"` pada gambar di bawah lipatan, `aspect-ratio` eksplisit agar CLS = 0.
- **Verifikasi**: semua tautan jangkar menggulir mulus ke seksi yang benar, form validasi bekerja dengan pesan umpan balik jelas, dan nol `console.error`.
