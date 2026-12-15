---
name: nginx-envoy-caddy-gateway
title: Production Reverse Proxy & API Gateway (Nginx, Envoy & Caddy)
category: ops
weight: 3
summary: Konfigurasi produksi Nginx, Caddy, dan Envoy: TLS 1.3 hardening, HTTP/3 QUIC, keepalive upstream, rate limit, caching, dan zero-downtime reload.
triggers: nginx config, envoy proxy, caddyfile, api gateway, reverse proxy, http3 quic, tls 1.3, upstream keepalive
---

# Production Reverse Proxy & API Gateway (Nginx, Envoy & Caddy)

Konfigurasi reverse proxy default sering meninggalkan celah performa (tanpa upstream keepalive → kehabisan ephemeral port), buffer streaming yang macet pada SSE/AI chat, dan header keamanan yang kosong.

## 1. Nginx Produksi yang Kencang & Aman
- **Upstream Keepalive (Wajib untuk QPS Tinggi)**:
  ```nginx
  upstream app_backend {
    server 127.0.0.1:3000 max_fails=3 fail_timeout=15s;
    keepalive 64;
  }
  ```
  Di `location`, wajib set `proxy_http_version 1.1;` dan `proxy_set_header Connection "";` agar koneksi keepalive ke backend benar-benar dipakai ulang!
- **Streaming SSE / LLM / WebSocket**:
  - Untuk endpoint streaming AI (`/api/chat`, `/v1/chat/completions`), wajib: `proxy_buffering off; proxy_cache off; gzip off; proxy_read_timeout 300s; chunked_transfer_encoding on;`.
  - Untuk WebSocket: teruskan `Upgrade $http_upgrade` dan `Connection $connection_upgrade` via `map`.
- **Proteksi & TLS Hardening**:
  - Aktifkan hanya `TLSv1.2 TLSv1.3`, `http2 on;`, HSTS (`max-age=31536000; includeSubDomains`), `server_tokens off;`, serta `client_max_body_size` sesuai kebutuhan upload.
  - Pasang `limit_req_zone` (rate limit) dan `limit_conn_zone` untuk menahan flood/brute-force di edge sebelum menyentuh Node.js/Python.

## 2. Caddy & Envoy
- **Caddy**: Pilihan paling ringkas untuk auto-HTTPS (ACME Let's Encrypt/ZeroSSL) + HTTP/3 bawaan; gunakan `flush_interval -1` pada `reverse_proxy` untuk streaming SSE/AI agar tidak tertahan buffer.
- **Envoy**: Standar untuk service mesh, L7 gRPC load balancing, circuit breaking, outlier detection, dan dynamic routing via xDS.

## 3. Verifikasi Sebelum Reload
- Selalu jalankan `nginx -t && nginx -s reload` (zero-downtime graceful reload) atau `caddy validate --config /etc/caddy/Caddyfile`. Jangan pernah `restart` saat trafik aktif bila `reload` cukup.

## 4. Standar Output
- Sertakan blok konfigurasi utuh siap tempel (tanpa placeholder ambigu), penjelasan tuning worker/ulimit, dan perintah pengujian header & streaming.
