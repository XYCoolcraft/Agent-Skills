---
name: voxel-minecraft-engine
title: Mesin dunia voksel 3D ala Minecraft
category: design
weight: 4
summary: Chunk, meshing face-culling, fisika pemain, raycast DDA, kontrol PC/Android, siklus hari waktu nyata.
triggers: minecraft, voxel, voksel, dunia blok, block world, game blok, sandbox 3d, city ai, kota ai, craft game, game 3d blok, terrain generator, perlin noise, world generation, chunk, /clone[^.!?
]*?minecraft/i
---
# Mesin Dunia Voksel 3D (Gaya Minecraft dengan Three.js / WebGL)

Bangun dunia voksel 3D yang mulus 60fps, memiliki generatif terrain kaya bioma, fisika pemain akurat, interaksi pasang/hancurkan blok presisi, dan nyaman dimainkan di PC maupun HP.

## 1. Arsitektur Chunk & Meshing Cepat (WAJIB Face-Culling)
- **JANGAN pernah membuat 1 `THREE.Mesh` per blok** (10.000 blok langsung membekukan browser).
- Simpan dunia dalam **Chunk `16 × 128 × 16`** (`Uint8Array` datar: `idx = x + z * 16 + y * 256`).
- **Face Culling**: saat membangun `BufferGeometry` chunk, hanya emit 1 quad (2 segitiga) untuk sisi blok yang berbatasan dengan blok udara atau transparan (termasuk mengecek chunk tetangga di tepi `x=0/15`, `z=0/15`).
- Gunakan **Texture Atlas prosedural** (kanvas 16×16 pixel-art per jenis blok dengan `THREE.NearestFilter` agar tajam tanpa blur) + *ambient occlusion* sederhana di sudut vertex agar dunia terlihat bervolume dan artistik.
- Pisahkan mesh solid dan mesh transparan (air/daun/kaca) serta bangun ulang hanya chunk yang berubah (*dirty chunk queue*, maks. 1–2 chunk per frame agar bebas stutter).

## 2. Terrain Prosedural, Raycast DDA & Fisika Pemain
- **Terrain**: kombinasikan *multi-octave Simplex/Perlin noise* untuk ketinggian daratan, noise kedua untuk bioma (padang rumput, gurun, salju, hutan), permukaan air di `SEA_LEVEL`, pohon, dan gua sederhana.
- **Raycast DDA (Amanatides & Woo)**: telusuri grid voksel dari posisi mata sepanjang arah pandang (jangkauan 5–6 blok) untuk menemukan blok target + normal sisi yang terkena (untuk menaruh blok baru tanpa menindih AABB pemain!).
- **Fisika AABB Pemain**: kapsul/kotak `0.6 × 1.8 × 0.6`, gravitasi, lompat, dan resolusi tabrakan terpisah per sumbu (`X → Z → Y`) agar bisa meluncur mulus di dinding tanpa nyangkut.

## 3. Kontrol PC & Android + Siklus Hari
- **PC**: Pointer Lock (`WASD`, `Space` lompat, `Shift` jongkok, klik kiri hancurkan, klik kanan pasang, angka `1–9` / scroll untuk hotbar).
- **Android/HP**: joystick virtual kiri + geser kanan untuk kamera + tombol aksi Loncat / Pecah / Pasang yang ergonomis.
- Tambahkan siklus siang–malam (warna langit, matahari/bulan, intensitas `DirectionalLight` + `Fog`) serta simpan perubahan blok di `localStorage` / IndexedDB.
