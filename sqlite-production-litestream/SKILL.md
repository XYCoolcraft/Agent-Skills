---
name: sqlite-production-litestream
title: Production SQLite, WAL Tuning & Litestream Replication
category: data
weight: 3
summary: Menjalankan SQLite secara tangguh di produksi: WAL mode, PRAGMA tuning, pencegahan SQLITE_BUSY, FTS5 full-text search, dan replikasi Litestream/Turso.
triggers: sqlite production, wal mode, sqlite_busy, litestream, turso libsql, fts5 sqlite, pragma sqlite
---

# Production SQLite, WAL Tuning & Litestream Replication

SQLite dengan konfigurasi default mudah terkena `SQLITE_BUSY` di produksi. Dengan tuning PRAGMA yang tepat dan arsitektur single-writer, SQLite mampu melayani ribuan read/detik dan ratusan write/detik dengan latensi sub-milidetik tanpa biaya server DB terpisah.

## 1. PRAGMA Wajib Saat Membuka Koneksi Produksi
Jalankan segera setelah membuka koneksi DB:
```sql
PRAGMA journal_mode = WAL;          -- baca & tulis konkuren tanpa saling blokir
PRAGMA synchronous = NORMAL;        -- aman di WAL, 5-10x lebih cepat dari FULL
PRAGMA busy_timeout = 5000;         -- tunggu 5 detik sebelum melempar SQLITE_BUSY
PRAGMA foreign_keys = ON;           -- default SQLite adalah OFF!
PRAGMA cache_size = -64000;         -- ~64 MB page cache di RAM
PRAGMA temp_store = MEMORY;
PRAGMA mmap_size = 268435456;       -- 256 MB memory-mapped I/O
```
- Selalu jalankan `PRAGMA optimize;` berkala (atau saat shutdown) dan pastikan ada **strict typing** (`STRICT` tables di SQLite 3.37+).

## 2. Menghindari `SQLITE_BUSY` pada Konkurensi Write
- Gunakan **`BEGIN IMMEDIATE`** (bukan `BEGIN DEFERRED`) untuk transaksi yang akan menulis! Transaksi deferred yang mulai membaca lalu naik ke menulis gagal instan dengan `SQLITE_BUSY` tanpa menghormati `busy_timeout`.
- Jaga transaksi tulis super singkat (< 10ms) dan batasi hanya 1 proses/node writer (atau serialisasi antrean tulis). Jangan letakkan file SQLite di **NFS/network filesystem** (file locking tidak andal → risiko korup!).

## 3. FTS5 & Replikasi Backup Berkelanjutan
- Manfaatkan **FTS5** (`unicode61`) + BM25 untuk pencarian full-text instan terintegrasi.
- Untuk ketahanan data (Disaster Recovery), pasang **Litestream** yang mengalirkan halaman WAL SQLite terus-menerus ke S3/Cloudflare R2 (RPO hitungan detik), atau gunakan **libSQL / Turso** bila butuh replika baca tersebar di edge.

## 4. Standar Output
- Sertakan modul koneksi SQLite produksi (Node `better-sqlite3` / Go / Python), skema `STRICT` + FTS5, dan konfigurasi `litestream.yml` + perintah restore.
