---
name: numerical-methods-scipy-ode
title: Numerical Methods, Stiff ODEs, Optimization & SciPy Engineering
category: code
weight: 3
summary: Komputasi numerik presisi tinggi dengan NumPy/SciPy: stabilitas floating-point, pemilihan solver ODE stiff (Radau/BDF), optimasi non-linier dengan Jacobian analitik, dan aljabar linier sparse.
triggers: numerical methods, scipy ode, solve_ivp, stiff ode, scipy optimize, finite difference, condition number, sparse matrix
---

# Numerical Methods, Stiff ODEs, Optimization & SciPy Engineering

Komputasi numerik yang tampak "jalan tanpa error" bisa menghasilkan jawaban yang salah 100% akibat *catastrophic cancellation*, matriks *ill-conditioned*, atau memakai solver ODE eksplisit pada sistem *stiff*. Rekayasa numerik menuntut kendali ketat atas **stabilitas algoritma, pengkondisian masalah, dan verifikasi konvergensi**.

## 1. Stabilitas Floating-Point & Aljabar Linier (`scipy.linalg` / `sparse`)
- **Condition Number ($\kappa(A) = \|A\| \|A^{-1}\|$)**: jika $\kappa(A) pprox 10^k$, solusi $Ax = b$ di FP64 (~16 digit presisi) kehilangan sekitar $k$ digit akurasi. Selalu lakukan **scaling/nondimensionalisasi variabel** sebelum menyelesaikan sistem linier atau optimasi!
- **JANGAN Hitung `np.linalg.inv(A) @ b`**: gunakan `scipy.linalg.solve(A, b)` (LU/Cholesky dengan `assume_a='pos'` untuk SPD), `lstsq` (QR/SVD untuk *overdetermined* / *rank-deficient*), atau `scipy.sparse.linalg.spsolve` / `cg` / `gmres` + prekondisioner **ILU / AMG** untuk matriks sparse besar ($N > 10^4$).
- **Hindari Catastrophic Cancellation**: hitung $\log(1+x)$ dengan `np.log1p(x)`, $e^x - 1$ dengan `np.expm1(x)`, dan `log(sum(exp(x)))` dengan `scipy.special.logsumexp(x)`.

## 2. Solver ODE & Sistem Stiff (`scipy.integrate.solve_ivp`)
Persamaan diferensial $y' = f(t, y)$ dikatakan **stiff** jika rasio nilai eigen Jacobian $|\lambda_{\max}| / |\lambda_{\min}| \gg 1$ (mis. kinetika kimia, rangkaian listrik, perpindahan panas diskret).
- **Non-Stiff**: `RK45` (default) atau `DOP853` (presisi sangat tinggi `rtol=1e-10`).
- **Stiff**: **WAJIB pakai `Radau` atau `BDF`** (metode implisit L-stable)! Memakai `RK45` pada sistem stiff memaksa *step size* menyusut ke $10^{-12}$ dan memakan jutaan evaluasi.
- **Sediakan Jacobian Analitik (`jac=...`)** atau *sparsity pattern* (`jac_sparsity`) untuk sistem berdimensi besar ($N > 50$) agar `Radau`/`BDF` tidak menghabiskan $O(N^2)$ evaluasi *finite difference* setiap langkah!
- **Verifikasi Konvergensi**: selalu uji solusi pada dua toleransi berbeda (`rtol=1e-6` vs `rtol=1e-9`) dan periksa kekekalan invarian fisik (energi, massa, probabilitas = 1).

## 3. Optimasi Non-Linier & Root Finding (`scipy.optimize`)
```python
from scipy.optimize import minimize, check_grad
# Selalu verifikasi gradien analitik terhadap finite-difference sebelum optimasi!
err = check_grad(obj_fun, grad_fun, x0)
assert err < 1e-6, f"Gradient bug! err={err}"

res = minimize(obj_fun, x0, jac=grad_fun, method="L-BFGS-B", bounds=bounds,
               options={"ftol": 1e-10, "gtol": 1e-8})
assert res.success, f"Optimizer failed: {res.message}"
```
- **Pemilihan Metode**:
  - Unconstrained/Box-bounded smooth: **`L-BFGS-B`** (skala besar) atau **`trust-ncg`/`trust-exact`** (bila Hessian tersedia).
  - Constrained non-linier: **`SLSQP`** atau **`trust-constr`**.
  - Non-linear least squares (curve fitting): **`least_squares(..., method='trf', loss='soft_l1')`** (tahan outlier!).
  - Non-smooth / multimodal global: **`differential_evolution`** atau **`dual_annealing`** lalu *polishing* lokal dengan `L-BFGS-B`.

## 4. Failure Modes & Standar Output
- **Mengabaikan `res.success`**: selalu periksa flag konvergensi, `nfev`, dan norma gradien akhir — banyak skrip diam-diam memakai hasil iterasi yang terhenti karena `maxiter`!
- **Standar Output**: formulasi nondimensionalisasi, pemilihan solver + justifikasi stabilitas/stiffness, kode Python NumPy/SciPy dengan verifikasi gradien (`check_grad`) dan *grid/tolerance convergence study*, serta metrik residual akhir.
