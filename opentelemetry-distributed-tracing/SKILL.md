---
name: opentelemetry-distributed-tracing
title: OpenTelemetry Distributed Tracing & Collector Ops
category: ops
weight: 3
summary: Instrumentasi vendor-neutral OpenTelemetry (OTLP, W3C TraceContext, SDK) dan arsitektur OTel Collector produksi (batch, memory_limiter, tail_sampling).
triggers: opentelemetry, otel, otel collector, distributed tracing, otlp, traceparent, tail sampling, span
---

# OpenTelemetry Distributed Tracing & Collector Ops

**OpenTelemetry (OTel)** adalah standar industri *vendor-neutral* untuk mengumpulkan traces, metrics, dan logs melalui protokol **OTLP (gRPC/HTTP)** tanpa vendor lock-in ke Datadog, Grafana Tempo, Jaeger, atau Honeycomb.

## 1. Instrumentasi Aplikasi & Context Propagation
- **W3C TraceContext (`traceparent`, `tracestate`)**: Pastikan header `traceparent` diteruskan melewati API Gateway, HTTP client, gRPC metadata, hingga **message broker** (Kafka headers / RabbitMQ properties / SQS MessageAttributes) agar trace tidak terputus di batas asinkron!
- **Auto + Custom Spans**: Mulai dengan auto-instrumentation (HTTP, DB driver, Redis), lalu tambahkan *manual span* hanya pada domain logic kritis (mis. `checkout.fraud_check`, `payment.capture`) dengan **Semantic Conventions** resmi (`db.system`, `messaging.operation`, `enduser.id` yang di-hash bila PII).
- **Zero-PII di Span Attributes**: Jangan pernah menaruh nomor kartu, password, token JWT, atau payload mentah di span attribute—gunakan `transform` atau `attributes` processor di Collector untuk redaksi tambahan.

## 2. Arsitektur OTel Collector Produksi (Agent + Gateway)
- **Tier 1 (Agent / DaemonSet)**: Jalan lokal di tiap node/sidecar menerima OTLP dari aplikasi (latensi sub-ms), menyisipkan metadata `k8sattributes` (pod, namespace, node), melakukan `memory_limiter` + `batch`, lalu meneruskan ke Gateway.
- **Tier 2 (Gateway Pool)**: Menangani **Tail-Based Sampling**, redaksi PII terpusat, dan routing ke backend (Tempo, Prometheus Remote Write, Loki).
- **Wajib Load-Balancing Exporter untuk Tail Sampling**: Semua span dengan `trace_id` yang sama HARUS mendarat di instance Gateway yang sama agar keputusan sampling akurat (`loadbalancingexporter` dengan `routing_key: traceID`).

```yaml
# Cuplikan otel-collector-gateway.yaml (urutan processor SANGAT menentukan!)
processors:
  memory_limiter:
    check_interval: 1s
    limit_percentage: 75
    spike_limit_percentage: 20
  tail_sampling:
    decision_wait: 10s
    num_traces: 100000
    policies:
      - name: errors-policy
        type: status_code
        status_code: { status_codes: [ERROR] }
      - name: slow-traces
        type: latency
        latency: { threshold_ms: 1000 }
      - name: baseline-sample
        type: probabilistic
        probabilistic: { sampling_percentage: 5 }
  batch:
    send_batch_size: 2048
    timeout: 5s
service:
  pipelines:
    traces:
      receivers: [otlp]
      processors: [memory_limiter, tail_sampling, batch]
      exporters: [otlp/tempo]
```

## 3. Urutan Processor & Tuning Kritis
1. **`memory_limiter` WAJIB pertama**: Menolak/backpressure data sebelum Collector di-OOMKilled oleh kernel.
2. **`batch` di akhir**: Mengompresi ribuan span kecil menjadi batch OTLP untuk menghemat CPU dan bandwidth jaringan.
3. **Graceful Flush di Serverless/CLI**: Panggil `sdk.shutdown()` / `tracerProvider.forceFlush()` sebelum proses exit agar span terakhir tidak hilang.

## 4. Failure Modes & Mitigasi
- **Broken / Orphaned Spans**: Terjadi karena library async (mis. worker pool, goroutine tanpa `ctx`, atau queue consumer) tidak membawa `context.Context` / `AsyncLocalStorage`.
- **Biaya Ingest Meledak**: Head sampling 100% di trafik 10k RPS menghasilkan terabyte trace sehat yang tidak berguna. Terapkan **Tail Sampling** (100% error + 100% slow > 1s + 1–5% baseline) atau **ParentBased(TraceIdRatioBased)** di edge.

## 5. Standar Output
- Sajikan konfigurasi `otel-collector.yaml` lengkap dengan urutan processor aman, snippet inisialisasi SDK + propagasi context lintas queue, dan cara memverifikasi metrik kesehatan Collector (`otelcol_processor_refused_spans`).
