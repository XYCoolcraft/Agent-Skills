---
name: pixijs-2d-webgl-engine
title: PixiJS v8 2D WebGL & WebGPU Rendering Engine
category: code
weight: 3
summary: Arsitektur aplikasi 2D performa tinggi PixiJS v8: async Application.init, Assets bundles, Sprite/ParticleContainer batching, RenderTexture, dan memory cleanup.
triggers: pixijs, pixi.js, pixi v8, ParticleContainer, RenderTexture pixi, pixi spritesheet, pixi webgpu, pixi graphics
---
# PixiJS v8 2D WebGL & WebGPU Rendering Engine

Bangun aplikasi grafis 2D interaktif berkecepatan 60–120 FPS (peta interaktif, editor desain, visualisasi ribuan node, mini-game) dengan memanfaatkan arsitektur renderer WebGPU/WebGL2 terbaru di PixiJS v8.

## 1. Inisialisasi Asinkron v8 & Manajemen Aset (`Assets`)
- Di PixiJS v8, `Application` **wajib** diinisialisasi secara asinkron dengan `await app.init(...)` dan memilih renderer otomatis (`preference: 'webgpu'` dengan fallback mulus ke `webgl`):
```ts
import { Application, Assets, Container, Sprite } from 'pixi.js';

const app = new Application();
await app.init({
  resizeTo: containerEl,
  preference: 'webgpu',
  antialias: true,
  resolution: Math.min(window.devicePixelRatio, 2),
  autoDensity: true,
  backgroundAlpha: 0,
});
containerEl.appendChild(app.canvas);
```
- **Asset Bundles & Texture Atlases**: deklarasikan manifest di `Assets.init({ manifest })`, muat per layar via `Assets.loadBundle('level-1')`, dan selalu gabungkan ikon/sprite kecil ke dalam **Spritesheet Atlas** (JSON + WebP/PNG) agar masuk ke satu *draw call* batching GPU.

## 2. Draw Call Batching, GraphicsContext & Particle Scaling
- **Berbagi `GraphicsContext`**: di PixiJS v8, jangan menggambar ulang bentuk vektor identik di ratusan objek `Graphics`. Buat satu `new GraphicsContext().roundRect(...).fill(...)` lalu bagikan ke banyak `new Graphics(sharedCtx)` untuk memangkas penggunaan memori geometri dan waktu triangulasi.
- **Culling & Viewport Frustum**: aktifkan `Culler` (atau hitung bounding box manual terhadap viewport kamera) agar ribuan objek di luar layar tidak dikirim ke vertex shader.
- **Hindari Filter & Mask Berlebihan**: setiap `BlurFilter`, `DropShadowFilter`, atau `mask` memaksa *render pass* baru dan memecah batching. Untuk bayangan statis, bake menjadi tekstur; untuk kontainer statis kompleks, pertimbangkan `cacheAsTexture(true)` (pengganti `cacheAsBitmap` di v8).
- **Delta-Time Ticker**: selalu gunakan `app.ticker.add((ticker) => { sprite.x += speed * ticker.deltaMS / 1000; })` agar kecepatan gerak identik pada monitor 60Hz, 120Hz, dan 144Hz.

## 3. Interaksi, Hit-Testing & Memory Lifecycle
- Set `eventMode = 'none'` pada kontainer dekoratif/latar dan gunakan `interactiveChildren = false` pada ribuan sprite non-interaktif agar traversal event pointer tidak memakan CPU.
- **Zero GPU Memory Leak**: saat menutup view/unmount React/Vue, panggil `sprite.destroy({ texture: false })` untuk sprite yang memakai atlas bersama, dan `Assets.unloadBundle(...)` + `app.destroy({ removeView: true }, { children: true, texture: true })` saat menghancurkan aplikasi penuh.

## 4. Edge Cases & Failure Modes
- **Context Lost (`webglcontextlost`)**: tangani event kehilangan konteks GPU (sering terjadi di mobile saat berpindah tab) dengan menampilkan state pemulihan atau re-init tekstur dinamis (`RenderTexture`).
- **Teks Tajam di Zoom**: `Text` standar merender ke bitmap canvas dan menjadi buram saat di-scale besar; gunakan `BitmapText` (MSDF/SDF font) untuk angka HUD yang berubah tiap frame atau teks yang di-zoom dinamis.

## 5. Standar Output
- Sajikan kode PixiJS v8 (bukan API v7 yang sudah deprecated seperti `new Application({ view })` atau `cacheAsBitmap`), strategi atlas/batching, dan cleanup lifecycle lengkap.
