---
name: etl-data-pipeline
title: Data Engineering, ETL/ELT & Pemrosesan Skala Besar
category: code
weight: 2
summary: Pipeline idempoten, DuckDB/Polars, validasi kontrak data, muat inkremental, Parquet, partisi.
triggers: etl, elt, data pipeline, duckdb, polars, parquet, airflow, dbt, data warehouse, data engineering, ingest data, sinkronisasi data
---
# Perancangan Pipeline Data (ETL / ELT) yang Idempoten & Tangguh

Bangun alur pengolahan data dari sumber mentah hingga tabel siap analitik yang cepat, hemat memori, dapat dijalankan ulang dengan aman, dan tervalidasi kualitasnya.

## 1. Prinsip Desain Pipeline Produksi
- **Idempoten 100%**: menjalankan pipeline untuk tanggal/partisi yang sama dua kali harus menghasilkan data akhir identik (pakai pola *delete-insert per partisi*, `UPSERT/MERGE`, atau penulisan atomik ke file baru).
- **Lapisan Medallion jelas**: **Bronze/Raw** (data mentah persis dari sumber, tak diubah) → **Silver/Cleaned** (deduplikasi, tipe tepat, normalisasi zona waktu) → **Gold/Mart** (agregasi siap dashboard/ML).
- **Alat modern cepat**: gunakan **DuckDB** atau **Polars** + format **Parquet** (kompresi kolom 5–10× lebih kecil & cepat daripada CSV) untuk dataset ratusan MB hingga puluhan GB di satu mesin.

## 2. Validasi Kualitas Data & Observabilitas
- Terapkan **Data Quality Checks** di setiap batas tahap: jumlah baris > 0, kolom wajib tidak `NULL`, keunikan primary key, rentang nilai wajar, dan skema cocok.
- Catat metrik setiap run (`run_id`, `rows_in`, `rows_out`, `rows_rejected`, `duration_ms`, watermark terakhir) dan kirim baris korup ke tabel *quarantine/dead-letter* daripada membiarkan data kotor meracuni laporan.
