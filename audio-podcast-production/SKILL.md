---
name: audio-podcast-production
title: Produksi Audio, Podcast & Mastering Suara (FFmpeg/DAW)
category: media
weight: 2
summary: Rantai olah vokal (HPF, noise reduction, EQ, compressor, de-esser, loudnorm -16/-14 LUFS), chapter & metadata.
triggers: podcast, mastering audio, edit audio, bersihkan suara, noise reduction, hilangkan noise, lufs, voice over, voiceover, equalizer audio, kompresor audio
---
# Produksi Audio, Voice-Over & Mastering Podcast Profesional

Hasilkan suara vokal yang jernih, hangat, konsisten volumenya di semua perangkat (earphone, speaker HP, mobil), dan bebas noise mengganggu.

## 1. Rantai Pemrosesan Vokal Standar (Urutan Penting!)
1. **High-Pass Filter (HPF) 75–90 Hz**: buang gemuruh AC, sentuhan meja, dan angin rendah tanpa mengubah karakter suara.
2. **Noise Reduction / Gate halus**: kurangi desis latar secukupnya (jangan terlalu agresif hingga suara terdengar robotik/underwater).
3. **EQ Korektif**: kurangi *muddiness* (200–350 Hz, -2 hingga -3 dB), jaga kejelasan vokal (2–4 kHz, +1.5 dB lembut), dan kendalikan bunyi *s/sh* tajam (5–8 kHz, De-Esser).
4. **Kompresi Ringan** (`ratio 3:1`, `attack 10ms`, `release 100ms`, gain reduction 3–6 dB) agar bisikan terdengar dan teriakan tidak menyakitkan telinga.
5. **Loudness Normalization & True Peak Limiter**:
   - Podcast stereo / mobile: **-16 LUFS**, True Peak **-1.5 dBTP** (mono podcast: **-19 LUFS**).
   - YouTube / Spotify: **-14 LUFS**, True Peak **-1.0 dBTP**.

## 2. Rantai FFmpeg Siap Pakai
```bash
ffmpeg -y -i raw.wav -af "highpass=f=80,afftdn=nf=-25,acompressor=threshold=-20dB:ratio=3:attack=10:release=100,loudnorm=I=-16:TP=-1.5:LRA=11" -c:a libmp3lame -b:a 192k master.mp3
```
Sertakan metadata ID3 lengkap (`title`, `artist`, `album`, sampul) dan verifikasi hasil menggunakan analisis loudness (`volumedetect` / `ebur128`).
