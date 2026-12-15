---
name: webxr-ar-vr-immersive
title: WebXR Device API untuk AR, VR & Spatial Web
category: code
weight: 3
summary: Pengembangan pengalaman AR/VR imersif di browser via WebXR Device API: immersive-vr/ar sessions, hit-test, anchors, hand tracking, dan comfort UX.
triggers: webxr, immersive-ar, immersive-vr, xr hit-test, xr session, spatial web, webxr hand tracking, navigator.xr
---
# WebXR Device API untuk AR, VR & Spatial Web

Bangun pengalaman Virtual Reality (Quest, VisionOS, PCVR) dan Augmented Reality (ARCore/Android WebXR) di browser dengan frame rate stabil 72–90 FPS, interaksi nyaman tanpa *motion sickness*, dan fallback elegan untuk perangkat non-XR.

## 1. Feature Detection, Session Lifecycle & Reference Spaces
- Selalu cek dukungan sebelum menampilkan tombol "Masuk VR/AR", dan panggil `requestSession` **wajib dari user gesture** (klik tombol):
```ts
const supported = navigator.xr && await navigator.xr.isSessionSupported('immersive-ar');
const session = await navigator.xr.requestSession('immersive-ar', {
  requiredFeatures: ['local-floor', 'hit-test'],
  optionalFeatures: ['dom-overlay', 'anchors', 'light-estimation', 'hand-tracking'],
  domOverlay: { root: document.getElementById('ar-overlay')! },
});
```
- **Pemilihan Reference Space**:
  - `local-floor`: standar untuk VR berdiri/duduk dan AR (origin Y=0 berada di permukaan lantai nyata).
  - `viewer`: menempel pada kepala/kamera pengguna (hanya untuk reticle/HUD singkat atau fallback).
  - `bounded-floor`: untuk pengalaman *room-scale* yang perlu mengetahui poligon batas aman ruangan.

## 2. AR Hit-Test, Anchors & DOM Overlay
- **Surface Placement dengan Hit-Test**: minta `viewerSpace = await session.requestReferenceSpace('viewer')` lalu `hitTestSource = await session.requestHitTestSource({ space: viewerSpace })`. Di dalam `session.requestAnimationFrame(onXRFrame)`, baca `frame.getHitTestResults(hitTestSource)` untuk menempatkan reticle di lantai/meja nyata.
- **Persistensi Posisi (`XRAnchor`)**: setelah pengguna mengetuk untuk meletakkan objek 3D, buat anchor (`await hitResult.createAnchor()`) agar objek tetap terkunci stabil di dunia nyata meskipun sistem SLAM mengoreksi drift pelacakan.
- **DOM Overlay**: pada mode AR dengan `dom-overlay`, elemen HTML di atas kamera tetap interaktif; tambahkan event listener `beforexrselect` pada tombol HUD dengan `e.preventDefault()` agar ketukan tombol UI tidak ikut memicu penempatan objek 3D di belakangnya.

## 3. Performa Stereo Rendering & Comfort Engineering
- **Render Loop Wajib `session.requestAnimationFrame`**: jangan gunakan `window.requestAnimationFrame` selama sesi XR aktif! Frame rate headset (72/90/120 Hz) dikendalikan oleh `XRSession`.
- **Budget Draw Call Stereo**: VR merender dua mata (kecuali memakai ekstensi Multiview/Foveated Rendering). Jaga draw call < 100, triangle count < 150K untuk standalone headset, aktifkan `framebufferScaleFactor` adaptif bila frame drop, dan hindari shader transparan berlapis yang membebani fill-rate.
- **Anti Motion Sickness**: gunakan *teleport locomotion* atau *snap turn* (30–45 derajat) sebagai default; jika memakai smooth locomotion, tambahkan *comfort vignette* dinamis saat bergerak dan jangan pernah memaksa rotasi kamera tanpa input kepala pengguna.

## 4. Edge Cases & Fallback iOS Safari
- Safari iOS belum mendukung WebXR `immersive-ar` penuh di semua skenario; sediakan fallback **AR Quick Look** (`<a rel="ar" href="model.usdz">`) untuk iOS dan `<model-viewer>` untuk preview 3D lintas perangkat.
- Tangani event `session.addEventListener('end', ...)` untuk membersihkan `hitTestSource.cancel()`, mengembalikan kontrol OrbitControls, dan mereset ukuran canvas.

## 5. Standar Output
- Sertakan alur inisialisasi `navigator.xr`, konfigurasi `requiredFeatures` vs `optionalFeatures`, penanganan `beforexrselect`, cleanup sesi, dan strategi fallback perangkat non-XR.
