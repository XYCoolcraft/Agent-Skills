---
name: explainable-ai-shap-fairness
title: Explainable AI (SHAP, ICE/ALE) & Algorithmic Fairness Audits
category: ai
weight: 3
summary: Interpretabilitas model & audit keadilan algoritmik: TreeSHAP vs KernelSHAP, ALE plot untuk fitur berkorelasi, counterfactual explanations, dan metrik fairness (Fairlearn/AIF360).
triggers: explainable ai, shap, lime, algorithmic fairness, fairlearn, ale plot, counterfactual explanation, model interpretability
---

# Explainable AI (SHAP, ICE/ALE) & Algorithmic Fairness Audits

Di sektor keuangan, kesehatan, HR, dan layanan publik, model "kotak hitam" tanpa penjelasan lokal maupun audit bias melanggar regulasi (*right to explanation*, anti-diskriminasi) dan menghancurkan kepercayaan pengguna. Namun XAI yang diterapkan keliru (mis. memakai PDP pada fitur sangat berkorelasi atau salah menafsirkan SHAP sebagai hubungan kausal) justru menciptakan ilusi penjelasan yang berbahaya.

## 1. Memilih Metode Interpretabilitas yang Tepat
- **TreeSHAP (Exact & Cepat untuk LightGBM/XGBoost/CatBoost)**: menghitung nilai Shapley eksak dalam waktu polinomial:
  $$f(x) = \phi_0 + \sum_{j=1}^{M} \phi_j(x)$$
  Perhatikan pilihan `feature_perturbation`: `interventional` (mengukur ketergantungan langsung model terhadap fitur, direkomendasikan untuk *credit reason codes*) vs `tree_path_dependent` (terpengaruh korelasi fitur di data training).
- **ALE (Accumulated Local Effects) vs PDP**: JANGAN gunakan *Partial Dependence Plot (PDP)* jika fitur saling berkorelasi kuat (mis. luas rumah & jumlah kamar), karena PDP mengevaluasi kombinasi mustahil (rumah 20 m² dengan 6 kamar). Gunakan **ALE** yang menghitung perubahan prediksi secara lokal di dalam distribusi data nyata.
- **LIME vs SHAP**: hindari LIME untuk sistem audit produksi karena ketidakstabilan sampling acaknya (menjalankan LIME dua kali pada input sama dapat menghasilkan penjelasan berbeda). Gunakan SHAP atau *Integrated Gradients* (Captum) untuk neural networks.
- **Counterfactual Explanations (DiCE)**: menghasilkan rekomendasi aksi konkret bagi pengguna yang ditolak (*"Jika rasio utang-terhadap-pendapatan turun dari 48% ke 38% dan riwayat keterlambatan 0, pengajuan disetujui"*), dengan mematuhi kendala **immutability** (usia/gender tidak boleh diubah!).

## 2. Audit Keadilan Algoritmik (`fairlearn`)
Menghapus kolom sensitif (`gender`, `ras`, `agama`, `usia`) **TIDAK menghilangkan bias** (*fairness through unawareness* gagal karena *proxy variables* seperti kode pos, nama sekolah, atau jenis perangkat!).
Evaluasi model secara terpisah per sub-grup sensitif $A \in \{a, b\}$ pada 3 definisi utama:
1. **Demographic Parity Ratio**: $rac{P(\hat{Y}=1 \mid A=a)}{P(\hat{Y}=1 \mid A=b)} \ge 0.80$ (aturan *four-fifths* / 80%).
2. **Equalized Odds**: selisih TPR dan FPR antar grup sama kecil (kritis untuk fraud/kredit/medis agar satu grup tidak menanggung *false positive* atau *false negative* jauh lebih tinggi).
3. **Group Calibration**: skor probabilitas $\hat{p} = 0.7$ harus bermakna tingkat kejadian aktual 70% di SEMUA grup.
*(Teorema Impossibility Chouldechova: jika base-rate antar grup berbeda, tidak mungkin memenuhi Calibration dan Equalized Odds secara bersamaan — pilih metrik yang selaras dengan dampak hukum/bisnis dan dokumentasikan trade-off-nya!)*

## 3. Mitigasi Bias & Reason Codes
- **Pre-processing**: *reweighing*, perbaikan representasi data pelatihan yang timpang.
- **In-processing**: `ExponentiatedGradient` (`fairlearn`) dengan kendala `EqualizedOdds`.
- **Post-processing**: `ThresholdOptimizer` — menetapkan ambang keputusan spesifik per grup (jika diizinkan regulasi) atau menyetel fitur proxy bermasalah.
- **Peringatan Kausalitas**: nilai SHAP menjelaskan **bagaimana model menghitung skor**, BUKAN efek kausal dunia nyata! Jangan pernah mengklaim *"meningkatkan fitur X akan menyebabkan Y naik"* hanya dari plot SHAP.

## 4. Standar Output
Berikan skrip perhitungan TreeSHAP (global summary + local waterfall + pemetaan *top-3 human-readable reason codes*), kode audit `fairlearn.metrics.MetricFrame` per sub-grup sensitif, evaluasi counterfactuals (DiCE), dan dokumen Model Card berisi batas penggunaan & trade-off fairness.
