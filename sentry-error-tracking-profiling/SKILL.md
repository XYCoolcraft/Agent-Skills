---
name: sentry-error-tracking-profiling
title: Sentry Error Tracking, Release Health & Profiling
category: ops
weight: 3
summary: Implementasi produksi Sentry: source maps/debug symbols, PII scrubbing, fingerprinting, release health, alerting anti-noise, dan continuous profiling.
triggers: sentry, sentry.init, source maps sentry, error tracking, sentry profiling, sentry release, crash reporting
---

# Sentry Error Tracking, Release Health & Profiling

**Sentry** bukan sekadar penampung stack trace; jika dikonfigurasi benar, ia menjadi pusat deteksi regresi rilis (*Release Health*), pemetaan bottleneck kode (*Continuous Profiling*), dan pelacakan error produksi tanpa kebocoran data sensitif.

## 1. Setup Produksi: Release, Source Maps & Debug Symbols
- **Release & Commit Association**: Selalu ikat setiap build ke commit SHA (`release: "api@2.14.0+a1b2c3d"`) dan unggah **Source Maps** (JS/TS) atau **dSYM/ProGuard/DWARF** (Mobile/Rust/Go) di CI menggunakan `@sentry/cli` atau bundler plugin—**jangan pernah** menaruh file `.map` secara publik di CDN!
- **Environment & Sampling**: Pisahkan `environment` (`production`, `staging`). Set `tracesSampleRate` (atau `tracesSampler` dinamis: `0.0` untuk `/healthz` dan `/metrics`, `0.1` untuk endpoint normal, `1.0` untuk `/checkout`).

```typescript
import * as Sentry from "@sentry/node";
import { nodeProfilingIntegration } from "@sentry/profiling-node";

Sentry.init({
  dsn: process.env.SENTRY_DSN,
  release: process.env.APP_RELEASE,
  environment: process.env.NODE_ENV,
  integrations: [nodeProfilingIntegration()],
  tracesSampler: ({ name }) => (name.includes("/healthz") ? 0 : 0.1),
  profilesSampleRate: 0.1,
  sendDefaultPii: false,
  beforeSend(event) {
    if (event.request?.headers) {
      delete event.request.headers.authorization;
      delete event.request.headers.cookie;
    }
    return event;
  },
});
```

## 2. PII Scrubbing & Kepatuhan Data
- Set `sendDefaultPii: false` secara default. Aktifkan **Server-Side Data Scrubbing** dan **Relay PII Rules** di Project Settings untuk menghapus pola NIK, nomor kartu kredit, token Bearer, dan password sebelum event disimpan.
- Gunakan `Sentry.setUser({ id: hashedUserId })` alih-alih email/nomor telepon mentah kecuali memang diizinkan kebijakan privasi.

## 3. Fingerprinting & Mengendalikan Noise/Kuota
- **Custom Fingerprinting**: Jika error dari third-party API berbeda-beda pesan dinamisnya (mis. `Timeout connecting to 10.0.1.42` vs `10.0.1.43`) dan memecah menjadi ratusan issue, kelompokkan dengan `event.fingerprint = ['upstream-payment-timeout', endpoint]`.
- **Inbound Filters & `ignoreErrors`**: Saring error noise browser (`ResizeObserver loop limit exceeded`, ekstensi Chrome, bot crawler) agar kuota event tidak habis sebelum insiden nyata terjadi.
- **Alerting yang Actionable**: Buat alert berbasis **Issue Regression**, **New Issue with > 20 users in 5m**, atau **Crash-Free Sessions < 99.5%** — bukan alert untuk setiap 1 error individual yang menimbulkan *alert fatigue*.

## 4. Continuous Profiling & Self-Hosted Ops
- Aktifkan **Profiling** (sample 5–10% dari traced transactions) untuk melihat *flamegraph* fungsi persis di produksi yang menyebabkan p95 lambat.
- Jika menjalankan **Self-Hosted Sentry**, pisahkan volume ClickHouse/Kafka/PostgreSQL, set `SENTRY_EVENT_RETENTION_DAYS` (mis. 30–90 hari), dan pantau disk ClickHouse agar tidak penuh dan menghentikan ingest.

## 5. Standar Output
- Berikan snippet `Sentry.init` lengkap dengan `tracesSampler` dan `beforeSend` scrubbing, perintah upload source maps di CI (`sentry-cli sourcemaps inject/upload`), serta rekomendasi aturan alert anti-noise.
