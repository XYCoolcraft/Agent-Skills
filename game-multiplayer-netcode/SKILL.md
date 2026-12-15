---
name: game-multiplayer-netcode
title: Multiplayer Game Netcode & Real-Time Synchronization
category: code
weight: 3
summary: Arsitektur netcode game multiplayer responsif dan anti-cheat: authoritative server, client-side prediction, reconciliation, interpolation, dan lag compensation.
triggers: netcode, multiplayer game, client side prediction, server reconciliation, lag compensation, tick rate, game server
---

# Multiplayer Game Netcode & Real-Time Synchronization

Kunci game multiplayer yang terasa mulus sekaligus kebal cheat adalah prinsip: **Never trust the client**, sambil menyembunyikan latensi jaringan (50–150ms) lewat prediksi dan interpolasi yang presisi.

## 1. Model Otoritas & Protokol Transport
- **Server-Authoritative**: Klien hanya mengirim **Input** (tombol gerak, arah bidik, timestamp/sequence number)—bukan posisi baru atau jumlah damage. Server memvalidasi dan mensimulasikan fisika/aturan game pada **Fixed Tick Rate** (mis. 20–64 Hz untuk FPS/action, 10–20 Hz untuk MMO/RPG).
- **Transport**: Gunakan **UDP** (ENet, LiteNetLib, WebRTC DataChannel unordered/unreliable) untuk snapshot posisi/input frekuensi tinggi agar bebas *TCP Head-of-Line Blocking*. Gunakan channel reliable hanya untuk event diskret penting (chat, inventory, spawn, kematian). WebSocket (TCP) hanya ideal untuk turn-based, card game, atau game kasual browser yang toleran jitter.

## 2. Empat Pilar Netcode Modern
1. **Client-Side Prediction**: Klien langsung menerapkan input pemain lokal di frame saat ini dan menyimpan input tersebut dalam buffer ber-`seq` agar gerakan terasa instan (0ms delay).
2. **Server Reconciliation**: Saat snapshot server tiba berisi `lastProcessedInputSeq` + posisi otoritatif, klien membuang input lama, membandingkan hasil; jika meleset melampaui epsilon, klien snap ke posisi server lalu me-replay sisa input di buffer.
3. **Entity Interpolation**: Pemain/entitas lain dirender sedikit di masa lalu (mis. 100ms / 2 tick behind) agar pergerakan antar snapshot selalu halus meski paket datang tidak teratur.
4. **Lag Compensation (Hitscan/FPS)**: Server menyimpan ring buffer hitbox historis (~200–500ms); saat pemain menembak, server me-rewind posisi target ke waktu yang dilihat penembak (dibatasi max rewind cap agar ping ekstrem tidak merusak pengalaman lawan).

## 3. Optimasi Bandwidth & Anti-Cheat
- Terapkan **Area of Interest (Spatial Partitioning)** agar klien hanya menerima entitas di sekitar jangkauannya (sekaligus mencegah wallhack/maphack data!).
- Gunakan **Delta Compression** & **Bit Packing / Quantization** untuk mengecilkan paket snapshot.

## 4. Standar Output
- Sertakan struktur paket biner/JSON, alur loop tick server & klien, serta contoh kode reconciliation buffer yang deterministik.
