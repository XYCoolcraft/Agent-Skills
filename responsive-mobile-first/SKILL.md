---
name: responsive-mobile-first
title: Responsif & mobile-first (Android dulu)
category: design
weight: 3
summary: Breakpoint, layout fluida, sentuhan, safe-area, performa HP, PWA dasar.
triggers: responsif, responsive, mobile first, mobile-first, tampilan hp, tampilan mobile, android web, pwa, progressive web app, layar kecil, safe area, notch, ukuran layar
always_with: web
---
# Desain Web Responsif & Mobile-First (Android & iOS)

Rancang antarmuka mulai dari layar sempit 360px lalu berkembang anggun ke tablet dan desktop—nyaman dioperasikan satu tangan, cepat di jaringan seluler, dan bebas masalah klasik mobile browser.

## 1. Layout Fluida & Viewport Modern
- Wajib `<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">`.
- Gunakan **`100dvh`** (dynamic viewport height), BUKAN `100vh`, agar tombol bawah tidak terpotong address bar Chrome Android / Safari iOS.
- Hormati *safe-area* notch & gesture bar: `padding-bottom: max(16px, env(safe-area-inset-bottom))`.
- Bangun grid adaptif dengan CSS Grid `repeat(auto-fit, minmax(min(280px, 100%), 1fr))` dan tipografi/spacing fluida `clamp()` agar tidak bergantung pada puluhan breakpoint kaku.
- Breakpoint standar mobile-first (`min-width`): `640px` (phablet/tablet kecil), `768px` (tablet), `1024px` (laptop), `1280px` (desktop).

## 2. Ergonomi Sentuh & Input Mobile
- **Target sentuh minimal `44×44px`** dengan jarak ≥ 8px antar tombol agar tidak salah tekan.
- Jangan bergantung pada `:hover` untuk fitur penting (bungkus efek hover khusus desktop di `@media (hover: hover) and (pointer: fine)`).
- Set `font-size: 16px` minimal pada `<input>`/`<select>`/`<textarea>` agar iOS Safari tidak melakukan auto-zoom saat mengetik.
- Gunakan `inputmode` yang tepat (`numeric`, `decimal`, `email`, `tel`, `search`) agar keyboard HP yang muncul langsung sesuai.

## 3. Anti-Overflow & Performa Seluler
- Cegah scroll horizontal di 360px: terapkan `box-sizing: border-box`, `img, svg, video { max-width: 100%; height: auto; }`, `overflow-wrap: anywhere` pada URL/teks panjang, dan `min-width: 0` pada anak flex/grid.
- Tabel lebar di HP: bungkus dengan kontainer scroll horizontal berindikator atau ubah menjadi tampilan kartu bertumpuk di `< 640px`.
