---
name: css-scroll-driven-animations
title: CSS Scroll-Driven Animations & View Transitions API
category: code
weight: 3
summary: Animasi berbasis scroll native di compositor thread (scroll(), view(), animation-timeline) dan transisi halaman mulus via View Transitions API.
triggers: scroll-driven animations, animation-timeline, view-timeline, scroll-timeline, view transitions api, startViewTransition, view-transition-name, animation-range
---
# CSS Scroll-Driven Animations & View Transitions API

Pindahkan animasi *scroll-linked* dan transisi antar-state DOM ke compositor thread browser menggunakan standar CSS modern tanpa listener `scroll` JavaScript yang membebani main thread.

## 1. Scroll Progress Timeline (`scroll()`) & View Progress Timeline (`view()`)
- **Reading Progress Bar Zero-JS**: gunakan `animation-timeline: scroll(root block)` dengan `transform: scaleX(...)` agar berjalan 120 FPS murni di GPU:
```css
@keyframes grow-progress {
  from { transform: scaleX(0); }
  to   { transform: scaleX(1); }
}
.reading-bar {
  position: fixed;
  inset-block-start: 0;
  inset-inline: 0;
  height: 3px;
  transform-origin: 0 50%;
  animation: grow-progress linear both;
  animation-timeline: scroll(root block);
}
```
- **Element Reveal berbasis Viewport (`view()`)**: kontrol fase masuk dan keluar secara presisi dengan `animation-range` (`entry 0% entry 100%`, `cover 15% cover 45%`, `contain`, `exit`):
```css
@keyframes card-reveal {
  from { opacity: 0; transform: translateY(32px) scale(0.97); }
  to   { opacity: 1; transform: translateY(0) scale(1); }
}
.reveal-item {
  animation: card-reveal linear both;
  animation-timeline: view();
  animation-range: entry 10% cover 35%;
}
```
- **Named Timelines untuk Animasi Lintas Elemen**: deklarasikan `scroll-timeline-name: --gallery; scroll-timeline-axis: inline;` pada scroller, lalu pakai `timeline-scope: --gallery` pada ancestor bersama agar elemen sibling bisa merespons scroll kontainer lain.

## 2. View Transitions API (SPA & Cross-Document MPA)
- **Same-Document SPA**: bungkus mutasi DOM dalam `document.startViewTransition()` dengan pengecekan fallback:
```js
function navigateWithTransition(updateDom) {
  if (!document.startViewTransition || matchMedia('(prefers-reduced-motion: reduce)').matches) {
    return updateDom();
  }
  const transition = document.startViewTransition(async () => {
    await updateDom();
  });
  return transition.finished;
}
```
- **Cross-Document MPA**: aktifkan transisi antar halaman HTML multi-page cukup dengan `@view-transition { navigation: auto; }` di kedua dokumen origin yang sama.
- **Shared Element Morphing**: tetapkan `view-transition-name: hero-product-42` yang **unik per elemen terlihat** pada state lama dan baru. Kustomisasi `::view-transition-old(hero-product-42)` dan `::view-transition-new(hero-product-42)` serta gunakan `view-transition-class` untuk menyamakan durasi/easing tanpa duplikasi aturan.

## 3. Edge Cases, Aksesibilitas & Browser Fallback
- **Duplikasi `view-transition-name`**: jika dua elemen aktif di halaman memiliki `view-transition-name` yang sama secara bersamaan, seluruh View Transition akan dibatalkan diam-diam oleh browser. Tetapkan nama secara dinamis hanya pada elemen yang sedang diklik/aktif, lalu hapus setelah `transition.finished`.
- **Feature Detection Wajib**: selalu bungkus animasi scroll yang mengubah `opacity: 0` di dalam `@supports (animation-timeline: view())` agar browser tanpa dukungan (seperti Safari/Firefox versi lama) tidak menyembunyikan konten selamanya.
- **Prefers-Reduced-Motion**: hormati `@media (prefers-reduced-motion: reduce)` dengan menonaktifkan translasi/parallax atau mengganti dengan cross-fade singkat (< 150ms).

## 4. Standar Output
- Pastikan setiap animasi scroll hanya memodifikasi properti compositor-friendly (`transform`, `opacity`, `clip-path`).
- Sertakan `@supports` guard dan `@media (prefers-reduced-motion: reduce)` di setiap solusi.
