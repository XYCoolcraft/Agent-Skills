---
name: cuda-triton-gpu-optimization
title: CUDA & OpenAI Triton GPU Kernel Optimization
category: code
weight: 3
summary: Pemrograman & optimasi kernel GPU performa tinggi: hierarki memori HBM/SRAM/Shared, coalescing, bank conflict, kernel fusion di Triton, Roofline analysis, dan profiling Nsight.
triggers: cuda kernel, triton kernel, gpu optimization, kernel fusion, roofline model, nsight compute, shared memory, memory coalescing
---

# CUDA & OpenAI Triton GPU Kernel Optimization

Sebagian besar bottleneck deep learning dan komputasi numerik di GPU modern (A100/H100/RTX 4090) **bukan** karena kurangnya FLOPS, melainkan **memory-bandwidth bound**—membolak-balikkan tensor antara HBM (global memory) dan SRAM (on-chip) untuk operasi elementwise/reduksi terpisah. Memahami model *Roofline* dan *kernel fusion* di Triton/CUDA dapat mempercepat operasi 3–10×.

## 1. Analisis Roofline: Compute-Bound vs Memory-Bound
Hitung **Arithmetic Intensity (AI)** sebuah kernel dalam FLOPs/Byte:
$$	ext{AI} = rac{	ext{Total FLOPs}}{	ext{Total Bytes Read/Written to HBM}}$$
Bandingkan dengan *ridge point* GPU (mis. H100 FP16 Tensor Core: ~989 TFLOPS / 3,35 TB/s ≈ **295 FLOPs/Byte**; A100: ~156 FLOPs/Byte):
- **$	ext{AI} \ll 	ext{Ridge Point}$ (Memory-Bound)**: LayerNorm, RMSNorm, Softmax, RoPE, aktivasi (SiLU/GELU), residual add. Solusi: **Kernel Fusion** (baca sekali dari HBM, lakukan 4–5 operasi di SRAM/register, tulis sekali ke HBM).
- **$	ext{AI} \ge 	ext{Ridge Point}$ (Compute-Bound)**: GEMM besar, FlashAttention. Solusi: **Tiling ke Shared Memory + Tensor Core (WMMA/WGMMA)** + *software pipelining* (`cp.async` / TMA).

## 2. Pola Kernel Fusion di OpenAI Triton
Triton mengotomatiskan *memory coalescing*, *shared memory management*, dan *vectorization* di level *block* sehingga produktivitas mendekati Python dengan performa 85–98% CUDA tulisan tangan:
```python
import triton, triton.language as tl

@triton.jit
def fused_rmsnorm_kernel(X, W, Y, stride_x, N, eps, BLOCK_SIZE: tl.constexpr):
    row = tl.program_id(0)
    cols = tl.arange(0, BLOCK_SIZE)
    mask = cols < N
    x = tl.load(X + row * stride_x + cols, mask=mask, other=0.0).to(tl.float32)
    w = tl.load(W + cols, mask=mask, other=0.0).to(tl.float32)
    rstd = tl.rsqrt(tl.sum(x * x, axis=0) / N + eps)
    y = x * rstd * w
    tl.store(Y + row * stride_x + cols, y.to(X.dtype.element_ty), mask=mask)
```
- **Gunakan `@triton.autotune`**: cari kombinasi optimal `BLOCK_SIZE`, `num_warps` (4/8), dan `num_stages` (2–5 untuk *pipelining*) per dimensi tensor.
- **Akumulasi FP32 Wajib**: saat memproses FP16/BF16 pada operasi reduksi (sum, variance, softmax), selalu upcast ke `tl.float32` untuk menghindari *overflow* / kehilangan presisi.

## 3. Prinsip Fundamental CUDA C++ & Profiling Nsight
- **Memory Coalescing**: 32 thread dalam 1 *warp* harus mengakses alamat HBM bersebelahan (selaras 128-byte cache line) agar tidak memicu 32 transaksi memori terpisah.
- **Shared Memory Bank Conflicts**: 32 bank berlebar 4 byte; hindari stride kelipatan 32 saat transpose matriks dengan menambah padding `+1` kolom (`__shared__ float tile[32][33]`).
- **Warp Divergence**: hindari percabangan `if/else` yang membelah thread di dalam satu warp; gunakan operasi predikasi atau *warp shuffle* (`__shfl_down_sync`) untuk reduksi tanpa shared memory.
- **Profiling Sebelum Optimasi**: gunakan `torch.profiler` untuk melihat *CUDA kernel launch overhead* (solusi: `torch.compile` atau **CUDA Graphs** untuk batch kecil), lalu **Nsight Compute (`ncu`)** untuk membaca `% of Peak Memory Bandwidth`, `% of Peak Compute`, *Achieved Occupancy*, dan *Register Spilling*.

## 4. Standar Output
Berikan analisis Roofline & kalkulasi *effective bandwidth* (GB/s vs peak GPU), kode kernel Triton atau CUDA lengkap beserta wrapper PyTorch autograd (forward + backward bila diperlukan), unit test kesetaraan numerik (`torch.testing.assert_close`), dan benchmark `triton.testing.do_bench`.
