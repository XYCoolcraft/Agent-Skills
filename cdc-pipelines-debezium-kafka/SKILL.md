---
name: cdc-pipelines-debezium-kafka
title: Debezium Change Data Capture (CDC) & Outbox Pipelines
category: data
weight: 3
summary: Streaming perubahan database real-time dengan Debezium + Kafka Connect: logical replication slot, Outbox Event Router, schema evolution (Avro/Schema Registry), dan WAL bloat prevention.
triggers: debezium, cdc pipeline, change data capture, kafka connect, logical replication slot, outbox pattern, wal bloat
---

# Debezium Change Data Capture (CDC) & Outbox Pipelines

**Debezium** membaca transaction log database (PostgreSQL WAL, MySQL Binlog, MongoDB Oplog) secara real-time untuk mengalirkan setiap `INSERT`, `UPDATE`, dan `DELETE` ke Kafka/Redpanda/NATS—menghilangkan pola *dual-write* yang rapuh dan polling database yang membebani produksi.

## 1. Persiapan Database & Pencegahan WAL Bloat (Kritis!)
Pada PostgreSQL, Debezium menggunakan **Logical Replication Slot** (`wal_level = logical`, plugin `pgoutput`).
- **Bahaya #1 — Replication Slot WAL Bloat**: Jika konektor Debezium berhenti selama beberapa hari, PostgreSQL menahan seluruh file WAL untuk slot tersebut hingga disk penuh dan **database produksi crash**!
  - **Mitigasi Wajib**: Set `max_slot_wal_keep_size` di `postgresql.conf` (mis. `20GB`), aktifkan **`heartbeat.interval.ms: 10000`** + **`heartbeat.action.query`** (menulis ke tabel heartbeat kecil agar LSN slot terus maju meski tabel yang dipantau sepi trafik!), dan pasang alert Prometheus pada `pg_replication_slot_lag_bytes`.
- **REPLICA IDENTITY**: Default (`DEFAULT`) hanya mengirim Primary Key pada event `DELETE`/`UPDATE`. Set `ALTER TABLE orders REPLICA IDENTITY FULL;` hanya jika consumer benar-benar membutuhkan nilai `before` seluruh kolom.

## 2. Transactional Outbox Pattern dengan Debezium SMT
Menangkap tabel domain mentah mengikat consumer eksternal pada skema internal database Anda (*tight coupling*). Solusi enterprise: tulis event bisnis ke tabel `outbox_events` dalam transaksi ACID yang sama dengan tabel bisnis, lalu gunakan **Debezium Outbox Event Router SMT**:
```json
{
  "name": "orders-outbox-connector",
  "config": {
    "connector.class": "io.debezium.connector.postgresql.PostgresConnector",
    "plugin.name": "pgoutput",
    "slot.name": "debezium_orders_outbox",
    "publication.autocreate.mode": "filtered",
    "table.include.list": "public.outbox_events",
    "transforms": "outbox",
    "transforms.outbox.type": "io.debezium.transforms.outbox.EventRouter",
    "transforms.outbox.table.field.event.key": "aggregate_id",
    "transforms.outbox.route.by.field": "aggregate_type",
    "transforms.outbox.route.topic.replacement": "domain.events.${routedByValue}",
    "heartbeat.interval.ms": "10000"
  }
}
```
- Hapus baris lama di tabel `outbox_events` memakai partisi harian atau langsung `DELETE` setelah insert (Debezium tetap menangkap event `INSERT` dari WAL meskipun langsung di-`DELETE` dalam transaksi yang sama!).

## 3. Initial Snapshot, Schema Registry & Delivery Semantics
- **Incremental Snapshot (Signal Table)**: Untuk tabel ratusan GB, hindari blocking initial snapshot lama; gunakan *Incremental Snapshot* via tabel sinyal Debezium agar snapshot berjalan per-chunk tanpa mengunci tulis dan bisa di-resume.
- **Schema Evolution**: Pasang **Confluent Schema Registry (Avro/Protobuf)** dengan kompatibilitas `BACKWARD` agar penambahan kolom opsional tidak memecah consumer downstream.
- **At-Least-Once Delivery**: Debezium menjamin *at-least-once* — setiap consumer WAJIB idempoten berdasarkan `event_id` atau pasangan `(lsn/txId, op)`.

## 4. Failure Modes & Mitigasi
- **DDL Breakage pada MySQL / Postgres**: Mengubah tipe kolom atau rename tabel di source memutus parser sink. Uji migrasi di staging CDC dengan Schema Registry check.
- **Tombstone Events (`value: null`)**: Setelah setiap `DELETE`, Debezium mengirim event tombstone agar *Kafka Log Compaction* menghapus key tersebut; pastikan consumer tidak crash saat menerima `record.value == null`.

## 5. Standar Output
- Sajikan konfigurasi JSON Kafka Connect Debezium lengkap (termasuk `pgoutput`, `heartbeat`, dan Outbox SMT jika relevan), DDL database prerequisite (`wal_level`, `max_slot_wal_keep_size`, publication), serta query monitoring lag replikasi.
