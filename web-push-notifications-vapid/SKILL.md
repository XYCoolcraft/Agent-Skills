---
name: web-push-notifications-vapid
title: Web Push API, VAPID Encryption & Notification UX
category: code
weight: 3
summary: Implementasi Web Push end-to-end: VAPID keypair, PushManager subscription, Service Worker push/notificationclick, iOS PWA requirement, dan opt-in UX.
triggers: web push, vapid key, PushManager, notificationclick, web-push node, push subscription, browser push notification, applicationServerKey
---
# Web Push API, VAPID Encryption & Notification UX

Implementasikan notifikasi push web lintas platform (Chrome, Edge, Firefox, Safari macOS, dan Safari iOS 16.4+ Home Screen PWA) secara aman menggunakan standar RFC 8292 (VAPID) tanpa membakar kepercayaan pengguna.

## 1. Opt-In UX yang Bertanggung Jawab (Double-Prompt Pattern)
- **JANGAN panggil `Notification.requestPermission()` saat halaman pertama dimuat!** Browser modern (Chrome/Firefox) akan menurunkan reputasi domain menjadi *Quiet UI* atau memblokir otomatis.
- Terapkan **Soft-Ask (Pre-Prompt)** kontekstual (mis. setelah pengguna menyelesaikan pesanan atau mengaktifkan pengingat): jelaskan manfaat konkret, baru panggil `Notification.requestPermission()` tepat saat pengguna menekan tombol *"Aktifkan Notifikasi"*.
- Tangani ketiga status secara eksplisit: `'granted'`, `'denied'` (tampilkan instruksi singkat cara membuka izin di pengaturan browser), dan `'default'`.

## 2. Subscription Klien dengan VAPID Public Key
- Konversi VAPID public key (base64url) menjadi `Uint8Array` lalu daftarkan lewat `registration.pushManager.subscribe`:
```ts
function urlBase64ToUint8Array(base64String: string): Uint8Array {
  const padding = '='.repeat((4 - (base64String.length % 4)) % 4);
  const base64 = (base64String + padding).replace(/-/g, '+').replace(/_/g, '/');
  const raw = atob(base64);
  return Uint8Array.from([...raw].map((ch) => ch.charCodeAt(0)));
}

const sub = await registration.pushManager.subscribe({
  userVisibleOnly: true,
  applicationServerKey: urlBase64ToUint8Array(VAPID_PUBLIC_KEY),
});
await fetch('/api/push/subscribe', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify(sub.toJSON()), // berisi endpoint, keys.p256dh, keys.auth
});
```
- Dengarkan event `pushsubscriptionchange` di Service Worker untuk memperbarui langganan ke backend bila browser merotasi endpoint secara otomatis.

## 3. Handler Service Worker (`push` & `notificationclick`)
- Di event `push`, **wajib** bungkus `self.registration.showNotification(...)` di dalam `event.waitUntil(...)` agar browser tidak mematikan worker sebelum notifikasi tampil (atau melanggar aturan `userVisibleOnly` yang bisa mencabut izin push).
- Di event `notificationclick`, tutup notifikasi (`event.notification.close()`), cari tab aplikasi yang sudah terbuka lewat `clients.matchAll({ type: 'window', includeUncontrolled: true })`, fokuskan dan navigasikan ke URL target — baru buka `clients.openWindow(url)` bila belum ada tab terbuka.
- Gunakan properti `tag` + `renotify: false` untuk menggabungkan notifikasi beruntun dari thread yang sama agar pengguna tidak dibanjiri spam.

## 4. Pengiriman Backend & Edge Cases iOS/Pruning
- Gunakan pustaka standar (`web-push` di Node.js / `pywebpush` di Python) dengan payload terenkripsi **<= 4 KB** (batas RFC 8291). Jangan pernah taruh data rahasia sensitif di teks notifikasi yang tampil di lock screen.
- **Pruning Subscription Mati**: saat push service mengembalikan HTTP **404 Not Found** atau **410 Gone**, segera hapus subscription tersebut dari database agar pengiriman tidak terus gagal.
- **Syarat Khusus iOS**: di iOS/iPadOS Safari, Web Push **hanya** bekerja jika situs memiliki `manifest.json` dengan `"display": "standalone"` dan pengguna telah menambahkannya ke Home Screen (`window.matchMedia('(display-mode: standalone)').matches`). Deteksi kondisi ini dan tampilkan panduan instalasi PWA sebelum menawarkan notifikasi.

## 5. Standar Output
- Sertakan kode lengkap klien (konversi VAPID + subscribe), Service Worker (`push` + `notificationclick` + fokus tab), backend pengiriman dengan pruning 404/410, dan deteksi syarat iOS standalone.
