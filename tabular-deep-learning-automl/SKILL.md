---
name: tabular-deep-learning-automl
title: Tabular Deep Learning, Foundation Models & Production AutoML
category: ai
weight: 3
summary: Pemodelan data tabular mutakhir: komparasi GBDT vs TabPFN/FT-Transformer/RealMLP, AutoGluon multi-layer stacking, ensembling terkalibrasi, dan strategi validasi bebas kebocoran.
triggers: tabular deep learning, automl, autogluon, tabpfn, ft-transformer, realmlp, stacking ensemble, tabular ml
---

# Tabular Deep Learning, Foundation Models & Production AutoML

Di dunia data tabular bisnis, masih banyak tim membuang waktu minggu-minggu melatih MLP standar yang kalah jauh dari XGBoost default—atau sebaliknya, mengabaikan terobosan baru seperti **AutoGluon stacking**, **TabPFN v2**, dan **Numerical Embeddings (PLR)** yang kini mampu melampaui GBDT tunggal di berbagai benchmark.

## 1. Lanskap Model Tabular Modern (Kapan Memakai Apa?)
- **GBDT Trio (LightGBM, CatBoost, XGBoost)**: tetap tulang punggung produksi untuk $N > 10.000$ baris karena kecepatan inferensi, ketahanan terhadap *missing values*, dan handling kategorikal alami (CatBoost *ordered target statistics*).
- **Tabular Foundation Models (TabPFN v2 / TabICL)**: *in-context learning* untuk dataset kecil–menengah ($N \le 10.000$ baris, fitur $\le 500$). Tanpa training/tuning panjang, sering mengalahkan GBDT yang di-tune berjam-jam! Sangat kuat sebagai baseline kilat dan anggota ensemble.
- **Tabular Deep Learning Modern (RealMLP, TabM, FT-Transformer, ResNet-PLR)**: kunci agar Neural Network kompetitif di data tabular adalah **Periodic/Piecewise-Linear Numerical Embeddings (PLR)** (Gorishniy et al.) untuk fitur kontinu + *quantile/robust scaling* + *cosine annealing* + *weight decay*. Sangat bernilai ketika data tabular digabung dengan **modalitas teks/gambar** (multimodal fusion end-to-end) atau untuk meningkatkan diversitas ensemble bersama GBDT!

## 2. Production AutoML dengan AutoGluon (Bukan Sekadar HPO)
Berbeda dari HPO buta (mencari 500 hyperparameter 1 model), **AutoGluon-Tabular** mengungguli kompetisi berkat **Multi-Layer Stack Ensembling** + **Repeated Bagging (Out-of-Fold)** melintasi keluarga model beragam (LightGBM + CatBoost + XGBoost + RealMLP/FastAI NN + TabPFN):
```python
from autogluon.tabular import TabularPredictor

predictor = TabularPredictor(
    label="target", eval_metric="roc_auc", path="./ag_models"
).fit(
    train_df,
    presets="best_quality",     # Otomatis bagging + multi-layer stacking
    time_limit=1800,
    num_bag_folds=5,            # Gunakan group/time split manual jika data panel/time-series!
    excluded_model_types=["KNN"] # Buang model lambat saat inferensi produksi
)
# Distilasi ensemble berat menjadi 1 model cepat (LightGBM/NN) bila SLO latensi ketat (<10 ms)!
predictor.distill(time_limit=300)
```

## 3. Ensembling & Optimasi Latensi Produksi
- **Caruana Ensemble Selection (Greedy Weighted Blending)**: cari bobot non-negatif $\sum w_m = 1$ pada prediksi **Out-of-Fold (OOF)** yang meminimalkan *log-loss* atau memaksimalkan metrik target secara langsung—lebih stabil dan bebas overfitting dibanding meta-learner kompleks.
- **Model Distillation untuk Low-Latency Serving**: jika ensemble 12 model terlalu lambat (>150 ms) untuk API real-time, gunakan ensemble untuk melabeli *soft probabilities* pada data train/unlabeled, lalu latih 1 model LightGBM/ONNX tunggal meniru output ensemble (mempertahankan ~95% kenaikan akurasi dengan latensi 10× lebih cepat).

## 4. Failure Modes Kritis
1. **Random K-Fold pada Data Grup / Time-Series**: AutoML yang memakai random K-fold pada data transaksi berulang per user atau deret waktu akan membocorkan informasi (*data leakage*) dan memunculkan skor OOF palsu. Selalu berikan kolom `groups` (`GroupKFold`) atau *temporal hold-out* eksplisit!
2. **Preprocessing Fit di Luar Fold**: melakukan `QuantileTransformer` atau *target encoding* sebelum split CV menyebabkan leakage; wajib dibungkus di dalam setiap fold.

## 5. Standar Output
Berikan rekomendasi arsitektur model sesuai ukuran data & target latensi, strategi CV anti-leakage, skrip AutoGluon / ensemble OOF (GBDT + Tabular NN/TabPFN) + opsi distilasi, dan tabel perbandingan leaderboard OOF vs hold-out serta latensi inferensi.
