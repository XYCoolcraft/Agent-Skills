---
name: blue-green-canary-db-rollouts
title: Blue-Green, Canary & Zero-Downtime Database Rollouts
category: ops
weight: 4
summary: Strategi deployment tanpa downtime: Argo Rollouts/ALB Canary analisis metrik otomatis, Blue-Green cutover, dan pola Expand-and-Contract untuk migrasi database aman.
triggers: blue green deployment, canary deployment, zero downtime migration, expand and contract, argo rollouts, online migration, rollback database
---

# Blue-Green, Canary & Zero-Downtime Database Rollouts

Deployment aplikasi Blue-Green atau Canary akan tetap menjatuhkan produksi jika Anda menjalankan `ALTER TABLE users RENAME COLUMN name TO full_name` secara langsung! Selama fase transisi, **versi kode lama (v1) dan baru (v2) berjalan bersamaan terhadap database yang sama** — sehingga kompatibilitas mundur skema wajib dijaga.

## 1. Pola Expand-and-Contract (Zero-Downtime DB Migration)
Setiap perubahan skema *breaking* (rename kolom, ubah tipe data, split tabel, tambah `NOT NULL`) WAJIB dipecah menjadi **3–4 release terpisah**:
1. **Expand**: Tambah kolom baru `full_name NULL` (tanpa lock tabel!). Di PostgreSQL, `ADD COLUMN ... DEFAULT ...` sudah instan sejak PG 11, dan selalu gunakan `CREATE INDEX CONCURRENTLY` agar tidak memblokir tulis (`ACCESS EXCLUSIVE` lock).
2. **Dual-Write & Backfill**: Deploy kode v2 yang menulis ke `name` DAN `full_name` (membaca dari `COALESCE(full_name, name)`). Jalankan job backfill bertahap (batch 1.000–5.000 baris + sleep 50ms agar tidak memicu replication lag atau autovacuum stall).
3. **Verify & Switch Read**: Tambahkan `CHECK (full_name IS NOT NULL) NOT VALID`, lalu `VALIDATE CONSTRAINT` (hanya mengambil `SHARE UPDATE EXCLUSIVE` lock, tidak memblokir baca/tulis!). Deploy v3 yang hanya membaca/menulis `full_name`.
4. **Contract**: Setelah v2 tidak lagi berjalan dan jendela rollback lewat, hapus kolom lama `name`.

```sql
-- Selalu set lock_timeout & statement_timeout pada setiap skrip migrasi produksi!
SET lock_timeout = '3s';
SET statement_timeout = '30s';
ALTER TABLE users ADD COLUMN IF NOT EXISTS full_name TEXT;
-- Buat indeks di luar transaksi DDL agar tidak memblokir trafik:
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_users_full_name ON users (full_name);
```

## 2. Canary & Blue-Green Application Rollouts
- **Blue-Green**: Menyiapkan lingkungan Green identik (100% kapasitas), menjalankan smoke test pada preview URL, lalu memindahkan 100% trafik di Load Balancer sekaligus. Rollback instan (< 5 detik) cukup menggeser LB kembali ke Blue—tapi butuh kapasitas compute 2x sementara.
- **Canary Progressive Delivery (Argo Rollouts / Flagger / ALB Weighted)**: Geser trafik bertahap `5% (5m) -> 20% (10m) -> 50% (10m) -> 100%` dengan **Automated Canary Analysis (ACA)** terhadap metrik Prometheus/Datadog (`error_rate < 0.5%`, `p99_latency < 300ms`). Jika metrik melanggar ambang batas, controller langsung melakukan **auto-abort & rollback** ke versi stabil!

## 3. Graceful Shutdown & Connection Draining
Pastikan tidak ada error `502 Bad Gateway` saat pod lama dimatikan:
- Pasang `preStop: { exec: { command: ["sleep", "10"] } }` di Kubernetes agar kube-proxy/ALB selesai menghapus endpoint pod dari pool sebelum SIGTERM menutup listener HTTP.
- Tangkap `SIGTERM` di aplikasi: hentikan penerimaan koneksi baru (`server.close()`), selesaikan request aktif, tutup DB/Redis pool, lalu exit `0`.

## 4. Failure Modes & Mitigasi
- **Lock Queue Pile-Up di PostgreSQL**: `ALTER TABLE` menunggu transaksi baca panjang selesai, dan sementara ia menunggu, **seluruh query `SELECT/INSERT` baru antre di belakangnya** hingga situs lumpuh! Wajib pakai `SET lock_timeout = '3s'` + retry loop di skrip migrasi!
- **Stateful / Sticky Session Putus**: Gunakan session store eksternal (Redis/JWT) dan pastikan format serialisasi cache/session kompatibel mundur antara v1 dan v2.

## 5. Standar Output
- Sajikan rencana migrasi multi-fase *Expand-and-Contract* lengkap dengan SQL aman (`lock_timeout`, `CONCURRENTLY`, `NOT VALID`), konfigurasi Argo Rollouts/ALB Canary + AnalysisTemplate, dan checklist verifikasi rollback.
