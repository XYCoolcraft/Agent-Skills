---
name: animated-components
title: Komponen web beranimasi (beUI, React/Next/RN)
category: design
weight: 3
always_with: web
summary: Memakai/meniru komponen animasi beUI.dev: token motion, spring, shadcn registry, port vanilla untuk HTML tunggal.
triggers: komponen animasi, animated component, beui, be ui, framer motion, motion react, shadcn, micro-interaction, mikro interaksi, hover effect, efek hover, text effect, efek teks, animasi komponen, spring animation, scroll reveal, animasi scroll, react native animasi, next.js animasi
---
# Komponen Web Beranimasi (Mikro-Interaksi & Motion System)

Rancang komponen UI beranimasi yang terasa taktil, cepat, bermakna, dan tidak mengganggu alur baca—baik di React/Next.js (`motion/react` / Framer Motion + Tailwind/shadcn) maupun versi port Vanilla HTML/CSS/JS tanpa dependensi.

## 1. Token Motion Terpusat (Wajib Konsisten)
Definisikan token gerak satu kali dan gunakan di seluruh komponen agar ritme aplikasi terasa menyatu:
```css
:root {
  --dur-fast: 140ms;      /* hover, press, toggle */
  --dur-base: 240ms;      /* dropdown, tooltip, tab indicator */
  --dur-slow: 420ms;      /* modal, drawer, page reveal */
  --ease-out: cubic-bezier(0.22, 1, 0.36, 1);
  --ease-spring: cubic-bezier(0.34, 1.56, 0.64, 1);
}
```
Di React (`motion/react`):
- **Snappy spring** (tombol, tab pill, switch): `{ type: "spring", stiffness: 420, damping: 30, mass: 0.8 }`
- **Gentle spring** (modal, card expand, sheet): `{ type: "spring", stiffness: 260, damping: 28, mass: 1 }`

## 2. Katalog Pola Komponen Bernilai Tinggi
- **Magnetic / Tactile Button**: `scale(0.97)` saat `:active`, ripple/highlight halus mengikuti pointer (`--mx`, `--my`), serta transisi state `idle → loading → success` tanpa lompatan lebar (`min-width` tetap).
- **Sliding Tab Indicator (`layoutId` / FLIP)**: garis bawah atau pil latar meluncur mulus antar tab aktif; versi vanilla hitung `getBoundingClientRect()` lalu animasikan `transform: translateX(...) scaleX(...)`.
- **Spotlight / Bento Card**: border dan radial-gradient lembut mengikuti kursor menggunakan `pointermove` + CSS custom properties (hanya pada perangkat `hover: hover`).
- **Accordion & Disclosure Mulus**: hindari animasi `height: auto` yang patah; gunakan trik CSS Grid `grid-template-rows: 0fr → 1fr` dengan anak `overflow: hidden` dan `transition: grid-template-rows 280ms var(--ease-out)`.
- **Kinetic Text Reveal**: muncul per kata/baris dengan `clip-path: inset(0 0 100% 0)` → `inset(0 0 0 0)` dan stagger 35–60ms (hanya sekali saat masuk viewport via `IntersectionObserver`, `unobserve` setelah tampil).
- **Number Ticker / Counter**: animasi angka KPI memakai `requestAnimationFrame` dengan `font-variant-numeric: tabular-nums` agar digit tidak bergoyang ke samping.

## 3. Aturan Kinerja & Anti-Slop Motion
- **GPU-only properties**: animasikan HANYA `transform`, `opacity`, dan `clip-path`. Jangan menganimasikan `top`, `left`, `width`, `height`, `margin`, atau `box-shadow` besar setiap frame.
- **Jangan over-animate**: hindari memberi `fade-up` pada setiap paragraf dan setiap kartu dengan delay panjang yang membuat pengguna menunggu.
- **Interupsi alami**: transisi harus bisa dibatalkan di tengah jalan tanpa patah saat pengguna bergerak cepat.
- **Aksesibilitas wajib**: bungkus seluruh animasi dengan `@media (prefers-reduced-motion: reduce)` (atau `<MotionConfig reducedMotion="user">`) agar pengguna sensitif gerak mendapat transisi instan/opacity ringan saja.

## 4. Daftar Periksa Verifikasi
- [ ] Semua komponen tetap berfungsi penuh meski JavaScript animasi gagal atau `prefers-reduced-motion: reduce` aktif.
- [ ] Tidak ada *layout shift* (CLS = 0) saat komponen terbuka/tertutup atau state berubah.
- [ ] Halus 60fps di perangkat mobile kelas menengah (tanpa filter blur berat di elemen yang dianimasikan terus-menerus).
