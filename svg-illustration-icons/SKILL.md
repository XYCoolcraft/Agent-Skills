---
name: svg-illustration-icons
title: SVG: ilustrasi, ikon, dan logo buatan sendiri
category: design
weight: 2
summary: Menggambar vektor dari kode: grid ikon, stroke konsisten, ilustrasi datar, pola, filter, animasi path.
triggers: svg, ikon, icon set, ilustrasi, illustration, logo, vektor, vector, favicon, maskot, mascot, gambar vektor, buat logo, pola background, pattern
always_with: web
---
# Pembuatan SVG Vektor, Set Ikon & Ilustrasi Presisi dari Kode

Gambar ikon, logo, diagram, dan ilustrasi vektor langsung dengan SVG bersih—tajam di ukuran berapa pun, ringan, mudah diwarnai lewat CSS, dan bebas cacat geometri.

## 1. Standar Set Ikon Profesional
- Gunakan `viewBox="0 0 24 24"` dengan area aman (*live area*) `2px` di tiap tepi (konten berada di `2..22`).
- Kunci konsistensi visual di seluruh set: `fill="none"`, `stroke="currentColor"`, `stroke-width="1.75"` (atau `2`), `stroke-linecap="round"`, `stroke-linejoin="round"`.
- Seimbangkan bobot optik (*optical balance*): lingkaran dan segitiga sedikit diperbesar 1–2px melampaui kotak agar tampak sama besar di mata manusia.

## 2. Ilustrasi, Logo & Pola Latar
- **Struktur rapi**: kelompokkan lapisan dengan `<g id="bg">`, `<g id="subject">`, `<g id="highlights">`, definisikan gradien/clipPath/pattern di `<defs>` dengan **ID unik** agar tidak bentrok bila beberapa SVG inline berada di satu halaman HTML.
- **Logo & Favicon**: rancang bentuk geometris kuat yang tetap terbaca jelas bahkan pada ukuran `16×16px` (hindari detail garis tipis atau teks mikro di dalam logo).
- **Animasi SVG halus**: animasikan `stroke-dasharray`/`stroke-dashoffset` untuk efek menggambar garis, dan set `transform-box: fill-box; transform-origin: center;` agar rotasi/skala elemen SVG berpusat akurat.

## 3. Aksesibilitas & Kebersihan Kode
- Ikon dekoratif di samping teks: tambahkan `aria-hidden="true" focusable="false"`.
- Ikon/ilustrasi informatif berdiri sendiri: tambahkan `role="img" aria-label="..."` dan `<title>`.
- Bulatkan koordinat ke 1–2 desimal, hindari angka mentah berlebih, dan selalu tentukan `viewBox` eksplisit.
