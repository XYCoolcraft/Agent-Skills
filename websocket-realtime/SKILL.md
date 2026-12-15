---
name: websocket-realtime
title: Aplikasi Real-Time (WebSocket, Socket.IO & SSE)
category: code
weight: 3
summary: Protokol event, heartbeat, reconnect exponential backoff, room/presence, backpressure, skalabilitas pub/sub.
triggers: websocket, socket.io, socketio, realtime, real-time, chat realtime, live update, presence, pubsub, webrtc, kolaborasi realtime
---
# Arsitektur Real-Time: WebSocket, Socket.IO & SSE

Bangun fitur real-time (chat, notifikasi langsung, kolaborasi, live tracker, game multiplayer) yang tangguh terhadap koneksi seluler yang putus-nyambung dan aman di skala multi-instance.

## 1. Pilih Transport yang Tepat
- **SSE (Server-Sent Events)**: cukup dan jauh lebih sederhana bila aliran 1 arah (server → klien: streaming AI, notifikasi, feed harga, progress job). Otomatis reconnect di browser!
- **WebSocket / Socket.IO**: pilih saat butuh komunikasi dua arah rendah latensi (chat interaktif, kursor kolaborasi, multiplayer).

## 2. Ketahanan Koneksi & Protokol Pesan
- **Heartbeat (Ping/Pong)**: deteksi koneksi setengah-mati (*zombie socket*) tiap 20–30 detik dan tutup bersih bila tidak merespons.
- **Reconnect Exponential Backoff + Jitter**: klien menyambung ulang pada `1s → 2s → 4s → 8s` (maks. 30s) ditambah jitter acak agar ribuan klien tidak menyerbu server bersamaan (*thundering herd*) setelah server restart.
- **Amplop pesan tervalidasi**: `{ type, id, ts, payload }`; validasi skema & otorisasi pada SETIAP event masuk (jangan hanya saat handshake awal), dan terapkan rate limit per koneksi serta batas ukuran pesan (`maxPayload`).
- **Sinkronisasi pasca-putus**: simpan *sequence ID* / timestamp terakhir agar klien bisa meminta pesan yang terlewat (*catch-up*) saat tersambung kembali.
- **Skalabilitas**: gunakan Redis Pub/Sub atau adapter untuk menyiarkan pesan lintas beberapa instance server.
