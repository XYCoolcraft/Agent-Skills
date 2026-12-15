---
name: database-postgres-tuning
title: PostgreSQL Lanjutan & Performance Tuning
category: code
weight: 2
summary: EXPLAIN ANALYZE, indeks B-tree/GIN/GiST/BRIN/Partial, JSONB, FTS, partitioning, vacuum & pooling.
triggers: explain analyze, postgres tuning, postgresql performance, gin index, jsonb postgres, pgbouncer, vacuum postgres, full text search postgres, partitioning postgres
---
# PostgreSQL Lanjutan: Indexing, Query Tuning & Operasi Skala Besar

Optimalkan PostgreSQL dari jutaan hingga ratusan juta baris berdasarkan bukti `EXPLAIN (ANALYZE, BUFFERS)`—bukan tebak-tebakan.

## 1. Memilih Jenis Indeks yang Tepat
- **B-Tree (default)**: equality (`=`), range (`<, >, BETWEEN`), dan `ORDER BY`.
- **Partial Index**: `CREATE INDEX idx_orders_pending ON orders(created_at) WHERE status = 'pending';` — jauh lebih kecil & cepat untuk antrean aktif!
- **Covering Index (`INCLUDE`)**: memungkinkan *Index-Only Scan* tanpa menyentuh tabel utama.
- **GIN**: untuk pencarian `JSONB` (`@>`), array, dan Full-Text Search (`tsvector` + `pg_trgm` untuk `ILIKE '%kata%'`).
- **BRIN**: ultra-kecil untuk tabel log/event berurutan waktu (`created_at`) ratusan juta baris.
- Selalu gunakan `CREATE INDEX CONCURRENTLY` di produksi agar tidak mengunci operasi tulis!

## 2. Membaca `EXPLAIN (ANALYZE, BUFFERS)` & Kesehatan DB
- Perhatikan *Seq Scan* pada tabel besar, selisih besar antara `estimated rows` vs `actual rows` (jalankan `ANALYZE`), `Buffers: shared read` tinggi, dan *External Merge Disk Sort*.
- Gunakan connection pooler (**PgBouncer** mode transaction) di depan aplikasi serverless/banyak worker, pantau *table bloat* dan autovacuum, serta pertimbangkan *declarative range partitioning* per bulan untuk tabel arsip/log raksasa.
