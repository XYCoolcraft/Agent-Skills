---
name: rf-antenna-lorawan-iot
title: RF Engineering, Link Budget, Antenna Design & LoRaWAN IoT
category: general
weight: 3
summary: Rekayasa nirkabel jarak jauh & LoRaWAN: perhitungan Link Budget & Fresnel Zone, impedance matching 50 Ohm (VSWR/Smith Chart), tuning SF/BW/ADR LoRa, dan kepatuhan pita frekuensi AS923 Indonesia.
triggers: lorawan, rf engineering, link budget, antenna design, vswr, fresnel zone, as923, lora spreading factor, smith chart
---

# RF Engineering, Link Budget, Antenna Design & LoRaWAN IoT

Klaim pemasaran *"jangkauan LoRa 15 km"* langsung runtuh menjadi 400 meter di lapangan apabila antena tidak cocok impedansi (*VSWR buruk*), *Fresnel Zone* terhalang gedung/pohon, *Spreading Factor* disetel sembarangan, atau perangkat memakai pita frekuensi ilegal. Rekayasa RF selalu dimulai dari **matematika Link Budget dan fisika propagasi**.

## 1. Link Budget & Zona Fresnel (Wajib Sebelum Deployment!)
Hitung daya terima $P_{	ext{rx}}$ (dalam dBm) dan pastikan memiliki **Fade Margin minimal 10–15 dB** di atas sensitivitas receiver:
$$P_{	ext{rx}} = P_{	ext{tx}} + G_{	ext{tx}} - L_{	ext{tx}} - 	ext{FSPL} - L_{	ext{misc}} + G_{	ext{rx}} - L_{	ext{rx}}$$
- **Free Space Path Loss (FSPL)**:
  $$	ext{FSPL (dB)} = 32.45 + 20\log_{10}(d_{	ext{km}}) + 20\log_{10}(f_{	ext{MHz}})$$
  (Di lingkungan urban/hutan tropis, eksponen *path loss* $n$ naik dari 2,0 menjadi $3.0	ext{–}4.5$ — gunakan model *Okumura-Hata / COST-231* atau pengukuran RSSI/SNR lapangan).
- **Radius Zona Fresnel Pertama** pada titik tengah lintasan jarak $d$ (km):
  $$r_1 	ext{ (meter)} = 8.657 \sqrt{rac{d_{	ext{km}}}{f_{	ext{GHz}}}}$$
  Minimal **60% dari Zona Fresnel pertama** harus bebas hambatan agar propagasi mendekati *Line-of-Sight*! Pada 923 MHz jarak 5 km, $r_1 pprox 20.1	ext{ m}$ → antena perlu ketinggian efektif $> 12	ext{ m}$ di atas penghalang!

## 2. Desain Antena, Impedance Matching & PCB RF
- **Impedance Matching $50\,\Omega$**: ketidaksesuaian impedansi memantulkan daya kembali ke PA (*Power Amplifier*). Koefisien pantulan $\Gamma = rac{Z_L - Z_0}{Z_L + Z_0}$, $	ext{VSWR} = rac{1+|\Gamma|}{1-|\Gamma|}$, dan $	ext{Return Loss} = -20\log_{10}|\Gamma|$. Target produksi: **$	ext{VSWR} \le 1.5	ext{–}2.0$** ($	ext{RL} \ge 10	ext{–}14	ext{ dB}$) diukur menggunakan **VNA (NanoVNA/Keysight)** — selalu sisakan *Pi-matching network* (3 pad pasif L/C) tepat sebelum konektor/antena PCB!
- **Jalur RF PCB**: gunakan *Coplanar Waveguide with Ground (CPWG)* $50\,\Omega$ sependek mungkin, *via stitching* rapat ($\le \lambda/20$) di sepanjang jalur RF, *keep-out zone* bebas tembaga di bawah antena chip/PCB, dan jangan pernah menyalakan pemancar daya tinggi tanpa beban antena!

## 3. Rekayasa LoRaWAN & Regulasi Indonesia (AS923-2)
- **Pita Frekuensi Indonesia**: **AS923-2** (`920–923 MHz`, sesuai regulasi SDPPI/Komdigi — BUKAN EU868 atau US915!). Perhatikan batas EIRP maksimum ($\le 16	ext{ dBm}$ di AS923 default / sesuai izin kelas) dan *dwell time* maksimal 400 ms!
- **Trade-off Spreading Factor (SF7–SF12) pada BW 125 kHz**:
  - Setiap kenaikan +1 SF menambah sensitivitas ~2,5 dB (jangkauan naik ~1,3×), **TETAPI menggandakan Time-on-Air (ToA) ~2×** → baterai boros 2× dan peluang tabrakan paket (*ALOHA collision*) naik tajam!
  - Contoh: payload 20 byte di SF7 ≈ 56 ms ToA; di SF12 ≈ **1.482 ms** (melanggar batas *dwell time* 400 ms AS923!).
- **Adaptive Data Rate (ADR)**: aktifkan ADR untuk node statis agar *Network Server* (ChirpStack / TTN) otomatis menurunkan SF ke nilai tercepat yang masih aman; matikan ADR untuk aset bergerak (*asset tracker*) dan pakai *blind ADR / multi-SF*.
- **Efisiensi Payload**: JANGAN kirim JSON teks lewat LoRaWAN! Kemas data sensor ke format biner ringkas (**CayenneLPP / custom bit-packed struct 8–16 byte**).

## 4. Standar Output
Berikan tabel kalkulasi Link Budget + Fresnel Zone + Fade Margin, pemilihan parameter LoRa (AS923-2, SF, BW, CR, estimasi Time-on-Air & umur baterai), skema payload biner + decoder JS/Python, serta checklist layout PCB RF & pengukuran VNA.
