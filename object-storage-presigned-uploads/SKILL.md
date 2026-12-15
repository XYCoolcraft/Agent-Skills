---
name: object-storage-presigned-uploads
title: Object Storage & Direct Multipart Presigned Uploads (S3/R2/GCS)
category: code
weight: 3
summary: Arsitektur upload file skala produksi ke S3/Cloudflare R2/GCS: direct presigned PUT/POST, multipart resumable upload, validasi MIME/ukuran/malware async, dan zero-egress R2.
triggers: presigned url, multipart upload, s3 upload, cloudflare r2, direct upload, file storage architecture, virus scan upload
---

# Object Storage & Direct Multipart Presigned Uploads (S3/R2/GCS)

Melewatkan upload berkas 50MB–5GB melalui server API aplikasi Anda (`multipart/form-data` ke Node/Python/Go) adalah anti-pattern klasik: ia menyedot RAM, mengikat worker selama puluhan detik, menggandakan biaya bandwidth, dan melanggar batas body proxy (Cloudflare 100MB / API Gateway 10MB).

## 1. Alur Direct-to-Storage Presigned Upload (3 Langkah Aman)
1. **Initiate (`POST /api/v1/uploads/init`)**: Klien mengirim metadata (`filename`, `mimeType`, `sizeBytes`, `sha256`). Server memvalidasi kuota tenant, tipe file yang diizinkan, batas ukuran, lalu membuat record DB `status = 'PENDING'` dengan object key acak UUID (JANGAN pernah pakai nama file mentah dari user sebagai S3 key — cegah path traversal & overwrite!) dan mengembalikan **Presigned PUT URL** ber-TTL pendek (`5–15 menit`).
2. **Direct Upload**: Klien mengunggah langsung ke S3/R2/GCS (dengan header `Content-Length`, `Content-Type`, dan `x-amz-checksum-sha256` yang **dikunci di dalam signature** sehingga user tidak bisa menyusupkan file 5GB memakai URL untuk file 2MB!).
3. **Complete & Verify (`POST /api/v1/uploads/complete` atau S3 Event Trigger)**: Server memanggil `HeadObject` untuk memverifikasi eksistensi & ukuran aktual, lalu memicu pipeline validasi asinkron.

## 2. Multipart Resumable Upload untuk File Besar (> 50–100MB)
- Pecah file di klien menjadi chunk `5MB–16MB` (minimum part S3 adalah 5MB kecuali part terakhir).
- Server memanggil `CreateMultipartUpload`, menerbitkan Presigned URL per `PartNumber` (paralel 3–5 chunk bersamaan, mendukung retry/resume per chunk jika sinyal putus), lalu menyelesaikan dengan `CompleteMultipartUpload` memakai daftar `{ PartNumber, ETag }`.
- **Wajib Lifecycle Rule**: Pasang aturan `AbortIncompleteMultipartUpload: { DaysAfterInitiation: 3 }` di bucket agar upload yang ditinggalkan pengguna tidak menumpuk biaya storage siluman selamanya!

```typescript
// Generate Presigned PUT URL terkunci Content-Length, Content-Type & Checksum (AWS SDK v3)
import { PutObjectCommand } from "@aws-sdk/client-s3";
import { getSignedUrl } from "@aws-sdk/s3-request-presigner";

const cmd = new PutObjectCommand({
  Bucket: process.env.UPLOADS_QUARANTINE_BUCKET,
  Key: `tenants/${tenantId}/${crypto.randomUUID()}`,
  ContentType: validatedMime,
  ContentLength: declaredBytes,
  ChecksumSHA256: clientSha256Base64,
});
const uploadUrl = await getSignedUrl(s3, cmd, {
  expiresIn: 600,
  signableHeaders: new Set(["content-type", "content-length", "x-amz-checksum-sha256"]),
});
```

## 3. Keamanan File Upload (Quarantine Bucket & Magic Bytes)
- **Pola Quarantine -> Clean Bucket**: Unggah seluruh file user ke bucket `uploads-quarantine` (tidak pernah diakses publik!). Worker asinkron (EventBridge/SQS) memverifikasi **Magic Bytes** (jangan percaya ekstensi `.jpg` atau header `Content-Type`!), memindai malware (**ClamAV** / GuardDuty Malware Protection), dan me-re-encode gambar/PDF (menghapus metadata EXIF GPS & payload polyglot) sebelum memindahkan file bersih ke bucket `uploads-clean`.
- **Anti-XSS saat Download**: Sajikan file unduhan dari **domain terpisah** (`files-usercontent.example.net`, bukan domain utama app!) dengan header `Content-Disposition: attachment` dan `X-Content-Type-Options: nosniff` agar file SVG/HTML berbahaya tidak pernah dapat mencuri cookie sesi domain utama.

## 4. Optimasi Biaya Storage (S3 vs Cloudflare R2)
- Jika trafik unduhan publik tinggi, pertimbangkan **Cloudflare R2** (S3-compatible API dengan **$0 egress fee**) untuk menghemat hingga 80–90% biaya transfer data dibanding S3 standar.

## 5. Standar Output
- Sajikan alur API 3-tahap + skema tabel `uploads`, kode presigned URL terkunci header/size/checksum, konfigurasi CORS bucket minimal + lifecycle rule, dan arsitektur Quarantine/Malware scan.
