---
name: ui-anti-slop
title: Desain UI profesional (anti "AI slop")
category: design
weight: 4
always_with: web
summary: Sistem keputusan desain: gaya, palet, tipografi, spacing, interaksi, dan daftar periksa sebelum menyerahkan UI.
triggers: landing page, website, web app, webapp, situs web, halaman web, antarmuka, ui, ux, frontend, front-end, dashboard, aplikasi web, portfolio, portofolio, company profile, html css, desain web, tampilan, redesign, /(buat|bikin|buatkan)[^.!?\n]*?(web|halaman|aplikasi|app)/i
---
# Desain UI yang tidak terlihat "AI slop"
Prinsip: **keputusan desain dibuat dari konteks produk, bukan dari kebiasaan model.** Sebelum menulis kode, tulis 5 baris keputusan (jenis produk → gaya → palet → tipografi → pola layout). Terinspirasi sistem "UI/UX Pro Max" (uupm.cc: aturan gaya, palet, tipografi, UX per jenis produk + daftar periksa pra-penyerahan).

## 1. Tanda khas AI slop — HINDARI
- Gradien ungu→biru pada hero putih/gelap, kartu kaca (glassmorphism) di mana-mana, glow neon tanpa alasan.
- Emoji sebagai ikon fitur. Gunakan SVG ikon konsisten (satu keluarga: Lucide/Phosphor/Heroicons; stroke sama).
- Tiga kartu fitur identik berderet + "Trusted by" logo palsu + testimoni generik + harga 3 tier tanpa konteks.
- Font default sistem tanpa hierarki, teks abu-abu kontras rendah, semua rata tengah, padding seragam tak berirama.
- Judul klise ("Revolusioner", "Next-gen", "Seamless"), angka statistik karangan, nama orang palsu bergaya AI.
- Animasi yang hanya "fade-up semua elemen" dengan delay berderet.
## 2. Keputusan yang WAJIB spesifik
**Gaya** (pilih SATU dan konsisten): minimalis editorial, brutalis, neo-brutal, soft-UI, bento, swiss/grid, retro-terminal, glass sebagai aksen kecil, kertas/cetak, dark OLED teknis. Pilih sesuai produk: fintech → tenang, tepercaya, angka tabular; kreatif → ekspresif, tipografi besar; kesehatan → lapang, kontras tinggi; game → kontras tegas, bentuk berani; edukasi → ramah, hierarki jelas.
**Palet**: 1 netral (4–5 tingkat), 1 warna merek, 1 aksen langka, + semantik (sukses/peringatan/bahaya). Definisikan sebagai CSS variables `--bg --surface --text --muted --brand --accent --line --danger`. Kontras teks ≥ 4.5:1 (besar ≥ 3:1). Dark mode = palet terpisah, bukan inversi.
**Tipografi**: maksimal 2 keluarga (display + teks/mono). Skala modular (mis. 12/14/16/20/28/40/64), `line-height` 1.5 (teks) / 1.05–1.15 (judul besar), `letter-spacing` negatif tipis di judul besar, `font-variant-numeric: tabular-nums` untuk angka. Bila tanpa internet gunakan stack lokal: `ui-sans-serif, system-ui, "Segoe UI", Roboto` / `ui-monospace, "Cascadia Code", Menlo`.
**Spacing**: kelipatan 4/8; ritme vertikal berbeda antar seksi (rapat → lapang) agar tidak monoton. Lebar baca 60–75 karakter.
**Bentuk**: satu bahasa radius (mis. 10/16/24) dan satu bahasa bayangan; garis tipis `1px` lebih "mahal" daripada bayangan besar.
## 3. Interaksi & UX (tidak bisa ditawar)
- Semua elemen klik: `cursor:pointer`, area sentuh ≥ 44×44 px, status `:hover`, `:focus-visible` (ring jelas), `:active`, `disabled`, dan **loading/empty/error** state.
- Transisi 150–250 ms untuk mikro-interaksi, 300–500 ms untuk transisi panel; easing `cubic-bezier(.2,.8,.2,1)`; hormati `prefers-reduced-motion`.
- Form: label terlihat (bukan hanya placeholder), validasi inline, pesan galat spesifik, `autocomplete` dan `inputmode` benar.
- Navigasi: satu aksi utama per layar; breadcrumb/aktif state jelas; tidak ada tautan mati (`href="#"`) — beri tujuan nyata atau jadikan tombol.
- Mobile-first: uji 360 px, 768 px, 1280 px; tanpa scroll horizontal; `viewport` meta; `100dvh` bukan `100vh`.
## 4. Konten nyata
Tulis salinan spesifik untuk produk (angka, nama fitur, kasus nyata). Bila data tidak diketahui, gunakan placeholder yang jujur bertanda jelas — jangan mengarang testimoni, logo klien, atau statistik. Gambar: SVG/CSS buatan sendiri atau pola; jangan tautkan gambar acak yang bisa mati.
## 5. Daftar periksa sebelum menyerahkan
☐ Tidak ada emoji sebagai ikon ☐ Semua tombol/tautan berfungsi ☐ Kontras teks lolos ☐ Fokus keyboard terlihat ☐ Tanpa scroll horizontal di 360 px ☐ Reduced-motion dihormati ☐ Judul halaman, meta description, `lang`, `alt` terisi ☐ Satu sistem ikon & radius ☐ Tidak ada `console.error` ☐ Berkas dibuka dan DIPERIKSA (render/jsdom/tangkapan layar) sebelum menyatakan selesai.
Rujukan: https://www.uupm.cc (basis pengetahuan desain), https://beui.dev (komponen animasi), skill `animated-components`, `design-tokens-typography`, `a11y-wcag`, `responsive-mobile-first`.
