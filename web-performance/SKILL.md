---
name: web-performance
title: Performa web & optimasi
category: code
weight: 2
summary: Core Web Vitals, bundel, gambar, caching, render-blocking, profil.
triggers: performa web, web performance, lambat, loading lama, optimasi, core web vitals, lighthouse, page speed, lcp, cls, bundle size, kompres gambar, caching, cdn, lazy load
---
# Optimasi Performa Web & Core Web Vitals

Diagnosis dan percepat situs/aplikasi web secara terukur berbasis profil nyata, dengan target lulus Core Web Vitals (**LCP ≤ 2.5s**, **INP ≤ 200ms**, **CLS ≤ 0.1**) pada perangkat mobile menengah.

## 1. Mengoptimalkan 3 Metrik Core Web Vitals
- **LCP (Largest Contentful Paint)**:
  - Jangan pasang `loading="lazy"` pada gambar hero utama! Beri `fetchpriority="high"` dan `<link rel="preload" as="image">`.
  - Gunakan format gambar modern (`AVIF`/`WebP`), ukuran responsif (`srcset`/`sizes`), dan kompresi tepat.
  - Minimalkan *render-blocking* CSS/JS: inline critical CSS kecil, pakai `defer`/`type="module"` untuk skrip, dan `preconnect` ke domain font/API kritis.
- **CLS (Cumulative Layout Shift)**:
  - Selalu tetapkan `width` & `height` atau `aspect-ratio` pada gambar, video, iframe, dan slot iklan/kartu.
  - Pakai `font-display: swap` + ukuran fallback font yang dekat agar tidak melompat saat font web selesai diunduh.
- **INP (Interaction to Next Paint)**:
  - Pecah *long tasks* (> 50ms) di main thread, debounce input pencarian, virtualisasikan daftar panjang (> 200 baris), dan pindahkan komputasi berat ke Web Worker.

## 2. Bundel, Jaringan & Caching
- **Code Splitting**: muat halaman/komponen berat (chart, editor, 3D) secara dinamis (`import()`); periksa ukuran bundel untuk membuang dependensi raksasa yang hanya dipakai 1 fungsi.
- **HTTP Caching**:
  - Aset ber-hash (`app.a1b2c3.js`): `Cache-Control: public, max-age=31536000, immutable`.
  - HTML/API dinamis: `no-cache` + `ETag` atau `stale-while-revalidate`.
  - Aktifkan kompresi **Brotli / Gzip** dan HTTP/2–HTTP/3 di server/CDN.
- **Prinsip wajib**: selalu ukur *before* dan *after* (Lighthouse, Chrome DevTools Performance/Network, atau benchmark waktu) agar optimasi benar-benar berdampak nyata.
