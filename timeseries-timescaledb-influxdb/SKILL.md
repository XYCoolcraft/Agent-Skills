---
name: timeseries-timescaledb-influxdb
title: TimescaleDB & InfluxDB Time-Series Database Engineering
category: data
weight: 3
summary: Arsitektur time-series produksi dengan TimescaleDB (hypertables, compression, continuous aggregates) dan InfluxDB v3/v2 (line protocol, tag cardinality, retention).
triggers: timescaledb, influxdb, hypertable, continuous aggregate, time series database, time_bucket, flux influx, line protocol
---

# TimescaleDB & InfluxDB Time-Series Database Engineering

Data metrik server, sensor IoT, harga tick finansial, dan telemetri aplikasi menghasilkan jutaan titik data append-only per menit. Memakai tabel PostgreSQL biasa tanpa partisi waktu akan membengkakkan indeks B-Tree hingga insert melambat 50x.

## 1. Memilih TimescaleDB vs InfluxDB
- **TimescaleDB (Ekstensi PostgreSQL)**: Pilihan terbaik jika Anda membutuhkan **SQL penuh**, **JOIN dengan tabel relasional** (mis. join sensor telemetry dengan metadata perangkat/pelanggan), ACID, PostGIS, dan ekosistem driver PostgreSQL yang sudah ada.
- **InfluxDB (v3 berbasis Apache Arrow/Parquet/DataFusion atau v2 TSM)**: Pilihan kuat untuk ingest metrik infrastruktur/IoT murni berkecepatan sangat tinggi dengan protokol ringan (**Line Protocol**) dan penyimpanan kolumnar objek S3/GCS hemat biaya di v3.

## 2. TimescaleDB Produksi: Hypertables, Compression & Continuous Aggregates
- **Chunk Interval**: Atur `chunk_time_interval` (mis. `1 day` atau `1 week`) agar 1 chunk aktif beserta indeksnya muat di **~25% total RAM** sehingga seluruh insert berjalan di memori tanpa disk thrashing.
- **Columnar Compression (Hemat 90–95% Disk!)**: Aktifkan kompresi otomatis untuk chunk lebih tua dari 7 hari dengan `compress_segmentby` (kolom filter utama seperti `device_id`) dan `compress_orderby` (`ts DESC`).
- **Continuous Aggregates**: Pengganti materialized view standar — otomatis di-refresh secara inkremental hanya pada rentang waktu yang berubah, ideal untuk dashboard 1-menit / 1-jam / 1-hari.

```sql
CREATE TABLE sensor_metrics (
  ts TIMESTAMPTZ NOT NULL,
  device_id INT NOT NULL,
  temp_c DOUBLE PRECISION,
  voltage DOUBLE PRECISION
);
SELECT create_hypertable('sensor_metrics', by_range('ts', INTERVAL '1 day'));
CREATE INDEX idx_sensor_dev_ts ON sensor_metrics (device_id, ts DESC);

-- Kompresi kolumnar otomatis setelah 7 hari + retensi hapus setelah 180 hari
ALTER TABLE sensor_metrics SET (
  timescaledb.compress,
  timescaledb.compress_segmentby = 'device_id',
  timescaledb.compress_orderby = 'ts DESC'
);
SELECT add_compression_policy('sensor_metrics', INTERVAL '7 days');
SELECT add_retention_policy('sensor_metrics', INTERVAL '180 days');

-- Rollup 5-menit otomatis
CREATE MATERIALIZED VIEW sensor_5m WITH (timescaledb.continuous) AS
SELECT time_bucket('5 minutes', ts) AS bucket, device_id,
       avg(temp_c) AS avg_temp, max(temp_c) AS max_temp
FROM sensor_metrics GROUP BY 1, 2;
```

## 3. InfluxDB Produksi: Schema & Cardinality Discipline
- **Tag vs Field**: **Tags** diindeks (untuk `WHERE` / `GROUP BY` berkardinalitas rendah-sedang seperti `region`, `host`, `sensor_type`); **Fields** tidak diindeks (untuk nilai pengukuran kontinu seperti `cpu_pct`, `temp`). Menaruh `request_id` atau `timestamp_ms` sebagai Tag di InfluxDB v2 akan menyebabkan *series cardinality explosion* dan OOM!
- **Batch Write**: Jangan kirim 1 titik per HTTP POST! Buffer dan kirim batch **5.000–10.000 baris** Line Protocol terkompresi `gzip` setiap 1–5 detik.

## 4. Failure Modes & Mitigasi
- **Backfill Data Lama ke Chunk Terkompresi (TimescaleDB)**: Di versi lama gagal, di versi modern memicu dekompresi-rekompresi mahal. Kelompokkan backfill dan jalankan di luar jam sibuk.
- **Retention via `DELETE` Bukan `drop_chunks`**: Jangan pernah jalankan `DELETE FROM sensor_metrics WHERE ts < ...`! Selalu pakai `add_retention_policy` / `drop_chunks` yang menghapus file chunk instan tanpa bloat/vacuum.

## 5. Standar Output
- Sajikan DDL Hypertable lengkap (`chunk_time_interval`, indeks `(entity_id, ts DESC)`, kebijakan kompresi & retensi, Continuous Aggregate) atau skema Tag/Field InfluxDB beserta strategi batch ingestion.
