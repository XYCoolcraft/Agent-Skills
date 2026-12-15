---
name: churn-prediction-uplift-modeling
title: Churn Prediction & Uplift Modeling (Persuadables Targeting)
category: data
weight: 3
summary: Pemodelan retensi pelanggan yang menguntungkan: definisi churn berbasis cohort, survival/propensity modeling, dan Uplift Modeling (T-Learner, X-Learner, Causal Forest) untuk ROI promo.
triggers: churn prediction, uplift modeling, persuadables, qini curve, auuc, retention ml, sleeping dogs, cate uplift
---

# Churn Prediction & Uplift Modeling (Persuadables Targeting)

Kesalahan paling mahal dalam proyek *churn prediction* adalah mengirim diskon retensi kepada semua pelanggan dengan skor probabilitas churn tertinggi. Banyak dari mereka adalah **Lost Causes** (tetap pergi meski diberi diskon) atau **Sure Things** (tetap bertahan tanpa diskon — membakar margin), bahkan **Sleeping Dogs** (justru ingat untuk membatalkan langganan saat dikirimi email!). **Uplift Modeling** memecahkan ini dengan memprediksi **efek kausal inkremental** dari intervensi.

## 1. Empat Kuadran Pelanggan & Tujuan Uplift
Target kita bukan $P(Y=1 \mid X)$ (propensity), melainkan **CATE (Conditional Average Treatment Effect)**:
$$	au(x) = P(Y=1 \mid X=x, T=1) - P(Y=1 \mid X=x, T=0)$$
Di mana $T=1$ adalah pemberian intervensi (diskon/call retensi) dan $Y=1$ adalah pelanggan bertahan (*retained*):
- **Persuadables** ($	au(x) \gg 0$): bertahan HANYA jika diberi intervensi → **TARGET UTAMA**.
- **Sure Things** ($	au(x) pprox 0$, $P pprox 1$): tetap bertahan tanpa promo → **JANGAN diberi diskon**.
- **Lost Causes** ($	au(x) pprox 0$, $P pprox 0$): tetap churn meski diberi promo → **hemat anggaran**.
- **Sleeping Dogs** ($	au(x) < 0$): intervensi justru memicu churn → **WAJIB dihindari**.

## 2. Desain Definisi Churn & Fitur Perilaku
- **Contractual (SaaS/Telco)**: churn jelas (pembatalan/tidak perpanjang). Gunakan *observation window* (mis. 90 hari), *buffer/lead time* (14 hari agar tim sempat bertindak!), dan *prediction window* (30 hari).
- **Non-Contractual (E-commerce/Fintech)**: definisikan ambang inaktivitas berbasis distribusi *inter-purchase time* per segmen (mis. persentil ke-90 jarak antar transaksi) atau pakai model probabilistik **BG/NBD + Gamma-Gamma** (`lifetimes`/`pymc-marketing`).
- **Fitur Paling Kuat**: *trend/slope* penggunaan (aktivitas 14 hari terakhir dibagi rata-rata 60 hari sebelumnya), penurunan frekuensi login, tiket komplain yang belum selesai, gagal bayar kartu (*involuntary churn*), dan *feature adoption depth*.

## 3. Algoritma Meta-Learner & Causal ML (`causalml` / `econml` / `scikit-uplift`)
Syarat mutlak: butuh data **Randomized Controlled Trial (RCT)** di mana sebagian pengguna secara acak masuk grup *Control* ($T=0$, tanpa promo) dan *Treatment* ($T=1$).
- **T-Learner**: dua model terpisah $\hat{\mu}_1(x)$ dan $\hat{\mu}_0(x)$, lalu $\hat{	au}(x) = \hat{\mu}_1(x) - \hat{\mu}_0(x)$. Mudah, namun varians tinggi jika rasio treatment:control tidak seimbang.
- **X-Learner**: sangat efektif saat grup control jauh lebih kecil/besar dari treatment; menghitung *imputed treatment effects* lalu menggabungkannya dengan bobot *propensity score* $e(x)$.
- **DR-Learner (Doubly Robust) / Causal Forest (GRF)**: estimasi CATE langsung dengan interval kepercayaan dan tahan terhadap misspecification salah satu model.

## 4. Evaluasi Uplift: Qini Curve & AUUC
Karena kita tidak pernah mengamati $Y(1)$ dan $Y(0)$ sekaligus untuk individu yang sama, evaluasi dilakukan pada level grup menggunakan **Uplift@k%** dan **Qini Coefficient (AUUC)**:
$$Q(\phi) = N_{T, Y=1}(\phi) - N_{C, Y=1}(\phi) \cdot rac{N_T(\phi)}{N_C(\phi)}$$
Urutkan pelanggan dari $\hat{	au}(x)$ tertinggi; model yang baik memiliki kurva Qini melengkung jauh di atas garis acak diagonal, dan menurun di ekor kanan (mendeteksi *Sleeping Dogs*).

## 5. Standar Output
Berikan definisi jendela observasi-buffer-prediksi, skema eksperimen RCT hold-out (minimal 10–20% control), kode training T/X-Learner atau Causal Forest, evaluasi Qini Curve + Uplift@20%, serta kalkulasi ROI bersih `(Incremental_LTV - Promo_Cost)`.
