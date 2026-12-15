---
name: machine-learning-sklearn
title: Machine Learning Tabular (Scikit-Learn, XGBoost & Evaluasi)
category: code
weight: 3
summary: Pipeline anti-data-leakage, cross-validation, feature engineering, metrik imbalanced, interpretabilitas.
triggers: machine learning, scikit-learn, sklearn, xgboost, lightgbm, catboost, klasifikasi, prediksi ml, random forest, cross validation, feature engineering, model prediksi
---
# Pipeline Machine Learning Tabular Anti-Leakage

Bangun model ML tabular (klasifikasi, regresi, peramalan, clustering) yang generalisasinya nyata di data baru—bukan skor palsu akibat *data leakage*.

## 1. Aturan Mutlak Anti-Data-Leakage
- **Split data PERTAMA** (`train_test_split` / `StratifiedKFold` / `TimeSeriesSplit` untuk data waktu — **jangan pernah mengacak data deret waktu!**) sebelum melakukan imputasi, scaling, encoding, atau seleksi fitur.
- Bungkus seluruh prapemrosesan + model di dalam `sklearn.pipeline.Pipeline` dan `ColumnTransformer` agar transformasi di-`fit` HANYA pada data latih dan identik saat inferensi produksi.

## 2. Baseline, Metrik Tepat & Iterasi Terukur
- Mulai dari **baseline sederhana** (`DummyClassifier`, `LogisticRegression`/`Ridge`) sebelum beralih ke `LightGBM`/`XGBoost`/`CatBoost`.
- **Pilih metrik sesuai masalah bisnis**:
  - Kelas timpang (*fraud*, *churn*): JANGAN pakai Accuracy! Gunakan **PR-AUC**, **F1**, **Recall/Precision pada threshold optimal**, dan *Confusion Matrix*.
  - Regresi: kombinasikan **MAE** (mudah diinterpretasi) + **RMSE** (sensitif outlier) + plot residual.
- Cek **feature importance** / SHAP values untuk memverifikasi model belajar sinyal nyata (bukan ID bocor) dan simpan artefak model + versi skema fitur (`joblib`/`onnx`).
