---
name: monitoring-observability
title: Observability, Logging Terstruktur, Metrik & Alerting
category: code
weight: 2
summary: Structured JSON logs, correlation ID, RED/USE metrics, Prometheus/Grafana, OpenTelemetry, SLO & alerting.
triggers: observability, structured logging, prometheus, grafana, opentelemetry, otel, sentry, alerting, slo, sli, error tracking, apm
---
# Observability: Logging, Metrik, Tracing & Alerting yang Bermakna

Rancang sistem pemantauan yang memberi tahu Anda sebelum pengguna mengeluh dan mempercepat investigasi akar masalah dari hitungan jam menjadi hitungan menit.

## 1. Tiga Pilar Observability Praktis
- **Structured Logging (JSON)**: gunakan Pino/Winston (Node), `structlog` (Python), atau `log/slog` (Go). Sertakan `timestamp`, `level`, `service`, `requestId`/`traceId`, `userId` (bukan PII/password/token!). Jangan pernah mencetak `console.log("error")` tanpa konteks.
- **Metrik RED (untuk layanan API)**: **Rate** (req/detik), **Errors** (rasio 5xx), **Duration** (histogram **p50, p95, p99** — rata-rata saja menyembunyikan ekor lambat!).
- **Metrik USE (untuk infrastruktur)**: **Utilization**, **Saturation**, **Errors** pada CPU, RAM, Disk, DB connection pool.
- **Distributed Tracing (OpenTelemetry)**: propagasi `traceparent` lintas HTTP/queue/DB agar satu transaksi lambat terlihat penuh dalam satu waterfall.

## 2. Alerting Anti-Burnout
- Buat alert pada **gejala yang berdampak ke pengguna** (mis. error rate > 1% selama 5 menit, p95 > 2s, disk > 85%), bukan fluktuasi CPU 10 detik.
- Setiap alert wajib memuat: tingkat keparahan, grafik/link dashboard, dan **tautan Runbook** tindakan pertama.
