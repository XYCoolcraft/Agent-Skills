---
name: signal-processing-fft-wavelets
title: Digital Signal Processing (DSP), FFT, Filter Banks & Wavelets
category: code
weight: 3
summary: Analisis & pemrosesan sinyal ilmiah/industri: teorema Nyquist & anti-aliasing, Welch PSD, desain filter IIR/FIR (sosfiltfilt), STFT vs Continuous/Discrete Wavelet Transform (PyWavelets).
triggers: signal processing, fft, wavelet transform, pywavelets, butterworth filter, stft spectrogram, psd welch, dsp filter
---

# Digital Signal Processing (DSP), FFT, Filter Banks & Wavelets

Menerapkan `np.fft.fft()` mentah pada sinyal sensor (getaran mesin, ECG/EEG, seismik, akustik, arus listrik) tanpa memahami *spectral leakage*, *aliasing*, *phase distortion*, dan keterbatasan resolusi waktu-frekuensi menghasilkan puncak frekuensi palsu dan bentuk gelombang terdistorsi.

## 1. Akuisisi, Nyquist & Analisis Spektral yang Benar
- **Anti-Aliasing Hardware**: frekuensi pencuplikan $f_s$ wajib memenuhi $f_s > 2 f_{\max}$ (praktik rekayasa: $f_s \ge 5	ext{–}10 f_{\max}$). Aliasing yang sudah terjadi saat ADC **TIDAK BISA** diperbaiki secara digital — pasang filter *low-pass* analog sebelum ADC!
- **Windowing & Spectral Leakage**: sinyal diskrit terbatas memicu kebocoran spektrum jika tidak periodik tepat di jendela. Terapkan window **Hann** (umum/analisis spektral) atau **Flat-Top** (bila butuh akurasi amplitudo puncak tinggi) setelah membuang DC offset (`scipy.signal.detrend`).
- **Welch's PSD (`scipy.signal.welch`)**: daripada satu periodogram FFT yang sangat bising (varians tidak mengecil walau panjang data bertambah!), gunakan metode Welch (rata-rata segmen ber-overlap 50% ber-window Hann) untuk estimasi *Power Spectral Density* (satuan $	ext{V}^2/	ext{Hz}$) yang mulus dan konsisten.

## 2. Desain Filter Digital: FIR vs IIR & Zero-Phase Filtering
- **IIR (Butterworth, Chebyshev, Elliptic)**: orde rendah, latensi kecil, komputasi ringan, namun **fase non-linier**. **ATURAN MUTLAK di SciPy**: SELALU gunakan format **Second-Order Sections (`output='sos'`) + `sosfilt` / `sosfiltfilt`**! Format transfer function polinomial `(b, a)` mengalami ketidakstabilan numerik parah pada orde $> 6	ext{–}8$ atau cutoff sempit!
- **FIR (`firwin` / `remez`)**: selalu stabil dan memiliki **linear phase** (penundaan grup konstan $	au_g = (M-1)/(2 f_s)$ — bentuk pulsa/gelombang QRS ECG tidak terdistorsi!), meski butuh orde lebih tinggi.
- **Offline vs Real-Time**: untuk analisis offline (post-processing), pakai `scipy.signal.sosfiltfilt` (maju-mundur → **zero phase distortion**!). Untuk sistem real-time/kontrol, JANGAN pakai `filtfilt` (non-kausal!); pakai `sosfilt` kausal dengan menyimpan state `zi`.

## 3. Analisis Sinyal Non-Stasioner: STFT vs Wavelets (`PyWavelets`)
Pada sinyal yang frekuensinya berubah seiring waktu (benturan bantalan mesin, *chirp*, anomali ECG), FFT kehilangan seluruh informasi waktu:
- **STFT (Short-Time Fourier Transform)**: resolusi waktu–frekuensi tetap ($\Delta t \cdot \Delta f \ge rac{1}{4\pi}$). Jendela pendek = presisi waktu tajam tapi frekuensi kabur; jendela panjang = sebaliknya.
- **Wavelet Transform (CWT & DWT/MODWT)** — resolusi **multi-skala** (tajam di waktu untuk transien frekuensi tinggi, tajam di frekuensi untuk tren frekuensi rendah!):
  - **CWT (`pywt.cwt`, wavelet `cmor` / `morl`)**: ideal untuk visualisasi *scalogram* transien dan deteksi cacat *bearing* / EEG.
  - **DWT / Wavelet Denoising (`pywt.wavedec` + BayesShrink / VisuShrink soft thresholding)**: membersihkan derau putih sambil mempertahankan tepi tajam (*spikes/discontinuities*) yang hancur oleh filter low-pass biasa!

## 4. Failure Modes & Standar Output
1. **Decimation Tanpa Anti-Aliasing**: melakukan `signal[::10]` langsung menyebabkan aliasing berat! Selalu gunakan `scipy.signal.decimate` atau `resample_poly` yang menyertakan filter anti-aliasing internal.
2. **Edge Transients**: filter dan wavelet mengalami efek tepi (*ringing*) di awal/akhir sinyal; gunakan *mirror/symmetric padding* (`mode='symmetric'`) dan pangkas *cone of influence (COI)*.
- **Standar Output**: kalkulasi parameter sampling & resolusi ($\Delta f = f_s / N$), kode Python (`scipy.signal` dengan `sos` + `PyWavelets`), plot respons frekuensi (magnitude & phase/group delay), dan verifikasi SNR sebelum/sesudah pemrosesan.
