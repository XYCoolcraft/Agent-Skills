---
name: audio-music-generation-stems
title: Audio/Music Generation, Stem Separation & Neural Audio Codecs
category: ai
weight: 3
summary: Rekayasa AI audio & musik: pemisahan stem (HTDemucs/BS-RoFormer), neural audio codecs (EnCodec/DAC), model generatif (MusicGen/AudioLDM/Stable Audio), loudness mastering, dan evaluasi FAD.
triggers: stem separation, demucs, musicgen, neural audio codec, audio generation, bs-roformer, fade audio, vocal isolation
---

# Audio/Music Generation, Stem Separation & Neural Audio Codecs

Pemrosesan audio generatif dan pemisahan sumber suara (*source separation*) bekerja pada sinyal berdimensi sangat tinggi (44,1–48 kHz = 44.100–48.000 sampel/detik per kanal stereo). Memahami representasi **Neural Audio Codecs**, **Time-Frequency Separation**, dan **Loudness Standards** memisahkan hasil yang terdengar jernih berkelas studio dari output penuh artefak metalik (*phasey/underwater artifacts*).

## 1. Stem Separation & Vocal Isolation Produksi
- **HTDemucs (`htdemucs_ft` / `htdemucs_6s`)**: arsitektur *Hybrid Transformer* dua cabang (domain waktu + spektrogram STFT) memisahkan 4 stem (`vocals, drums, bass, other`) atau 6 stem (`+ guitar, piano`).
- **BS-RoFormer / Mel-Band RoFormer**: *state-of-the-art* saat ini untuk isolasi vokal & instrumental bersih (SDR > 10–12 dB), sangat unggul untuk pra-pemrosesan dataset TTS/voice cloning dan karaoke.
- **Praktik Wajib Separation**:
  - Aktifkan *overlap-add* (`--overlap 0.25` dan `--shifts 2`) untuk meredam artefak tepi potongan segmen.
  - Simpan stem dalam format lossless **WAV/FLAC 24-bit** selama tahap penyuntingan agar tidak terjadi degradasi kompresi berantai (*generation loss*).
  - Evaluasi kualitas pemisahan menggunakan **SI-SDR (Scale-Invariant Signal-to-Distortion Ratio)** pada dataset ber-stem referensi (MUSDB18-HQ).

## 2. Neural Audio Codecs & Arsitektur Generatif
Agar Transformer atau Diffusion mampu memodelkan audio 44,1 kHz secara efisien, sinyal dikompresi menjadi token diskrit atau laten kontinu:
- **Residual Vector Quantization (RVQ) Codecs** (**EnCodec**, **Descript Audio Codec / DAC**, **Mimi**): mengubah audio menjadi $K$ aliran token paralel (*codebooks*) pada 50–86 Hz. Semakin banyak codebook = fidelitas frekuensi tinggi (>12 kHz) makin tajam.
- **Autoregressive LM** (**MusicGen** dengan *delay pattern interleaving* antar codebook): kuat pada kontrol melodi (*chromagram conditioning*) dan struktur musikal jangka pendek.
- **Latent Diffusion / Flow Matching** (**Stable Audio Open**, **AudioLDM2**): beroperasi pada laten VAE kontinu 44,1 kHz stereo; unggul pada efek suara (*SFX/Foley*), tekstur ambient, dan kontrol durasi eksak (*timing conditioning*).

## 3. Post-Processing, Seamless Looping & Mastering Otomatis
Audio mentah hasil model generatif sering memiliki *DC offset*, *clipping*, atau volume tidak konsisten:
```python
import pyloudnorm as pyln, soundfile as sf, numpy as np

audio, sr = sf.read("generated_track.wav")
audio = audio - np.mean(audio, axis=0)  # Hapus DC offset
meter = pyln.Meter(sr)
loudness = meter.integrated_loudness(audio)
# Normalisasi ke standar streaming (-14 LUFS) + true-peak ceiling (-1 dBTP)
normalized = pyln.normalize.loudness(audio, loudness, -14.0)
normalized = np.clip(normalized, -0.891, 0.891)  # Soft limiter/ceiling -1 dBFS
```
- **Seamless Loop**: untuk musik latar game/aplikasi, potong di *zero-crossing* pada batas ketukan (*beat-aligned* via `librosa.beat.beat_track`) dengan *equal-power crossfade* ($\cos/\sin$) 0,5–2 detik.

## 4. Evaluasi & Kepatuhan Hak Cipta
- **Metrik Objektif**: **FAD (Fréchet Audio Distance)** dengan embedding CLAP/VGGish (lebih rendah = kualitas akustik lebih dekat referensi), **CLAP Score** (kesesuaian teks-ke-audio), dan deteksi *audio fingerprinting* terhadap lagu berhak cipta untuk mencegah memorisasi.

## 5. Standar Output
Berikan arsitektur pipeline (separation / generation / codec), skrip Python (`demucs`/`audio-separator`/`audiocraft`/`diffusers` + `pyloudnorm`), konfigurasi kualitas & VRAM, serta panduan evaluasi objektif (SI-SDR/FAD/LUFS).
