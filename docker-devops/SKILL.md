---
name: docker-devops
title: Docker, deploy, dan operasi server
category: code
weight: 2
summary: Dockerfile multi-stage, compose, Nginx/Caddy, systemd, CI, backup, pemantauan.
triggers: docker, dockerfile, docker compose, deploy, deployment, vps, nginx, caddy, systemd, pm2, ci cd, github actions, server linux, ssl, https, reverse proxy, railway, render.com
---
# Docker, Deployment & Operasi Server Produksi

Siapkan konfigurasi container dan deployment yang kecil, cepat di-build, aman (non-root), mudah di-rollback, dan tangguh menghadapi restart server.

## 1. Dockerfile Multi-Stage Berstandar Produksi
- **Pisahkan stage `builder` dan `runner`** agar compiler, devDependencies, dan cache build tidak ikut ke image produksi.
- **Manfaatkan layer cache**: salin `package.json` + `package-lock.json` (atau `requirements.txt`) lalu install dependensi SEBELUM menyalin seluruh kode sumber.
- **Keamanan wajib**:
  - Pin versi base image (`node:22-alpine`, `python:3.12-slim`), hindari `:latest`.
  - Jalankan proses sebagai **non-root user** (`USER node` atau `adduser --system app`).
  - Sertakan `.dockerignore` lengkap (`node_modules`, `.git`, `.env`, `*.log`, `dist`, `tests`).
  - Tambahkan `HEALTHCHECK` nyata (mis. cek `/healthz`).

## 2. Docker Compose & Manajemen State
- Gunakan `restart: unless-stopped`, batasi resource (`mem_limit` / `deploy.resources.limits`), dan atur log rotation (`max-size: "10m"`, `max-file: "3"`) agar disk VPS tidak penuh oleh log.
- Pisahkan konfigurasi rahasia lewat `.env` (jangan di-commit; sediakan `.env.example`).
- Simpan data persisten (SQLite/Postgres/uploads) di named volume atau bind mount dengan izin direktori yang cocok dengan UID container.
- Gunakan `depends_on` dengan `condition: service_healthy` untuk ketergantungan database/Redis.

## 3. Reverse Proxy, HTTPS & Proses Server
- **Caddy**: HTTPS otomatis Let's Encrypt dalam 3 baris (`domain.com { reverse_proxy app:3000 }`).
- **Nginx**: aktifkan HTTP/2, gzip/brotli, header proxy (`Host`, `X-Real-IP`, `X-Forwarded-For`, `X-Forwarded-Proto`), `proxy_buffering off` untuk SSE/streaming, dan upgrade header untuk WebSocket.
- **Graceful Shutdown**: tangkap `SIGTERM` & `SIGINT` di aplikasi untuk berhenti menerima request baru, selesaikan koneksi aktif, tutup DB, lalu `process.exit(0)`.

## 4. Backup & Verifikasi Deploy
- Jadwalkan backup otomatis database (SQLite pakai `.backup` / `VACUUM INTO`, Postgres pakai `pg_dump`) ke penyimpanan terpisah + uji restore berkala.
- Verifikasi sebelum serah terima: build image tanpa error, cek ukuran image, uji `/healthz`, dan pastikan container tetap hidup setelah `docker compose restart`.
