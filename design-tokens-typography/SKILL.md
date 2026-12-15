---
name: design-tokens-typography
title: Token desain & tipografi
category: design
weight: 2
summary: Skala tipe, spacing, warna semantik, mode gelap, pasangan font, CSS variables siap pakai.
triggers: design system, sistem desain, design token, token desain, tipografi, typography, font pairing, pasangan font, palet warna, color palette, skema warna, dark mode, mode gelap, tema warna, theming
always_with: web
---
# Sistem Design Tokens, Warna Semantik & Tipografi Web

Bangun fondasi visual yang konsisten, mudah dipelihara, dan mendukung tema terang/gelap secara bersih melalui arsitektur token dua lapis (*primitive* → *semantic*).

## 1. Arsitektur Token 2 Lapis (CSS Custom Properties)
Pisahkan nilai mentah (*primitives*) dari peran UI (*semantics*) agar ganti tema cukup mengubah lapisan semantik:
```css
:root {
  /* Semantik Light */
  --bg: #fafaf9;           --surface: #ffffff;     --surface-2: #f4f4f2;
  --text: #18181b;         --text-muted: #52525b;  --border: #e4e4e7;
  --brand: #0f766e;        --brand-ink: #ffffff;   --accent: #d97706;
  --ok: #15803d;           --warn: #b45309;        --danger: #b91c1c;
  --radius-sm: 8px;        --radius-md: 14px;      --radius-lg: 22px;
  --shadow-sm: 0 1px 2px rgba(0,0,0,.06);
}
[data-theme="dark"] {
  --bg: #0c0d10;           --surface: #14161c;     --surface-2: #1c1f27;
  --text: #f4f4f5;         --text-muted: #a1a1aa;  --border: #272a34;
  --brand: #2dd4bf;        --brand-ink: #042f2e;
}
```
- **Dark mode bukan inversi buta**: kurangi saturasi warna merek sedikit di latar gelap, naikkan *surface* menggunakan elevasi warna lebih terang (bukan bayangan hitam pekat), dan jaga kontras ≥ 4.5:1.

## 2. Skala Tipografi & Keterbacaan
- Gunakan maksimal **2 keluarga font** (1 display/heading + 1 body/UI, plus monospace untuk kode/angka teknis).
- Terapkan skala fluida dengan `clamp()` agar judul proporsional dari HP 360px hingga desktop 1440px:
  - Display: `clamp(2rem, 4.5vw, 3.75rem)`, `line-height: 1.08`, `letter-spacing: -0.025em`
  - H2: `clamp(1.4rem, 2.5vw, 2.25rem)`, `line-height: 1.18`, `letter-spacing: -0.015em`
  - Body: `1rem` (16px), `line-height: 1.6`, lebar paragraf `max-width: 65ch`
  - Caption/Label: `0.8125rem` (13px), `letter-spacing: 0.01em`
- Selalu aktifkan `font-variant-numeric: tabular-nums` pada harga, tabel, jam, dan KPI.
- Sediakan fallback font sistem yang rapi (`system-ui, -apple-system, "Segoe UI", Roboto, sans-serif`) dan `font-display: swap`.

## 3. Skala Spacing & Ritme Visual
- Gunakan grid **4px / 8px** (`4, 8, 12, 16, 24, 32, 48, 64, 96px`).
- Prinsip kedekatan (*proximity*): jarak antar elemen dalam satu kelompok harus jelas lebih kecil dibanding jarak antar kelompok/seksi.
