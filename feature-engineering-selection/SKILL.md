---
name: feature-engineering-selection
title: Feature Engineering, Encoding & Rigorous Feature Selection
category: data
weight: 3
summary: Rekayasa & seleksi fitur tabular bebas leakage: out-of-fold target encoding, transformasi siklikal & interaksi, Boruta/SHAP/permutation selection, dan deteksi multikolinearitas (VIF).
triggers: feature engineering, feature selection, target encoding, boruta, permutation importance, vif multicollinearity, data leakage
---

# Feature Engineering, Encoding & Rigorous Feature Selection

Pada data tabular, 10 fitur domain yang dirancang tajam hampir selalu mengalahkan 500 fitur mentah berisik. Sebaliknya, seleksi fitur yang ceroboh—menghitung korelasi atau *target encoding* pada seluruh dataset sebelum split, atau mengandalkan *default split-count importance* pohon—menghasilkan model rapuh yang gagal di produksi.

## 1. Pola Feature Engineering Berdampak Tinggi
- **Rasio, Selisih & Agregasi Grup (GroupBy Stats)**: bandingkan setiap baris terhadap norma grupnya: `price / mean_price_by_category`, `tx_amt - user_median_amt_30d`, `z_score_in_peer_group`.
- **Fitur Temporal & Siklikal**: untuk jam, hari, atau bulan, ubah menjadi proyeksi trigonometri agar jam 23:00 berdekatan dengan 00:00:
  $$\sin\left(rac{2\pi \cdot h}{24}ight), \quad \cos\left(rac{2\pi \cdot h}{24}ight)$$
  Tambahkan *recency* (waktu sejak kejadian terakhir), *frequency*, dan *trend ratio* (7d / 30d).
- **High-Cardinality Categoricals (Out-of-Fold Smoothed Target Encoding)**:
  $$\hat{\mu}_c = rac{n_c ar{y}_c + m ar{y}_{	ext{global}}}{n_c + m}$$
  Gunakan `sklearn.preprocessing.TargetEncoder(cv=5, smooth="auto")` di dalam `Pipeline` agar bebas *target leakage* dan mencegah overfitting pada kategori langka ($n_c$ kecil).
- **Missingness as Signal**: jika data hilang tidak acak (*MNAR*, mis. pendapatan tidak diisi), tambahkan indikator biner `is_missing_<col>` sebelum imputasi.

## 2. Mengapa Default Feature Importance Menyesatkan?
- **MDI (Mean Decrease in Impurity / Gain/Split count)** di Random Forest & GBDT memiliki bias kuat terhadap **fitur kontinu dan kategorikal ber-kardinalitas tinggi**—bahkan fitur angka acak murni bisa masuk top-10!
- **Metode Seleksi Andal (Wajib pada Validation Fold)**:
  1. **Permutation Importance** (`sklearn.inspection.permutation_importance`): ukur penurunan metrik validasi ketika satu fitur diacak. (Catatan: jika dua fitur sangat berkorelasi, acak salah satu mungkin tidak menurunkan skor karena fitur kembarannya menggantikan → klasterkan dulu fitur berkorelasi via *Hierarchical Clustering* pada korelasi Spearman!).
  2. **Null Importance / Shadow Features (Boruta / BorutaSHAP)**: tambahkan salinan acak (*shadow features*) ke data; pertahankan hanya fitur yang skor SHAP/importance-nya konsisten mengalahkan *shadow feature* terbaik melintasi beberapa iterasi.
  3. **VIF (Variance Inflation Factor)** & **L1/ElasticNet**: khusus untuk model linier/logistik/Cox agar koefisien stabil ($	ext{VIF} = rac{1}{1-R_j^2} < 5	ext{–}10$).

## 3. Pipeline Anti-Leakage (`scikit-learn` ColumnTransformer)
```python
from sklearn.compose import ColumnTransformer
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import TargetEncoder, QuantileTransformer
from sklearn.impute import SimpleImputer

preproc = ColumnTransformer([
    ("num", Pipeline([("imp", SimpleImputer(strategy="median", add_indicator=True)),
                      ("scl", QuantileTransformer(output_distribution="normal"))]), num_cols),
    ("high_cat", TargetEncoder(cv=5, smooth="auto", random_state=42), high_card_cols),
], remainder="drop")
# WAJIB: fit() hanya pada X_train di dalam loop CV, transform() pada X_val & X_test!
```

## 4. Failure Modes & Feature Stability
- **Adversarial Validation (Deteksi Train-Test Shift)**: latih classifier untuk membedakan data `train` (label 0) vs `test/produksi` (label 1). Jika ROC-AUC > 0,70, inspeksi fitur teratas yang membedakannya—fitur tersebut mengalami *covariate shift* atau berisi ID/timestamp bocor dan harus dibuang atau dinormalisasi!

## 5. Standar Output
Berikan katalog hipotesis fitur domain, kode `Pipeline`/`ColumnTransformer` (atau Polars/SQL point-in-time) bebas leakage, skrip seleksi fitur (clustering korelasi + Permutation/BorutaSHAP + Adversarial Validation), serta analisis trade-off jumlah fitur vs skor CV.
