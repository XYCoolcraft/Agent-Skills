---
name: rate-limited-queue-fair-scheduling
title: Rate-Limited Queues & Multi-Tenant Fair Scheduling
category: code
weight: 3
summary: Desain antrean adil dan pembatasan laju terdistribusi: Redis Lua GCRA/Token Bucket, Deficit Round Robin / Weighted Fair Queuing, sharded tenant queues, dan adaptive concurrency.
triggers: fair scheduling, rate limited queue, gcra rate limit, token bucket redis, deficit round robin, weighted fair queuing, noisy neighbor queue, adaptive concurrency
---

# Rate-Limited Queues & Multi-Tenant Fair Scheduling

Dalam antrean FIFO biasa (SQS/RabbitMQ/BullMQ tunggal), jika Tenant A memasukkan **100.000 job** sekaligus, maka **1 job penting** dari Tenant B yang masuk 1 detik kemudian harus menunggu berjam-jam (**Head-of-Line Blocking**). Fair scheduling dan distributed rate limiting memastikan setiap tenant mendapat bagian kapasitas yang adil tanpa menjatuhkan API pihak ketiga.

## 1. Algoritma Rate Limiting Terdistribusi (Redis + Lua Atomik)
Hindari *Fixed Window* sederhana (rentan burst 2x di perbatasan menit!). Gunakan **GCRA (Generic Cell Rate Algorithm / Leaky Bucket)** atau **Token Bucket** dalam satu skrip **Redis Lua** atomik (1 round-trip, bebas race condition):
```lua
-- Atomic Token Bucket di Redis (KEYS[1]=bucket_key, ARGV[1]=capacity, ARGV[2]=refill_per_sec, ARGV[3]=now_ms, ARGV[4]=cost)
local data = redis.call("HMGET", KEYS[1], "tokens", "ts")
local cap, rate, now, cost = tonumber(ARGV[1]), tonumber(ARGV[2]), tonumber(ARGV[3]), tonumber(ARGV[4])
local tokens = tonumber(data[1]) or cap
local last_ts = tonumber(data[2]) or now
tokens = math.min(cap, tokens + ((now - last_ts) / 1000.0) * rate)
if tokens < cost then
  local wait_ms = math.ceil(((cost - tokens) / rate) * 1000)
  return {0, math.floor(tokens), wait_ms}
end
tokens = tokens - cost
redis.call("HMSET", KEYS[1], "tokens", tokens, "ts", now)
redis.call("PEXPIRE", KEYS[1], math.ceil((cap / rate) * 2000))
return {1, math.floor(tokens), 0}
```
- **Menghormati Downstream Rate Limit (mis. OpenAI / WhatsApp / Stripe API)**: Jika worker menerima `429 Too Many Requests` beserta header `Retry-After`, segera simpan `pause_until` di Redis untuk pasangan `(provider, tenant_key)` agar seluruh worker lain berhenti menembak sementara (*cooperative backoff*) alih-alih membakar kuota retry!

## 2. Multi-Tenant Fair Scheduling (Anti Head-of-Line Blocking)
- **Virtual Queue per Tenant + Round-Robin / Weighted Fair Queuing (WFQ)**:
  - Simpan job per tenant di Redis List/Sorted Set (`q:tenant:{id}`), dan daftarkan `tenantId` yang punya backlog ke struktur `active_tenants` (Sorted Set diurutkan berdasarkan *virtual finish time* / total durasi eksekusi terakhir).
  - Worker selalu mengambil tenant dengan *virtual time* terkecil (atau bobot lebih tinggi untuk tier Enterprise via **Deficit Round Robin**), memproses 1 job, lalu memperbarui *virtual time* tenant tersebut. Hasilnya: 1 job Tenant B selesai dalam **detik** meski Tenant A sedang menumpuk 100.000 job!
- **Per-Tenant Concurrency Cap**: Batasi maksimal slot worker aktif per tenant (mis. `max_in_flight = 20%` dari total pool worker) menggunakan Redis Semaphore ber-TTL (lease) sehingga satu tenant tidak pernah memonopoli 100% worker.
- **Shuffle Sharding (Skala Besar)**: Untuk ribuan tenant, petakan setiap tenant secara deterministik ke 2 dari 16 queue fisik; bahkan jika 1 tenant banjir ekstrem, peluang dua tenant lain terdampak bersamaan sangat kecil.

## 3. Adaptive Concurrency & Load Shedding
- Terapkan **AIMD / Vegas Adaptive Concurrency** (seperti Netflix Concurrency Limits): saat latensi downstream meningkat di atas baseline `min_rtt`, turunkan batas concurrency otomatis sebelum antrean meledak; naikkan perlahan saat latensi kembali normal.
- Ketika kedalaman antrean melewati ambang SLO, lakukan **Graceful Load Shedding** (tolak job prioritas rendah dengan `429`/`503` + `Retry-After`) guna melindungi layanan inti.

## 4. Standar Output
- Sajikan skrip Redis Lua atomik (GCRA/Token Bucket), desain struktur data Fair Queue (WFQ/DRR + per-tenant concurrency cap), penanganan `429 Retry-After` lintas worker, serta metrik observabilitas (queue wait time per tenant p95/p99).
