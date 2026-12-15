---
name: monte-carlo-simulation-risk
title: Monte Carlo Simulation, Variance Reduction & Quantitative Risk
category: data
weight: 3
summary: Pemodelan risiko stokastik & simulasi Monte Carlo tervektorisasi: pemilihan distribusi, korelasi Cholesky/Copula, variance reduction (antithetic, LHS/Sobol), serta metrik VaR/CVaR/P90.
triggers: monte carlo, risk simulation, var cvar, latin hypercube, copula, cholesky correlation, stochastic simulation, simulasi risiko
---

# Monte Carlo Simulation, Variance Reduction & Quantitative Risk

Menggunakan satu angka rata-rata (*deterministic point estimate*) pada proyek konstruksi, valuasi DCF, inventori, atau portofolio finansial menghasilkan **Flaw of Averages**—karena fungsi non-linier $f(\mathbb{E}[X]) 
eq \mathbb{E}[f(X)]$, rata-rata input hampir selalu meremehkan risiko keterlambatan dan kerugian ekstrem (*tail risk*).

## 1. Pemilihan Distribusi & Pemodelan Korelasi (Kritis!)
Kesalahan paling umum dalam simulasi Monte Carlo adalah mengasumsikan semua variabel acak **Normal dan Independen**.
- **Distribusi Sesuai Fisik/Bisnis**:
  - **PERT / Triangular** (`min, mode, max`): estimasi durasi tugas & biaya proyek berbasis pakar (PERT memberi bobot 4× pada *mode*, lebih realistis dari Triangular).
  - **Lognormal / Gamma / Weibull**: variabel non-negatif *right-skewed* (harga aset, ukuran klaim, *time-to-failure*).
  - **Student-t ($
u=3	ext{–}6$)**: return pasar finansial (*fat tails* — distribusi Normal meremehkan krisis ekstrem ribuan kali lipat!).
  - **Poisson / Negative Binomial**: jumlah kejadian/kedatangan (*overdispersed count data* pakai Negative Binomial).
- **Korelasi Antar Variabel**:
  - Korelasi linier Gaussian: dekomposisi **Cholesky** $L L^	op = \Sigma$, lalu $Z_{	ext{corr}} = Z L^	op$.
  - Korelasi non-linier & *tail dependence* (saat krisis semua aset jatuh bersamaan!): gunakan **t-Copula** atau **Clayton Copula** (via transformasi peringkat / *Iman-Conover* untuk mempertahankan distribusi marginal arbitrer).

## 2. Vektorisasi & Variance Reduction Techniques
Untuk galat standar Monte Carlo $	ext{SE} = \sigma / \sqrt{N}$, mengecilkan error 10× butuh 100× sampel—kecuali memakai *variance reduction*:
- **Latin Hypercube Sampling (LHS)** atau **Quasi-Monte Carlo (Sobol / Halton sequences)** (`scipy.stats.qmc`): konvergensi mendekati $O((\log N)^d / N)$ vs $O(1/\sqrt{N})$ pada PRNG biasa—memotong kebutuhan sampel 5–20×!
- **Antithetic Variates**: pasangkan setiap sampel standar normal $Z$ dengan $-Z$ untuk memangkas varians estimator rata-rata.
- **Vektorisasi NumPy**: jalankan $N = 100.000$ iterasi dalam <0,5 detik menggunakan array 2D `(N, T)` dan `np.random.default_rng(seed)` — JANGAN gunakan `for`-loop Python murni.

## 3. Metrik Risiko & Analisis Sensitivitas
```python
import numpy as np
from scipy.stats import qmc, norm

rng = np.random.default_rng(42)
N = 65536  # Pangkat 2 optimal untuk Sobol!
sampler = qmc.Sobol(d=2, scramble=True, seed=rng)
u = np.clip(sampler.random(N), 1e-6, 1 - 1e-6)
z = norm.ppf(u)
L = np.linalg.cholesky([[1.0, 0.65], [0.65, 1.0]])
z_corr = z @ L.T
# Hitung metrik risiko ekor (tail risk)
# VaR_95 = np.percentile(losses, 95)
# CVaR_95 (Expected Shortfall) = losses[losses >= VaR_95].mean()
```
- **VaR vs CVaR (Expected Shortfall)**: selalu laporkan **CVaR (ES)** di samping VaR, karena VaR tidak *coherent* (tidak menangkap seberapa parah kerugian *di luar* persentil 95%).
- **Tornado Chart (Rank Correlation / Spearman)**: hitung korelasi Spearman tiap input terhadap output untuk mengidentifikasi 3 variabel pendorong risiko terbesar.

## 4. Failure Modes
1. **Matriks Korelasi Tidak Positive-Definite**: estimasi korelasi manual sering gagal Cholesky. Terapkan proyeksi *nearest correlation matrix* (Higham algorithm / clipping eigenvalue).
2. **Jumlah Sampel Terlalu Kecil untuk Tail 99%**: $N=1.000$ hanya memiliki 10 titik di ekor 1% → CVaR sangat bising. Gunakan minimal $N \ge 50.000$ dan laporkan *Monte Carlo Standard Error (MCSE)* / bootstrap CI untuk persentil ekor.

## 5. Standar Output
Sajikan tabel asumsi distribusi + matriks korelasi, kode Python tervektorisasi (Sobol/LHS + Cholesky/Copula), tabel statistik lengkap (Mean, P10/P50/P90, VaR95, CVaR95, probabilitas target terlampaui, MCSE), dan ranking sensitivitas Tornado.
