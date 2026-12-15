---
name: typography-variable-fonts-web
title: Web Typography Engineering, Variable Fonts & OpenType
category: code
weight: 3
summary: Engineering tipografi web modern: Variable Fonts (wght/opsz/wdth), subsetting WOFF2, zero-CLS font metric overrides, fluid clamp() type scale, dan OpenType features.
triggers: variable fonts, font-variation-settings, size-adjust css, font-display swap, opentype features, tabular-nums, fluid typography clamp, woff2 subsetting
---
# Web Typography Engineering, Variable Fonts & OpenType

Kuasai performa dan kualitas optik tipografi web: muat font secepat kilat tanpa pergeseran layout (*0.000 CLS*), manfaatkan sumbu kontinu *Variable Fonts*, dan terapkan detail *micro-typography* kelas editorial.

## 1. Variable Fonts & Sumbu Optik (`wght`, `opsz`, `wdth`)
- Satu file **Variable Font WOFF2** (~40–90 KB subset Latin) menggantikan 6–12 file statis (Regular, Medium, SemiBold, Bold, Italic), menghemat HTTP request sekaligus membuka kontrol sumbu kontinu:
```css
@font-face {
  font-family: 'InterVar';
  src: url('/fonts/inter-var-latin.woff2') format('woff2-variations');
  font-weight: 100 900;
  font-display: swap;
  unicode-range: U+0000-00FF, U+0131, U+0152-0153, U+2000-206F;
}
body {
  font-family: 'InterVar', 'Inter Fallback', system-ui, sans-serif;
  font-optical-sizing: auto; /* aktifkan sumbu opsz untuk ketajaman ukuran kecil vs display */
}
```
- Jangan lupa gunakan `font-synthesis: none;` pada font kustom yang sudah menyediakan bobot/italic asli agar browser tidak menciptakan *faux bold* atau *faux italic* yang merusak bentuk huruf.

## 2. Zero-CLS Font Loading & Fallback Metric Overrides
- **Masalah Klasik `font-display: swap`**: saat webfont selesai diunduh dan menggantikan `Arial`/`sans-serif`, tinggi paragraf berubah drastis sehingga skor **CLS** membengkak.
- **Solusi Metric Overrides**: definisikan `@font-face` fallback yang menyelaraskan metrik vertikal & lebar karakter dengan webfont (dapat dihitung otomatis via `fontaine`, `capsize`, atau `next/font`):
```css
@font-face {
  font-family: 'Inter Fallback';
  src: local('Arial');
  size-adjust: 107%;
  ascent-override: 90%;
  descent-override: 22%;
  line-gap-override: 0%;
}
```
- **Preload Selektif**: pasang `<link rel="preload" as="font" type="font/woff2" crossorigin>` **maksimal untuk 1–2 file font kritis above-the-fold** (jangan preload 8 file font karena akan memblokir LCP gambar hero!). Selalu sertakan atribut `crossorigin` meskipun self-hosted, atau browser akan mengunduh font dua kali!

## 3. Fluid Type Scale, Ritme Baca & Fitur OpenType
- **Fluid Typography Aksesibel**: gunakan `clamp(min, preferred, max)` dengan campuran `rem + vw/cqi`, mis. `font-size: clamp(1.75rem, 1.2rem + 2.5vw, 3.25rem)`. WAJIB ada komponen `rem` di tengah (bukan `5vw` murni!) agar teks tetap membesar saat pengguna melakukan Zoom 200% (syarat WCAG 1.4.4 Resize Text).
- **Keterbacaan & Micro-Typography**:
  - Panjang baris optimal: `max-inline-size: 62ch` hingga `72ch` untuk artikel panjang.
  - Heading seimbang tanpa *orphan word*: `text-wrap: balance;` untuk judul (<= 4 baris) dan `text-wrap: pretty;` untuk paragraf tubuh.
  - **Fitur OpenType Wajib di UI Data**:
    - `font-variant-numeric: tabular-nums;` pada tabel harga, timer, skor, dan dashboard agar angka tidak bergetar ke kiri-kanan saat berubah!
    - `font-feature-settings: "cv02", "cv03", "cv04", "ss01";` secara selektif untuk membedakan `1`, `l`, `I`, dan `0` vs `O` pada kode/OTP.

## 4. Standar Output
- Sertakan deklarasi `@font-face` Variable Font + Fallback Metric Overrides, aturan preload aman, fluid scale berbasis `rem + vw`, dan fitur OpenType sesuai konteks UI/editorial.
