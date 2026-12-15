---
name: payment-gateway-id
title: Integrasi Payment Gateway Indonesia (Midtrans, Xendit, QRIS)
category: code
weight: 3
summary: Alur checkout aman, Midtrans/Xendit/QRIS/VA, verifikasi signature webhook, idempotensi transaksi, rekonsiliasi.
triggers: midtrans, xendit, qris, payment gateway, pembayaran online, virtual account, gopay api, ovo api, dana api, duitku, tripay, webhook pembayaran, checkout pembayaran
---
# Integrasi Payment Gateway Indonesia (Midtrans, Xendit, Tripay, QRIS, VA)

Bangun sistem pembayaran yang tahan terhadap kecurangan harga, webhook ganda/terlambat, dan kegagalan jaringan—tanpa pernah kehilangan jejak transaksi.

## 1. Aturan Emas Keamanan Transaksi
1. **Hitung total di SERVER, jangan pernah percaya nominal dari klien**: klien hanya mengirim `{ items: [{ productId, qty }], voucherCode }`; server mengambil harga asli dari DB dan menghitung subtotal, ongkir, pajak, serta total.
2. **State Machine Order Eksplisit**: `PENDING → PAID → FULFILLED` (atau `EXPIRED` / `CANCELLED` / `REFUNDED`). Cegah transisi ilegal (mis. `PAID` tidak boleh kembali jadi `PENDING`).
3. **Sumber Kebenaran adalah Webhook Server-to-Server**, BUKAN redirect URL browser (`finish_redirect_url`) karena pengguna bisa menutup tab sebelum redirect selesai.

## 2. Verifikasi Webhook & Idempotensi (WAJIB)
- **Verifikasi Signature**:
  - Midtrans: validasi `SHA512(order_id + status_code + gross_amount + server_key) === signature_key` memakai `timingSafeEqual`.
  - Xendit: validasi header `x-callback-token` cocok dengan webhook verification token di env.
- **Idempotensi total**: gateway sering mengirim webhook yang sama 2–3 kali. Bungkus pembaruan status dalam transaksi DB dengan cek kondisi `WHERE order_id = ? AND status = 'PENDING'` agar saldo/tiket/stok tidak pernah diproses ganda!
- Simpan payload webhook mentah di tabel `payment_events` untuk audit dan rekonsiliasi.
- Sediakan tombol/cron **Cek Status Pembayaran** langsung ke API gateway sebagai cadangan bila webhook tertunda, dan uji tuntas di mode **Sandbox** (sukses, pending, expired, gagal, webhook duplikat).
