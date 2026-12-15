---
name: causal-inference-did-psm-iv
title: Causal Inference: DiD, PSM, Instrumental Variables & DAGs
category: data
weight: 3
summary: Estimasi dampak kausal pada data observasional saat A/B test mustahil: Structural Causal Models (DAG), Difference-in-Differences, Propensity Score Matching/IPW, IV/2SLS, dan Synthetic Control.
triggers: causal inference, difference in differences, propensity score matching, instrumental variable, synthetic control, dowhy, dag causal, 2sls
---

# Causal Inference: DiD, PSM, Instrumental Variables & DAGs

Korelasi bukan kausalitas—model prediktif standar (XGBoost/OLS) yang melatih dampak harga terhadap penjualan tanpa mengontrol *confounder* (mis. musim liburan) akan menghasilkan estimasi elastisitas yang terbalik arah! Ketika eksperimen acak (A/B test) mustahil secara etis, hukum, atau operasional, gunakan metode **Quasi-Experimental Causal Inference**.

## 1. Langkah 0 (Wajib): Gambar DAG & Identifikasi Bias
Sebelum menyentuh regresi, petakan **Directed Acyclic Graph (DAG)** hubungan antar variabel:
- **Confounder** ($X \leftarrow Z ightarrow Y$): WAJIB dikontrol agar *backdoor path* tertutup.
- **Mediator** ($X ightarrow M ightarrow Y$): JANGAN dikontrol jika ingin mengestimasi *Total Effect* (mengontrolnya menyisakan *Direct Effect* saja).
- **Collider** ($X ightarrow C \leftarrow Y$): **DILARANG KERAS** dikontrol atau difilter! Mengontrol collider membuka jalur korelasi palsu (*Berkson's paradox / selection bias*).

## 2. Pemilihan Metode Quasi-Eksperimen
1. **Difference-in-Differences (DiD)**: saat kebijakan/fitur diluncurkan ke sebagian grup/wilayah pada waktu $t_0$.
   $$Y_{it} = lpha + eta_1 	ext{Treat}_i + eta_2 	ext{Post}_t + \delta (	ext{Treat}_i 	imes 	ext{Post}_t) + \gamma X_{it} + \epsilon_{it}$$
   - **Asumsi Kritis**: *Parallel Trends* (tren pra-intervensi grup treatment & control harus sejajar — wajib diuji dengan *event-study plot* lead coefficients!). Untuk *staggered rollout* (adopsi bertahap di waktu berbeda), JANGAN pakai TWFE standar (bisa bias arah negatif!); gunakan estimator **Callaway & Sant'Anna** atau **Sun & Abraham**.
2. **Propensity Score Matching (PSM) & IPW / Doubly Robust (AIPW)**: saat penugasan bergantung pada kovariat teramati (*selection on observables*).
   - Hitung $e(X) = P(T=1 \mid X)$, cek **Positivity / Common Support** (overlap distribusi $e(X)$ antara treatment & control), lakukan *trimming* pada skor ekstrem (<0.05 atau >0.95), dan verifikasi keseimbangan kovariat pasca-pembobotan (**Standardized Mean Difference / SMD < 0.1** untuk SEMUA fitur).
3. **Instrumental Variables (IV / 2SLS)**: saat ada *unobserved confounder* ($U$). Cari instrumen $Z$ yang memenuhi: (a) **Relevance** ($F$-stat tahap 1 $> 10$, idealnya $> 20$ agar bebas *weak instrument bias*), (b) **Exclusion Restriction** ($Z$ memengaruhi $Y$ HANYA lewat $T$), dan (c) **Monotonicity**. Mengestimasi LATE (*Local Average Treatment Effect*).
4. **Regression Discontinuity Design (RDD)** & **Synthetic Control**: RDD saat penugasan ditentukan ambang skor tajam (mis. beasiswa untuk IPK $\ge 3.5$); Synthetic Control saat hanya ada 1–2 unit treatment agregat (mis. kebijakan pajak di 1 provinsi).

## 3. Uji Ketahanan (Refutation & Sensitivity Analysis)
Estimasi kausal tidak sah tanpa uji refutasi (pakai `DoWhy` / `EconML` / `pyfixest`):
- **Placebo Treatment Test**: acak label treatment atau geser tanggal intervensi ke masa lalu (*in-time placebo*) → efek estimasi harus mendekati nol.
- **Clustered Standard Errors**: pada DiD panel, WAJIB gunakan *cluster-robust SE* di level unit treatment (mis. kota/toko) agar tidak menghasilkan *false positive* akibat autokorelasi serial.
- **Oster's $\delta$ / E-Value**: hitung seberapa kuat *unobserved confounder* harus ada untuk membatalkan hasil.

## 4. Standar Output
Sajikan diagram DAG (Mermaid), justifikasi metode kausal + daftar asumsi identifikasi, kode Python (`pyfixest`/`statsmodels`/`dowhy`) lengkap dengan *balance check* (SMD) atau *parallel trends plot*, estimasi efek beserta 95% CI, dan hasil uji refutasi.
