---
name: ollama-llamacpp-local-inference
title: Ollama & llama.cpp Local LLM Inference
category: ai
weight: 3
summary: Deployment LLM lokal & air-gapped dengan GGUF, kuantisasi K-quant/IQ, hybrid CPU-GPU offload, flash attention, dan tuning RAM/VRAM di perangkat edge maupun workstation.
triggers: ollama, llama.cpp, gguf, local llm, k-quant, modelfile, llama-server, kuantisasi lokal
---

# Ollama & llama.cpp Local LLM Inference

Menjalankan LLM secara lokal (laptop Apple Silicon, workstation GPU konsumer 8–24 GB, atau server *air-gapped* on-premise) menuntut keseimbangan ketat antara *memory bandwidth*, presisi kuantisasi GGUF, dan ukuran konteks agar model tetap responsif (>15 tok/s) tanpa kehabisan RAM.

## 1. Memahami Kuantisasi GGUF (K-Quants & I-Quants)
Jangan asal memilih `Q4_0`. Gunakan matriks pemilihan berbasis *perplexity degradation* dan *memory bandwidth*:
- **`Q8_0`** (~8.5 bpw): nyaris *lossless* vs FP16; ideal jika VRAM cukup atau untuk model kecil (≤8B) pada tugas coding/reasoning kritis.
- **`Q6_K` / `Q5_K_M`** (~6.6 / 5.7 bpw): *sweet spot* kualitas tertinggi untuk model 14B–32B; degradasi *perplexity* <0,05.
- **`Q4_K_M`** (~4.8 bpw): standar emas produksi lokal — memangkas VRAM ~70% dengan degradasi minimal; memakai 6-bit untuk tensor sensitif (`attention.wv`, `feed_forward.w2`).
- **`IQ4_XS` / `IQ3_M`** (Importance Matrix / `imatrix`): pakai saat VRAM sangat mepet (mis. 70B di 32–48 GB unified memory); wajib dibuat dengan berkas kalibrasi `imatrix` agar tidak rusak pada bahasa non-Inggris/kode.

## 2. Rumus Bandwidth & Hybrid CPU-GPU Offload
Pada tahap *decode* (1 token/langkah), kecepatan inferensi dibatasi *memory bandwidth*:
`Max_tok_per_sec ≈ Memory_Bandwidth_GBps / Model_Size_GB`
- Contoh: RTX 4090 (1008 GB/s) + model 8B Q4_K_M (~4.9 GB) → batas teoretis ~205 tok/s (aktual ~130–160 tok/s).
- Contoh: DDR5 dual-channel CPU (~75 GB/s) + model 14B Q4_K_M (~9 GB) → ~6–8 tok/s.
- **Aturan offload (`-ngl` / `num_gpu`)**: bila model tidak muat penuh di VRAM, offload sebanyak mungkin layer ke GPU (`-ngl 32`), sisanya di RAM. Memindahkan bahkan 5 layer ke CPU langsung menjatuhkan kecepatan 3–5× karena bottleneck PCIe + RAM bandwidth.

## 3. Tuning Produksi `llama-server` & Ollama
```bash
# llama-server produksi: Flash Attention + KV-cache Q8_0 + parallel slots
llama-server -m ./models/qwen2.5-coder-14b-q4_k_m.gguf \
  -ngl 99 --ctx-size 16384 --parallel 4 \
  --flash-attn --cache-type-k q8_0 --cache-type-v q8_0 \
  --threads 8 --batch-size 1024 --ubatch-size 512 \
  --host 127.0.0.1 --port 8080 --metrics
```
Untuk **Ollama** di server:
- Set env systemd: `OLLAMA_FLASH_ATTENTION=1`, `OLLAMA_KV_CACHE_TYPE=q8_0`, `OLLAMA_NUM_PARALLEL=4`, `OLLAMA_MAX_LOADED_MODELS=2`, `OLLAMA_KEEP_ALIVE=15m`.
- Buat `Modelfile` eksplisit dengan `PARAMETER num_ctx 8192` (default Ollama sering hanya 2048–4096 sehingga memotong prompt panjang secara diam-diam!).

## 4. Failure Modes & Diagnostik
1. **Silent Context Truncation di Ollama**: prompt > `num_ctx` terpotong dari awal tanpa error. Selalu verifikasi `prompt_eval_count` di respons JSON.
2. **Thread Oversubscription di CPU**: memakai `--threads` = seluruh logical core (termasuk hyperthreading/E-cores) justru menurunkan kecepatan 30%. Set `--threads` = jumlah *physical performance cores* saja.
3. **Swap Thrashing di macOS/Linux**: bila ukuran model + KV-cache mendekati 85% RAM fisik, OS melakukan paging ke SSD dan kecepatan jatuh ke <1 tok/s. Sisakan minimal 4–6 GB RAM untuk OS.
4. **Template Chat Salah**: ketidaksesuaian token `<|im_start|>` / `[INST]` membuat model melantur atau gagal berhenti (*infinite loop*). Selalu inspeksi metadata Jinja `tokenizer.chat_template` di header GGUF.

## 5. Standar Output
Sertakan estimasi VRAM/RAM eksak, rekomendasi kuantisasi GGUF terbaik untuk hardware pengguna, perintah `llama-server` atau `Modelfile` siap pakai, serta cara benchmark dengan `llama-bench` (pp512 vs tg128).
