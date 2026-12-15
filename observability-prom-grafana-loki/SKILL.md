---
name: observability-prom-grafana-loki
title: Prometheus, Grafana, Loki & Tempo (LGTM Stack)
category: ops
weight: 3
summary: Desain dan tuning LGTM observability stack: PromQL/recording rules, pengendalian high cardinality, LogQL Loki, Tempo tracing, dan korelasi exemplar.
triggers: prometheus, grafana, loki, tempo, promql, logql, alertmanager, cardinality, lgtm stack
---

# Prometheus, Grafana, Loki & Tempo (LGTM Stack)

Stack **LGTM (Loki, Grafana, Tempo, Mimir/Prometheus)** menyatukan tiga pilar observabilitas (Metrics, Logs, Traces) dalam satu pengalaman korelasi—memungkinkan engineer melompat dari lonjakan latensi p99 di grafik langsung ke trace bermasalah dan log terkait.

## 1. Prometheus & Pengendalian High Cardinality
Penyebab #1 Prometheus OOM dan lambat adalah **high cardinality** (menaruh `user_id`, `request_id`, `order_id`, atau URL path mentah ber-UUID sebagai label metrik!).
- **Aturan Label**: Jumlah kombinasi seri per metrik sebaiknya < 10.000. Normalisasi route HTTP menjadi template (`/api/v1/orders/:id`), dan simpan `user_id`/`trace_id` hanya di **Loki (logs)** atau **Tempo (traces)**, bukan label Prometheus.
- **Histogram & RED Method**: Pantau setiap layanan dengan metrik **Rate, Errors, Duration** menggunakan **Native Histograms** (atau bucket yang sesuai SLO, mis. `[0.01, 0.05, 0.1, 0.25, 0.5, 1, 2.5, 5]`).
- **Recording Rules**: Pre-compute query berat yang sering dibuka dashboard (mis. `job:http_requests:rate5m`) agar Grafana merender < 500ms.

```promql
# Error rate (%) dan p99 latency per service dengan perlindungan divide-by-zero
sum by (service) (rate(http_server_request_duration_seconds_count{status_code=~"5.."}[5m]))
/ clamp_min(sum by (service) (rate(http_server_request_duration_seconds_count[5m])), 1) * 100

histogram_quantile(0.99, sum by (le, service) (rate(http_server_request_duration_seconds_bucket[5m])))
```

## 2. Grafana Loki (Structured Logging Hemat Biaya)
- **Label Minimal, Filter di Pipeline**: Loki hanya mengindeks label, bukan isi teks log. Pertahankan label statis rendah (`env`, `cluster`, `namespace`, `app`, `level`), lalu parse JSON/logfmt saat query menggunakan **LogQL**:
```logql
{env="prod", app="payment-api"} | json | level="error" | latency_ms > 500 | line_format "{{.trace_id}} {{.err}}"
```
- **Structured Metadata (Loki 3.0+)**: Simpan `trace_id`, `span_id`, dan `user_id` sebagai *structured metadata* agar bisa difilter cepat tanpa meledakkan indeks label.
- Gunakan **TSDB index + S3/GCS object storage** dan set `retention_period` per-tenant di Compactor.

## 3. Tempo & Korelasi Exemplars (Metrics -> Traces -> Logs)
- Aktifkan **Exemplars** di Prometheus (`--enable-feature=exemplar-storage`) sehingga titik data histogram menyimpan `trace_id` sampel.
- Di Grafana Data Source, hubungkan Prometheus -> Tempo (`derivedFields` / `exemplarTraceIdDestinations`) dan Tempo -> Loki (`tracesToLogsV2` memakai `service.name` + `trace_id`), sehingga klik satu titik merah di grafik p99 langsung membuka flamegraph trace dan log pod terkait.

## 4. Failure Modes & Mitigasi
- **Prometheus Scrape Timeout / Ingestion Spike**: Cek `/tsdb-status` (Top 10 label names with highest value count) dan pasang `metric_relabel_configs` untuk membuang metrik/label tidak terpakai sebelum disimpan.
- **Alert Fatigue**: Jangan alert pada CPU 80% sesaat; terapkan **Multi-Window Multi-Burn-Rate SLO Alerts** berbasis error budget.

## 5. Standar Output
- Berikan query PromQL/LogQL teroptimasi, konfigurasi `scrape_configs`/`recording_rules` YAML, desain label anti-high-cardinality, serta langkah validasi korelasi trace-log di Grafana.
