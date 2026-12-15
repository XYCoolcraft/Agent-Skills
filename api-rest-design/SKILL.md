---
name: api-rest-design
title: Desain API (REST/OpenAI-kompatibel) & dokumentasi
category: code
weight: 2
summary: Resource, versi, paginasi, idempotensi, galat, rate limit, streaming SSE, OpenAPI.
triggers: api design, desain api, rest api, openapi, swagger, endpoint, api publik, public api, webhook, sse streaming, server-sent events, pagination, paginasi, rate limit, dokumentasi api
---
# Desain API REST & Kontrak Layanan Produksi

Rancang API yang konsisten, mudah diprediksi, aman untuk perubahan jangka panjang, dan nyaman dikonsumsi oleh frontend, mobile, maupun integrasi pihak ketiga.

## 1. Penamaan Resource, Metode & Versioning
- Gunakan kata benda jamak huruf kecil dengan tanda hubung: `/v1/orders`, `/v1/orders/{id}/items`. Hindari kata kerja di URL (`/v1/getUsers`); gunakan sub-resource aksi hanya untuk operasi non-CRUD (`/v1/orders/{id}/cancel`).
- Semantik HTTP ketat:
  - `GET` (aman, idempoten, cacheable)
  - `POST` (membuat resource baru → `201 Created` + header `Location`)
  - `PUT` (penggantian penuh, idempoten) / `PATCH` (pembaruan parsial)
  - `DELETE` (menghapus, idempoten → `204 No Content` atau `200 OK`)
- Terapkan versioning sejak hari pertama (`/v1/...`). Perubahan aditif (field opsional baru) tidak memecah versi; perubahan hapus/rename/ubah tipe wajib versi baru dengan header `Deprecation` dan `Sunset`.

## 2. Amplop Respons, Paginasi & Penyaringan
- Konsisten pada format JSON (pilih `camelCase` atau `snake_case` secara seragam di seluruh API) dan timestamp ISO-8601 UTC (`2026-12-14T13:30:00Z`).
- **Paginasi berbasis cursor** (lebih stabil & cepat daripada offset untuk data bergerak):
  ```json
  { "data": [...], "page": { "nextCursor": "eyJpZCI6MTAwfQ", "hasMore": true, "limit": 20 } }
  ```
- Dukung filter dan sort eksplisit dengan allowlist kolom (`?status=paid&sort=-created_at&limit=20`), batasi `limit` maksimum (mis. 100).

## 3. Format Galat Terstandar (RFC 9457 / Problem Details)
Jangan mengembalikan string error acak atau `200 OK` berisi `{ error: ... }`:
```json
{
  "type": "https://api.example.com/errors/validation-failed",
  "title": "Validasi input gagal",
  "status": 422,
  "code": "VALIDATION_ERROR",
  "requestId": "req_01J9XYZ",
  "errors": [{ "field": "email", "message": "Format email tidak valid" }]
}
```
Peta status tepat: `400` sintaks rusak, `401` belum autentikasi, `403` tidak berwenang, `404` tidak ditemukan, `409` konflik/duplikat, `422` validasi semantik gagal, `429` rate limit terlampaui, `500/503` kesalahan server.

## 4. Idempotensi, Rate Limit, Webhook & SSE Streaming
- **Idempotensi**: untuk `POST` transaksi/pembayaran/order, terima header `Idempotency-Key` dan simpan respons hasil selama ≥ 24 jam agar retry jaringan tidak menggandakan transaksi.
- **Rate Limit**: kirim header `RateLimit-Limit`, `RateLimit-Remaining`, `RateLimit-Reset`, dan `Retry-After` saat `429`.
- **SSE Streaming**: header `Content-Type: text/event-stream`, `Cache-Control: no-cache`, `X-Accel-Buffering: no`, kirim heartbeat komentar `: ping

` tiap 15–25 detik, dan akhiri dengan event selesai yang jelas.
- **Webhook**: tanda tangani payload dengan HMAC-SHA256 (`X-Signature` + timestamp anti-replay 5 menit), validasi dengan `timingSafeEqual`, dan proses secara asinkron (kembalikan `200` cepat).

## 5. Dokumentasi OpenAPI & Verifikasi
- Sediakan spesifikasi OpenAPI 3.1 lengkap dengan contoh request/response nyata, skema error, dan contoh `curl`.
- Verifikasi kontrak: uji status code, validasi payload rusak, auth/permission, idempotency replay, dan batas paginasi.
