---
name: hls-dash-live-streaming-cdn
title: Video Streaming Pipeline (HLS, DASH, ABR & CDN)
category: media
weight: 3
summary: Arsitektur streaming video VOD dan Live skala besar: FFmpeg ABR encoding ladder, HLS/CMAF segmentasi, CDN caching, dan proteksi signed URL.
triggers: hls streaming, m3u8, dash video, abr ladder, live streaming rtmp, cmaf, video vod cdn, hls.js
---

# Video Streaming Pipeline (HLS, DASH, ABR & CDN)

Menyajikan file `.mp4` mentah 200 MB lewat `<video src="...">` membuat pengguna HP buffering parah dan menghabiskan biaya bandwidth saat mereka hanya menonton 15 detik pertama. Gunakan **Adaptive Bitrate Streaming (HLS/CMAF)**.

## 1. Encoding Ladder (ABR) yang Efisien
- Buat minimal 3–4 rendisi sesuai target audiens (contoh praktis: `360p @ 800 kbps`, `480p @ 1.4 Mbps`, `720p @ 2.8 Mbps`, `1080p @ 5 Mbps`) menggunakan H.264 (`libx264`, `-profile:v main/high`, `-pix_fmt yuv420p`) + audio AAC (`128 kbps`, 48 kHz) agar kompatibel di 99.9% perangkat (Safari iOS, Android, Smart TV, Desktop).
- **Kunci Keyframe Alignment (Wajib)**: Set GOP tetap (`-g 48 -keyint_min 48 -sc_threshold 0` untuk 24fps atau `-g 60` untuk 30fps, durasi segmen 2s atau 4s) agar perpindahan kualitas antar rendisi berlangsung mulus tepat di batas segmen tanpa glitch!
- Gunakan **fMP4 / CMAF** (`-hls_segment_type fmp4`) agar segmen yang sama bisa dipakai baik oleh HLS maupun DASH (hemat storage & naikkan CDN cache hit ratio 2x).

## 2. Playback & CDN Caching
- Di browser non-Safari, gunakan **`hls.js`** atau **Shaka Player**; di Safari/iOS gunakan dukungan HLS native (`video.canPlayType('application/vnd.apple.mpegurl')`).
- **Cache-Control Optimal**:
  - Segmen immutable (`.m4s`/`.ts`): `Cache-Control: public, max-age=31536000, immutable`.
  - Playlist VOD (`.m3u8`): `Cache-Control: public, max-age=3600`.
  - Playlist Live (`.m3u8`): `Cache-Control: public, max-age=1, stale-while-revalidate=2` (jangan pernah cache playlist live terlalu lama!).
- Proteksi konten berbayar dengan **CDN Signed URL / Signed Cookies** (Cloudflare/CloudFront) + CORS header akurat.

## 3. Standar Output
- Berikan perintah FFmpeg multi-rendition HLS/CMAF lengkap, contoh master playlist `.m3u8`, player `hls.js` dengan fallback Safari, dan header caching CDN.
