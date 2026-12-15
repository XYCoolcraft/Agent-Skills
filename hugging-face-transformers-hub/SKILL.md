---
name: hugging-face-transformers-hub
title: Hugging Face Ecosystem (Transformers, Diffusers & Hub)
category: ai
weight: 4
summary: Pengembangan AI open-source dengan Hugging Face: Transformers, Inference Providers/Router, LoRA/PEFT fine-tuning, GGUF/quantization, dan Datasets.
triggers: hugging face, huggingface, transformers library, peft lora, hf_token, gradio spaces, gguf quantize, diffusers
---

# Hugging Face Ecosystem (Transformers, Diffusers & Hub)

Gunakan ekosistem Hugging Face secara efisien dan modern: hindari API lawas yang sudah deprecated, perhatikan VRAM/quantization, dan verifikasi lisensi model sebelum deploy komersial.

## 1. Inference API & Custom Provider Integration
- **OpenAI-Compatible Endpoint**: Hugging Face Inference Providers (`https://router.huggingface.co/v1`) mendukung skema `/v1/chat/completions` standar sehingga dapat langsung dihubungkan ke SDK OpenAI atau Custom Provider Xayz Ai menggunakan `HF_TOKEN`.
- **Self-Hosted Serving**: Jangan gunakan `model.generate()` murni di dalam FastAPI untuk produksi multi-user. Gunakan engine inferensi ber-continuous batching seperti **vLLM**, **SGLang**, **TGI (Text Generation Inference)**, atau **llama.cpp / Ollama** (untuk GGUF di CPU/GPU konsumen).

## 2. Fine-Tuning Hemat VRAM (PEFT / LoRA / QLoRA)
- Gunakan `trl` (`SFTTrainer` / `DPOTrainer`) + `peft` (`LoraConfig`) + `bitsandbytes` (NF4 4-bit `bnb_4bit_compute_dtype=torch.bfloat16`) untuk fine-tuning model 7B–70B pada GPU terbatas.
- **Kualitas Data > Kuantitas**: 1.000 contoh kurasi bersih dengan format chat template eksak (`tokenizer.apply_chat_template`) mengalahkan 50.000 data bising.
- Selalu jalankan evaluasi hold-out sebelum dan sesudah fine-tuning untuk mendeteksi *catastrophic forgetting* atau overfitting.

## 3. Datasets, Quantization & Lisensi
- Untuk dataset besar, aktifkan `load_dataset(..., streaming=True)` agar tidak memenuhi disk/RAM.
- Estimasi VRAM kasar: FP16/BF16 ≈ `2 × B` GB, INT8 ≈ `1.1 × B` GB, Q4_K_M/NF4 ≈ `0.65 × B` GB + overhead KV-cache sesuai panjang konteks.
- Wajib cek lisensi di Model Card (`Apache-2.0`, `MIT`, `Llama Community License`, `Gemma Terms`, non-commercial `CC-BY-NC`) sebelum penggunaan produksi.

## 4. Standar Output
- Sertakan kode Python/JS yang mutakhir (memakai `AutoModelForCausalLM`, `apply_chat_template`, atau `router.huggingface.co/v1`), estimasi VRAM realistis, dan langkah verifikasi output.
