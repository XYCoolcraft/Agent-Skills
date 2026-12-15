---
name: paas-fly-railway-render-ops
title: Fly.io, Railway & Render Production PaaS Operations
category: ops
weight: 3
summary: Operasional produksi di PaaS modern (Fly.io, Railway, Render): fly.toml multi-region, private networking 6PN, zero-downtime deploy, volume, dan backup.
triggers: fly.io, flyctl, fly.toml, railway app, render.com, render.yaml, paas deploy, 6pn fly
---

# Fly.io, Railway & Render Production PaaS Operations

PaaS modern seperti **Fly.io**, **Railway**, dan **Render** memangkas kompleksitas DevOps hingga 80% dibanding mengelola AWS/GCP mentah, namun tetap membutuhkan disiplin konfigurasi agar tahan outage, aman secara jaringan, dan tidak terkena tagihan mengejutkan.

## 1. Memilih Platform yang Tepat
- **Fly.io**: Unggul untuk aplikasi *edge multi-region* (region `sin` Singapura dekat Indonesia), Firecracker microVM cepat, jaringan privat IPv6 WireGuard (**6PN** `.internal`), dan `fly-replay` untuk routing tulis ke region primary DB.
- **Railway**: Unggul untuk monorepo fullstack + Postgres/Redis/Worker dalam satu project canvas, PR preview environment otomatis, dan private networking `.railway.internal` tanpa biaya egress internal.
- **Render**: Unggul untuk stabilitas tradisional dengan **Blueprint IaC (`render.yaml`)**, managed PostgreSQL dengan PITR, cron jobs, dan background worker terisolasi.

## 2. Konfigurasi Produksi Fly.io (`fly.toml`)
- **Minimal 2 Machine di Region Primary**: Set `min_machines_running = 2` (atau `auto_stop_machines = "off"`) untuk layanan produksi agar tidak ada cold start dan tetap hidup bila 1 host fisik maintenance.
- **Rolling Zero-Downtime + Health Checks**: Wajib definisikan `[[http_service.checks]]` (path `/healthz` yang memverifikasi app siap menerima trafik) dan `kill_signal = "SIGTERM"` + `kill_timeout = 30`.
- **Database & Volume**: Jangan anggap `Fly Volumes` bereplikasi otomatis — volume terikat ke satu host NVMe! Untuk PostgreSQL produksi, gunakan Managed Postgres (Neon/Supabase/RDS/Fly Managed PG) atau siapkan backup WAL kontinu ke S3/R2 (Litestream untuk SQLite, WAL-G untuk Postgres).

```toml
app = "xayz-api-prod"
primary_region = "sin"
kill_signal = "SIGTERM"
kill_timeout = 30

[http_service]
  internal_port = 8080
  force_https = true
  auto_stop_machines = "off"
  auto_start_machines = true
  min_machines_running = 2
  [http_service.concurrency]
    type = "requests"
    hard_limit = 250
    soft_limit = 200

[[http_service.checks]]
  interval = "15s"
  timeout = "5s"
  grace_period = "15s"
  method = "GET"
  path = "/healthz"
```

## 3. Operasional Railway & Render
- **Private Networking Wajib**: Hubungkan app ke Postgres/Redis melalui host privat (`*.railway.internal` atau Render internal URL), bukan public proxy URL — menghemat biaya egress publik dan mengurangi latensi serta permukaan serangan.
- **Pre-Deploy Migration Hook**: Jalankan migrasi skema (mis. `prisma migrate deploy` atau `alembic upgrade head`) di `release_command` (Fly.io) / `preDeployCommand` (Render/Railway) — **jangan** taruh migrasi di `CMD` startup container karena akan race condition saat multiple replica start bersamaan!
- **Resource & Cost Guardrails**: Pasang hard spending limit (Railway), pantau memori RSS (kontainer di-OOM kill tanpa swap secara default), dan set `NODE_OPTIONS=--max-old-space-size` sekitar 75% dari RAM alokasi.

## 4. Failure Modes & Mitigasi
- **IPv6-Only Private Bind Error (Fly/Railway)**: Aplikasi bind ke `127.0.0.1` atau hanya IPv4 (`0.0.0.0`) padahal private network memakai IPv6 (`::`). Solusi: listen pada `::` (dual-stack) dan pastikan driver DB mendukung resolusi AAAA.
- **Ephemeral Filesystem Data Loss**: Upload user disimpan di disk container lalu hilang saat redeploy -> wajib pindah ke S3/Cloudflare R2/Tigris via presigned URL.

## 5. Standar Output
- Sediakan berkas konfigurasi deklaratif (`fly.toml` / `render.yaml` / `railway.toml`), strategi `release_command` migrasi aman, perintah CLI rollback cepat (`fly releases`, `fly deploy --image`), dan daftar cek private networking.
