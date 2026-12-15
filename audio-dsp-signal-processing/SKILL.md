---
name: audio-dsp-signal-processing
title: Audio DSP, Digital Filters & Real-Time Signal Processing
category: code
weight: 3
summary: Pemrosesan sinyal audio & DSP presisi: teorema Nyquist, FFT/STFT, desain filter FIR/IIR, pengukuran loudness LUFS, dan pemrosesan real-time bebas glitch.
triggers: audio dsp, signal processing, fft stft, fir iir filter, lufs loudness, nyquist aliasing, real-time audio
---

# Audio DSP, Digital Filters & Real-Time Signal Processing

Kode audio real-time yang mengalokasikan memori, mengambil mutex, atau melakukan I/O file di dalam *audio callback thread* akan langsung menghasilkan bunyi *click/pop/dropout*. Terapkan disiplin DSP yang ketat.

## 1. Fondasi Sinyal Digital & Filter
- **Nyquist & Anti-Aliasing**: Frekuensi tertinggi yang dapat direpresentasikan tanpa aliasing adalah $f_s / 2$. Selalu pasang filter low-pass anti-aliasing sebelum downsampling (*decimation*) atau gunakan oversampling (2x–4x) sebelum proses non-linear (distorsi/waveshaping/limiter).
- **FIR vs IIR**:
  - **FIR**: Selalu stabil dan bisa berfase linier (*linear phase* — nol distorsi fase), tetapi butuh order lebih tinggi (latensi lebih besar).
  - **IIR (Butterworth, Chebyshev, Biquad RBJ)**: Sangat hemat CPU dan latensi rendah (cocok untuk EQ real-time), namun wajib dicek stabilitas kutubnya (semua pole di dalam unit circle) dan hindari lonjakan parameter mendadak (terapkan *parameter smoothing* eksponensial per sampel agar bebas *zipper noise*!).
- **STFT / FFT**: Selalu terapkan *window function* (Hann/Hamming/Blackman) dengan overlap minimal 50–75% (*COLA condition*) untuk menghindari *spectral leakage* dan artefak blok saat rekonstruksi ISTFT.

## 2. Aturan Emas Real-Time Audio Callback
Di dalam audio callback (Web Audio `AudioWorklet`, JUCE `processBlock`, Rust `cpal`):
- **DILARANG**: `malloc`/`new`/alokasi heap/GC, lock/mutex blocking, syscall/logging/disk/network I/O.
- Komunikasi dengan UI thread wajib memakai **Lock-Free Single-Producer Single-Consumer (SPSC) Ring Buffer** atau variabel atomik (`std::atomic` / `Atomics` di `SharedArrayBuffer`).
- Hindari angka *denormal floating-point* yang memperlambat CPU 10x pada ekor reverb/filter (flush-to-zero / tambahkan offset DC sangat kecil).

## 3. Standar Output
- Sertakan rumus matematis / implementasi kode bersih (Python `scipy.signal` untuk offline/prototipe, atau C++/Rust/Web Audio `AudioWorklet` untuk real-time), spesifikasi sample rate & buffer size, serta target loudness (ITU-R BS.1770 / `-14 LUFS` streaming, `-1 dBTP` true peak).
