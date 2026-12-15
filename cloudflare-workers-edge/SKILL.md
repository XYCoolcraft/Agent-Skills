---
name: cloudflare-workers-edge
title: Cloudflare Workers, D1, R2, KV & Edge Computing
category: code
weight: 2
summary: Workers runtime, Hono, D1 SQLite, R2 object storage, KV, Durable Objects, Wrangler & Pages.
triggers: cloudflare workers, wrangler, cloudflare d1, cloudflare r2, cloudflare kv, durable objects, cloudflare pages, hono, edge functions, turnstile
---
# Pengembangan Edge App dengan Cloudflare Workers (Hono, D1, R2, KV)

Bangun API dan aplikasi web ultra-cepat di ratusan lokasi edge Cloudflare dengan biaya mendekati nol dan cold-start hampir 0ms.

## 1. Memilih Penyimpanan Cloudflare yang Tepat
- **D1 (SQLite Edge)**: data relasional transaksional, gunakan `db.prepare(...).bind(...)` dan `db.batch([...])` untuk efisiensi round-trip.
- **KV**: baca super cepat, jarang berubah, *eventually consistent* (konfigurasi, redirect, cache HTML) — JANGAN pakai KV untuk counter transaksi atau stok!
- **R2**: berkas besar/media/aset tanpa biaya egress, dukung presigned URL untuk upload langsung dari browser.
- **Durable Objects**: state real-time terkoordinasi tunggal (WebSocket room, rate limiter presisi, lock).

## 2. Praktik Terbaik Workers & Wrangler
- Gunakan **Hono** untuk routing ringan, middleware CORS/auth, dan validasi Zod yang berjalan identik di Workers maupun Node.
- Kelola rahasia via `wrangler secret put` (lokal di `.dev.vars`, masuk `.gitignore`), perhatikan batas CPU time & memori Worker, dan gunakan `ctx.waitUntil(...)` untuk tugas latar belakang (logging/webhook) tanpa memperlambat respons ke pengguna.
