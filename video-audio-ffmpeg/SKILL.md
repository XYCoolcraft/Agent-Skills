---
name: video-audio-ffmpeg
title: Video, audio & gambar dengan FFmpeg/ImageMagick
category: media
weight: 3
summary: Konversi, potong, gabung, subtitle, kompres, ekstrak frame, normalisasi suara, GIF.
triggers: ffmpeg, konversi video, convert video, potong video, gabung video, kompres video, compress video, ekstrak audio, extract audio, mp3, wav, gif, subtitle video, watermark video, resize gambar, imagemagick, konversi gambar, video ke gif, thumbnail video, normalisasi audio, ubah format
---
# Pengolahan Video, Audio & Gambar dengan FFmpeg & ImageMagick

Jalankan pipeline media yang tajam, kompatibel di semua pemutar (WhatsApp, TikTok, Safari, Android, Windows), cepat, dan bebas artefak kompresi.

## 1. Periksa Media Sebelum Mengolah (`ffprobe`)
Selalu inspeksi resolusi, FPS, codec, durasi, dan stream audio terlebih dahulu:
```bash
ffprobe -v error -show_format -show_streams input.mp4
```

## 2. Resep FFmpeg Produksi yang Teruji
- **Kompres MP4 universal (kompatibel HP/Browser/WA)**:
  `ffmpeg -y -i in.mp4 -c:v libx264 -preset medium -crf 23 -pix_fmt yuv420p -c:a aac -b:a 128k -movflags +faststart out.mp4`
  *(Wajib `-pix_fmt yuv420p` dan `-movflags +faststart` agar bisa diputar di QuickTime/iOS/WhatsApp dan langsung streaming!)*
- **Potong cepat tanpa re-encode** (`-ss` SEBELUM `-i` untuk seek instan; pakai re-encode bila butuh potong akurat per frame):
  `ffmpeg -y -ss 00:00:10 -to 00:00:25 -i in.mp4 -c copy out.mp4`
- **Ekstrak audio MP3 / WAV**:
  `ffmpeg -y -i in.mp4 -vn -c:a libmp3lame -b:a 192k out.mp3`
- **Normalisasi loudness podcast/YouTube (-16 LUFS)**:
  `ffmpeg -y -i in.mp3 -af "loudnorm=I=-16:TP=-1.5:LRA=11" out.mp3`
- **Video ke GIF tajam (2-pass palettegen, bukan konversi mentah berbintik)**:
  `ffmpeg -y -i in.mp4 -vf "fps=15,scale=640:-1:flags=lanczos,split[s0][s1];[s0]palettegen[p];[s1][p]paletteuse" out.gif`
- **Gabung video + audio**:
  `ffmpeg -y -i v.mp4 -i a.m4a -c:v copy -c:a aac -b:a 192k -shortest -movflags +faststart out.mp4`
- **Scale aman codec H.264 (dimensi wajib genap)**: `scale=1080:-2` (bukan `-1` yang bisa menghasilkan tinggi ganjil dan gagal di libx264).

## 3. Verifikasi Hasil Media
Setelah selesai, cek dengan `ffprobe` bahwa berkas keluaran memiliki ukuran > 0, durasi sesuai, audio tidak bisu (cek `volumedetect`), dan tidak ada frame hitam/korup.
