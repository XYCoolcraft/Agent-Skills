---
name: aws-s3-cloudfront-waf
title: AWS S3 Security, CloudFront CDN & AWS WAF
category: ops
weight: 3
summary: Pengamanan dan akselerasi aset/API dengan AWS S3 (OAC, lifecycle, encryption), CloudFront (cache policy, signed URL, Functions), dan AWS WAFv2.
triggers: aws s3, cloudfront, aws waf, origin access control, oac, s3 bucket policy, signed url cloudfront, wafv2
---

# AWS S3 Security, CloudFront CDN & AWS WAF

Kombinasi **S3 + CloudFront + AWS WAF** adalah fondasi distribusi konten statis, media privat, dan proteksi edge API. Kesalahan kecil pada bucket policy atau cache key dapat menyebabkan kebocoran data publik atau cache poisoning.

## 1. Hardening AWS S3 Produksi
- **Block Public Access**: Aktifkan keempat flag `BlockPublicAcls`, `IgnorePublicAcls`, `BlockPublicPolicy`, `RestrictPublicBuckets` di level akun dan bucket. Akses publik hanya melalui CloudFront memakai **Origin Access Control (OAC)** (menggantikan OAI lama yang tidak mendukung SSE-KMS).
- **Enkripsi & Integritas**: Aktifkan default encryption **SSE-KMS** dengan **S3 Bucket Keys** (menekan biaya panggilan KMS hingga 99%). Wajibkan TLS via bucket policy `Deny` bila `aws:SecureTransport: false`.
- **Versioning & Lifecycle**: Aktifkan Versioning + `AbortIncompleteMultipartUpload` (7 hari) agar sisa upload gagal tidak menyedot biaya tersembunyi. Transisikan objek dingin ke `Intelligent-Tiering` atau `Glacier Instant Retrieval` setelah 30–90 hari.
- **Object Lock (WORM)**: Untuk log audit atau arsip finansial, gunakan mode `Compliance` atau `Governance` agar ransomware yang mengambil alih credential pun tidak bisa menghapus objek.

## 2. Arsitektur CloudFront CDN & Cache Policy
- **Cache Key Minimal**: Jangan pernah meneruskan semua header (`*`) atau semua query string ke cache key — itu menghancurkan *cache hit ratio*. Gunakan **Cache Policy** terpisah dari **Origin Request Policy**:
  - Aset ber-hash (`/assets/app.a1b2c3.js`): `Cache-Control: public, max-age=31536000, immutable`.
  - HTML/SPA entry (`index.html`): `Cache-Control: public, max-age=60, stale-while-revalidate=300`.
- **Konten Privat**: Gunakan **CloudFront Signed Cookies** (untuk HLS/DASH banyak segmen) atau **Signed URLs** (untuk download satu berkas) dengan rotasi key pair via Key Groups.
- **CloudFront Functions vs Lambda@Edge**: Pakai **CloudFront Functions** (sub-ms, 1/6 biaya) untuk rewrite URL SPA, normalisasi header, dan security headers (`Strict-Transport-Security`, `Content-Security-Policy`, `X-Content-Type-Options`). Pakai **Lambda@Edge** hanya jika butuh network call atau ukuran kode > 10KB.

```javascript
// CloudFront Function (viewer-response): injeksi security headers ketat
function handler(event) {
  var h = event.response.headers;
  h['strict-transport-security'] = { value: 'max-age=63072000; includeSubDomains; preload' };
  h['x-content-type-options'] = { value: 'nosniff' };
  h['x-frame-options'] = { value: 'DENY' };
  h['referrer-policy'] = { value: 'strict-origin-when-cross-origin' };
  return event.response;
}
```

## 3. Proteksi Edge dengan AWS WAFv2
- **Scope CLOUDFRONT wajib di `us-east-1`**. Mulai rule baru dalam mode **Count** selama 24–72 jam sambil menganalisis log WAF di Athena/CloudWatch sebelum pindah ke **Block** agar tidak memblokir pengguna sah (false positive).
- **Layered Rule Groups**:
  1. **Rate-Based Rule**: Mis. blokir IP > 1.000 req/5 menit pada `/api/auth/*` atau `/checkout` (gunakan `ScopeDownStatement`).
  2. **AWSManagedRulesCommonRuleSet** + **AWSManagedRulesKnownBadInputsRuleSet** + **AWSManagedRulesSQLiRuleSet** (kecualikan rule `SizeRestrictions_BODY` khusus endpoint upload multipart jika diperlukan).
  3. **Custom Origin Header**: Sisipkan header rahasia `X-Origin-Verify` dari CloudFront ke ALB/Origin dan tolak request langsung ke origin tanpa header tersebut (cegah bypass WAF!).

```bash
# Invalidate hanya jalur kritis (1.000 jalur/bulan gratis; hindari /* berulang pada trafik tinggi)
aws cloudfront create-invalidation --distribution-id E1234567890 --paths "/index.html" "/manifest.json"
```

## 4. Standar Output
- Sajikan S3 Bucket Policy (OAC + TLS-only), CloudFront Cache/Origin Request Policy, konfigurasi WAFv2 (dengan urutan prioritas rule), dan perintah verifikasi `curl -I` untuk mengecek `x-cache: Hit from cloudfront`.
