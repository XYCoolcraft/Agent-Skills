---
name: vllm-sglang-llm-serving
title: vLLM & SGLang High-Throughput LLM Serving
category: ai
weight: 3
summary: Arsitektur serving LLM produksi berlatensi rendah: PagedAttention, RadixAttention, continuous batching, tensor parallelism, kuantisasi FP8/AWQ, dan observability SLO.
triggers: vllm, sglang, pagedattention, radixattention, llm serving, continuous batching, tensor parallel, speculative decoding
---

# vLLM & SGLang High-Throughput LLM Serving

Menyajikan LLM skala 7B–70B+ di produksi bukan sekadar membungkus `model.generate()` dengan FastAPI. Tanpa manajemen memori KV-cache tingkat halaman dan *continuous batching*, utilisasi GPU jatuh di bawah 15% sementara *Time-to-First-Token* (TTFT) meledak saat trafik paralel masuk.

## 1. Perhitungan Memori GPU & Kapasitas KV-Cache
Sebelum memilih GPU (L40S, A100 80GB, H100), hitung kebutuhan VRAM secara eksak:
- **Bobot model**: `VRAM_weights ≈ Params × (bits / 8) × 1.05` (overhead metadata & aktivasi). Contoh: Llama-3-70B di FP8 ≈ `70B × 1 byte × 1.05 ≈ 73.5 GB` (butuh 2× H100 80GB dengan `TP=2`).
- **KV-Cache per token (dengan GQA)**:
  `KV_per_token = 2 × n_layers × n_kv_heads × head_dim × bytes_per_elem`
  Untuk Llama-3-8B (`n_layers=32, n_kv_heads=8, head_dim=128, FP16=2B`): `2 × 32 × 8 × 128 × 2 = 131 KB/token`. Pada konteks 8.192 token, 1 request memakai ~1,07 GB KV-cache.
- **Konkurensi aman**: `Max_Concurrent_Seqs = floor((VRAM_total - VRAM_weights - 4GB_activations) / (avg_seq_len × KV_per_token))`.

## 2. Pemilihan Engine: vLLM vs SGLang
- **vLLM**: unggul untuk beban umum OpenAI-compatible API, dukungan luas kuantisasi (`AWQ`, `GPTQ`, `FP8`, `Marlin` kernel), *chunked prefill* (`--enable-chunked-prefill`), dan *prefix caching* (`--enable-prefix-caching`).
- **SGLang**: unggul pada pola *agentic*, *multi-turn chat*, *tree-of-thought*, dan *few-shot* berkat **RadixAttention** (prefix cache berbentuk radix tree di GPU/CPU RAM) serta *compressed FSM* untuk *structured JSON decoding* hingga 2–3× lebih cepat pada output terstruktur ketat.

## 3. Konfigurasi Produksi & Optimasi Latensi
```bash
# Contoh vLLM produksi (2x H100, FP8 KV-cache, prefix caching, chunked prefill)
vllm serve meta-llama/Llama-3.3-70B-Instruct \
  --tensor-parallel-size 2 \
  --quantization fp8 --kv-cache-dtype fp8 \
  --gpu-memory-utilization 0.90 \
  --max-model-len 16384 --max-num-seqs 128 \
  --enable-prefix-caching --enable-chunked-prefill \
  --speculative-model meta-llama/Llama-3.2-1B-Instruct --num-speculative-tokens 5
```
- **Prefill vs Decode Disaggregation**: pisahkan node *prefill* (compute-bound, konteks panjang) dan node *decode* (memory-bandwidth-bound) saat TTFT terganggu oleh *decode stalls* di klaster multi-node.
- **Speculative Decoding / Medusa / Eagle**: efektif pada batch kecil–menengah (QPS rendah–sedang) untuk memotong *Inter-Token Latency* (ITL) 1,5–2,2× tanpa mengubah distribusi output.

## 4. Failure Modes & Guardrail Produksi
1. **CUDA OOM mendadak saat lonjakan konteks panjang**: batasi `--max-model-len` dan `--max-num-batched-tokens`, jangan biarkan default 128K menyedot seluruh KV-cache.
2. **Preemption / Swapping storm**: pantau metrik Prometheus `vllm:num_requests_waiting`, `vllm:gpu_cache_usage_perc` (>85% terus-menerus = antrean meledak), dan `vllm:num_preemptions_total`.
3. **Degradasi kualitas akibat kuantisasi agresif**: selalu jalankan uji regresi (MMLU/GSM8K/eval domain + JSON schema adherence) setelah berpindah dari BF16 ke FP8/INT4 AWQ; jangan aktifkan `kv-cache-dtype fp8` tanpa kalibrasi skala (`--calculate-kv-scales`) jika model sensitif pada *needle-in-a-haystack*.
4. **Routing sadar-prefix**: pada multi-replica di balik Kubernetes/Nginx, pakai *consistent hashing* berbasis prefix system prompt (mis. `vllm-router` / SGLang Router) agar *prefix cache hit rate* tetap >70%.

## 5. Standar Output
Berikan: (1) tabel kalkulasi VRAM & sizing GPU berdasarkan target QPS/TTFT/ITL, (2) perintah launch atau manifest Kubernetes (dengan `shm` volume `/dev/shm` dan readiness probe `/health`), (3) perintah benchmark `vllm bench serve` / `sglang.bench_serving`, dan (4) panel alert SLO (P95 TTFT, P95 TPOT, throughput tok/s).
