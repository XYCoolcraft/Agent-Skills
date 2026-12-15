---
name: fullstack-node-app
title: Aplikasi full-stack Node.js yang rapi
category: code
weight: 3
summary: Struktur proyek, server Express/Fastify/http, SQLite, auth, validasi, env, deploy ringan.
triggers: node.js, nodejs, express, fastify, backend, back-end, server api, rest api server, full stack, fullstack, sqlite, aplikasi web lengkap, login register, sistem login, crud, npm project, bot telegram, bot whatsapp, webhook
---
# Arsitektur Aplikasi Full-Stack Node.js Produksi

Bangun aplikasi Node.js yang rapi, aman, mudah diuji, dan langsung jalan tanpa kompleksitas berlebihan.

## 1. Struktur Proyek Modular
```text
project/
├── src/
│   ├── config.js          # Baca & validasi env di satu tempat
│   ├── db.js              # Koneksi DB + migrasi skema idempoten
│   ├── middleware/        # Auth, rate-limit, error handler, logger
│   ├── routes/            # Definisi route tipis (validasi → service)
│   ├── services/          # Logika bisnis murni (mudah di-unit test)
│   └── server.js          # Bootstrap HTTP server + graceful shutdown
├── public/                # Frontend statis (HTML/CSS/JS)
├── tests/                 # Tes unit & integrasi API
├── .env.example           # Dokumentasi seluruh variabel lingkungan
└── package.json
```

## 2. Database, Validasi & Autentikasi Aman
- **SQLite (ringan & cepat)**: aktifkan `PRAGMA journal_mode = WAL;`, `PRAGMA foreign_keys = ON;`, `PRAGMA busy_timeout = 5000;`. Selalu gunakan *prepared statements* / placeholder `?` — jangan pernah menyambung string SQL.
- **Validasi input di batas sistem**: validasi `req.body`, `req.params`, dan `req.query` (pakai Zod atau validator eksplisit), tolak field tak dikenal pada operasi sensitif (*mass assignment*).
- **Autentikasi**:
  - Hash password dengan `crypto.scrypt` (salt acak 16 byte + `timingSafeEqual`) atau `argon2`/`bcrypt` — jangan pernah MD5/SHA256 biasa.
  - Sesi cookie: `HttpOnly`, `SameSite=Lax`, `Secure` (di produksi), token acak 32 byte, rotasi saat login, dan kedaluwarsa jelas.
- **Keamanan default**: batas ukuran body (`limit: '1mb'`), header keamanan (`X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`), rate-limit pada endpoint login/register, dan `async` error handler terpusat agar server tidak crash karena *unhandled rejection*.

## 3. Pengoperasian & Verifikasi
- Sediakan endpoint `GET /healthz` untuk cek kesehatan server + koneksi database.
- Tangani `SIGTERM`/`SIGINT` untuk menutup HTTP server dan koneksi DB secara bersih.
- Verifikasi nyata: jalankan `node --check`, tes migrasi DB dari kosong, uji CRUD + auth + error case via script tes atau `curl`.
