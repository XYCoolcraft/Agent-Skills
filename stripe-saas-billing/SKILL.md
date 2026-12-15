---
name: stripe-saas-billing
title: Stripe & SaaS Subscription Billing Engineering
category: code
weight: 3
summary: Implementasi billing SaaS dengan Stripe: Checkout, Subscriptions, webhook idempotent, proration, dunning, dan entitlement sync.
triggers: stripe, saas billing, subscription webhook, stripe checkout, customer portal, proration, metered billing
---

# Stripe & SaaS Subscription Billing Engineering

Sistem billing tidak boleh mengandalkan redirect browser (`success_url`) untuk mengaktifkan langganan. Sumber kebenaran status akses adalah **database lokal yang disinkronkan secara idempotent oleh webhook terverifikasi**.

## 1. Arsitektur Sinkronisasi Status (Source of Truth)
- Simpan relasi `stripe_customer_id`, `stripe_subscription_id`, `price_id`, `status`, `current_period_end`, dan `cancel_at_period_end` di tabel lokal.
- **Webhook Wajib Ditangani**:
  - `checkout.session.completed` (inisialisasi customer/subscription)
  - `customer.subscription.created` / `updated` / `deleted` (perubahan paket, cancel, pause, trial berakhir)
  - `invoice.paid` (perpanjangan sukses → perbarui `current_period_end`)
  - `invoice.payment_failed` (aktifkan status grace period / dunning alert, jangan langsung hapus data user)
- **Verifikasi Signature & Raw Body**: Wajib memverifikasi header `Stripe-Signature` memakai **raw body bytes** (bukan JSON yang sudah di-parse middleware).

## 2. Idempotency & Race Condition Webhooks
- Event Stripe dapat datang lebih dari sekali atau **di luar urutan** (mis. `subscription.updated` datang sebelum `checkout.session.completed`).
- Simpan `event.id` di tabel `processed_webhook_events` dengan unique constraint, atau gunakan pola *sync-on-event*: saat menerima webhook penting, fetch state terbaru objek subscription dari Stripe API (atau bandingkan timestamp/status) lalu upsert secara atomik.
- Kirim `Idempotency-Key` pada setiap API call mutasi ke Stripe (`checkout.sessions.create`, `refunds.create`).

## 3. Lifecycle UX & Edge Cases
- Gunakan **Stripe Customer Portal** untuk upgrade/downgrade, ganti kartu, unduh invoice, dan pembatalan agar mengurangi kode billing custom.
- Atur kebijakan **Proration** secara eksplisit (upgrade langsung prorata, downgrade di akhir periode) dan **Smart Retries / Dunning** untuk gagal bayar kartu.
- Cek akses fitur di backend berdasarkan `entitlements` (bukan hardcode nama paket di 20 file), dan tetap izinkan akses hingga `current_period_end` saat `cancel_at_period_end = true`.

## 4. Standar Output
- Sertakan skema tabel billing, handler webhook lengkap dengan verifikasi signature & idempotency, serta perintah uji lokal (`stripe listen --forward-to ...`).
