---
name: websockets-scale-redis-uws
title: High-Scale WebSockets (Redis Pub/Sub, uWebSockets & Backpressure)
category: code
weight: 3
summary: Arsitektur WebSocket skala ratusan ribu koneksi konkuren: uWebSockets/Go, sharded Redis Pub/Sub/Streams, heartbeat, backpressure slow consumers, dan thundering herd reconnect.
triggers: websockets scale, uwebsockets, redis pubsub websocket, socket.io scale, websocket backpressure, thundering herd reconnect, 100k websockets
---

# High-Scale WebSockets (Redis Pub/Sub, uWebSockets & Backpressure)

Membangun prototipe WebSocket untuk 100 pengguna sangat mudah; menskalakannya ke **100.000+ koneksi persisten konkuren** melintasi puluhan server memunculkan tantangan baru: batas file descriptor OS, kehabisan RAM akibat *slow consumers*, broadcast storm di Redis, dan *thundering herd* saat deploy ulang.

## 1. Memilih Engine & Tuning OS untuk C100K+
- **Runtime Hemat Memori**: Di Node.js, **uWebSockets.js** (C++ native) hanya memakan ~2–4KB per koneksi dibanding ~40–60KB pada Socket.IO penuh. Alternatif lain berkinerja tinggi: **Go (`gobwas/ws` / `coder/websocket`)**, **Rust (`tokio-tungstenite`)**, atau **Elixir/Phoenix Channels**.
- **Linux Kernel Tuning Wajib**: Naikkan `ulimit -n 200000`, `net.core.somaxconn = 65535`, `net.ipv4.ip_local_port_range = 1024 65535`, dan set `proxy_read_timeout 3600s` di Nginx/ALB agar koneksi idle tidak diputus paksa tiap 60 detik.

## 2. Horizontal Scaling dengan Redis Sharded Pub/Sub / NATS
Karena koneksi WebSocket bersifat *stateful* di satu node, pesan dari User A (di Node 1) ke Room X (di Node 2, 3, 4) harus didistribusikan lewat message bus:
- **Gunakan Redis 7+ Sharded Pub/Sub (`SPUBLISH`/`SSUBSCRIBE`)** atau **NATS Core** alih-alih Redis Pub/Sub klasik pada Redis Cluster (Pub/Sub klasik mem-broadcast ke SEMUA shard cluster sehingga throughput mentok!).
- **Jangan Subscribe 1 Channel Redis per User jika > 50k User per Node**: Kelompokkan subscription berdasarkan `room:{roomId}` atau sharded buckets (`user_shard:{hash(userId) % 256}`) agar metadata broker tetap ringan.
- **Sticky Sessions Hanya Jika Memakai Long-Polling Fallback**: Untuk WebSocket murni (tanpa HTTP long-polling), Load Balancer L4/L7 cukup melakukan routing koneksi TCP awal tanpa sticky cookie rumit.

## 3. Backpressure, Heartbeat & Anti-Thundering Herd
- **Slow Consumer Protection (Wajib!)**: Jika klien di jaringan seluler buruk tidak mampu membaca pesan secepat server mengirim, buffer socket akan membengkak hingga server OOM! Periksa **`ws.getBufferedAmount()`** sebelum `ws.send()`; jika melebihi batas (mis. `64KB`–`256KB`), **drop pesan non-kritis** (seperti cursor/tick harga lama) atau **putus koneksi klien (`1008/1011`)** agar klien melakukan resync snapshot!
- **Application-Level Heartbeat (Ping/Pong)**: TCP tidak langsung tahu saat ponsel masuk terowongan (*half-open connection*). Kirim ping tiap `25–30 detik`; jika tidak ada pong dalam `10 detik`, tutup socket dan bersihkan state room!
- **Thundering Herd saat Server Restart**: Ketika 1 node berisi 50.000 klien di-restart saat deploy, semua 50.000 klien akan reconnect serentak dalam 1 detik dan menghancurkan Auth/DB!
  - **Mitigasi Klien**: Wajib terapkan **Exponential Backoff + Full Jitter** (`delay = random(0, min(30s, 1s * 2^attempt))`).
  - **Mitigasi Server**: Lakukan **staggered drain** (tutup koneksi secara bertahap 1.000/detik saat `SIGTERM` sebelum proses exit).

## 4. Failure Modes & Mitigasi
- **Pesan Hilang saat Reconnect Singkat**: Pub/Sub bersifat *at-most-once*. Untuk chat/notifikasi penting, simpan pesan di DB/Redis Streams dengan `seq_id` monotonik; saat klien reconnect, kirim `last_seq_id` agar server mengirim delta yang terlewat.
- **Auth Token Kadaluarsa di Koneksi Lama**: WebSocket hanya memeriksa cookie/header saat HTTP Upgrade awal. Tangani refresh token via frame kontrol in-band atau tutup koneksi paksa ketika sesi dicabut lewat Redis revocation channel.

## 5. Standar Output
- Sajikan arsitektur multi-node (WS Gateway + Redis Sharded Pub/Sub / NATS), contoh handler dengan cek `getBufferedAmount` + heartbeat + staggered shutdown, skrip `sysctl` OS tuning, dan algoritma reconnect jitter klien.
