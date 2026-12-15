---
name: motion-web
title: Motion web & video animasi dari kode (gaya Prompt Motion)
category: design
weight: 4
summary: Membuat animasi/video motion dari HTML+SVG+JS: skenario, timeline deterministik, tipografi kinetik, UI produk, chart, partikel.
triggers: motion web, motion graphic, motion graphics, prompt motion, animasi motion, video animasi, animasi promo, kinetic typography, tipografi kinetik, product ui animation, animasi produk, animated chart, chart animasi, animasi diagram, intro animasi, animasi logo, explainer, animasi penjelasan, reel, show reel, animasi partikel, particle animation, /(buat|bikin)[^.!?
]*?(animasi|motion)/i
---
# Motion Web & Animasi Video dari Kode (HTML + SVG + Canvas + JS)

Bangun animasi motion graphic kelas studio langsung di browser—sinkron, deterministik, tajam di semua resolusi, dan bisa direkam atau diekspor jadi video.

## 1. Prinsip Arsitektur Timeline Deterministik
- **Satu Sumber Waktu `t` (detik)**: setiap adegan, posisi, skala, opasitas, dan warna dihitung dari fungsi murni `render(t)` (atau GSAP master timeline yang seekable). Jangan mengandalkan `setTimeout` berantai yang cepat meleset saat FPS turun.
- **Helper Animasi Wajib**:
  - `clamp01(x)`, `remap(t, t0, t1)` → progress lokal `[0, 1]`
  - Kurva easing ekspresif: `easeOutExpo`, `easeInOutCubic`, `easeOutBack` (overshoot terkendali), dan `spring(t, stiffness, damping)`
  - Stagger mikro (`i * 0.045s`) untuk huruf, baris, atau batang grafik.

## 2. Pola Adegan Motion Graphic Berkelas
- **Tipografi Kinetik**: gunakan *mask reveal* (overflow hidden + translateY 105% → 0%) dengan tracking yang sedikit menyempit saat settle; hindari fade polos membosankan.
- **Product UI Animation**: tampilkan mockup antarmuka tajam dengan kursor virtual yang bergerak mengikuti kurva Bezier, klik tombol dengan ripple, lalu UI bereaksi nyata (card expand, chart naik, notifikasi muncul).
- **Animated Chart & Diagram**: gambar garis SVG memakai `stroke-dashoffset`, batang naik berurutan dengan angka `tabular-nums` berputar halus, dan anotasi titik puncak muncul dengan pegas.
- **Transisi Antar-Adegan**: gunakan *match-cut* (elemen dari adegan A berubah bentuk menjadi elemen adegan B), *wipe*, *iris zoom*, atau *push* — hindari crossfade datar di setiap pergantian.

## 3. Kontrol Pemutar & Standar Pengujian
- Kanvas responsif rasio `16:9` (desktop/YouTube) atau `9:16` (TikTok/Reels), penskalaan `devicePixelRatio`, dan kontrol pemutar di bawah frame: **Play/Pause (Spasi)**, **Restart (R)**, **Scrubber timeline**, **Timecode**, serta tombol **16:9 / 9:16**.
- Hormati `prefers-reduced-motion` dan verifikasi bahwa melompat ke sembarang waktu `t` lewat scrubber selalu menghasilkan frame bersih tanpa sisa state adegan sebelumnya.
