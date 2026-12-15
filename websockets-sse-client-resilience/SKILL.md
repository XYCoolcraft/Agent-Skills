---
name: websockets-sse-client-resilience
title: WebSockets & Server-Sent Events (SSE) Client Resilience
category: code
weight: 3
summary: Engineering klien real-time tangguh di browser: pemilihan SSE vs WebSocket, exponential backoff + jitter, heartbeat ping/pong, Last-Event-ID resume, dan tab sharing.
triggers: sse client, EventSource, websocket reconnect, exponential backoff jitter, Last-Event-ID, server-sent events frontend, websocket heartbeat, fetch event source
---
# WebSockets & Server-Sent Events (SSE) Client Resilience

Bangun koneksi real-time di frontend yang tetap bertahan melewati perpindahan Wi-Fi ke 4G, laptop sleep/wake, proxy timeout, dan restart server tanpa memicu *thundering herd* atau kehilangan pesan.

## 1. Memilih Protokol: SSE vs WebSocket
- **Server-Sent Events (SSE)**: pilihan terbaik untuk aliran **satu arah server -> klien** (streaming token LLM/AI, feed notifikasi, ticker harga, progress job). Bekerja di atas HTTP/2–HTTP/3 biasa, otomatis melewati firewall korporat, dan mendukung `Last-Event-ID` untuk resume otomatis.
  - Catatan: `EventSource` native hanya mendukung `GET` dan tidak bisa mengirim custom header `Authorization: Bearer ...`. Untuk POST streaming (seperti AI chat) atau auth header, gunakan `fetch()` + `ReadableStream` + `TextDecoderStream` (atau `@microsoft/fetch-event-source`).
- **WebSocket**: gunakan saat membutuhkan **komunikasi dua arah berlatensi rendah** atau payload biner (kolaborasi CRDT, multiplayer game, trading orderbook, chat interaktif).

## 2. Reconnect Tangguh: Exponential Backoff + Full Jitter + Heartbeat
- **JANGAN Reconnect dengan Interval Tetap (mis. tiap 1 detik)**: jika server restart dengan 50.000 klien aktif, semua klien akan menghantam server pada milidetik yang sama (*thundering herd*). Gunakan **Exponential Backoff + Full Jitter**:
```ts
function nextReconnectDelay(attempt: number, baseMs = 1000, capMs = 30_000): number {
  const exp = Math.min(capMs, baseMs * 2 ** attempt);
  return Math.floor(Math.random() * exp); // Full Jitter
}
```
- **Deteksi Koneksi Setengah Mati (*Half-Open TCP*)**: saat kabel LAN dicabut atau sinyal 4G hilang diam-diam, event `onclose` WebSocket bisa tidak terpanggil selama beberapa menit! Implementasikan **Application-Level Heartbeat**: kirim `{ type: 'ping' }` setiap 25 detik; jika tidak ada `{ type: 'pong' }` dalam 8 detik, tutup paksa socket (`ws.close()`) dan picu reconnect.
- **Stop Reconnect pada Error Permanen**: jangan retry selamanya pada kode close kustom auth/policy (mis. `4001 Unauthorized`, `4003 Forbidden`, `1008 Policy Violation`); arahkan ke refresh token atau login ulang.

## 3. State Recovery, Deduplikasi & Multi-Tab Sharing
- **Resume Tanpa Pesan Hilang**: kirim `lastSeqId` / `Last-Event-ID` saat reconnect agar server mengirim ulang pesan yang terlewat (*gap fill*), lalu deduplikasi di klien berdasarkan `event.id` (`Set` berbatas LRU).
- **Konektivitas Jaringan & Sleep**: dengarkan `window.addEventListener('online', ...)` dan `document.addEventListener('visibilitychange', ...)` untuk segera mereset timer backoff saat pengguna kembali online atau membuka kembali tab laptop dari mode sleep.
- **Batas 6 Koneksi HTTP/1.1 & Multi-Tab**: jika pengguna membuka 8 tab aplikasi yang sama, gunakan **`SharedWorker`** atau **`BroadcastChannel` + Web Locks API (`navigator.locks`)** untuk memilih 1 tab pemimpin (*leader election*) yang membuka 1 koneksi SSE/WebSocket tunggal lalu menyiarkan pesan ke semua tab lain.

## 4. Standar Output
- Sertakan state machine koneksi (`connecting | open | reconnecting | offline | auth_failed`), kelas klien dengan Full Jitter + Heartbeat timeout + `AbortController`, dan indikator status UI yang jelas bagi pengguna.
