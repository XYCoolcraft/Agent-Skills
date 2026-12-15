---
name: live-streaming-obs-audio-routing
title: Live Streaming Production (OBS Studio, Audio Routing & Scene Design)
category: media
weight: 3
summary: Arsitektur live streaming stabil di OBS Studio: bitrate & encoder NVENC/x264, pemisahan track audio Voicemeeter/Application Capture, nested scenes, dan failover.
triggers: obs studio, live streaming, setting obs, audio routing stream, bitrate streaming, scene obs
---

# Live Streaming Production (OBS Studio, Audio Routing & Scene Design)

Siaran langsung tidak memberi kesempatan *take* kedua. Audio yang bocor/gema, frame patah-patah (*dropped frames*), atau salah klik layar pribadi bisa langsung membubarkan penonton. Setup OBS profesional dibangun dengan **modularitas *nested scenes*, pemisahan jalur audio, dan batas bitrate yang realistis**.

## 1. Arsitektur Encoder, Resolusi & Bitrate Stabil
- **Pilih Encoder**: utamakan hardware encoder **NVENC H.264 (New)** (NVIDIA) atau **Apple VideoToolbox / Intel QSV** agar CPU bebas untuk game/aplikasi. Gunakan *Multipass Mode: Two Passes (Quarter Resolution)*, *Look-ahead: OFF* (untuk game gerak cepat), *Psycho Visual Tuning: ON*, *Keyframe Interval: **2 detik*** (wajib untuk Twitch/YouTube/RTMP!).
- **Matriks Resolusi & Bitrate (Upload Speed ≥ 1,5× Bitrate)**:
  - `1080p 60fps` (YouTube Live): **6.000–9.000 Kbps** (H.264) atau hingga 12.000 Kbps; (Twitch cap ~6.000 Kbps — untuk game FPS gerak ekstrem, **936p 60fps @ 6000 Kbps** sering lebih tajam secara *bits-per-pixel* daripada 1080p buram!).
  - `1080p 30fps` (Talkshow/Webinar/Coding): **4.000–5.000 Kbps** sudah sangat jernih.
  - Audio Bitrate: **160–192 Kbps AAC**, Sample Rate **48 kHz** seragam di Windows/macOS maupun OBS (ketidakcocokan 44.1 vs 48 kHz memicu *audio drift* & klik!).

## 2. Audio Routing & Rantai Filter Vokal Bersih
- **Pisahkan Sumber Audio (No Single Desktop Audio Blob)**: matikan *Global Desktop Audio*, gunakan **Application Audio Capture** (OBS modern) atau virtual mixer (Sonar/Wave Link/Voicemeeter/BlackHole) untuk memisahkan **Mic**, **Game/App**, **Discord/Tamu**, dan **Musik** ke track berbeda.
- **VOD Track Separation**: arahkan Musik hanya ke Track 1 (Live) dan kecualikan dari Track 2 (Twitch VOD / Recording) agar arsip rekaman aman dari klaim hak cipta DMCA dan mudah diedit ulang.
- **Urutan Filter Mikrofon di OBS (Urutan Penting!)**:
  1. *Noise Suppression* (RNNoise / NVIDIA Broadcast halus — jangan berlebihan hingga suara terpotong).
  2. *Expander* (lebih natural daripada *Noise Gate* keras untuk meredam bunyi keyboard saat diam).
  3. *3-Band / Parametric EQ* (potong low rumble < 80 Hz, sedikit hangat/clarity sesuai karakter mic).
  4. *Compressor* (Ratio 3:1–4:1, Attack 6 ms, Release 60 ms, agar suara tidak meledak saat bersemangat).
  5. *Limiter* (puncak keras di **-1,5 hingga -3 dB** sebagai pengaman absolut anti-clipping).
- Pasang **Sidechain Ducking** pada track Musik/Game yang dipicu oleh Mikrofon (-6 hingga -10 dB) agar suara pembicara selalu dominan.

## 3. Nested Scenes, Hotkeys & Protokol Anti-Bencana
- **Nested Scenes**: buat scene dasar terpisah (`_CAM_BASE`, `_AUDIO_GLOBAL`, `_ALERTS_OVERLAY`) lalu masukkan sebagai *Source* ke scene utama (`Starting Soon`, `Just Chatting`, `Screen Share`, `Interview Dual`, `BRB`, `Ending`). Mengubah filter kamera sekali otomatis memperbarui seluruh scene!
- **Pre-Flight Check 5 Menit Sebelum Live**: uji *Bandwidth Test Mode*, cek sinkronisasi audio-video (*sync offset ms*), nyalakan *Studio Mode* untuk preview sebelum transisi, tutup notifikasi OS (*Do Not Disturb*), dan siapkan scene darurat *"Technical Difficulties / BRB"* pada 1 tombol hotkey.

## 4. Standar Output
- Sajikan **OBS Output & Video Settings Table**, **Diagram Audio Routing & Track Matrix (Tracks 1–6)**, **Daftar Hierarki Scene & Nested Sources**, serta **Pre-Stream & Troubleshooting Checklist** (rendering lag vs encoding lag vs network dropped frames).
