---
name: diffusion-models-controlnet-lora
title: Diffusion Models, Flux/SDXL, ControlNet & LoRA Fine-Tuning
category: ai
weight: 3
summary: Rekayasa pipeline generatif gambar produksi: arsitektur DiT/Flow Matching (Flux/SD3.5) vs UNet (SDXL), training LoRA (Kohya/Diffusers), ControlNet/IP-Adapter, dan optimasi inferensi.
triggers: diffusion model, controlnet, lora training, flux sdxl, comfyui pipeline, ip adapter, flow matching, diffusers
---

# Diffusion Models, Flux/SDXL, ControlNet & LoRA Fine-Tuning

Mengubah model difusi dari eksperimen prompt menjadi pipeline produksi (katalog produk konsisten, aset game, arsitektur, atau virtual try-on) menuntut kendali presisi atas **komposisi spasial (ControlNet)**, **identitas/gaya (LoRA & IP-Adapter)**, serta **latensi inferensi** agar biaya per gambar tetap ekonomis.

## 1. Evolusi Arsitektur: UNet (SDXL) vs MMDiT / Flow Matching (Flux / SD3.5)
- **SDXL (Latent Diffusion UNet)**: ekosistem paling matang untuk ControlNet, IP-Adapter, inpainting, dan fine-tuning ringan; memakai *noise prediction* ($\epsilon$-pred) dan *Classifier-Free Guidance (CFG)* skala `5.0–7.5`.
- **Flux / SD3.5 (Rectified Flow + MMDiT)**: memakai *Flow Matching* (lintasan lurus antara noise $x_0$ dan data $x_1$: $x_t = (1-t)x_0 + t x_1$, target kecepatan $v = x_1 - x_0$) dengan dual text encoder (T5-XXL + CLIP) sehingga unggul jauh dalam **tipografi teks, anatomi tangan, dan kepatuhan prompt panjang**. Perhatikan Flux.1-dev adalah *guidance-distilled* (pakai `guidance_scale ~ 3.5` tertanam, bukan CFG ganda 2× NFE!).

## 2. Training LoRA Berkualitas Produksi (Karakter, Produk, Gaya)
Kualitas LoRA 80% ditentukan oleh **kurasi dataset & captioning**, bukan sekadar jumlah step:
- **Dataset**: 15–30 gambar tajam (resolusi $\ge 1024	ext{px}$, bebas watermark/kompresi parah), beragam sudut, pencahayaan, dan latar belakang. Aktifkan *Aspect Ratio Bucketing* agar objek tidak terpotong paksa menjadi persegi.
- **Strategi Captioning (Kritis!)**: deskripsikan segala sesuatu yang **ingin bisa diubah saat inferensi** (latar belakang, pakaian, pencahayaan), dan gunakan **trigger token unik** (mis. `ohwx_chair`) untuk konsep yang ingin dikunci! Jika semua foto produk memakai latar putih dan caption tidak menyebut "white studio background", latar putih akan terkunci permanen di bobot LoRA (*concept bleeding*).
- **Hyperparameter Aman**: `rank=16..32`, `alpha=rank` (atau `rank/2`), `optimizer=AdamW8bit / Prodigy`, LR UNet/DiT `1e-4` (teks encoder `1e-5` atau dibekukan untuk Flux), `min_snr_gamma=5.0` (SDXL), *noise offset* `0.03` untuk kontras dinamis. Simpan checkpoint setiap 250 step dan evaluasi visual dengan **fixed validation grid** (seed & prompt tetap) untuk mendeteksi *overfitting/deep-frying*.

## 3. Kendali Spasial & Pipeline Produksi (`diffusers` / ComfyUI Headless)
- **ControlNet & Union ControlNet**: kunci struktur geometris menggunakan *Canny/Lineart* (sketsa/produk), *Depth* (DepthAnythingV2 untuk interior/arsitektur), atau *OpenPose/DWPose* (pose manusia). Atur `controlnet_conditioning_scale` (`0.6–0.85`) dan `control_guidance_end` (`0.8`) agar detail tekstur halus tetap natural di 20% langkah terakhir.
- **IP-Adapter / InstantID / PuLID**: injeksi referensi gaya atau identitas wajah secara *zero-shot* melalui *decoupled cross-attention* tanpa perlu training ulang.
- **Optimasi Inferensi**: aktifkan `torch.compile`, **FP8 quantization** (`torchao` / `quanto`) untuk Flux agar muat di 16–24 GB VRAM, **TAESD** untuk preview cepat, serta sampler cepat (**DPM++ 2M Karras** 20–25 step atau distilled **Flux.1-Schnell / Hyper-SD / LCM** 4–8 step).

## 4. Failure Modes & Standar Output
- **VAE Tiling Artifacts & Banding**: selalu aktifkan `pipe.vae.enable_tiling()` dan jalankan VAE decode di `float32`/`bfloat16` (hindari `float16` di VAE SDXL yang menghasilkan NaN/gambar hitam!).
- **Standar Output**: rancangan pipeline end-to-end (preprocessing → conditioning → sampling → upscale/face-restore), konfigurasi training LoRA + pedoman captioning, skrip `diffusers` atau spesifikasi workflow ComfyUI API, dan estimasi VRAM/waktu per gambar.
