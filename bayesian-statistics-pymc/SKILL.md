---
name: bayesian-statistics-pymc
title: Bayesian Statistics, Hierarchical Models & PyMC
category: data
weight: 3
summary: Inferensi statistik Bayesian penuh dengan PyMC & ArviZ: pemilihan prior informatif lemah, model hierarkis (partial pooling), diagnostik MCMC (R-hat, ESS, divergences), dan posterior predictive checks.
triggers: bayesian statistics, pymc, arviz, mcmc, hierarchical model, posterior predictive, nuts sampler, credible interval
---

# Bayesian Statistics, Hierarchical Models & PyMC

Statistik Bayesian bukan sekadar mengganti p-value dengan probabilitas posterior—kekuatan sejatinya ada pada **kuantifikasi ketidakpastian penuh**, **integrasi pengetahuan domain melalui prior**, dan **Hierarchical Modeling (Partial Pooling)** untuk menangani grup berukuran kecil (mis. toko baru, cabang daerah, atau eksperimen dengan sampel sedikit) tanpa overfitting.

## 1. Alur Kerja Bayesian Modern (Principled Bayesian Workflow)
Jangan langsung memanggil `pm.sample()` dan percaya hasilnya! Ikuti 5 tahap wajib:
1. **Spesifikasi Model Generatif & Weakly Informative Priors**: hindari *flat/improper priors* (`Uniform(-inf, inf)`) yang merusak geometri posterior. Gunakan prior terkalibrasi skala (mis. `Normal(0, 1)` pada fitur terstandarisasi, `HalfNormal(1)` atau `Exponential(1)` untuk standar deviasi $\sigma$).
2. **Prior Predictive Check** (`pm.sample_prior_predictive()`): pastikan simulasi data dari prior saja menghasilkan rentang nilai yang masuk akal secara fisik/bisnis sebelum melihat data.
3. **Inferensi MCMC (NUTS / NumPyro / Nutpie)**: jalankan minimal **4 chains independen** (mis. `draws=2000, tune=1000, target_accept=0.9`).
4. **Diagnostik Konvergensi (ArviZ — WAJIB LULUS SEMUA)**:
   - **$\hat{R}$ (Rank-normalized R-hat) $\le 1.01$** untuk seluruh parameter.
   - **ESS (Bulk & Tail Effective Sample Size) $\ge 400$** (minimal 100 per chain).
   - **Divergences = 0** (bahkan 1–5 *divergent transitions* menandakan bias geometri seperti *Neal's funnel*!).
   - **BFMI (Bayesian Fraction of Missing Information) $> 0.3$**.
5. **Posterior Predictive Check (PPC)** & **Perbandingan Model**: cek apakah distribusi data simulasi posterior menyerupai data observasi (`az.plot_ppc`), lalu bandingkan kandidat model dengan **PSIS-LOO-CV** (`az.compare(..., ic="loo")`, pantau *Pareto $k < 0.7$*).

## 2. Pola Kunci: Non-Centered Parameterization untuk Model Hierarkis
Pada model hierarkis dengan sampel per grup kecil, *centered parameterization* ($	heta_j \sim \mathcal{N}(\mu, \sigma)$) sering memicu puluhan *divergences* akibat geometri *funnel*. Gunakan **Non-Centered Parameterization**:
```python
import pymc as pm
import arviz as az

with pm.Model(coords={"store": store_names}) as hier_model:
    mu = pm.Normal("mu", mu=0.0, sigma=1.0)
    sigma = pm.HalfNormal("sigma", sigma=0.5)
    # Non-centered: pisahkan z ~ N(0,1) dari skala sigma
    z_store = pm.Normal("z_store", mu=0.0, sigma=1.0, dims="store")
    store_effect = pm.Deterministic("store_effect", mu + z_store * sigma, dims="store")

    y_obs = pm.Normal("y_obs", mu=store_effect[store_idx], sigma=0.5, observed=y)
    idata = pm.sample(2000, tune=1500, chains=4, target_accept=0.95, nuts_sampler="nutpie")
```

## 3. Pengambilan Keputusan Berbasis Posterior (Bayesian Decision Theory)
Alih-alih melaporkan "signifikan / tidak signifikan", hitung langsung besaran keputusan bisnis:
- **94% HDI (Highest Density Interval)** dan **ROPE (Region of Practical Equivalence)**.
- **Probability of Direction / Superiority**: $P(	heta_B > 	heta_A \mid 	ext{data})$.
- **Expected Loss**: $\mathbb{E}[\max(0, 	heta_A - 	heta_B)]$ — ambang penghentian A/B test Bayesian yang jauh lebih intuitif bagi pemangku kepentingan bisnis.

## 4. Failure Modes Umum
- **Data Tidak Distandarisasi**: fitur berskala ribuan (mis. harga dalam Rupiah `10_000_000`) menyebabkan *step size* NUTS kolaps. Selalu z-score fitur kontinu sebelum masuk model, lalu transformasi balik koefisien di posterior.
- **Label Switching pada Mixture Model**: terapkan `pm.distributions.transforms.ordered` pada mean komponen campuran agar chain tidak saling bertukar label.

## 5. Standar Output
Berikan formulasi matematis model (likelihood + prior + hierarki), kode PyMC v5 + ArviZ lengkap (prior check, sampling, diagnostik $\hat{R}$/ESS/divergences, PPC, LOO-CV), dan interpretasi HDI + Expected Loss yang actionable.
