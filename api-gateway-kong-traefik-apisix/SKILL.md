---
name: api-gateway-kong-traefik-apisix
title: API Gateway Engineering (Kong, Traefik & Apache APISIX)
category: ops
weight: 3
summary: Arsitektur API Gateway produksi dengan Kong, Traefik, dan Apache APISIX: declarative config, JWT/mTLS auth, distributed rate limiting, circuit breaker, dan Kubernetes Gateway API.
triggers: kong gateway, traefik, apisix, api gateway, kong declarative, traefik middleware, gateway api kubernetes
---

# API Gateway Engineering (Kong, Traefik & Apache APISIX)

**API Gateway** adalah gerbang lalu lintas utara-selatan (L7) yang memusatkan terminasi TLS, autentikasi JWT/API Key, rate limiting, observabilitas, dan routing canary — sehingga setiap microservice di belakangnya tidak perlu mengulang boilerplate infrastruktur yang sama.

## 1. Memilih Gateway yang Tepat
- **Kong (DB-less / Konnect)**: Ekosistem plugin enterprise sangat kaya (OIDC, Rate Limiting Advanced, Request Transformer), stabil di atas OpenResty/Nginx. Di Kubernetes/GitOps, gunakan mode **DB-less (`kong.yaml`)** atau **Kong Ingress Controller (KIC)** agar tidak perlu mengelola database PostgreSQL tambahan di jalur kritis!
- **Traefik**: Paling ergonomis untuk Docker/Kubernetes dengan auto-discovery dinamis, ACME Let's Encrypt otomatis, middleware bersih, dan dukungan **Kubernetes Gateway API** (`HTTPRoute`) yang sangat baik.
- **Apache APISIX**: Performa ekstrem berbasis OpenResty + etcd (sub-ms route matching memakai radixtree, mendukung ratusan ribu route dinamis tanpa reload worker, hot-reload plugin Lua/WASM/Go).

## 2. Pola Konfigurasi Produksi (Deklaratif & Zero-Reload)
- **Timeout & Retry Eksplisit**: Jangan pernah membiarkan upstream timeout tak terbatas! Set `connect_timeout: 5s`, `read_timeout: 30s`, dan batasi `retries` hanya pada metode idempoten (`GET`, `HEAD`, `OPTIONS`) — jangan retry `POST /payments` secara otomatis di gateway!
- **Distributed Rate Limiting**: Rate limit lokal per-node tidak akurat pada cluster 10 replica. Gunakan backend **Redis Cluster** (sliding window / token bucket) dengan `fault_tolerant: true` (fail-open dengan fallback limit lokal bila Redis gangguan sementara, kecuali endpoint kritikal auth yang fail-closed).
- **Header Sanitization**: Hapus header internal (`X-Internal-User-Id`, `X-Tenant-Role`, `X-Forwarded-For` palsu) dari request klien di edge sebelum gateway menyisipkan nilai terverifikasi hasil validasi JWT!

```yaml
# Contoh Kong DB-less declarative config (kong.yaml)
_format_version: "3.0"
services:
  - name: order-service
    url: http://order-svc.prod.svc.cluster.local:8080
    connect_timeout: 5000
    read_timeout: 15000
    retries: 0
    routes:
      - name: order-api-v1
        paths: ["/api/v1/orders"]
        strip_path: false
    plugins:
      - name: rate-limiting
        config:
          minute: 300
          policy: redis
          redis_host: redis-ratelimit.prod.svc
          fault_tolerant: true
      - name: correlation-id
        config:
          header_name: X-Request-ID
          generator: uuid#counter
          echo_downstream: true
```

## 3. Health Checks, Graceful Drain & Observabilitas
- Aktifkan **Active + Passive Health Checks** (circuit breaker upstream) agar pod yang melempar 5xx beruntun otomatis dikeluarkan dari load balancer dalam detik.
- Emit structured access log JSON berisi `request_id`, `upstream_latency_ms`, `gateway_latency_ms`, `status`, `consumer_id` serta ekspor metrik Prometheus (`/metrics` hanya di port internal!).

## 4. Failure Modes & Mitigasi
- **Gateway Jadi Bottleneck / SPOF**: Menaruh logika bisnis berat atau agregasi DB di dalam plugin gateway (*fat gateway anti-pattern*). Jaga gateway tetap *thin*: hanya cross-cutting concerns!
- **Reload Disruption**: Di Nginx/Kong klasik, perubahan route sering memicu worker reload. Gunakan APISIX (radixtree dinamis) atau Kong/Traefik dengan `graceful shutdown` + `preStop: sleep 10` di Kubernetes.

## 5. Standar Output
- Sajikan konfigurasi deklaratif siap pakai (`kong.yaml`, Traefik `HTTPRoute`/`Middleware`, atau APISIX route JSON), aturan sanitasi header keamanan, kebijakan rate-limiting Redis, dan checklist verifikasi health check.
