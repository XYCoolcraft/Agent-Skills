---
name: jax-flax-scientific-ml
title: JAX, Flax NNX & Scientific Machine Learning (DiffEq/PINNs)
category: ai
weight: 3
summary: Komputasi ilmiah & ML berkecepatan XLA dengan JAX: transformasi fungsional (jit, vmap, grad, pmap/sharding), Flax NNX, PRNG deterministik, dan differential equations (Diffrax/PINNs).
triggers: jax, flax nnx, xla jit, vmap grad, optax, diffrax, equinox, scientific ml, pinn
---

# JAX, Flax NNX & Scientific Machine Learning (DiffEq/PINNs)

JAX bukan "PyTorch versi lain"—JAX adalah sistem transformasi fungsi murni (*pure functional transformations*) yang dikompilasi ke **XLA** (GPU/TPU). Mengadopsi pola imperatif PyTorch (mutasi *in-place*, loop Python di dalam fungsi terkompilasi, atau *side-effects*) di JAX justru menyebabkan rekompilasi berulang dan performa lebih lambat dari NumPy.

## 1. Empat Pilar Transformasi JAX (Composable Transformations)
- **`jax.jit`**: mengompilasi fungsi Python menjadi satu *fused XLA kernel*. Semua array input harus punya *static shape & dtype*; argumen non-array/kondisional ditandai `static_argnames`.
- **`jax.vmap` (Auto-Vectorization)**: tulis logika untuk **1 sampel tunggal** secara bersih, lalu vektorisasi otomatis ke seluruh batch atau ensemble simulasi tanpa menulis ulang dimensi batch manual.
- **`jax.grad` / `jax.value_and_grad` / `jax.jacfwd` / `jax.jacrev`**: diferensiasi otomatis orde tinggi (Hessian, Jacobian-Vector Product `jvp`, Vector-Jacobian Product `vjp`) — fondasi *Physics-Informed Neural Networks (PINNs)* dan *Neural ODEs*.
- **`jax.lax.scan` & `jax.lax.cond`**: pengganti `for` dan `if` Python di dalam `jit` agar XLA tidak melakukan *loop unrolling* ribuan kali yang meledakkan waktu kompilasi!

## 2. Aturan Emas JAX (PRNG, Immutability, Pytrees)
1. **Explicit PRNG Splitting**: JAX tidak punya global RNG state. Selalu pecah kunci secara eksplisit: `key, subkey = jax.random.split(key)` — memakai ulang `key` yang sama menghasilkan derau identik!
2. **Immutable Updates**: tidak ada `x[0] = 1.0`. Gunakan `x = x.at[0].set(1.0)` (XLA otomatis mengoptimalkannya menjadi mutasi *in-place* bila aman dengan `donate_argnums`).
3. **Ekosistem Modern**:
   - **Flax NNX** (atau **Equinox**): API neural network modern yang ergonomis namun tetap 100% kompatibel dengan transformasi JAX.
   - **Optax**: optimizer komposisional (`optax.chain(optax.clip_by_global_norm(1.0), optax.adamw(3e-4))`).
   - **Diffrax & Lineax & Optimistix**: solver ODE/SDE/CDE terdiferensiasi (*adjoint sensitivity*) dan optimasi non-linier langsung di GPU/TPU.

## 3. Contoh Pola Scientific ML: PINN / PDE Residual via `vmap` + `grad`
```python
import jax, jax.numpy as jnp

# Hitung turunan parsial u_t dan u_xx untuk 1D Heat Equation: u_t - alpha * u_xx = 0
def pde_residual(params, x, t, alpha=0.01):
    u = lambda x_, t_: model_apply(params, jnp.stack([x_, t_])).squeeze()
    u_t = jax.grad(u, argnums=1)(x, t)
    u_xx = jax.grad(jax.grad(u, argnums=0), argnums=0)(x, t)
    return u_t - alpha * u_xx

# Vektorisasi ke 10.000 collocation points secara paralel di GPU!
batch_residual = jax.jit(jax.vmap(pde_residual, in_axes=(None, 0, 0)))
```

## 4. Failure Modes & Debugging JAX
- **Silent Recompilation Storm**: memanggil fungsi `@jax.jit` dengan *shape* dinamis berbeda-beda (mis. panjang teks bervariasi tiap batch) memicu kompilasi XLA baru setiap langkah. Solusi: *bucketing/padding* ke kelipatan tetap (mis. 64, 128, 256).
- **Float32 Default di Scientific Computing**: JAX default ke `float32` meski input `float64`! Untuk solver ODE/stiff PDE atau aljabar linier presisi tinggi, aktifkan di awal skrip: `jax.config.update("jax_enable_x64", True)`.
- **Asynchronous Dispatch saat Benchmarking**: operasi JAX bersifat asinkron; selalu panggil `.block_until_ready()` saat mengukur waktu eksekusi!

## 5. Standar Output
Berikan desain fungsi murni & Pytree, kode JAX/Flax NNX/Optax/Diffrax yang bebas rekompilasi (menggunakan `lax.scan` & `vmap`), konfigurasi presisi `x64`/sharding (`NamedSharding`), serta verifikasi gradien dan benchmark waktu kompilasi vs eksekusi.
