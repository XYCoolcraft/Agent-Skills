---
name: ab-testing-experimentation
title: A/B Testing, Experiment Design & Causal Statistics
category: data
weight: 3
summary: Desain dan analisis eksperimen A/B valid: power analysis, MDE, Sample Ratio Mismatch (SRM), guardrail metrics, dan pencegahan peeking bias.
triggers: a/b test, ab test, eksperimen produk, sample ratio mismatch, statistical significance, power analysis, p-value eksperimen
---

# A/B Testing, Experiment Design & Causal Statistics

Mayoritas eksperimen A/B yang "menang signifikan" di dunia nyata sebenarnya adalah False Positive akibat *peeking* (menghentikan tes begitu p < 0.05), ketidakseimbangan alokasi trafik, atau metrik yang tidak selaras dengan bisnis.

## 1. Desain Pra-Eksperimen (Sebelum Launch)
- **Hipotesis & Metrik**: Tentukan 1 **Primary Metric (OEC)**, 2–3 **Secondary Metrics**, dan wajib 2–4 **Guardrail Metrics** (crash rate, latency p95, uninstall/churn, margin) yang tidak boleh memburuk.
- **Unit Randomisasi**: Pastikan unit randomisasi (`user_id`, `org_id`, `session_id`) konsisten dan tidak mengalami interferensi/spillover (untuk marketplace/jejaring sosial gunakan cluster randomization atau switchback).
- **Power Analysis & Durasi**: Hitung ukuran sampel minimum per varian berdasarkan Baseline Conversion Rate, **MDE** (Minimum Detectable Effect yang bernilai bisnis), $lpha = 0.05$, dan Power $1-eta = 0.80$. Jalankan minimal **1–2 siklus mingguan penuh (7–14 hari)** untuk menangkap variasi weekday vs weekend dan efek novelty.

## 2. Validasi Kesehatan Eksperimen (Trust Checks)
1. **Sample Ratio Mismatch (SRM)**: Wajib jalankan uji Chi-Square goodness-of-fit antara rasio alokasi yang direncanakan (mis. 50:50) vs aktual. Jika p < 0.001 pada SRM, **hasil eksperimen tidak valid**—periksa bug logging/redirect/bot terlebih dahulu!
2. **Larang Peeking Tanpa Koreksi**: Jika ingin memantau harian dan menghentikan lebih awal, gunakan metode valid seperti **Group Sequential Testing (O'Brien-Fleming)** atau **Always-Valid p-values (mSPRT)**, bukan uji t-test berulang biasa.
3. **Multiple Testing**: Jika menguji banyak varian atau memotong 15 segmen, terapkan koreksi **Benjamini-Hochberg (FDR)** atau Bonferroni.

## 3. Analisis & Pengambilan Keputusan
- Laporkan **Absolute Lift**, **Relative Lift**, **95% Confidence Interval**, p-value, serta **Practical Significance** (apakah lift +0.2% cukup menutup biaya maintenance fitur?). Gunakan **CUPED** (variance reduction dengan data pre-experiment) untuk mempercepat deteksi efek.

## 4. Standar Output
- Berikan perhitungan ukuran sampel/durasi, kode Python/SQL uji SRM + uji hipotesis (Welch's t-test / Mann-Whitney / proportion z-test), dan rekomendasi Ship / Iterate / Kill yang tegas.
