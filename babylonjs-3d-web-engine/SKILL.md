---
name: babylonjs-3d-web-engine
title: Babylon.js 3D Web Engine, PBR & Physics Pipeline
category: code
weight: 3
summary: Engineering aplikasi 3D web dengan Babylon.js: tree-shakeable ES6 imports, PBRMaterial/IBL, glTF/Draco, Havok Physics, Thin Instances, dan WebGPU engine.
triggers: babylonjs, babylon.js, havok physics, babylon pbr, thin instances babylon, babylon webgpu, babylon scene, babylon gltf
---
# Babylon.js 3D Web Engine, PBR & Physics Pipeline

Bangun pengalaman 3D web skala produksi (configurator produk, digital twin, simulasi interaktif) dengan Babylon.js menggunakan arsitektur ES6 modular yang hemat bundle dan stabil di desktop maupun mobile.

## 1. Tree-Shakeable Imports & Engine Lifecycle
- **Wajib `@babylonjs/core` Modular**: impor langsung dari submodule (`@babylonjs/core/Engines/engine`, `@babylonjs/core/Meshes/meshBuilder`, `@babylonjs/core/Materials/PBR/pbrMaterial`) + side-effect loader (`@babylonjs/loaders/glTF`) agar ukuran bundle terpangkas dari >4 MB menjadi ratusan KB.
- **WebGPU dengan Fallback WebGL2**: gunakan `WebGPUEngine.IsSupportedAsync` untuk memilih `WebGPUEngine` (dengan `await engine.initAsync()`) dan jatuh ke `Engine` WebGL2 bila belum didukung.
- Selalu daftarkan `ResizeObserver` pada kontainer kanvas yang memanggil `engine.resize()`, dan panggil `scene.dispose()` serta `engine.dispose()` saat komponen unmount agar buffer WebGL/GPU dibebaskan penuh.

## 2. PBR Lighting, IBL Environment & Asset Pipeline glTF
- **Image-Based Lighting (IBL)**: material PBR (`PBRMaterial` / `PBRMetallicRoughnessMaterial`) terlihat hitam/datar tanpa environment texture. Selalu muat file `.env` pre-filtered (dibuat via Babylon IBL tool, jauh lebih kecil dan cepat daripada `.hdr` mentah):
```ts
const envTex = CubeTexture.CreateFromPrefilteredData('/assets/studio.env', scene);
scene.environmentTexture = envTex;
scene.environmentIntensity = 0.9;
```
- **Optimasi Model glTF/GLB**: kompres geometri dengan **Draco** atau **Meshopt** dan tekstur dengan **KTX2 (Basis Universal)** agar VRAM GPU tetap hemat hingga 6x lipat di perangkat mobile.
- **Tone Mapping**: aktifkan `DefaultRenderingPipeline` dengan `imageProcessingEnabled = true`, `toneMappingType = ImageProcessingConfiguration.TONEMAPPING_ACES`, dan `samples = 4` (MSAA) untuk hasil fotorealistis tanpa clipping highlight.

## 3. Optimasi Draw Calls & Fisika Havok
- **Thin Instances (`mesh.thinInstanceSetBuffer`)**: untuk merender ribuan objek identik (pohon, rak gudang, partikel arsitektur), gunakan Thin Instances — seluruh objek dirender dalam **1 draw call** dengan matriks transformasi per instance.
- **Scene Freezing**: pada scene arsitektur/produk yang banyak mesh statis, panggil `mesh.freezeWorldMatrix()` dan `material.freeze()` untuk memotong overhead CPU `evaluateActiveMeshes` tiap frame.
- **Havok Physics (`@babylonjs/havok`)**: muat WASM Havok secara asinkron (`new HavokPlugin(true, await HavokPhysics())`), pisahkan collider sederhana (`PhysicsShapeType.BOX` / `CONVEX_HULL`) dari visual mesh berpoligon tinggi.

## 4. Edge Cases & Debugging
- **Shadow Acne & Peter-Panning**: atur `shadowGenerator.bias`, `normalBias`, dan `usePercentageCloserFiltering = true`; batasi frustum `DirectionalLight` (`autoCalcShadowZBounds = true`) agar resolusi shadow map tidak terbuang percuma.
- **Babylon Inspector**: muat `@babylonjs/inspector` hanya lewat dynamic `import()` di mode development (`import.meta.env.DEV`) agar tidak ikut masuk ke bundle produksi.

## 5. Standar Output
- Sertakan setup engine + resize + dispose yang bersih, konfigurasi PBR + `.env` IBL, strategi optimasi draw call (Thin Instances/KTX2/Draco), dan integrasi Havok bila ada simulasi fisika.
