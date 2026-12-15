---
name: cockroachdb-distributed-sql
title: CockroachDB Distributed SQL & Multi-Region Architecture
category: data
weight: 3
summary: Arsitektur CockroachDB produksi: PostgreSQL wire compatibility, Raft consensus, menghindari hot ranges, SERIALIZABLE retry loop, dan geo-partitioning (REGIONAL BY ROW).
triggers: cockroachdb, crdb, distributed sql, regional by row, cockroach multi region, serializable retry, hot range
---

# CockroachDB Distributed SQL & Multi-Region Architecture

**CockroachDB** menggabungkan antarmuka **PostgreSQL SQL + ACID SERIALIZABLE** dengan ketahanan *shared-nothing distributed consensus* (Raft)—mampu bertahan dari matinya seluruh Availability Zone atau Region tanpa kehilangan satu transaksi pun (RPO = 0).

## 1. Perbedaan Kritis dari PostgreSQL Tradisional
- **Jangan Gunakan `SERIAL` / Sequential Integer Primary Key**: Nilai monotonik (`1, 2, 3...`) memaksa seluruh operasi `INSERT` mendarat di **satu Raft Range** yang sama (*write hotspot*), meniadakan keunggulan scale-out! Wajib gunakan **`UUID DEFAULT gen_random_uuid()`** atau **Hash-Sharded Index** (`USING HASH WITH (bucket_count = 16)`) jika memang butuh kolom timestamp terindeks.
- **Isolasi Default adalah `SERIALIZABLE`**: Tidak ada *write skew* atau *phantom read*, tetapi transaksi yang bersaing pada baris sama bisa menerima error **`SQLSTATE 40001` (`restart transaction: TransactionRetryWithProtoRefreshError`)**.
- **Client-Side Retry Loop Wajib**: Aplikasi HARUS membungkus transaksi dengan retry loop (exponential backoff + jitter) ketika menangkap `SQLSTATE 40001` (atau gunakan `SAVEPOINT cockroach_restart`).

## 2. Multi-Region Survival Goals & Table Localities
CockroachDB memungkinkan penempatan data deklaratif per-tabel demi kepatuhan residensi data (mis. data Indonesia tetap di region Jakarta/Singapura) dan latensi baca/tulis lokal:
1. **`REGIONAL BY TABLE`** (default): Seluruh tabel berpusat di satu region (cocok untuk layanan regional).
2. **`REGIONAL BY ROW`**: Setiap baris otomatis ditempatkan di region rumah pemiliknya (`crdb_region`) — baca dan tulis pengguna Jakarta selesai lokal tanpa round-trip lintas benua!
3. **`GLOBAL`**: Untuk tabel referensi baca-sangat-sering/jarang-ubah (daftar negara, mata uang, tarif) — baca lokal berkecepatan sub-ms di seluruh dunia memakai *non-blocking reads*.

```sql
ALTER DATABASE appdb SET PRIMARY REGION "ap-southeast-1";
ALTER DATABASE appdb ADD REGION "ap-southeast-3"; -- Jakarta
ALTER DATABASE appdb SURVIVE REGION FAILURE;

CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  country_code STRING NOT NULL,
  email STRING NOT NULL UNIQUE,
  region crdb_internal_region AS (
    CASE WHEN country_code = 'ID' THEN 'ap-southeast-3' ELSE 'ap-southeast-1' END
  ) STORED
) LOCALITY REGIONAL BY ROW AS region;
```

## 3. Optimasi Query & Follower Reads
- **Follower Reads (`AS OF SYSTEM TIME follower_read_timestamp()`)**: Untuk query analitik/dashboard yang toleran staleness ~4.8 detik, baca langsung dari replika Raft terdekat tanpa menghubungi Leaseholder di region lain.
- **Hindari Foreign Key Cross-Region di Hot Path**: Memeriksa FK ke tabel di region lain menambah round-trip jaringan pada setiap `INSERT/UPDATE`.
- **Changefeeds (CDC Native)**: Gunakan `CREATE CHANGEFEED FOR TABLE orders INTO 'kafka://...'` untuk streaming perubahan data secara terdistribusi tanpa memerlukan Debezium eksternal.

## 4. Failure Modes & Mitigasi
- **Transaction Contention / High Retry Rate**: Transaksi terlalu lama atau memperbarui 1 baris counter global secara paralel. Pecah counter menjadi sharded buckets dan perpendek durasi transaksi.
- **Clock Skew / Node Mati Mendadak**: CockroachDB bergantung pada sinkronisasi jam (`--max-offset=500ms`). Wajib jalankan `chrony` pada seluruh node dan pantau metrik `clock_offset_meannanos`.

## 5. Standar Output
- Sajikan DDL CockroachDB dengan UUID/hash-sharded index dan `LOCALITY` yang tepat, pola client retry loop untuk `40001`, query `EXPLAIN (ANALYZE, DISTSQL)`, serta desain topologi survival goal.
