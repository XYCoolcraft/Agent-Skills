---
name: webgl-glsl-shaders
title: WebGL & GLSL Fragment/Vertex Shaders
category: design
weight: 3
summary: Pipeline shader GLSL, SDF, raymarching, FBM/Simplex noise, post-processing, optimasi GPU.
triggers: glsl, fragment shader, vertex shader, raymarching, sdf shader, shadertoy, post processing webgl, custom shader, uniform shader
---
# Pemrograman Shader GLSL & Visual Prosedural GPU

Ciptakan efek visual real-time 60fps langsung di GPU dengan GLSL (WebGL2 / Three.js `ShaderMaterial`) yang bersih secara matematis dan aman di GPU mobile.

## 1. Fondasi Koordinat & Presisi
- Normalisasi UV bebas distorsi aspek: `vec2 uv = (gl_FragCoord.xy - 0.5 * uResolution.xy) / uResolution.y;`.
- Deklarasikan presisi tepat di WebGL (`precision highp float;` untuk waktu/koordinat agar bebas jitter di HP).
- Gunakan `smoothstep(edge0, edge1, x)` dengan lebar anti-aliasing berbasis `fwidth()` atau `1.5 / uResolution.y` agar tepi bentuk SDF tajam tanpa bergerigi (*jaggies*).

## 2. Teknik Inti Kreatif
- **Signed Distance Fields (SDF)**: primitif (lingkaran, kotak rounded, kapsul) + operasi boolean halus (*smooth minimum* `smin`) untuk efek metaball/organik.
- **Noise Prosedural**: Value/Gradient/Simplex noise + *Fractal Brownian Motion (FBM)* 4–5 oktaf dan *domain warping* untuk awan, cairan, plasma, atau tekstur kertas/batu.
- **Raymarching**: batasi langkah (`MAX_STEPS = 64–96`), `MAX_DIST`, `SURF_DIST = 0.001`, hitung normal via *tetrahedron finite differences*, dan tambahkan Fresnel + ambient occlusion murah.
- **Palet Warna Kosinus (Inigo Quilez)**: `a + b * cos(6.28318 * (c * t + d))` untuk gradasi harmonis tanpa banding.

## 3. Optimasi & Fallback
- Hindari percabangan dinamis berat dan loop tak terbatas di fragment shader; periksa `gl.getShaderInfoLog` saat kompilasi untuk menangkap error sintaks GLSL segera.
