---
name: data-engineering-dbt-warehouse
title: Data Engineering, dbt & Modern Data Warehouse
category: data
weight: 3
summary: Pemodelan data warehouse dengan dbt: Medallion/Star Schema, incremental models, pengujian kualitas data, lineage, dan efisiensi biaya query.
triggers: dbt, data warehouse, star schema, bigquery modeling, snowflake modeling, medallion architecture, slowly changing dimension
---

# Data Engineering, dbt & Modern Data Warehouse

Data warehouse yang tidak terstruktur berubah menjadi kuburan query lambat dan angka dashboard yang saling bertentangan. Terapkan rekayasa perangkat lunak (version control, modularitas, testing) pada transformasi SQL.

## 1. Arsitektur Layer dbt yang Bersih
- **`staging` (`stg_*`)**: 1-to-1 dengan tabel sumber mentah (`source()`). Hanya melakukan renaming konsisten, type casting, normalisasi timezone ke UTC, dan deduplikasi ringan. Materialisasi default: `view`.
- **`intermediate` (`int_*`)**: Logika bisnis reusable, join antar entitas, dan agregasi perantara. Tidak diekspos langsung ke tool BI.
- **`marts` (`fct_*`, `dim_*`)**: Star Schema siap konsumsi BI/ML.
  - *Fact Tables (`fct_orders`, `fct_events`)*: event transaksional ber-grain tunggal yang jelas, append-heavy, terpartisi tanggal.
  - *Dimension Tables (`dim_users`, `dim_products`)*: atribut deskriptif; gunakan **SCD Type 2** (`dbt snapshot`) bila riwayat perubahan atribut penting (mis. tier langganan user saat transaksi terjadi).

## 2. Kualitas Data & Idempotency
- Setiap model wajib memiliki definisi grain eksplisit dan minimal test `unique` + `not_null` pada primary key, `relationships` pada foreign key, dan `accepted_values` pada kolom status.
- Tambahkan **freshness check** pada `sources.yml` agar pipeline gagal/memberi alert jika data upstream terlambat masuk.
- Untuk tabel besar (> puluhan juta baris), gunakan materialisasi **`incremental`** dengan strategi `merge` atau `insert_overwrite` berdasarkan partisi tanggal + lookback window (mis. 3 hari terakhir untuk menangani late-arriving data).

## 3. Optimasi Biaya Warehouse (BigQuery / Snowflake / Redshift)
- Wajib terapkan **Partitioning** (kolom tanggal event) dan **Clustering / Sort Key** (kolom filter utama seperti `tenant_id`, `country`, `status`).
- Larang `SELECT *` pada tabel kolomnar; pilih hanya kolom yang diperlukan agar bytes scanned turun drastis.

## 4. Standar Output
- Sertakan struktur folder dbt, SQL model `stg_` → `fct_` lengkap dengan `{{ ref() }}` dan konfigurasi incremental, serta file `schema.yml` pengujiannya.
