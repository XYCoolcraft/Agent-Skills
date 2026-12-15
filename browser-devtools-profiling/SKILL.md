---
name: browser-devtools-profiling
title: Browser DevTools, Memory Leak & Runtime Profiling
category: code
weight: 3
summary: Diagnosa performa frontend mendalam: Flamechart main thread, heap snapshot memory leak, layout thrashing, paint/composite, dan network waterfall.
triggers: devtools, memory leak browser, heap snapshot, layout thrashing, long task, flamechart, fps drop, jank
---

# Browser DevTools, Memory Leak & Runtime Profiling

Jangan menebak bagian mana yang lambat di frontend. Setiap optimasi harus berbasis bukti profil (Performance panel, Memory panel, dan Network waterfall) dengan metrik sebelum/sesudah.

## 1. Main Thread & Rendering Pipeline (60–120 FPS)
Frame budget 60 FPS hanya **16.6 ms** (termasuk JS + Style + Layout + Paint + Composite).
- **Long Tasks (> 50 ms)**: Identifikasi fungsi terlebar di Flamechart. Pecah pekerjaan berat dengan `scheduler.yield()` / chunking, atau pindahkan komputasi CPU-bound (parsing, enkripsi, image processing) ke **Web Worker**.
- **Forced Synchronous Layout (Layout Thrashing)**: Terjadi saat JS menulis DOM (`el.style.width = ...`) lalu segera membaca properti geometris (`offsetHeight`, `getBoundingClientRect()`) di dalam loop. Solusi: batch semua operasi **read** terlebih dahulu, lalu batch semua operasi **write** (atau gunakan `requestAnimationFrame`).
- **Compositor-Only Animations**: Animasikan hanya `transform` dan `opacity`. Hindari menganimasikan `top`, `left`, `width`, `height`, `margin`, atau `box-shadow` yang memicu Layout/Paint di setiap frame. Gunakan `will-change` secara hemat agar tidak meledakkan memori GPU layer.

## 2. Berburu Memory Leak (3-Snapshot Technique)
1. Ambil Heap Snapshot #1 (baseline).
2. Lakukan aksi yang dicurigai (buka-tutup modal, navigasi bolak-balik) beberapa kali, lalu klik GC dan ambil Snapshot #2.
3. Ulangi aksi yang sama, klik GC, ambil Snapshot #3.
4. Bandingkan *Objects allocated between Snapshot 1 and 2* yang masih bertahan di Snapshot 3.
- **Penyebab Paling Umum**: Event listener `window`/`document` tanpa `removeEventListener`, `setInterval` tanpa `clearInterval`, `IntersectionObserver`/`ResizeObserver` tanpa `disconnect()`, Detached DOM nodes yang masih direferensikan closure/Map (gunakan `WeakMap`), dan cache tanpa batas ukuran (LRU cap).

## 3. Standar Output
- Berikan langkah reproduksi di Chrome DevTools, akar penyebab spesifik di rendering pipeline, kode perbaikan yang terverifikasi, dan metrik target (INP < 200ms, 0 detached nodes, frame time < 16ms).
