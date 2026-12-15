---
name: durable-workflows-bullmq-temporal
title: BullMQ & Temporal Durable Execution Workflows
category: code
weight: 3
summary: Orkestrasi job asinkron dan workflow jangka panjang dengan BullMQ (Redis queues, flows, rate limits) dan Temporal (durable execution, saga, determinism, heartbeats).
triggers: bullmq, temporal.io, temporal workflow, durable execution, saga pattern, background job queue, redis queue, workflow activity
---

# BullMQ & Temporal Durable Execution Workflows

Ketika proses bisnis melibatkan banyak langkah eksternal (debit saldo -> pesan stok -> panggil ekspedisi -> kirim invoice -> tunggu 7 hari -> auto-complete), cron job dan `try/catch` biasa mudah meninggalkan state setengah jadi saat server crash. **BullMQ** dan **Temporal** menyelesaikan keandalan eksekusi pada tingkat kompleksitas berbeda.

## 1. Memilih BullMQ vs Temporal
- **BullMQ (Node.js/TypeScript di atas Redis)**: Sangat tepat untuk background jobs berkecepatan tinggi (kirim email, generate PDF, resize gambar, webhook retry, parent-child `FlowProducer` sederhana) dengan operasional ringan jika Redis sudah ada.
- **Temporal (Go/TS/Python/Java)**: Wajib dipilih untuk **Durable Workflows jangka panjang** (berjam-jam hingga berbulan-bulan), **Saga Pattern** dengan kompensasi otomatis, *human-in-the-loop approvals* (`Signals`), dan proses finansial/order yang menuntut riwayat audit deterministik lengkap.

## 2. BullMQ Produksi: Anti-Stalled & Redis Hygiene
- **Redis `maxmemory-policy: noeviction` WAJIB**: Jika Redis memakai `allkeys-lru`, Redis akan diam-diam menghapus metadata/lock job BullMQ dan menghancurkan integritas antrean!
- **Cleanup Otomatis**: Selalu set `removeOnComplete: { count: 1000, age: 86400 }` dan `removeOnFail: { count: 5000 }` agar Redis tidak OOM oleh jutaan riwayat job lama.
- **Concurrency & Stalled Jobs**: Jangan jalankan CPU-heavy task (parsing PDF/video) di event loop utama Worker BullMQ karena memblokir pembaruan `lockDuration` dan memicu *stalled job retry* ganda. Gunakan **Sandboxed Processor** (worker thread terpisah) atau naikkan `lockDuration`.

```typescript
// BullMQ Worker produksi dengan backoff, concurrency & graceful shutdown
const worker = new Worker("invoice-pdf", async (job) => {
  await generateAndUploadInvoice(job.data.invoiceId);
}, {
  connection: redisOpts, // maxRetriesPerRequest: null wajib untuk Worker!
  concurrency: 10,
  limiter: { max: 50, duration: 1000 },
});
process.on("SIGTERM", async () => { await worker.close(); process.exit(0); });
```

## 3. Temporal: Determinism, Activities & Saga Pattern
- **Aturan Emas Determinisme Workflow**: Kode di dalam *Workflow* dapat di-replay ulang dari Event History kapan saja. **DILARANG** memanggil `Math.random()`, `Date.now()`, HTTP call, atau baca DB langsung di dalam Workflow! Gunakan `workflow.sleep()`, `workflow.uuid4()`, dan pindahkan seluruh I/O ke **Activities**.
- **Activity Timeouts & Heartbeats**: Selalu set `startToCloseTimeout` (timeout 1 percobaan) dan `retryPolicy` (`nonRetryableErrorTypes` untuk error bisnis seperti `InsufficientFunds`). Untuk activity panjang (> 1 menit), panggil `heartbeat(progress)` agar crash worker terdeteksi dalam detik, bukan jam.
- **Saga Compensation**: Simpan daftar fungsi kompensasi (`compensations.push(() => refundPayment(id))`); jika langkah ke-3 gagal permanen, jalankan seluruh kompensasi secara terbalik (LIFO) di blok `catch`.
- **Workflow Versioning**: Saat mengubah alur workflow yang masih memiliki ribuan eksekusi aktif di produksi, gunakan `patched("v2-step")` atau **Worker Versioning** agar replay tidak melempar `NonDeterminismError`.

## 4. Failure Modes & Mitigasi
- **Non-Idempotent Activity**: Activity sukses menagih kartu kredit tapi worker mati sebelum melapor ke Temporal -> retry menagih 2x. Wajib kirim `workflowId + activityId` sebagai `Idempotency-Key` ke payment gateway!
- **Payload Terlalu Besar (> 2MB di Temporal / Redis)**: Jangan pernah menyimpan file/JSON raksasa di input job/workflow — simpan di S3/R2 dan kirim hanya object key/URI-nya.

## 5. Standar Output
- Berikan kode lengkap BullMQ (Queue + Worker + FlowProducer + graceful shutdown) atau Temporal (Workflow + Activity + RetryPolicy + Saga compensation), plus checklist konfigurasi Redis/Temporal Server.
