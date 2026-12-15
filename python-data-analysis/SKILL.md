---
name: python-data-analysis
title: Analisis data dengan Python (pandas, grafik)
category: code
weight: 3
summary: Membersihkan data, EDA, statistik dasar, visualisasi, laporan reproducible.
triggers: python, pandas, analisis data, data analysis, csv, excel python, matplotlib, numpy, data cleaning, bersihkan data, statistik, regresi, machine learning sederhana, scikit-learn, jupyter, notebook
---
# Analisis Data Reproducible dengan Python (Pandas, NumPy, Matplotlib/Seaborn)

Lakukan analisis data end-to-end yang akurat, bersih, bebas bias, dan mudah direproduksi ulang dari data mentah hingga kesimpulan bisnis.

## 1. Inspeksi & Pembersihan Data (Data Cleaning)
Sebelum menghitung rata-rata atau membuat grafik, WAJIB audit kualitas data:
1. Periksa `df.shape`, `df.dtypes`, `df.head()`, `df.isna().sum()`, dan jumlah baris duplikat (`df.duplicated().sum()`).
2. Normalisasi tipe data secara eksplisit: `pd.to_datetime(..., errors='coerce')`, bersihkan simbol mata uang/pemisah ribuan sebelum `pd.to_numeric`, dan rapikan whitespace/kapitalisasi kategori (`str.strip()`).
3. Tangani *missing values* dan *outliers* secara sadar dan terdokumentasi (laporkan berapa baris yang dibuang/diimputasi serta alasannya—jangan diam-diam menghapus data).

## 2. Eksplorasi Data (EDA) & Statistik Jujur
- Jangan hanya melaporkan *mean*: tampilkan **median, IQR (Q1–Q3), min/max, dan jumlah sampel (`n`)** karena data bisnis/keuangan hampir selalu miring (*skewed*).
- Waspadai **Simpson's Paradox** dan agregasi rasio: hitung rasio total (`sum(a) / sum(b)`), bukan rata-rata dari rasio (`mean(a / b)`).
- Gunakan operasi vektorisasi Pandas/NumPy (`groupby`, `agg`, `pivot_table`, `assign`) — hindari iterasi baris dengan `iterrows()` pada dataset besar.

## 3. Visualisasi Siap Presentasi (Matplotlib / Seaborn)
- Atur resolusi tajam (`dpi=150`), ukuran figur proporsional, judul berbasis temuan (*action title*), label sumbu lengkap dengan satuan, format angka ribuan (`FuncFormatter`), dan hilangkan *top/right spines* agar tampak bersih.
- Simpan grafik dengan `plt.tight_layout()` dan `plt.savefig(..., bbox_inches='tight')` lalu tutup figur (`plt.close()`) untuk mencegah kebocoran memori.

## 4. Reproduksibilitas & Pelaporan
- Set random seed (`np.random.seed(42)`), pisahkan skrip pembersihan dan analisis, dan cetak ringkasan temuan utama dengan angka persis yang diverifikasi dari eksekusi skrip.
