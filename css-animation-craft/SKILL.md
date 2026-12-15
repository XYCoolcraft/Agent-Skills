---
name: css-animation-craft
title: Animasi & efek CSS tingkat lanjut
category: design
weight: 2
summary: Teknik CSS modern: scroll-driven, view transitions, @property, mask, clip-path, 3D transform, filter.
triggers: efek css, css animation, animasi css, glassmorphism, neumorphism, gradient animasi, scroll-driven, view transition, clip-path, mask css, 3d css, parallax, marquee, animasi teks, shimmer, skeleton loading
---
# Animasi & Efek CSS Modern Tingkat Lanjut

Ciptakan efek visual dan gerak berkelas langsung di CSS modern tanpa membebani main thread JavaScript—dengan fallback anggun untuk browser lama dan kepatuhan ketat pada aksesibilitas gerak.

## 1. Teknik CSS Modern Bernilai Tinggi
- **`@property` untuk animasi gradien & sudut**: daftarkan custom property bertipe `<angle>` atau `<color>` agar `conic-gradient` border berputar atau pergeseran warna bisa dianimasikan mulus di GPU:
  ```css
  @property --angle { syntax: "<angle>"; inherits: false; initial-value: 0deg; }
  @keyframes spin-border { to { --angle: 360deg; } }
  ```
- **Scroll-Driven Animations (`animation-timeline: view()` / `scroll()`)**: buat progress bar baca, parallax halus, dan reveal elemen tanpa `scroll` event listener; bungkus dalam `@supports (animation-timeline: view())` agar elemen tetap terlihat di browser yang belum mendukung.
- **View Transitions API**: transisi halus antar state DOM atau halaman menggunakan `view-transition-name` dan `document.startViewTransition()` dengan fallback eksekusi langsung.
- **`clip-path` & `mask-image`**: reveal diagonal/iris, fade tepi marquee (`mask-image: linear-gradient(to right, transparent, black 10%, black 90%, transparent)`), dan efek shimmer skeleton yang ringan.
- **3D Transform terukur**: `perspective: 900px`, `transform-style: preserve-3d`, `backface-visibility: hidden` untuk flip card atau tilt halus (batasi sudut ≤ 8–12° agar tetap elegan).

## 2. Pola Efek Populer yang Rapi (Anti-Norak)
- **Infinite Marquee mulus**: duplikasi konten 2× dalam flex track, animasikan `translateX(0)` ke `translateX(-50%)`, hentikan saat `:hover` / `:focus-within`.
- **Glassmorphism berkelas**: gunakan hanya pada overlay/navbar tipis dengan `backdrop-filter: blur(12px) saturate(140%)`, border `1px solid rgba(255,255,255,0.14)`, dan pastikan kontras teks di atasnya tetap ≥ 4.5:1.
- **Skeleton Shimmer**: animasikan `background-position` pada linear-gradient lembut, hindari kedip terlalu cepat (durasi 1.4–1.8s).

## 3. Kinerja & Aksesibilitas Wajib
- Prioritaskan `transform`, `opacity`, `clip-path`, dan `filter` ringan; hindari `will-change` berlebihan pada puluhan elemen sekaligus (boros VRAM).
- Selalu sertakan blok:
  ```css
  @media (prefers-reduced-motion: reduce) {
    *, *::before, *::after { animation-duration: 0.01ms !important; animation-iteration-count: 1 !important; transition-duration: 0.01ms !important; }
  }
  ```
