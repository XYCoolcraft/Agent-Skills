---
name: canvas-svg-generative-art
title: Canvas 2D & SVG Generative Art Algorithms
category: code
weight: 3
summary: Algoritma seni generatif deterministik di Canvas 2D dan SVG: seeded PRNG, Perlin/Simplex flow fields, Poisson disc sampling, Voronoi, dan ekspor SVG plotter.
triggers: generative art, flow field, perlin noise canvas, poisson disc sampling, svg generative, creative coding canvas, seeded prng, pen plotter svg
---
# Canvas 2D & SVG Generative Art Algorithms

Ciptakan karya visual generatif yang deterministik, tajam di layar Retina/HiDPI maupun cetak/pen-plotter, dengan matematika prosedural yang bersih dan performa frame-rate stabil.

## 1. Determinisme Total: Seeded PRNG & Value/Simplex Noise
- Jangan pernah gunakan `Math.random()` untuk karya generatif yang perlu direproduksi atau diekspor ulang pada resolusi cetak 4K/SVG. Gunakan PRNG deterministik cepat seperti **Mulberry32** yang di-seed dari hash string (mis. FNV-1a):
```js
function mulberry32(seed) {
  let a = seed >>> 0;
  return () => {
    a |= 0; a = (a + 0x6D2B79F5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}
```
- **Fractal Brownian Motion (fBm)**: lapisi 3–5 oktaf Simplex/Perlin noise dengan `lacunarity = 2.0` dan `gain = 0.5` untuk menghasilkan tekstur organik (awan, kontur topografi, serat kertas) yang tidak terlihat seperti gelombang sinus kaku.

## 2. Algoritma Inti Creative Coding
- **Flow Fields (Medan Vektor)**: bagi kanvas menjadi grid resolusi `cols x rows`, isi tiap sel dengan sudut `angle = noise(x * scale, y * scale) * Math.PI * 2 * curl`, lalu integrasikan partikel menggunakan **Runge-Kutta orde 2 (RK2 / midpoint)** alih-alih Euler kasar agar garis kurva mulus tanpa patah di belokan tajam.
- **Bridson's Poisson Disc Sampling**: distribusi titik dengan jarak minimum `r` yang seragam secara estetis (jauh lebih alami daripada random uniform yang menggumpal) dalam waktu O(N) menggunakan background spatial grid berukuran `r / Math.SQRT2`.
- **Subdivision & Packing**: Circle Packing dengan spatial hash grid untuk deteksi tabrakan O(1), Recursive Mondrian/BSP Subdivision, serta Delaunay/Voronoi + Lloyd Relaxation untuk komposisi seluler seimbang.

## 3. HiDPI Canvas Setup & Ekspor SVG Plotter-Ready
- **Canvas HiDPI**: selalu kalikan backing store dengan `dpr = Math.min(window.devicePixelRatio || 1, 2)` (`canvas.width = w * dpr; ctx.setTransform(dpr, 0, 0, dpr, 0, 0)`) agar garis tipis tidak buram, dan hindari `shadowBlur` di dalam loop ribuan partikel (sangat lambat di CPU).
- **Ekspor SVG Presisi (Plotter/Cetak)**:
  - Pisahkan *engine geometri* (menghasilkan array polyline `Point[][]`) dari *renderer* (Canvas 2D vs SVG string).
  - Bulatkan koordinat ke 2 desimal (`x.toFixed(2)`), terapkan penyederhanaan Ramer-Douglas-Peucker bila jumlah titik berlebihan, dan kelompokkan `<g id="layer-1">` berdasarkan warna pena untuk kebutuhan AxiDraw/plotter.

## 4. Harmoni Warna & Komposisi
- Gunakan ruang warna **OKLCH / HSLuv** (bukan RGB/HSL mentah) agar variasi hue mempertahankan kecerahan perseptual yang konsisten. Terapkan aturan proporsi 60% warna dominan (latar), 30% sekunder, 10% aksen, serta margin *safe frame* minimal 6–10% di sekeliling kanvas.

## 5. Standar Output
- Sertakan arsitektur terpisah (Seeded PRNG -> Geometry Generator -> Canvas/SVG Renderer), parameter yang dapat dikontrol (seed, density, scale, palette), dan fungsi ekspor PNG resolusi tinggi serta SVG.
