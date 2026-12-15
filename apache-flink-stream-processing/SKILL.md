---
name: apache-flink-stream-processing
title: Apache Flink Real-Time Stream Processing & Stateful Analytics
category: data
weight: 3
summary: Pemrosesan aliran data berlatensi milidetik & tepat-sekali dengan Apache Flink: Event Time & Watermarks, stateful windowing, RocksDB checkpoints, CEP, dan penanganan backpressure.
triggers: apache flink, stream processing, watermark flink, stateful streaming, flink sql, rocksdb state, exactly once streaming, cep flink
---

# Apache Flink Real-Time Stream Processing & Stateful Analytics

Ketika sistem harus menghitung fitur *fraud velocity* dalam <50 ms, menggabungkan dua aliran event (*stream-stream join*), atau mendeteksi anomali sensor IoT secara terus-menerus, *micro-batching* biasa tidak cukup. **Apache Flink** adalah engine *true event-at-a-time* dengan jaminan *exactly-once state consistency* — asalkan **Event Time, Watermark, dan State TTL** dirancang benar.

## 1. Event Time, Watermarks & Late Data (Konsep Paling Krusial)
Di dunia nyata (jaringan seluler, Kafka multi-partisi), event tiba **tidak berurutan (*out-of-order*)**:
- Selalu gunakan **Event Time** (timestamp kejadian di sumber), BUKAN *Processing Time*, agar hasil agregasi deterministik dan dapat di-*replay* dari Kafka.
- **Watermark**: penanda progres waktu $W(t)$ yang menyatakan *"sistem berasumsi tidak ada lagi event dengan timestamp $< t$"*. Konfigurasi standar: `WatermarkStrategy.forBoundedOutOfOrderness(Duration.ofSeconds(10))`.
- **Perangkap Idle Partition**: jika 1 dari 16 partisi Kafka tidak menerima trafik selama 1 jam, watermark global macet dan SEMUA jendela (*window*) berhenti mengeluarkan output! **WAJIB** tambahkan `.withIdleness(Duration.ofMinutes(1))`.
- **Menangani Late Data**: event yang datang setelah watermark melewati akhir jendela tidak boleh hilang diam-diam — gunakan `allowedLateness` untuk pembaruan jendela dan arahkan sisanya ke `sideOutputLateData` (audit/koreksi).

## 2. Windowing, Flink SQL & State Management (RocksDB)
- **Tumbling Window**: potongan tetap tak tumpang tindih (mis. agregasi per 1 menit).
- **Hopping / Sliding Window**: tumpang tindih (mis. 5 menit, geser tiap 30 detik).
- **Session Window**: berbasis jeda inaktivitas (*gap*, mis. sesi klik user berakhir setelah 30 menit diam).
- **State Backend & State TTL (Wajib Anti-OOM!)**:
  - Untuk state besar (GB–TB), pakai **EmbeddedRocksDBStateBackend** + *incremental checkpoints* ke S3/GCS.
  - **ATURAN MUTLAK**: setiap `KeyedState` atau *stream-stream join* WAJIB memiliki **State TTL** (`StateTtlConfig` atau `table.exec.state.ttl` di Flink SQL) atau batas waktu eksplisit (`BETWEEN a.ts - INTERVAL '5' MINUTE AND a.ts`). Tanpa TTL, state tumbuh tak terbatas hingga disk/RAM meledak!

## 3. Checkpointing, Savepoints & Exactly-Once End-to-End
- **Chandy-Lamport Asynchronous Barriers**: konfigurasi `checkpointing.interval` (mis. 30–60 detik), `EXACTLY_ONCE`, dan aktifkan **Unaligned Checkpoints** bila terjadi *backpressure* berat agar checkpoint tidak timeout.
- **End-to-End Exactly-Once**: sumber harus *replayable* (Kafka offset) dan sink harus transaksional (Kafka Two-Phase Commit / Iceberg commit) atau **idempotent upsert** (PostgreSQL/ClickHouse/Redis dengan primary key deterministik).
- **Savepoint vs Checkpoint**: selalu ambil **Savepoint** sebelum upgrade kode/skema atau mengubah paralelisme, dan tetapkan `.uid("nama-unik-operator")` eksplisit di SEMUA operator agar state dapat dipetakan ulang pasca-deploy!

## 4. Diagnostik Backpressure & Data Skew
- Cek metrik Flink Web UI (`busyTimeMsPerSecond`, `backPressuredTimeMsPerSecond`, `checkpointAlignmentTime`).
- **Hot Key / Data Skew**: satu `user_id` atau `merchant_id` raksasa membebani 1 subtask 100% sementara 15 subtask lain menganggur. Solusi: **Local-Global / Two-Stage Aggregation** (tambah *salt* acak 0..N pada key untuk pre-agregasi lokal, lalu agregasi ulang di tahap kedua).

## 5. Standar Output
Berikan desain topologi Flink (Source → Watermark → Keyed/Window Operator → Sink), kode Flink SQL atau PyFlink/Java DataStream dengan `.uid()` + `withIdleness` + State TTL, konfigurasi checkpoint/RocksDB, dan strategi penanganan late data & hot-key skew.
