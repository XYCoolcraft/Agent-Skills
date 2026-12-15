---
name: concurrency-async-patterns
title: Concurrency, Parallelism & Async Patterns
category: code
weight: 3
summary: Penanganan race condition, deadlock, lock contention, worker pool, structured concurrency, dan konsistensi data paralel di backend & systems.
triggers: concurrency, race condition, deadlock, worker pool, mutex, semaphore, async await parallel, thread safety, optimistic lock
---

# Concurrency, Parallelism & Async Patterns

Bug konkurensi adalah jenis bug termahal karena sering lolos di lokal lalu merusak data di produksi. Desain alur paralel selalu dimulai dari model kepemilikan state dan batas sumber daya.

## 1. Aturan Emas Konkurensi
- **Bounded Concurrency**: Jangan pernah menjalankan `Promise.all(items.map(...))` atau spawn goroutine/thread tanpa batas atas array ukuran dinamis. Selalu gunakan semaphore, worker pool, atau batch concurrency limit (mis. `p-limit`, `errgroup.SetLimit`, `asyncio.Semaphore`).
- **Structured Concurrency & Cancellation**: Setiap tugas paralel wajib terikat pada `context.Context` / `AbortController` / `CancellationToken` dengan deadline jelas agar tidak terjadi goroutine/task leak saat caller membatalkan request.
- **Hindari Shared Mutable State**: Lebih baik berbagi data lewat message passing (channel/queue) atau struktur immutable daripada mengunci objek bersama.

## 2. Pencegahan Race Condition & Deadlock
- **Check-Then-Act Atomicity**: Pola `if (balance >= amount) { balance -= amount }` tanpa penguncian adalah bug klasik (TOCTOU). Selesaikan di level database dengan:
  - *Atomic conditional update*: `UPDATE wallets SET balance = balance - $1 WHERE id = $2 AND balance >= $1 RETURNING balance`.
  - *Optimistic Locking*: kolom `version` dengan `WHERE id = $1 AND version = $2` dan retry terbatas.
  - *Pessimistic Locking*: `SELECT ... FOR UPDATE` (atau `FOR UPDATE SKIP LOCKED` untuk job queue).
- **Deadlock Prevention**: Jika harus mengambil lebih dari satu lock, kunci selalu dalam **urutan deterministik** (mis. sort `account_id` ascending sebelum `FOR UPDATE`). Hindari melakukan network call/HTTP request saat masih memegang database transaction atau mutex!

## 3. Distributed Locking & Fencing
- Distributed lock (Redis Redlock/SET NX PX, Postgres Advisory Lock, etcd lease) tidak 100% kebal terhadap GC pause atau clock drift.
- Untuk operasi kritis (pembayaran, alokasi stok), kombinasikan lock dengan **fencing token** (monotonically increasing number) atau constraint unik di database sebagai garis pertahanan terakhir.

## 4. Standar Output
- Identifikasi secara eksplisit jendela interleaving (Timeline Thread A vs Thread B) yang memicu bug.
- Berikan solusi yang bebas unbounded spawn, mendukung timeout/cancellation, dan menyertakan cara mengujinya (mis. `go test -race`, stress test paralel 50 concurrent requests).
