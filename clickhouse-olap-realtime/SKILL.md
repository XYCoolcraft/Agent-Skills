---
name: clickhouse-olap-realtime
title: ClickHouse OLAP & Real-Time Billion-Row Analytics
category: data
weight: 3
summary: Desain skema & optimasi ClickHouse untuk analitik skala miliar baris: MergeTree, ORDER BY primary key, Materialized Views, TTL, dan batching.
triggers: clickhouse, mergetree, olap realtime, replacingmergetree, materialized view clickhouse, billion row analytics
---

# ClickHouse OLAP & Real-Time Billion-Row Analytics

ClickHouse bisa memindai miliaran baris dalam milidetik—tetapi hanya jika skema `ORDER BY`, partisi, dan pola ingestinya dirancang sesuai cara kerja mesin kolomnar MergeTree (bukan kebiasaan OLTP PostgreSQL/MySQL!).

## 1. Aturan Emas Skema MergeTree
- **`ORDER BY` adalah Segalanya**: ClickHouse menggunakan *sparse primary index* (1 entri per 8.192 baris/granule). Susun kolom `ORDER BY` dari **kardinalitas terendah → tertinggi** untuk kolom yang paling sering muncul di klausa `WHERE` (mis. `ORDER BY (tenant_id, event_type, toStartOfHour(ts), user_id)`).
- **`PARTITION BY` Kasar Saja**: Partisi per bulan (`toYYYYMM(ts)`) atau hari hanya untuk data raksasa. Jangan pernah mempartisi dengan kolom berkardinalitas tinggi (`user_id`) → memicu error `Too many parts` yang melumpuhkan cluster!
- **Tipe Data Hemat Memori**: Gunakan `LowCardinality(String)` untuk kolom berulang (< 10.000 nilai unik seperti `country`, `status`, `method`), `DateTime64(3, 'UTC')`, dan codec kompresi (`Delta, ZSTD` untuk timestamp/monotonik; `Gorilla, ZSTD` untuk float metrik).

## 2. Ingesti, Update & Materialized Views
- **Batch Insert Wajib**: Jangan pernah `INSERT` 1 baris per HTTP request! Batch minimal 1.000–50.000 baris per detik (atau aktifkan `async_insert = 1`) agar proses merge latar belakang sehat.
- **Hindari `ALTER TABLE UPDATE/DELETE` Sering**: Mutasi di ClickHouse menulis ulang seluruh part. Gunakan **`ReplacingMergeTree(updated_at)`** (dengan `FINAL` atau `argMax` saat query) atau **`CollapsingMergeTree`** untuk pola upsert/status terbaru.
- **Incremental Materialized Views (`SummingMergeTree` / `AggregatingMergeTree`)**: Hitung agregasi dashboard berat (count distinct via `uniqState`/`uniqMerge`, p95 via `quantileState`) secara real-time saat data masuk sehingga query dashboard selalu < 20ms.

## 3. Standar Output
- Sertakan DDL `CREATE TABLE`, `MATERIALIZED VIEW`, kebijakan `TTL` retensi otomatis, dan query `EXPLAIN indexes = 1` untuk membuktikan granule pruning bekerja.
