---
name: message-brokers-kafka-rabbitmq
title: Event Streaming & Message Brokers (Kafka & RabbitMQ)
category: code
weight: 3
summary: Arsitektur asinkron andal dengan Kafka dan RabbitMQ: partisi, consumer group, Transactional Outbox, DLQ, dan semantik pengiriman.
triggers: kafka, rabbitmq, message broker, dead letter queue, dlq, transactional outbox, event streaming, consumer group
---

# Event Streaming & Message Brokers (Kafka & RabbitMQ)

Memilih broker yang tepat dan menangani kegagalan pengiriman parsial adalah kunci agar arsitektur event-driven tidak kehilangan data atau memproses pembayaran dua kali.

## 1. Memilih Kafka vs RabbitMQ
- **Apache Kafka / Redpanda**: Log append-only terurut per partisi dengan retensi & replay. Ideal untuk high-throughput event streaming, audit log, CDC, multi-consumer independen, dan analitik realtime.
- **RabbitMQ / NATS JetStream**: Smart broker dengan routing fleksibel (topic/direct/headers exchange), per-message ACK, dan priority/delayed queue. Ideal untuk task queue, RPC asinkron, dan pola routing kompleks.

## 2. Konsistensi Produksi: Transactional Outbox
- **Anti-Pattern Dual-Write**: Menulis ke database lalu memanggil `kafka.produce()` di kode aplikasi pasti suatu saat gagal di tengah (DB commit sukses tapi broker timeout → event hilang).
- **Solusi**: Tulis payload event ke tabel `outbox_events` dalam **transaksi DB yang sama** dengan perubahan bisnis. Relay worker (polling `FOR UPDATE SKIP LOCKED` atau Debezium CDC) mempublikasikan event ke broker lalu menandainya terkirim.

## 3. Consumer Reliability, Ordering & Poison Pills
- **At-Least-Once + Idempotent Consumer**: Asumsikan setiap pesan bisa terkirim lebih dari sekali. Simpan `event_id` yang sudah diproses atau rancang handler agar idempotent secara alami.
- **Ordering**: Di Kafka, urutan hanya dijamin di dalam **satu partisi**—gunakan entity key (`order_id`, `user_id`) sebagai partition key. Jumlah consumer aktif dalam satu group maksimal sama dengan jumlah partisi.
- **Retry & Dead Letter Queue (DLQ)**: Pisahkan error transient (retry dengan delay topic / backoff) vs poison pill (JSON rusak / bug bisnis → kirim langsung ke DLQ dengan metadata stack trace agar tidak memblokir seluruh partisi).

## 4. Standar Output
- Tentukan topologi topic/exchange, partition key, strategi retry/DLQ, serta skema kontrak event (dengan `event_id`, `event_type`, `schema_version`, `occurred_at`, `trace_id`).
