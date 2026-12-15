---
name: time-series-forecasting
title: Time-Series Forecasting & Anomaly Detection
category: data
weight: 3
summary: Peramalan deret waktu dan deteksi anomali akurat: dekomposisi musiman, feature lag, walk-forward validation, LightGBM/Prophet/SARIMA, dan prediction interval.
triggers: time series, forecasting, peramalan, arima, prophet, anomaly detection, deret waktu, demand forecasting
---

# Time-Series Forecasting & Anomaly Detection

Kesalahan fatal terbesar pada time-series adalah menggunakan random train/test split atau menghitung fitur rolling/scaling pada seluruh dataset sebelum split—keduanya menyebabkan **data leakage dari masa depan** dan membuat model hancur di produksi.

## 1. Validasi Wajib: Walk-Forward / Expanding Window
- **Larang `train_test_split(shuffle=True)`**. Selalu pisahkan kronologis dan evaluasi dengan **Rolling/Expanding Origin Cross-Validation** (minimal 3–5 cutoff waktu berbeda yang mencakup variasi musiman).
- **Baseline Wajib**: Setiap model kompleks harus dibandingkan terhadap baseline sederhana: *Seasonal Naive* ($\hat{y}_t = y_{t-m}$, mis. penjualan hari yang sama minggu lalu) dan *Moving Average*. Jika model ML kalah dari Seasonal Naive, perbaiki fitur/datanya.

## 2. Feature Engineering & Pemodelan
- **Dekomposisi & Eksplorasi**: Periksa tren, musiman ganda (harian, mingguan, bulanan, efek gajian tgl 25–1, libur nasional/Lebaran/Harbolnas untuk konteks Indonesia), outlier, dan data hilang.
- **Model Selection**:
  - *SARIMAX / ETS / StatsForecast (AutoETS, AutoARIMA)*: kuat untuk seri tunggal pendek-menengah dengan musiman jelas.
  - *Prophet*: cepat untuk seri bisnis dengan banyak hari libur custom dan changepoint.
  - *Global ML (LightGBM / CatBoost / XGBoost dengan lag, rolling mean/std ter-shift, fitur kalender Fourier/cyclical, dan variabel eksogen seperti promo/harga)*: unggul untuk ribuan SKU sekaligus (*hierarchical/cross-series learning*).
- **Selalu Sertakan Ketidakpastian**: Berikan **Prediction Intervals** (mis. Quantile Regression P10/P50/P90 atau Conformal Prediction), bukan hanya titik prediksi tunggal.

## 3. Metrik yang Tepat
- Hindari **MAPE** jika ada nilai aktual 0 atau mendekati 0 (meledak ke tak hingga). Gunakan **WAPE** (Weighted Absolute Percentage Error), **MASE** (Mean Absolute Scaled Error, < 1 berarti mengalahkan Naive), **SMAPE**, atau **Pinball Loss** untuk quantile forecast.

## 4. Standar Output
- Sertakan pipeline bebas leakage (semua lag/rolling memakai `.shift(horizon)`), perbandingan metrik vs Seasonal Naive, dan interval prediksi P10–P90.
