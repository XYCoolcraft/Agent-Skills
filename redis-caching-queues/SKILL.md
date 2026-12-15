---
name: redis-caching-queues
title: Redis Caching, Rate Limiting & Job Queues
category: code
weight: 2
summary: Pola cache-aside, TTL & stampede protection, sliding-window rate limit, BullMQ background jobs.
triggers: redis, caching, cache-aside, bullmq, job queue, background job, worker queue, rate limiter, distributed lock, memcached
---
# Redis: Caching Cerdas, Rate Limiting & Antrean Pekerjaan (Job Queues)

Gunakan Redis secara tepat untuk mempercepat aplikasi, melindungi endpoint dari lonjakan trafik, dan memindahkan pekerjaan berat ke worker latar belakang.

## 1. Pola Caching yang Aman & Efektif
- **Cache-Aside**: baca cache → bila *miss*, baca DB → simpan ke Redis dengan **TTL eksplisit + jitter acak (±10%)** agar ribuan key tidak kedaluwarsa di detik yang sama (*cache stampede*).
- **Penamaan key terstruktur**: `app:v1:user:42:profile` (sertakan versi skema agar invalidasi saat deploy mudah).
- **Invalidasi sadar**: hapus/perbarui key cache saat mutasi terjadi; untuk data yang sangat jarang berubah atau toleran terlambat beberapa detik, andalkan TTL pendek.
- Atur kebijakan memori (`maxmemory` + `allkeys-lru` khusus instance cache; **JANGAN** pakai eviction policy LRU pada instance Redis yang menyimpan antrean BullMQ/sesi—pisahkan instance atau DB!).

## 2. Rate Limiting & Background Job Queues
- **Rate Limiter**: gunakan algoritma *Token Bucket* atau *Sliding Window* atomik (Lua script / `INCR` + `EXPIRE`) agar aman dari race condition.
- **Job Queue (BullMQ / Celery / Asynq)**: pindahkan kirim email, render PDF/video, webhook, dan impor CSV ke worker; setiap job wajib **idempoten**, punya batas `attempts` + `backoff` eksponensial, batas `timeout`, serta pembersihan job lama (`removeOnComplete`, `removeOnFail`).
