---
name: mysql-innodb-tuning-partitioning
title: MySQL 8 / InnoDB Performance Tuning & Partitioning
category: data
weight: 3
summary: Optimasi MySQL 8/InnoDB produksi: buffer pool, clustered primary key, covering index, deadlock analysis, range partitioning, dan online schema change (gh-ost).
triggers: mysql, innodb, buffer pool, mysql tuning, deadlock mysql, gh-ost, pt-online-schema-change, mysql partitioning
---

# MySQL 8 / InnoDB Performance Tuning & Partitioning

**InnoDB** (storage engine default MySQL 8/MariaDB) menyimpan seluruh data baris secara fisik di dalam B-Tree **Clustered Primary Key**. Memahami mekanisme clustered index, redo log, dan locking InnoDB adalah kunci menjaga latensi di bawah 10ms pada beban ribuan QPS.

## 1. Desain Primary Key & Indeks InnoDB
- **Primary Key Monotonik & Ringkas**: Gunakan `BIGINT UNSIGNED AUTO_INCREMENT` atau **UUIDv7 (`BINARY(16)`)**. **Jangan pernah** memakai UUIDv4 acak sebagai Primary Key InnoDB — penyisipan acak memicu *page split* parah, fragmentasi disk, dan memperbesar setiap Secondary Index (karena setiap Secondary Index InnoDB menyalin nilai Primary Key di leaf node-nya!).
- **Leftmost Prefix & Covering Index**: Indeks `(tenant_id, status, created_at)` dapat melayani query pada `(tenant_id)` dan `(tenant_id, status)`, tetapi TIDAK bisa dipakai oleh `WHERE status = 'OPEN'` saja. Hindari fungsi pada kolom terindeks (`WHERE DATE(created_at) = '2026-01-01'` mematikan indeks -> ganti dengan range `>= '2026-01-01' AND < '2026-01-02'`).
- **Charset Modern**: Selalu gunakan `utf8mb4` dengan kolasi `utf8mb4_0900_ai_ci`.

## 2. Parameter Kritis `my.cnf` untuk Produksi
```ini
[mysqld]
# Alokasikan 70-75% total RAM pada dedicated DB server
innodb_buffer_pool_size = 24G
innodb_buffer_pool_instances = 8
# Redo log besar mengurangi checkpoint flushing stall (MySQL 8.0.30+)
innodb_redo_log_capacity = 4G
# ACID penuh untuk data finansial (1 = flush setiap commit)
innodb_flush_log_at_trx_commit = 1
sync_binlog = 1
# Hindari double buffering OS & perbaiki I/O NVMe
innodb_flush_method = O_DIRECT
innodb_io_capacity = 2000
innodb_io_capacity_max = 4000
# Slow query logging untuk audit kontinu
slow_query_log = 1
long_query_time = 0.5
log_queries_not_using_indexes = 0
```

## 3. Table Partitioning & Online Schema Migration
- **Kapan Range Partitioning Berguna**: Terutama untuk **retensi data cepat** (tabel log/audit/transaksi ratusan juta baris per bulan). Menghapus data 1 bulan lama cukup `ALTER TABLE events DROP PARTITION p2025_01` (selesai dalam milidetik tanpa membebani undo log/replication lag seperti `DELETE FROM ...`!). Ingat: kolom partisi wajib menjadi bagian dari Primary Key / Unique Key.
- **Zero-Downtime DDL**: Pada tabel besar (> 10GB), `ALTER TABLE` yang tidak mendukung `ALGORITHM=INSTANT` atau `INPLACE` akan mengunci tulis dan menyebabkan replication lag parah. Gunakan **`gh-ost`** (GitHub Online Schema Transmogrifier) atau **`pt-online-schema-change`** dengan throttling otomatis saat replika tertinggal.

## 4. Investigasi Deadlock & Slow Query
```sql
-- Analisis rencana eksekusi nyata (waktu & jumlah baris aktual)
EXPLAIN ANALYZE SELECT id, total FROM orders WHERE tenant_id = 7 AND status = 'PAID' ORDER BY created_at DESC LIMIT 20;

-- Inspeksi deadlock terbaru & antrean transaksi aktif
SHOW ENGINE INNODB STATUS\G
SELECT * FROM performance_schema.data_lock_waits;
```
- **Mencegah Deadlock**: Akses dan kunci baris dalam urutan Primary Key yang konsisten, jaga transaksi sependek mungkin (jangan pernah melakukan HTTP call ke payment gateway di dalam transaksi DB!), dan pertimbangkan `READ COMMITTED` untuk mengurangi *gap lock* jika aplikasi tidak membutuhkan *repeatable read*.

## 5. Standar Output
- Sajikan analisis `EXPLAIN ANALYZE`, rekomendasi indeks/skema PK, tuning `my.cnf` sesuai spesifikasi RAM/disk server, dan skrip migrasi aman (`ALGORITHM=INSTANT` atau `gh-ost`).
