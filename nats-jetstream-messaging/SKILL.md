---
name: nats-jetstream-messaging
title: NATS Core & JetStream High-Throughput Messaging
category: code
weight: 3
summary: Arsitektur messaging ultra-ringan dengan NATS dan JetStream: subject hierarchy, streams/consumers, WorkQueue, Key-Value/Object store, Raft clustering, dan ack policy.
triggers: nats, jetstream, nats.io, nats server, nats kv, workqueue nats, nats subject, nats cluster
---

# NATS Core & JetStream High-Throughput Messaging

**NATS** adalah sistem messaging cloud-native berbahasa Go dengan footprint memori puluhan MB dan latensi mikrodetik. Dengan **JetStream** (engine persistensi bawaan berbasis Raft), NATS mampu melayani event streaming, work queue, request-reply microservices, hingga Key-Value store terdistribusi tanpa kompleksitas JVM/ZooKeeper.

## 1. Desain Subject Hierarchy & Wildcards
Subject adalah kunci routing utama di NATS (dipisah titik `.`). Desain secara hierarkis dan konsisten:
`<domain>.<env>.<entity>.<event>.<tenant_or_id>` (contoh: `orders.prod.invoice.paid.t42`).
- `*` cocok tepat 1 token (`orders.prod.*.paid.*`).
- `>` cocok 1 atau lebih token di akhir (`orders.prod.>`).
- **Kapan Core NATS vs JetStream**: Gunakan **Core NATS** (at-most-once, fire-and-forget, request-reply RPC) untuk telemetri live, presence, atau RPC sinkron. Gunakan **JetStream** (at-least-once / exactly-once via dedup) untuk order, billing, webhook, dan job yang tidak boleh hilang.

## 2. Konfigurasi Stream & Pull Consumer Produksi
- **Selalu Pilih Pull Consumer (Bukan Push Consumer)** untuk workload produksi modern! Pull consumer memberi kendali *backpressure* penuh di sisi worker (worker hanya meminta batch pesan sesuai kapasitasnya) dan mudah di-scale horizontal secara alami.
- **Retention Policy**:
  - `LimitsPolicy`: Event log (mirip Kafka, simpan berdasarkan `MaxAge`/`MaxBytes`, bisa di-replay banyak consumer independen).
  - `WorkQueuePolicy`: Pesan otomatis dihapus begitu di-`Ack` oleh salah satu consumer (cocok untuk job queue).
- **Deduplication & Exactly-Once Publish**: Kirim header `Nats-Msg-Id: <idempotency-key>` dengan `DuplicateWindow` (mis. `2m`–`1h`) agar retry publisher akibat timeout jaringan tidak menghasilkan pesan ganda di Stream.

```bash
# Buat Stream HA (replikasi 3 node Raft) & Durable Pull Consumer via NATS CLI
nats stream add ORDERS   --subjects="orders.prod.>"   --storage=file --replicas=3   --retention=limits --max-age=7d --max-bytes=50GB   --dupe-window=5m --discard=old

nats consumer add ORDERS billing-worker   --pull --deliver=all --ack=explicit   --wait=30s --max-deliver=5   --backoff=linear --backoff-steps=5 --backoff-min=5s --backoff-max=60s
```

## 3. Ack Policy, Nak & Poison Pill Handling
- Gunakan `AckExplicit`: panggil `msg.Ack()` hanya setelah database commit sukses.
- Jika pemrosesan butuh waktu lebih lama dari `AckWait` (mis. 30s), kirim **`msg.InProgress()`** secara berkala agar server tidak mengirim ulang pesan ke worker lain saat masih diproses!
- Jika error permanen (payload korup), panggil **`msg.Term()`** (Terminate) dan teruskan ke subject Dead-Letter (`dlq.orders.*`) agar tidak berputar di retry loop. Pantau event advisory `$JS.EVENT.ADVISORY.CONSUMER.MAX_DELIVERIES.<STREAM>.<CONSUMER>` untuk alerting DLQ.

## 4. Clustering, Leaf Nodes & Security
- Jalankan cluster **3 atau 5 node** (ganjil untuk Raft quorum) dengan `storage: file` di SSD/NVMe lokal. Untuk edge/IoT atau multi-region, gunakan **Leaf Nodes** atau **Supercluster (Gateways)**.
- Isolasi multi-tenant memakai **NATS Accounts + Decentralized NKey/JWT Auth** (`nsc`) + TLS wajib.

## 5. Standar Output
- Sajikan struktur subject hierarchy, perintah `nats stream/consumer add` atau konfigurasi `nats-server.conf` Raft 3-node, kode publisher (`Nats-Msg-Id`) + pull consumer (`Ack`/`Nak`/`InProgress`/`Term`), dan penanganan DLQ.
