---
name: cassandra-scylladb-wide-column
title: Apache Cassandra & ScyllaDB Wide-Column Data Modeling
category: data
weight: 3
summary: Pemodelan data query-first untuk Cassandra/ScyllaDB: partition key, clustering key, menghindari hot partition & tombstone, consistency level, dan compaction.
triggers: cassandra, scylladb, wide column, cql, partition key, tombstone, compaction, quorum cassandra
---

# Apache Cassandra & ScyllaDB Wide-Column Data Modeling

**Apache Cassandra** dan **ScyllaDB** (implementasi C++ thread-per-core yang kompatibel CQL tanpa JVM GC pause) dirancang untuk *write throughput* linear jutaan operasi/detik dengan ketersediaan multi-DC tanpa single point of failure. Namun, memodelkan tabel seperti RDBMS (normalisasi + join) akan menghancurkan performa cluster.

## 1. Aturan Emas Query-First Modeling
- **Satu Tabel per Pola Query**: Rancang tabel berdasarkan pertanyaan yang akan diajukan aplikasi, bukan berdasarkan relasi entitas. Duplikasi data antar-tabel adalah hal normal dan dianjurkan di wide-column store.
- **Partition Key vs Clustering Key**:
  - **Partition Key** menentukan node fisik mana yang menyimpan data (via consistent hashing). Harus memiliki kardinalitas tinggi dan distribusi merata agar tidak muncul **Hot Partition**.
  - **Clustering Key** menentukan urutan penyimpanan fisik di dalam partisi (memungkinkan range query super cepat seperti `ORDER BY event_time DESC LIMIT 50`).
- **Time-Bucketing Wajib untuk Partisi Tumbuh**: Jangan pernah menjadikan `user_id` atau `device_id` saja sebagai partition key untuk data chat/sensor! Partisi akan tumbuh tanpa batas (> 100MB / > 100.000 baris menyebabkan latency spike). Gunakan composite partition key `(device_id, bucket_month)` agar ukuran partisi tetap < 10–50MB.

```sql
CREATE TABLE telemetry.sensor_readings_by_day (
    sensor_id uuid,
    day_bucket date,
    recorded_at timestamp,
    temperature double,
    battery_pct smallint,
    PRIMARY KEY ((sensor_id, day_bucket), recorded_at)
) WITH CLUSTERING ORDER BY (recorded_at DESC)
  AND compaction = {
    'class': 'TimeWindowCompactionStrategy',
    'compaction_window_unit': 'DAYS',
    'compaction_window_size': 1
  }
  AND default_time_to_live = 2592000; -- 30 hari
```

## 2. Tunable Consistency & Quorum Math
- Rumus *Strong Consistency* pada Replication Factor `RF = 3`: **`R + W > RF`**. Gunakan **`LOCAL_QUORUM`** untuk tulis dan **`LOCAL_QUORUM`** untuk baca di deployment multi-DC agar tetap konsisten kuat tanpa penalti latensi lintas-region.
- Hindari **`ALLOW FILTERING`** di produksi — ia memicu full cluster scan yang dapat menjatuhkan node!
- Hindari **Lightweight Transactions (`IF NOT EXISTS` / Paxos / Raft)** di hot path bertrafik tinggi karena membutuhkan 4 round-trip jaringan.

## 3. Tombstones & Compaction Strategy
- **Bahaya Tombstone**: `DELETE` atau menyisipkan nilai `NULL` secara eksplisit di CQL tidak langsung menghapus data di disk, melainkan menulis marker *tombstone*. Jika sebuah query membaca > 100.000 tombstone (mis. pola queue/FIFO di Cassandra — **anti-pattern!**), query akan timeout atau memicu OOM.
- **Pilih Compaction Tepat**:
  - `TWCS (TimeWindowCompactionStrategy)`: Wajib untuk data time-series/TTL seragam (seluruh SSTable lama langsung di-drop tanpa I/O compaction!).
  - `LCS (LeveledCompactionStrategy)`: Untuk workload read-heavy / update-heavy.
  - `ICS (IncrementalCompactionStrategy)` di ScyllaDB Enterprise: Mengurangi kebutuhan ruang disk kosong saat compaction dari 50% menjadi ~10%.

## 4. Operasional & Diagnostik
- Jalankan **Repair** berkala (`nodetool repair -pr` atau **Scylla Manager**) sebelum `gc_grace_seconds` (default 10 hari) agar data yang sudah dihapus tidak bangkit kembali (*zombie data*).
- Pantau `nodetool tablestats` / `nodetool proxyhistograms` untuk ukuran partisi maksimum dan rasio tombstone per read.

## 5. Standar Output
- Sajikan definisi CQL lengkap dengan composite `PRIMARY KEY`, `CLUSTERING ORDER`, strategi compaction & TTL, pilihan Consistency Level, serta verifikasi bahwa semua pola query berjalan tanpa `ALLOW FILTERING`.
