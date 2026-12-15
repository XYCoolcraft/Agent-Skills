---
name: distributed-training-fsdp-deepspeed
title: Distributed Training: DDP, PyTorch FSDP2, DeepSpeed ZeRO & 3D Parallelism
category: ai
weight: 3
summary: Pelatihan model besar multi-GPU & multi-node: kalkulasi memori ZeRO-1/2/3 & FSDP2, activation checkpointing, 3D parallelism (DP/TP/PP), NCCL tuning, dan MFU benchmarking.
triggers: distributed training, fsdp, deepspeed zero, multi gpu training, 3d parallelism, tensor parallel, nccl, activation checkpointing
---

# Distributed Training: DDP, PyTorch FSDP2, DeepSpeed ZeRO & 3D Parallelism

Melatih model >7B parameter atau dataset ratusan miliar token di multi-GPU tidak cukup sekadar membungkus model dengan `DistributedDataParallel`. Tanpa sharding state optimizer, *activation checkpointing*, dan overlapping komunikasi-komputasi, GPU akan kehabisan memori atau menghabiskan 60% waktu hanya menunggu sinkronisasi jaringan (MFU anjlok).

## 1. Anggaran Memori Training (Mixed Precision AdamW)
Untuk model dengan $\Phi$ parameter dalam pelatihan BF16 + AdamW (FP32 master weights & states):
- **Parameter BF16**: $2\Phi$ bytes
- **Gradien BF16**: $2\Phi$ bytes
- **Optimizer States FP32** (master weights + momentum $m$ + variance $v$): $4\Phi + 4\Phi + 4\Phi = 12\Phi$ bytes
- **Total Static Memory (tanpa aktivasi)**: **$16\Phi$ bytes** → Model 7B saja butuh **112 GB VRAM** hanya untuk static state (belum termasuk aktivasi)!

## 2. Memilih Strategi Paralelisme
1. **DDP**: model muat penuh di 1 GPU (≤1–2B). Hanya melakukan *AllReduce* gradien.
2. **FSDP / DeepSpeed ZeRO**: memecah state di seluruh $N_d$ GPU data-parallel:
   - **ZeRO-1**: shard optimizer states ($4\Phi + 12\Phi/N_d$).
   - **ZeRO-2 / FSDP `SHARD_GRAD_OP`**: shard optimizer + gradien ($2\Phi + 14\Phi/N_d$).
   - **ZeRO-3 / FSDP2 `FULL_SHARD`**: shard parameter + gradien + optimizer ($16\Phi/N_d$), dengan *AllGather* parameter per layer tepat sebelum forward/backward (overhead komunikasi 1,5× DDP, tetapi memungkinkan model 70B dilatih di 8×80GB!).
   - **Hybrid Sharding (`HSDP`)**: sharding di dalam 1 node (NVLink cepat 900 GB/s), replikasi DDP antar node (InfiniBand/RoCE lebih lambat) — ideal untuk klaster multi-node.
3. **3D Parallelism (Megatron-LM / TorchTitan)** untuk model 70B–400B+:
   - **Tensor Parallelism (TP)**: WAJIB hanya di dalam satu node (butuh NVLink/NVSwitch!).
   - **Pipeline Parallelism (PP)**: lintas node dengan *interleaved 1F1B* / *Zero-Bubble* schedule untuk mengecilkan *pipeline bubble*.
   - **Context Parallelism (CP / Ring Attention)**: memecah sekuens super panjang (32K–128K token) lintas GPU.

## 3. Optimasi Memori Aktivasi & Efisiensi (MFU)
- **Selective Activation Checkpointing**: recompute hanya layer murah/memori besar (aktivasi MLP/norm) atau tiap transformer block; menghemat VRAM aktivasi ~70% dengan biaya waktu ~25–30%.
- **Model FLOPs Utilization (MFU)**: metrik sejati efisiensi klaster:
  $$	ext{MFU} = rac{6 \cdot \Phi \cdot 	ext{tokens\_per\_sec}}{N_{	ext{GPU}} \cdot 	ext{Peak\_BF16\_TFLOPS}}$$
  Target MFU sehat: **35–55%** di klaster H100/A100 (jika <20%, cek bottleneck dataloader, NCCL, atau micro-batch terlalu kecil).
- **Resilience & Async Checkpointing**: pada klaster >32 GPU, kegagalan hardware pasti terjadi. Gunakan `torch.distributed.checkpoint` (DCP) secara asinkron ke storage cepat dan validasi *gradient norm spike* untuk *auto-resume*.

## 4. Failure Modes & NCCL Debugging
- **NCCL Hang / Timeout**: pastikan semua rank mengeksekusi operasi kolektif dalam urutan identik (hati-hati `if` kondisional pada data shard yang panjangnya berbeda antar rank!). Debug dengan `TORCH_DISTRIBUTED_DEBUG=DETAIL` dan `NCCL_DEBUG=INFO`.
- **Global Batch Size Berubah Diam-Diam**: jaga konsistensi `Global_BS = micro_bs × grad_accum × world_size`; bila mengubah jumlah GPU, sesuaikan `grad_accum` atau skala learning rate secara hati-hati.

## 5. Standar Output
Berikan kalkulasi VRAM per GPU (static + activation), arsitektur paralelisme (FSDP2/DeepSpeed/3D), file konfigurasi (`ds_config.json` / `accelerate` / `torchrun` script), env var NCCL optimal, dan rumus pemantauan MFU + throughput.
