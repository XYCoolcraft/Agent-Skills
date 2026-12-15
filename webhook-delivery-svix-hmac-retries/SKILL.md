---
name: webhook-delivery-svix-hmac-retries
title: Webhook Delivery Systems (HMAC Signing, Retries & SSRF Defense)
category: code
weight: 3
summary: Desain sistem pengiriman dan penerimaan webhook produksi ala Svix/Standard Webhooks: HMAC-SHA256 timestamped, exponential backoff, SSRF egress proxy, dan circuit breaker.
triggers: webhook delivery, svix, standard webhooks, hmac webhook, webhook retry, webhook signature, ssrf webhook
---

# Webhook Delivery Systems (HMAC Signing, Retries & SSRF Defense)

Mengirim webhook dengan `await fetch(customerUrl)` langsung di dalam request handler checkout adalah resep pasti untuk outage: satu endpoint pelanggan yang lambat (30 detik) akan melumpuhkan seluruh API Anda dan rentan dieksploitasi menjadi **SSRF** ke jaringan internal cloud!

## 1. Standar Keamanan & Signing (Standard Webhooks / Svix Spec)
- **Header Standar**: Kirim `webhook-id` (ID event unik untuk idempotency), `webhook-timestamp` (Unix epoch detik), dan `webhook-signature` (`v1,<base64_hmac>`).
- **Signature Anti-Replay**: Hitung `HMAC-SHA256(secret, "${webhookId}.${timestamp}.${rawBody}")`. Di sisi penerima, **wajib**:
  1. Bandingkan signature memakai *constant-time comparison* (`crypto.timingSafeEqual` / `hmac.compare_digest`).
  2. Tolak request bila selisih `|now - timestamp| > 300 detik` (5 menit) guna mencegah *replay attack*.
  3. Verifikasi terhadap **raw request bytes** (sebelum JSON parse & re-stringify!).
- **Zero-Downtime Secret Rotation**: Dukung dua secret aktif bersamaan selama jendela transisi 24 jam dengan mengirimkan daftar signature dipisah spasi (`v1,<sig_old> v1,<sig_new>`).

## 2. Arsitektur Pengiriman Asinkron, Retry & Circuit Breaker
- **Transactional Outbox -> Queue -> Delivery Worker**: Simpan event di DB bersamaan transaksi bisnis, lalu worker asinkron mengirim HTTP POST dengan timeout ketat (`connectTimeout: 5s`, `responseTimeout: 10s`, **nonaktifkan auto-follow redirect 3xx**!).
- **Jadwal Exponential Backoff + Jitter**: Retry pada timeout, network error, `429`, dan `5xx` (jangan retry `400`/`401`/`403`/`404` kecuali `408`/`429`). Contoh jadwal 24 jam: `5s -> 1m -> 5m -> 30m -> 2h -> 6h -> 12h`.
- **Per-Endpoint Circuit Breaker**: Jika endpoint pelanggan gagal 100% selama > 24 jam atau 50x berturut-turut, tandai endpoint `DISABLED`, kirim email notifikasi ke pelanggan, dan sediakan tombol **Replay / Recover Failed Events** di dashboard.

## 3. Pertahanan SSRF Egress (Kritis!)
Pelanggan dapat mendaftarkan URL seperti `http://169.254.169.254/latest/meta-data/` atau domain yang memakai *DNS Rebinding* ke `127.0.0.1` / `10.0.0.0/8`!
- **Jangan hanya cek regex hostname!** Jalankan seluruh worker webhook melalui **Egress Proxy terisolasi** (mis. **Smokescreen** atau proxy khusus di VPC terpisah tanpa akses ke internal network/metadata service) yang memvalidasi IP hasil resolusi DNS tepat sebelum koneksi TCP dibuka dan memblokir seluruh RFC1918, loopback, link-local (`169.254.0.0/16`), dan IPv6 ULA/link-local.

```typescript
// Verifikasi sisi penerima: rawBody + constant-time + replay window
import crypto from "node:crypto";

export function verifyWebhook(rawBody: Buffer, id: string, ts: string, sigHeader: string, secret: Buffer): boolean {
  const now = Math.floor(Date.now() / 1000);
  if (Math.abs(now - Number(ts)) > 300) return false;
  const expected = crypto.createHmac("sha256", secret).update(`${id}.${ts}.${rawBody.toString("utf8")}`).digest("base64");
  return sigHeader.split(" ").some((part) => {
    const [, sig] = part.split(",");
    if (!sig) return false;
    const a = Buffer.from(expected), b = Buffer.from(sig);
    return a.length === b.length && crypto.timingSafeEqual(a, b);
  });
}
```

## 4. Standar Output
- Sajikan skema tabel `webhook_endpoints` + `webhook_deliveries`, kode signer & verifier (raw body + `timingSafeEqual` + timestamp check), jadwal retry & aturan circuit breaker, serta desain proteksi egress SSRF.
