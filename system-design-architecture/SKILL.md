---
name: system-design-architecture
title: System Design & Distributed Architecture
category: code
weight: 4
summary: Perancangan arsitektur sistem terdistribusi skala besar: estimasi kapasitas, partisi data, caching, replikasi, konsistensi, dan high availability.
triggers: system design, arsitektur sistem, distributed system, high availability, sharding, load balancer, back-of-the-envelope, skalabilitas
---

# System Design & Distributed Architecture

Ketika merancang sistem skala produksi atau menjawab tantangan arsitektur terdistribusi, hindari jawaban generik ("pakai Kafka dan Redis"). Setiap komponen wajib punya alasan kuantitatif, batas kegagalan, dan trade-off eksplisit.

## 1. Kerangka Desain Terstruktur
1. **Klarifikasi Scope & SLA**: Bedakan kebutuhan fungsional inti vs non-fungsional (target latency p95/p99, availability 99.9% vs 99.99%, konsistensi kuat vs eventual, rasio read:write, retensi data).
2. **Back-of-the-Envelope Estimation**: Hitung QPS rata-rata & peak (biasanya 3–5x rata-rata), bandwidth ingress/egress (MB/s), ukuran storage 1–5 tahun termasuk indeks & faktor replikasi 3x, serta kebutuhan RAM cache (aturan 80/20).
3. **High-Level Data Flow**: Pisahkan write path dan read path sejak awal jika rasio read/write timpang (CQRS ringan).
4. **Deep Dive Bottleneck**: Identifikasi minimal 3 titik kritis (hot partition, thundering herd, cascading failure, fan-out write) dan jelaskan mitigasinya.

## 2. Prinsip Desain Data & Partisi
- **Sharding / Partitioning**: Pilih partition key berkardinalitas tinggi yang tidak memicu hot shard (hindari tanggal murni atau tenant raksasa tanpa salting/composite key). Jelaskan strategi rebalancing (consistent hashing dengan virtual nodes).
- **Consistency & Consensus**: Terapkan CAP/PACELC secara realistis. Gunakan strong consistency (Raft/Paxos/serializable transaction) hanya untuk ledger, stok, atau otorisasi; gunakan eventual consistency untuk feed, analitik, dan counter.
- **Idempotency di Write Path**: Semua mutasi lintas jaringan wajib membawa `Idempotency-Key` dengan deduplication store ber-TTL agar retry client atau network timeout tidak menggandakan transaksi.

## 3. Caching, Antrean & Proteksi Trafik
- **Strategi Cache**: Tentukan pola (Cache-Aside, Write-Through, Write-Behind) beserta mitigasi:
  - *Cache Penetration*: Bloom filter atau negative caching (TTL pendek untuk key kosong).
  - *Cache Breakdown (Hot Key)*: Singleflight / distributed lock per key atau logical expiration.
  - *Cache Avalanche*: Random jitter pada TTL agar ribuan key tidak kedaluwarsa bersamaan.
- **Backpressure & Load Shedding**: Terapkan bounded queue, rate limiter di edge, priority queue untuk trafik kritis, dan graceful degradation (fallback ke stale cache atau matikan fitur non-esensial saat overload).

## 4. Standar Output
- Sajikan diagram arsitektur teks/Mermaid yang rapi (Client → Edge/CDN → API Gateway → Service → Queue/Cache/DB).
- Sertakan tabel trade-off untuk setiap keputusan besar (mis. SQL vs NoSQL, Push vs Pull fan-out, Sync vs Async).
- Tutup dengan daftar Failure Modes & Mitigation (mis. 1 AZ mati, primary DB failover, spike trafik 10x, lag consumer queue).
