---
name: api-resilience-rate-limiting
title: API Resilience, Rate Limiting & Fault Tolerance
category: code
weight: 3
summary: Desain ketahanan API produksi: circuit breaker, retry with exponential backoff + jitter, rate limiting, bulkhead, dan graceful degradation.
triggers: rate limit, circuit breaker, exponential backoff, retry policy, resilience, throttling, token bucket, sliding window, graceful degradation
---

# API Resilience, Rate Limiting & Fault Tolerance

Setiap panggilan jaringan pasti akan gagal, melambat, atau timeout pada waktunya. Sistem yang tangguh mengisolasi kegagalan agar satu dependency lambat tidak menjatuhkan seluruh platform.

## 1. Timeout & Retry yang Aman
- **Timeout Berlapis**: Tetapkan connect timeout ketat (mis. 2–3s) dan total request timeout yang lebih pendek dari sisa deadline caller (deadline propagation). Jangan pernah memakai client HTTP tanpa timeout.
- **Retry Budget & Jitter**:
  - Hanya retry untuk error transient (`429`, `502`, `503`, `504`, network reset) dan **hanya** untuk operasi idempotent (atau yang membawa `Idempotency-Key`). Jangan retry `400`, `401`, `403`, `404`, `422`.
  - Gunakan **Full Jitter Exponential Backoff**: `sleep = random(0, min(cap, base * 2^attempt))`.
  - Hormati header `Retry-After` dari upstream. Batasi maksimal 2–3 percobaan agar tidak memicu *retry storm* yang melipatgandakan beban server yang sedang sekarat.

## 2. Circuit Breaker & Bulkhead
- **Circuit Breaker (Closed → Open → Half-Open)**: Pantau rasio error dan slow-call rate pada jendela geser. Saat ambang terlampaui, fail-fast langsung tanpa membebani upstream; izinkan probe terbatas di state Half-Open.
- **Bulkhead Isolation**: Pisahkan connection pool, thread pool, dan worker queue antara endpoint kritis (checkout/auth) dan integrasi pihak ketiga yang lambat (email, webhook, analitik).

## 3. Algoritma Rate Limiting
Pilih algoritma sesuai kebutuhan:
- **Token Bucket**: Mengizinkan burst singkat yang terkontrol; cocok untuk API publik & user-facing.
- **Leaky Bucket / GCRA**: Menjaga laju keluar tetap halus (smoothing); cocok untuk melindungi downstream rapuh.
- **Sliding Window Counter (Redis Lua/INCR)**: Akurat, hemat memori, mencegah lonjakan 2x di batas jendela tetap (*boundary burst*).
- Selalu kirim header standar: `RateLimit-Limit`, `RateLimit-Remaining`, `RateLimit-Reset`, dan `Retry-After` pada respons `429 Too Many Requests`.

## 4. Standar Output
- Sertakan konfigurasi numerik konkret (timeout, max retries, window size, threshold) serta alasan pemilihannya.
- Jika menulis rate limiter Redis, pastikan eksekusinya atomik (Lua script atau pipeline transaksi) agar tidak bocor saat konkurensi tinggi.
