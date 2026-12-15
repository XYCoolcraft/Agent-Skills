---
name: duckdb-polars-local-analytics
title: High-Speed Local & Embedded Analytics (DuckDB & Polars)
category: data
weight: 3
summary: Pemrosesan data jutaan baris super cepat di satu mesin dengan DuckDB dan Polars: Parquet/Arrow, LazyFrame, predicate pushdown, dan out-of-core.
triggers: duckdb, polars, parquet analytics, pyarrow, lazyframe, pengganti pandas, olap lokal
---

# High-Speed Local & Embedded Analytics (DuckDB & Polars)

Sebelum menyewa cluster Spark mahal untuk dataset 500 MB – 50 GB, gunakan **DuckDB** dan **Polars**—keduanya multithreaded, vectorized, dan mampu memproses puluhan juta baris di satu laptop/VPS dalam hitungan detik.

## 1. Polars: Pola Idiomatis (Jangan Tulis Seperti Pandas!)
- **Selalu Mulai dengan Lazy API**: Gunakan `pl.scan_parquet(...)` / `pl.scan_csv(...)` bukan `read_parquet` agar optimizer Polars menjalankan **Projection Pushdown** (hanya baca kolom perlu) dan **Predicate Pushdown** (skip row groups yang tidak cocok filter) sebelum memuat ke RAM.
- **Larang `.map_elements()` / Python Loop**: Gunakan Expression API native Polars (`pl.col()`, `.over()` untuk window functions, `pl.when().then().otherwise()`, `.str.*`, `.dt.*`) yang berjalan 100% di Rust paralel.
- **Streaming Out-of-Core**: Untuk file lebih besar dari RAM, jalankan `.collect(engine="streaming")` atau `.sink_parquet("out.parquet")` agar data mengalir tanpa OOM.

## 2. DuckDB: SQL Analitik Langsung di Atas File & S3
- Query langsung file Parquet/CSV/JSON/SQLite/Postgres atau bucket S3/R2 (`SELECT * FROM read_parquet('s3://bucket/events/*.parquet', hive_partitioning=true)`).
- Integrasi **Zero-Copy via Apache Arrow**: DuckDB bisa men-query variabel `Polars LazyFrame/DataFrame` secara langsung di Python tanpa menyalin memori (`duckdb.sql("SELECT ... FROM polars_df").pl()`).
- Optimalkan penyimpanan dengan mengonversi CSV mentah ke **Parquet terurut + ZSTD** (`COPY (...) TO 'data.parquet' (FORMAT PARQUET, COMPRESSION ZSTD, ROW_GROUP_SIZE 100000)`).

## 3. Standar Output
- Tunjukkan pipeline Polars Lazy / DuckDB SQL yang bebas Python UDF lambat, jelaskan rencana eksekusi (`explain()`), dan bandingkan efisiensi memori vs pendekatan naive.
