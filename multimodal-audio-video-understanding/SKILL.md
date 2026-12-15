---
name: multimodal-audio-video-understanding
title: Multimodal Audio & Video Understanding Pipelines
category: ai
weight: 3
summary: Analisis video & audio dengan model multimodal (Gemini, Qwen2.5-VL/Omni, InternVL): adaptive frame sampling, scene detection, audio-visual alignment, dan ekstraksi terstruktur.
triggers: multimodal video, video understanding, qwen2.5-vl, audio understanding, frame sampling, video analytics ai, temporal grounding
---

# Multimodal Audio & Video Understanding Pipelines

Memasukkan video mentah 60 menit pada 30 FPS langsung ke Vision-Language Model (VLM) berarti memproses 108.000 frame—menghabiskan jutaan token, meledakkan biaya, dan menenggelamkan momen krusial dalam noise. Pipeline produksi memadukan **pra-pemrosesan temporal cerdas**, **penyelarasan audio-visual**, dan **ekstraksi terstruktur ber-timestamp**.

## 1. Strategi Sampling Frame & Anggaran Token
Setiap frame beresolusi tinggi memakan ~256–1.200 token visual (tergantung *dynamic resolution tiling* seperti AnyRes/NaViT).
- **Uniform Low-FPS Sampling**: 0,5–1 FPS cukup untuk kuliah, rapat, atau CCTV lambat; 2–4 FPS untuk olahraga, inspeksi manufaktur, atau UI screen-recording cepat.
- **Content-Aware Keyframe Sampling (PySceneDetect / SSIM / CLIP diff)**: deteksi perpindahan adegan (*shot boundary*) dan perubahan visual signifikan sehingga slide presentasi atau adegan statis 5 menit hanya diwakili 1–2 frame, sementara aksi cepat mendapat resolusi temporal tinggi.
- **Two-Stage Coarse-to-Fine**: tahap 1 scan seluruh video pada resolusi rendah (0,25–0,5 FPS) + transkrip audio untuk menemukan jendela timestamp relevan `[t_start, t_end]`; tahap 2 zoom-in pada segmen kandidat dengan 2–4 FPS resolusi penuh.

## 2. Penyelarasan Audio-Visual (Multimodal Fusion)
Video bukan hanya gambar bergerak—informasi kunci sering berada di narasi, nada suara, atau bunyi mesin.
- **Native Audio-Video Model** (Gemini 2.5, Qwen2.5-Omni): dapat memproses stream audio + visual secara bersamaan, menangkap intonasi, suara latar (*non-speech acoustic events* seperti alarm/batuk/musik), dan konteks visual sekaligus.
- **Hybrid Pipeline** (untuk model vision-only atau video super panjang): ekstrak audio (`ffmpeg -vn -ac 1 -ar 16000`), jalankan ASR + diarisasi (WhisperX/Pyannote) untuk menghasilkan transkrip ber-timestamp `[00:12.4 - 00:18.9] Speaker_1: ...`, lalu sisipkan segmen transkrip yang sejajar tepat di samping *contact sheet* atau urutan frame timestamp yang sama.

## 3. Teknik Engineering Praktis (Timestamp & Spatial Grounding)
```bash
# Ekstrak frame 1 FPS dengan burn-in timestamp pojok kiri atas agar VLM presisi merujuk waktu
ffmpeg -i input.mp4 -vf "fps=1,scale=1024:-2,drawtext=text='%{pts\:hms}':x=16:y=16:fontsize=28:fontcolor=white:box=1:boxcolor=black@0.6" frames/frame_%05d.jpg
```
- **Burn-in Timestamp & Frame Index**: menempelkan teks `MM:SS` langsung di piksel frame secara drastis mengurangi halusinasi timestamp pada VLM (error temporal turun dari ±15 detik menjadi ±1 detik).
- **Skema Output Ber-Event**: paksa output JSON berisi daftar event `[{start_sec, end_sec, event_type, visual_evidence, audio_cue, confidence}]`.

## 4. Failure Modes & Mitigasi
1. **Halusinasi Aksi dari Frame Tunggal**: VLM sering mengira objek diam sedang bergerak jika jarak antar frame terlalu lebar. Untuk deteksi aksi/arah gerakan, berikan sekuens minimal 4–8 frame berdekatan atau *optical flow / motion crop*.
2. **Teks Kecil Tidak Terbaca (UI / Plat / Slide)**: kompresi video + downscaling ke 448px menghancurkan teks. Gunakan resolusi tinggi (`1024–1280px`) khusus untuk frame slide/UI atau crop ROI (*Region of Interest*) sebelum inferensi.
3. **Batas Ukuran File & Timeout**: pecah video >30 menit menjadi *sliding window* ber-overlap (mis. segmen 5 menit dengan overlap 15 detik) agar kejadian di perbatasan segmen tidak terpotong, lalu lakukan *event deduplication* di tahap reducer.

## 5. Standar Output
Berikan arsitektur pipeline (preprocessing FFmpeg/PySceneDetect → multimodal fusion → structured extraction), kalkulasi estimasi token & biaya per jam video, skrip Python siap pakai, dan strategi evaluasi (Temporal IoU / Event F1).
