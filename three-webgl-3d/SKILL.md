---
name: three-webgl-3d
title: Three.js & WebGL: adegan 3D web
category: design
weight: 3
summary: Setup renderer, kamera, cahaya, bahan, geometri prosedural, performa, instancing, kontrol.
triggers: three.js, threejs, webgl, 3d web, adegan 3d, scene 3d, model 3d, render 3d, shader, glsl, babylon, 3d interaktif, objek 3d, kamera 3d, product viewer 3d, galeri 3d
---
# Pengembangan Adegan 3D Web dengan Three.js & WebGL

Bangun pengalaman 3D web yang tajam, realistis atau bergaya artistik kuat, ringan di laptop maupun HP, dan bebas kebocoran memori GPU.

## 1. Setup Renderer, Warna & Pencahayaan Berkelas
- **Renderer modern**: `antialias: true`, `renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2))`, `renderer.outputColorSpace = THREE.SRGBColorSpace`, `renderer.toneMapping = THREE.ACESFilmicToneMapping`, `renderer.toneMappingExposure = 1.05`.
- **Pencahayaan 3 Titik / Lingkungan**: kombinasikan `HemisphereLight` (langit hangat + pantulan tanah sejuk) + `DirectionalLight` utama dengan bayangan lembut (`PCFSoftShadowMap`, `shadow.bias = -0.0005`, frustum kamera bayangan ketat di sekitar subjek agar tidak pecah) + rim light tipis untuk memisahkan siluet dari latar.
- Gunakan `FogExp2` atau gradien langit agar kedalaman ruang terasa atmosferik, bukan melayang di ruang hampa hitam.

## 2. Geometri Prosedural, Material PBR & Performa
- Gunakan `MeshStandardMaterial` dengan variasi `roughness` dan `metalness` realistis (kayu `0.75–0.9`, logam `metalness 0.85, roughness 0.25`, keramik `0.2`). Buat tekstur prosedural tajam via offscreen `HTMLCanvasElement` + `CanvasTexture` bila tanpa aset eksternal.
- **Optimasi Draw Calls**: untuk objek berulang (pohon, gedung, partikel, ubin ≥ 20 buah), WAJIB pakai `THREE.InstancedMesh` alih-alih membuat ratusan `Mesh` terpisah.
- Batasi `delta = Math.min(clock.getDelta(), 0.05)` pada loop animasi dan selalu tangani `resize` (`camera.aspect`, `camera.updateProjectionMatrix()`, `renderer.setSize`).

## 3. Kontrol, Fallback & Pembersihan GPU
- Aktifkan `OrbitControls` dengan `enableDamping = true`, `minDistance`, `maxDistance`, dan `maxPolarAngle` agar kamera tidak menembus lantai.
- Sediakan pembersihan `.dispose()` untuk geometry, material, texture, dan renderer saat unmount, serta pesan ramah bila WebGL tidak didukung perangkat.
