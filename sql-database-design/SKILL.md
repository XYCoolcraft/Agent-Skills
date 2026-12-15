---
name: sql-database-design
title: Desain basis data & SQL
category: code
weight: 2
summary: Normalisasi, kunci, indeks, migrasi, kueri aman dan cepat, SQLite/PostgreSQL/MySQL.
triggers: database, basis data, sql, sqlite, postgres, postgresql, mysql, query sql, skema database, schema, normalisasi, migrasi database, join, indeks database, erd
---
# Desain Basis Data Relasional & Optimasi Kueri SQL

Rancang skema database (PostgreSQL, SQLite, MySQL) yang menjaga integritas data secara struktural, cepat saat data membesar, dan aman untuk evolusi jangka panjang.

## 1. Pemodelan & Integritas Skema
- Normalisasi hingga **3NF** sebagai baseline (hapus data berulang yang rawan inkonsistensi); lakukan denormalisasi terukur HANYA bila terbukti dibutuhkan performa.
- **Konvensi tipe & kunci**:
  - Nama tabel jamak `snake_case`, primary key eksplisit (`BIGINT GENERATED ALWAYS AS IDENTITY` atau UUIDv7 yang terurut waktu; di SQLite `INTEGER PRIMARY KEY` atau `TEXT` UUID).
  - Uang/nominal WAJIB pakai `NUMERIC(18,2)` atau integer satuan terkecil (`amount_cents` / `rupiah` `BIGINT`) — JANGAN pernah pakai `FLOAT`/`DOUBLE`.
  - Waktu simpan dalam UTC (`TIMESTAMPTZ` di Postgres, ISO-8601 UTC atau Unix epoch integer di SQLite) + `created_at` & `updated_at`.
- **Constraint di level DB**: selalu pasang `NOT NULL`, `UNIQUE`, `CHECK` (mis. `price >= 0`, `status IN (...)`), dan `FOREIGN KEY` dengan aksi eksplisit (`ON DELETE RESTRICT` untuk data transaksi, `CASCADE` hanya untuk anak yang benar-benar bergantung).

## 2. Strategi Indeks & Performa Kueri
- Buat indeks pada setiap **foreign key**, kolom filter `WHERE` berselektivitas tinggi, dan kolom `ORDER BY`.
- **Composite index** ikuti aturan *Equality → Sort → Range*: kolom `=` di depan, lalu kolom `ORDER BY` / range (`BETWEEN`, `>`).
- Hindari anti-pola pembunuh indeks: `WHERE LOWER(email) = ...` (pakai expression index atau citext), `LIKE '%kata%'` tanpa trigram/FTS, `SELECT *` pada tabel lebar, dan kueri N+1 di loop aplikasi.
- Gunakan **keyset pagination** (`WHERE (created_at, id) < (?, ?) ORDER BY created_at DESC, id DESC LIMIT 20`) ketimbang `OFFSET 50000`.
- Selalu jalankan `EXPLAIN ANALYZE` (Postgres) / `EXPLAIN QUERY PLAN` (SQLite) untuk memverifikasi indeks benar-benar dipakai.

## 3. Transaksi & Migrasi Aman
- Bungkus mutasi multi-tabel (mis. buat order + potong stok) dalam satu transaksi atomik; cegah *race condition* stok dengan `UPDATE products SET stock = stock - ? WHERE id = ? AND stock >= ?`.
- Tulis migrasi skema bernomor berurutan yang idempoten dan aman *zero-downtime* (tambah kolom nullable dulu → backfill → baru tambah `NOT NULL`).
