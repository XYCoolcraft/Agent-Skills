---
name: blender-3d-pipeline-assets
title: 3D Asset Pipeline, Blender & PBR Web/Game Optimization
category: design
weight: 3
summary: Standar produksi aset 3D profesional di Blender: clean quad topology, UV unwrapping, PBR baking, glTF/GLB optimization untuk web/game, dan scripting bpy.
triggers: blender, bpy, gltf, glb, pbr texture, retopology, uv unwrap, 3d asset optimization
---

# 3D Asset Pipeline, Blender & PBR Web/Game Optimization

Aset 3D hasil sculpt atau AI generator sering memiliki ratusan ribu segitiga berantakan, UV tumpang tindih, dan tekstur 4K tak terkompresi yang membuat browser/game lag. Terapkan pipeline produksi yang bersih dari awal.

## 1. Topology, Scale & Pivots
- **Real-World Scale & Transform**: Gunakan satuan meter nyata, terapkan `Ctrl+A → Apply Rotation & Scale` sebelum rigging, UV unwrap, atau export! Scale negatif akan membalik face normals.
- **Clean Topology**: Pertahankan aliran **all-quad** pada area deformasi/animasi (sendi, wajah) dengan support edge loops yang tepat; hindari N-gons (>4 sisi) dan non-manifold geometry. Cek orientasi Face Normals (semua biru di *Face Orientation overlay*).
- **Pivot/Origin**: Letakkan origin di pusat alas objek (Z=0) untuk furnitur/karakter atau di sumbu engsel untuk pintu/roda.

## 2. UV Unwrapping & PBR Texture Efficiency
- Pertahankan **Texel Density** yang seragam di seluruh bagian objek, letakkan seam di area tersembunyi, dan beri padding/margin 4–16px sesuai resolusi agar mipmap tidak bleeding.
- **Channel Packing (ORM)**: Gabungkan 3 peta grayscale ke dalam 1 tekstur RGB (**R** = Ambient Occlusion, **G** = Roughness, **B** = Metallic) untuk memangkas 66% penggunaan VRAM & texture fetch.
- Bake detail high-poly ke low-poly (Normal Map OpenGL `+Y` untuk glTF/Three.js/Blender vs DirectX `-Y` untuk Unreal/DirectX) memakai cage agar bebas artefak ray-miss.

## 3. Export glTF/GLB Optimal untuk Web & Game
- Format standar modern: **`.glb`** (binary glTF 2.0).
- Optimasi pasca-export memakai `gltf-transform`: kompresi geometri **Draco** atau **Meshopt**, kompresi tekstur **WebP** atau **KTX2 (Basis Universal)** (memangkas ukuran 70–90% sekaligus mengurangi memori GPU!).
- Untuk batch automation di Blender, gunakan Python API (`import bpy`) tanpa bergantung pada state UI aktif bila bisa dimanipulasi via data-blocks (`bpy.data`).

## 4. Standar Output
- Berikan checklist pipeline, anggaran polycount/tekstur sesuai platform (Web/Mobile/Desktop), dan skrip `bpy` atau CLI `gltf-transform` siap pakai.
