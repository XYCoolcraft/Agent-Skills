---
name: apache-iceberg-hudi-lakehouse
title: Apache Iceberg & Hudi Open Table Format Lakehouse
category: data
weight: 3
summary: Arsitektur Data Lakehouse modern dengan Apache Iceberg/Hudi/Delta: hidden partitioning, snapshot time-travel, Copy-on-Write vs Merge-on-Read, compaction, dan catalog governance.
triggers: apache iceberg, apache hudi, lakehouse, hidden partitioning, merge on read, copy on write, table compaction, iceberg catalog
---

# Apache Iceberg & Hudi Open Table Format Lakehouse

Menyimpan file Parquet mentah di S3/GCS (*Hive-style data lake*) cepat berubah menjadi *data swamp*: tidak ada transaksi ACID, *UPDATE/DELETE* lambat dan rawan korup, *schema evolution* memecah query, dan jutaan file kecil membunuh performa Spark/Trino/DuckDB. **Open Table Formats** (terutama **Apache Iceberg** dan **Apache Hudi**) membawa kapabilitas warehouse ACID langsung di atas object storage murah.

## 1. Arsitektur Metadata Iceberg & Keunggulan Kunci
Iceberg melacak tabel melalui hierarki 3 lapis yang imutabel: **Catalog Pointer → Metadata JSON → Manifest List (Snapshot) → Manifest Files (statistika min/max per kolom tiap file Parquet) → Data Files**.
- **ACID & Time-Travel**: setiap commit membuat snapshot baru secara atomik (*optimistic concurrency*). Query `FOR SYSTEM_TIME AS OF` atau rollback instan ke snapshot sebelumnya bebas biaya salin data.
- **Hidden Partitioning & Partition Evolution**: pengguna query `WHERE event_ts >= '2026-12-01'` tanpa perlu tahu partisi fisiknya (`days(event_ts)` atau `bucket(16, user_id)`). Partisi dapat diubah dari harian menjadi per jam **tanpa menulis ulang data lama**!
- **Schema Evolution Aman**: setiap kolom punya **field ID unik**, sehingga `RENAME`, `DROP`, `ADD`, atau mengubah urutan kolom tidak pernah mencampur data lama dengan baru.

## 2. Copy-on-Write (CoW) vs Merge-on-Read (MoR)
Pemilihan mode tabel menentukan performa baca vs tulis pada beban CDC/UPSERT:
- **Copy-on-Write (CoW)**: setiap `UPDATE/DELETE` menulis ulang seluruh file Parquet yang terdampak. **Baca super cepat**, tulis lebih lambat → ideal untuk *append-mostly*, batch harian, dan tabel analitik berat baca (*read-heavy*).
- **Merge-on-Read (MoR)**: tulis cepat dengan menambahkan *delete files* (Iceberg: *positional/equality deletes*) atau *delta log* (Hudi); engine menggabungkan saat baca. Ideal untuk **streaming CDC (Debezium/Flink) berfrekuensi tinggi** — WAJIB disertai jadwal **Compaction** rutin agar *read amplification* tidak meroket!
- **Kapan Hudi vs Iceberg?** Pilih **Iceberg** sebagai default ekosistem multi-engine terluas (Snowflake, BigQuery, Spark, Trino, Flink, DuckDB, Polaris/Nessie/Unity Catalog). Pilih **Hudi** bila kebutuhan utama adalah *high-throughput record-level upsert* dengan indeks Bloom/Record-Level bawaan.

## 3. Perawatan Tabel Wajib (Table Maintenance)
Tanpa perawatan terjadwal, performa lakehouse pasti merosot dalam hitungan minggu:
```sql
-- 1. Compaction (bin-pack file kecil menjadi 128-512 MB + sort/Z-order untuk data skipping!)
CALL catalog.system.rewrite_data_files(
  table => 'db.events', strategy => 'sort', sort_order => 'zorder(tenant_id, event_type)',
  options => map('target-file-size-bytes', '268435456')
);
-- 2. Hapus snapshot kedaluwarsa (mis. simpan riwayat 7 hari terakhir)
CALL catalog.system.expire_snapshots(table => 'db.events', older_than => TIMESTAMP '2026-12-08 00:00:00');
-- 3. Bersihkan file yatim (orphan files) dari job gagal (HANYA file > 3 hari agar aman!)
CALL catalog.system.remove_orphan_files(table => 'db.events', older_than => TIMESTAMP '2026-12-12 00:00:00');
```

## 4. Failure Modes Kritis
1. **Small Files Problem**: job Flink/Spark streaming commit tiap 1 menit menghasilkan 1.440 file kecil/hari per partisi → metadata membengkak dan S3 LIST/GET biaya & latensi meledak. Jadwalkan `rewrite_data_files` + `rewrite_manifests`.
2. **Menghapus Orphan Files Terlalu Agresif**: menjalankan `remove_orphan_files` dengan ambang `< 24 jam` dapat menghapus file yang sedang ditulis oleh job aktif dan **merusak tabel permanen**!
3. **Catalog Lock-In / Misconfiguration**: gunakan REST Catalog (Polaris / Tabular / AWS Glue / Nessie) — JANGAN gunakan Hadoop file-based catalog di S3 untuk produksi multi-writer karena tidak menjamin *atomic rename*.

## 5. Standar Output
Berikan desain tabel DDL Iceberg/Hudi (partisi, sort order/Z-order, CoW vs MoR), arsitektur catalog & multi-engine access (Spark/Flink/Trino/DuckDB), skrip maintenance terjadwal (compaction, snapshot expiry, orphan cleanup), dan strategi branching WAP.
