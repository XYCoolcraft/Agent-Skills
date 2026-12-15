---
name: fraud-risk-scoring-ml
title: Fraud Detection & Credit Risk Scoring Machine Learning
category: ai
weight: 3
summary: Pemodelan deteksi penipuan transaksi & credit scoring: penanganan extreme class imbalance, velocity/graph features, WoE/IV, kalibrasi probabilitas, dan cost-sensitive thresholding.
triggers: fraud detection, credit scoring, risk scoring, extreme imbalance, woe iv, ks statistic, velocity features, chargeback ml
---

# Fraud Detection & Credit Risk Scoring Machine Learning

Deteksi *fraud* (pembayaran, akun palsu, klaim asuransi) dan *credit risk scoring* (PD — *Probability of Default*) memiliki karakteristik unik yang menghancurkan pipeline ML biasa: **extreme class imbalance** (0,05%–2% positif), **delayed ground-truth labels** (chargeback/gagal bayar baru ketahuan 30–90 hari kemudian), dan **adversarial drift** (pelaku terus beradaptasi).

## 1. Feature Engineering Berdaya Ungkit Tertinggi
Pada data tabular fraud/risiko, rekayasa fitur jauh lebih menentukan daripada ganti algoritma:
- **Velocity & Aggregation Windows (Point-in-Time Correct!)**: jumlah transaksi, total nominal, dan jumlah perangkat/kartu unik per `user_id` / `device_fingerprint` / `ip_subnet` dalam jendela `5m`, `1h`, `24h`, `7d`, `30d`. Hitung juga rasio anomali: `amount / (user_avg_amount_30d + 1)`.
- **Entity Graph / Network Features**: *degree centrality* perangkat (berapa banyak akun berbeda memakai `device_id` atau rekening bank yang sama), jarak hop ke node yang pernah terkonfirmasi fraud (*fraud ring*).
- **Credit Risk (WoE & IV)**: untuk scorecard regulasi (OJK/Basel), transformasi fitur menggunakan *Weight of Evidence*:
  $$	ext{WoE}_i = \ln\left(rac{\%	ext{Non-Event}_i}{\%	ext{Event}_i}ight), \quad 	ext{IV} = \sum_i (\%	ext{Non-Event}_i - \%	ext{Event}_i) \cdot 	ext{WoE}_i$$
  Panduan IV: `<0.02` tidak prediktif, `0.1–0.3` sedang, `0.3–0.5` kuat, `>0.5` curigai *target leakage*!

## 2. Mengatasi Extreme Imbalance & Kalibrasi Probabilitas
- **JANGAN otomatis memakai SMOTE** pada data fraud berdimensi tinggi/kategorikal — SMOTE sering menciptakan sampel sintetis tak realistis dan merusak kalibrasi probabilitas.
- Gunakan **LightGBM / XGBoost / CatBoost** dengan `scale_pos_weight` atau *focal loss*, lalu wajib lakukan **Probability Calibration** (Isotonic Regression atau Platt Scaling pada *calibration fold* terpisah) agar output $\hat{p}$ benar-benar mencerminkan probabilitas aktual untuk perhitungan *Expected Loss* ($	ext{EL} = 	ext{PD} 	imes 	ext{LGD} 	imes 	ext{EAD}$).

## 3. Evaluasi & Cost-Sensitive Decision Thresholding
**JANGAN pernah memakai Accuracy!** Pada fraud 0,1%, model yang selalu memprediksi "aman" punya akurasi 99,9%.
- **Metrik Wajib**: **PR-AUC (Average Precision)**, **Recall@FPR=1%** (atau Recall pada kapasitas antrean *manual review* harian, mis. top-0,5% transaksi berisiko), serta **KS Statistic** & **Gini** ($2 \cdot 	ext{ROC-AUC} - 1$) untuk credit risk.
- **Optimasi Ambang Berbasis Biaya**: pilih dua ambang $(t_{	ext{review}}, t_{	ext{block}})$ yang meminimalkan total biaya bisnis:
  $$	ext{Total Cost} = C_{	ext{FN}} \cdot 	ext{FraudAmount}_{	ext{missed}} + C_{	ext{FP}} \cdot (	ext{LostMargin} + 	ext{CustomerChurn}) + C_{	ext{rev}} \cdot N_{	ext{manual}}$$

## 4. Failure Modes Kritis
1. **Label Maturity Bias**: melatih model hari ini menggunakan transaksi 10 hari terakhir yang belum sempat menjadi *chargeback* (melabelinya sebagai "bukan fraud") akan meracuni model. Gunakan *maturity window* (mis. hanya latih pada data >45 hari untuk chargeback / >90 hari untuk DPD90 credit).
2. **Point-in-Time Leakage**: menghitung `user_total_chargebacks` memakai data masa depan membuat AUC offline 0,99 tapi hancur di produksi. Semua agregasi wajib dihitung secara *strictly causal* (`timestamp < tx_time`).
3. **Rule Engine + ML Hybrid**: pisahkan aturan keras deterministik (blacklist, limit regulasi, impossible travel) di lapis *rule engine* sebelum/sesudah skor ML, dan sediakan *reason codes* (top-3 SHAP features) untuk kepatuhan audit & tim analis.

## 5. Standar Output
Berikan desain fitur point-in-time (SQL/Polars), skrip training & kalibrasi LightGBM dengan out-of-time validation, perhitungan KS/PR-AUC + kurva optimasi biaya threshold, dan desain sistem hibrida Rule + ML + Reason Codes.
