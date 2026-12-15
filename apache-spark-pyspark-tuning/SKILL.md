---
name: apache-spark-pyspark-tuning
title: Apache Spark, PySpark & Lakehouse (Delta/Iceberg) Tuning
category: data
weight: 3
summary: Optimasi job Spark/PySpark skala terabyte: mitigasi data skew (salting), AQE, broadcast join, eliminasi shuffle spill, dan optimasi Delta/Iceberg.
triggers: pyspark, apache spark, spark tuning, data skew, delta lake, apache iceberg, shuffle spill, broadcast join
---

# Apache Spark, PySpark & Lakehouse (Delta/Iceberg) Tuning

Job Spark yang berjalan 4 jam sering bisa dipangkas menjadi 8 menit tanpa menambah satu node pun—cukup dengan menghilangkan Python UDF, data skew, small-file explosion, dan shuffle tak perlu.

## 1. Penyebab Utama Job Spark Lambat & Solusinya
- **Data Skew (1 Task Jalan 90% Waktu Stage)**: Aktifkan **Adaptive Query Execution** (`spark.sql.adaptive.enabled=true`, `skewJoin.enabled=true`). Untuk agregasi berat pada key miring (mis. `user_id = NULL` atau merchant raksasa), terapkan **Salting** (tambahkan suffix acak `0..N` pada key → agregasi parsial → buang salt → agregasi final).
- **Broadcast Hash Join**: Untuk tabel dimensi kecil (< 10–100 MB), gunakan `F.broadcast(dim_df)` agar menghindari shuffle penuh tabel fakta raksasa.
- **Larang Python UDF Biasa**: Python UDF memicu serialisasi JVM ↔ Python per baris. Selalu pakai built-in `pyspark.sql.functions`; bila logika kustom wajib, gunakan **Pandas Vectorized UDF** (Apache Arrow) atau Scala/JVM UDF.
- **Shuffle & Partition Sizing**: Target ukuran partisi ideal adalah **128–256 MB per partisi**. Hindari `repartition(1)` pada data besar (OOM di 1 executor) dan hindari `collect()` ke driver tanpa `.limit()`.

## 2. Kesehatan Lakehouse (Delta Lake / Apache Iceberg)
- **Small File Problem**: Streaming atau partisi terlalu halus menghasilkan jutaan file 10 KB yang melumpuhkan metadata listing. Jalankan **`OPTIMIZE` / Compaction** berkala + **Z-Order / Liquid Clustering** pada kolom filter utama, diikuti **`VACUUM`** sesuai jendela time-travel.
- **Schema Evolution & Merge**: Gunakan `MERGE INTO` idempotent untuk upsert dan kunci partisi filter di klausa `ON` agar partition pruning bekerja.

## 3. Standar Output
- Sertakan kode PySpark bersih berbasis `pyspark.sql.functions`, konfigurasi `spark.conf` spesifik, serta langkah membaca Spark UI (Stages, Spill Disk/Memory, GC Time) untuk verifikasi percepatan.
