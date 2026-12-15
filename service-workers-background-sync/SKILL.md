---
name: service-workers-background-sync
title: Service Workers, Workbox & Background Sync API
category: code
weight: 3
summary: Engineering Service Worker produksi: lifecycle update aman, caching strategies Workbox, Background Sync antrean mutasi offline, dan cache busting.
triggers: service worker, workbox, background sync, SyncManager, CacheFirst, StaleWhileRevalidate, skipWaiting, sw.js
---
# Service Workers, Workbox & Background Sync API

Rancang Service Worker yang tangguh untuk keandalan jaringan buruk/offline tanpa menjebak pengguna di versi aplikasi lama atau memenuhi kuota penyimpanan perangkat.

## 1. Pemilihan Strategi Caching (Workbox / Native Fetch)
Cocokkan strategi per jenis resource — jangan gunakan satu strategi untuk semua rute:
- **App Shell & Hashed Static Assets (`/assets/*.[hash].js`)**: `CacheFirst` dengan `ExpirationPlugin` (maxEntries: 100, maxAgeSeconds: 30 hari) karena nama file sudah *content-hashed*.
- **Navigasi HTML & API Data Semi-Dinamis**: `NetworkFirst` dengan `networkTimeoutSeconds: 3` agar pengguna di jaringan lambat (*lie-fi*) cepat jatuh ke cache offline tanpa menunggu 30 detik.
- **Avatar, Referensi Katalog, Font**: `StaleWhileRevalidate` untuk tampilan instan sambil memperbarui cache di latar belakang.
- **Endpoint Sensitif (Auth, Pembayaran, PII)**: `NetworkOnly` — JANGAN pernah cache respons auth/saldo atau data lintas-akun di Cache Storage publik!

## 2. Lifecycle Update Aman (Hindari `skipWaiting` Membabi-Buta)
- Memanggil `self.skipWaiting()` secara otomatis di event `install` saat pengguna sedang aktif di SPA dapat merusak lazy-loaded JS chunks (chunk lama sudah dihapus di server, tab lama meminta chunk yang 404).
- **Pola Prompt-to-Update**:
  1. Deteksi `registration.waiting` di klien.
  2. Tampilkan banner halus: *"Versi baru tersedia — Muat ulang"*.
  3. Saat diklik, kirim `waitingWorker.postMessage({ type: 'SKIP_WAITING' })`.
  4. Dengarkan event `controllerchange` (dengan guard boolean `refreshing`) lalu panggil `window.location.reload()`.
- Di event `activate`, hapus seluruh cache versi lama (`caches.keys()`) agar tidak membocorkan kuota disk.

## 3. Background Sync & Antrean Mutasi Offline
- Untuk mutasi kritis (kirim laporan lapangan, pesan chat, submit absensi) saat offline, simpan payload ke IndexedDB atau gunakan `workbox-background-sync`:
```js
import { BackgroundSyncPlugin } from 'workbox-background-sync';
import { registerRoute } from 'workbox-routing';
import { NetworkOnly } from 'workbox-strategies';

const bgSyncPlugin = new BackgroundSyncPlugin('mutation-queue', {
  maxRetentionTime: 24 * 60, // simpan maksimal 24 jam (dalam menit)
  onSync: async ({ queue }) => {
    let entry;
    while ((entry = await queue.shiftRequest())) {
      try { await fetch(entry.request.clone()); }
      catch (err) { await queue.unshiftRequest(entry); throw err; }
    }
  },
});

registerRoute(
  ({ url }) => url.pathname.startsWith('/api/v1/reports'),
  new NetworkOnly({ plugins: [bgSyncPlugin] }),
  'POST'
);
```
- **Fallback Browser Non-Chromium**: `SyncManager` (`registration.sync`) tidak didukung di Safari/Firefox; pastikan antrean IndexedDB juga memicu replay otomatis saat event `online` atau `visibilitychange` terjadi di klien, dan **wajib sertakan `Idempotency-Key`** pada setiap request agar replay tidak membuat duplikasi transaksi di server!

## 4. Edge Cases & Debugging
- **Opaque Responses (status 0 dari CORS no-cors)**: satu opaque response bisa memakan **~7 MB padding kuota** di Chrome! Jangan pernah cache response status `0` kecuali memang disengaja dan dibatasi ketat dengan `CacheableResponsePlugin({ statuses: [200] })`.
- **Logout Cleanup**: saat pengguna logout, wajib bersihkan seluruh runtime API cache (`caches.delete('api-cache')`) agar data akun sebelumnya tidak tampil pada akun berikutnya.

## 5. Standar Output
- Sertakan strategi Workbox/SW per tipe rute, alur update `SKIP_WAITING` berbasis prompt, antrean Background Sync + `Idempotency-Key`, dan langkah verifikasi di DevTools Application panel.
