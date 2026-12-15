---
name: tailwind-design-system
title: Tailwind CSS Design System & Komponen Terstruktur
category: design
weight: 2
summary: Token tema Tailwind v3/v4, varian CVA, dark mode, container queries, anti-class-soup.
triggers: tailwind css, tailwindcss, tailwind config, cva, class-variance-authority, tailwind-merge, clsx, utility css, @theme tailwind
---
# Sistem Desain Tailwind CSS yang Rapi & Anti Class-Soup

Kelola Tailwind CSS (v3 & v4) secara terstruktur dengan token semantik, varian komponen bersih, dan konsistensi visual di seluruh aplikasi.

## 1. Token Semantik & Theming
- Di Tailwind v4, definisikan token di `@theme { --color-brand: ...; --font-display: ...; }` yang memetakan ke CSS variables agar pergantian tema terang/gelap otomatis tanpa menulis `dark:` berulang di setiap elemen.
- Hindari nilai arbitrer acak berulang (`text-[#3a4b5c]`, `p-[13px]`); daftarkan skala spacing, radius, dan warna merek di tema.

## 2. Komponen Reusable & Varian Bersih
- Gabungkan kelas kondisional dengan helper `cn(...inputs)` (`clsx` + `tailwind-merge`) agar override kelas dari pemanggil selalu menang secara deterministik.
- Gunakan `class-variance-authority` (CVA) atau peta objek varian eksplisit (`size`, `variant`) untuk Button, Badge, Card, dan Input.
- Gunakan **Container Queries** (`@container`, `@md:grid-cols-2`) untuk komponen kartu yang tampil di sidebar maupun konten utama, serta `focus-visible:ring-2` di semua kontrol interaktif.
