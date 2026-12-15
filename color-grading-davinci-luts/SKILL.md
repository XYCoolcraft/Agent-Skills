---
name: color-grading-davinci-luts
title: Color Grading Workflow (DaVinci Resolve, Scopes & LUTs)
category: media
weight: 3
summary: Alur kerja color correction & grading profesional di DaVinci Resolve: color management (CST/ACES), membaca scopes, node tree terstruktur, skin tone, dan delivery.
triggers: color grading, davinci resolve, lut, color correction, waveform scopes, rec709
---

# Color Grading Workflow (DaVinci Resolve, Scopes & LUTs)

Color grading bukan sekadar menempelkan LUT sinematik ke klip Log lalu berharap terlihat bagus. LUT yang dipasang sembarangan merusak *highlights*, membuat warna kulit oranye/hijau pucat, dan menghasilkan kontras antar-shot yang belang. Grading profesional selalu memisahkan **Color Management**, **Color Correction (Balancing)**, dan **Creative Look**.

## 1. Color Management yang Benar (CST vs RCM vs ACES)
- **Jangan Grade Langsung di Atas Display LUT**: selalu bekerja di ruang warna lebar (*Wide Gamut*) seperti **DaVinci Wide Gamut / Intermediate (DWG/I)** atau **ACEScct**, lalu konversi ke target delivery (**Rec.709 Gamma 2.4** untuk broadcast/web standar, atau **Rec.709-A** di macOS untuk menghindari *gamma shift* di QuickTime).
- **Pipeline Node CST (Color Space Transform)**:
  - *Node Awal*: CST Input (mis. Sony S-Log3 / S-Gamut3.Cine → DWG / DaVinci Intermediate).
  - *Node Tengah*: seluruh koreksi eksposur, white balance, dan look berjalan di ruang DWG yang konsisten.
  - *Node Akhir*: CST Output (DWG / DaVinci Intermediate → Rec.709 / Gamma 2.4 dengan *Tone Mapping: Luminance Mapping* dan *Gamut Mapping: Saturation Compression*).

## 2. Membaca Video Scopes (Mata Bisa Menipu, Scopes Tidak)
- **Waveform (Luma)**: jaga *shadows* tidak jatuh mati di 0 IRE kecuali diinginkan; kulit umumnya berada di rentang **45–70 IRE** tergantung warna kulit; *highlights* tidak terpotong rata (*clipped*) di 100 IRE.
- **RGB Parade**: untuk *white balance* netral, sejajarkan puncak dan dasar saluran Red, Green, Blue pada objek putih/abu-abu/hitam di adegan.
- **Vectorscope (Skin Tone Indicator)**: aktifkan *Skin Tone Line* (garis I-line antara merah dan kuning). Isolasi wajah dengan *Power Window* sementara—apapun etnis subjek, rona kulit manusia yang sehat selalu jatuh sangat dekat di sepanjang garis ini.

## 3. Arsitektur Fixed Node Tree (8 Node Standar)
Bangun struktur node konsisten di setiap klip agar cepat direvisi:
1. `NR` (Temporal/Spatial Noise Reduction — selalu di paling awal atau diaktifkan saat render).
2. `CST In` (Kamera Log → DWG).
3. `Exposure & Contrast` (Offset / Pivot / HDR Wheels).
4. `White Balance & Saturation` (Temp/Tint + ColorSlice/HSV Saturation agar warna tetap padat, bukan neon).
5. `Shot Matching` (menyamakan kamera A/B dan kontinuitas antar adegan).
6. `Secondaries` (Power Windows, Qualifier kulit/langit, Relight halus — gunakan *tracking* dan *softness* tinggi agar tidak terlihat artifisial).
7. `Look / Film Emulation` (Split-toning halus, Kurva Hue vs Hue/Sat/Lum, Halation, Film Grain).
8. `CST Out` (DWG → Rec.709) + `Sharpen/Limiter` (Broadcast Safe jika perlu).

## 4. Standar Output
- Sajikan **Color Pipeline Spec** sesuai kamera sumber & platform tujuan, **Diagram Node Tree** beserta urutan koreksi per adegan, panduan troubleshooting masalah spesifik (*log banding, mixed lighting LED hijau, macOS gamma shift*), dan checklist ekspor final (ProRes 422 HQ / DNxHR / H.265 10-bit).
