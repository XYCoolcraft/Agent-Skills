---
name: multi-tenant-saas-isolation
title: Multi-Tenant SaaS Isolation, RLS & Noisy-Neighbor Control
category: code
weight: 3
summary: Arsitektur B2B multi-tenant SaaS: silo vs bridge vs pool, PostgreSQL Row-Level Security (RLS), tenant context propagation, isolasi cache/queue, dan kuota noisy neighbor.
triggers: multi-tenant, multitenant, saas isolation, row level security, rls postgres, tenant_id, noisy neighbor, b2b saas
---

# Multi-Tenant SaaS Isolation, RLS & Noisy-Neighbor Control

Insiden terburuk dalam B2B SaaS adalah **cross-tenant data leak** (Tenant A melihat invoice Tenant B karena satu query lupa menulis `WHERE tenant_id = ?`). Keamanan multi-tenant tidak boleh bergantung pada ingatan developer semata — harus ditegakkan di lapisan database, cache, storage, dan antrean.

## 1. Memilih Model Isolasi Data (Silo, Bridge, Pool)
- **Pool (Shared DB, Shared Schema + `tenant_id` + RLS)**: Paling hemat biaya dan mudah migrasi untuk ribuan tenant UMKM/startup. Wajib diperkuat dengan PostgreSQL **Row-Level Security (RLS)** sebagai *defense-in-depth*.
- **Bridge (Shared DB, Schema per Tenant)**: Cocok untuk puluhan–ratusan tenant, tetapi migrasi DDL dan catalog bloat Postgres mulai berat di atas ~500–1.000 skema.
- **Silo (Database / Cluster Dedicated per Enterprise Tenant)**: Wajib untuk pelanggan bank/pemerintahan dengan syarat residensi data, *Bring Your Own Key (BYOK)* KMS, atau SLA terisolasi. Desain aplikasi agar mendukung **hybrid routing** (tier Standard di Pool, tier Enterprise di Silo).

## 2. Pertahanan Lapisan Database: PostgreSQL RLS Wajib!
Jangan gunakan role `SUPERUSER` atau table owner dengan `BYPASSRLS` untuk koneksi aplikasi runtime! Buat role `app_runtime` khusus dan paksa RLS:
```sql
ALTER TABLE invoices ENABLE ROW LEVEL SECURITY;
ALTER TABLE invoices FORCE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation_policy ON invoices
  USING (tenant_id = current_setting('app.current_tenant_id', true)::uuid)
  WITH CHECK (tenant_id = current_setting('app.current_tenant_id', true)::uuid);
```
- **Transaction-Scoped Context (Aman dengan PgBouncer!)**: Pada setiap awal transaksi DB (di middleware/repository wrapper), eksekusi **`SELECT set_config('app.current_tenant_id', $1, true)`** (`is_local = true` agar otomatis ter-reset saat `COMMIT`/`ROLLBACK` sehingga koneksi pooled tidak pernah membocorkan tenant ke request berikutnya!).
- **Indeks Komposit**: Selalu taruh `tenant_id` sebagai kolom pertama pada semua indeks utama `(tenant_id, created_at DESC)` dan `(tenant_id, status)`.

## 3. Isolasi di Luar Database (Cache, S3, Search, Queue)
- **Redis Cache**: Wajib prefix setiap key dengan `t:{tenantId}:...` melalui wrapper client terpusat; jangan biarkan developer merangkai key mentah.
- **Object Storage (S3/R2)**: Gunakan prefix `tenants/{tenantId}/...` dan untuk tenant Enterprise terapkan IAM Session Policy / KMS key terpisah.
- **Noisy Neighbor Protection**:
  - Pasang **per-tenant rate limiting** (API RPS) dan **per-tenant concurrency cap** di background job queue agar satu tenant yang mengimpor 1 juta baris CSV tidak memblokir worker tenant lain!
  - Pasang `statement_timeout` (mis. `10s`) per transaksi agar query berat satu tenant tidak mengunci pool DB bersama.

## 4. Pengujian Otomatis Anti-Leak
- Tulis **Cross-Tenant Integration Test** wajib di CI: buat Tenant A dan Tenant B, autentikasi sebagai Tenant A, lalu pastikan `GET/PATCH/DELETE` terhadap ID milik Tenant B mengembalikan `404`/`403` dan tidak pernah mengembalikan baris milik B bahkan jika `WHERE` di aplikasi dihapus.

## 5. Standar Output
- Sajikan matriks keputusan Silo/Bridge/Pool, DDL PostgreSQL RLS + `FORCE ROW LEVEL SECURITY` + non-superuser role, pola middleware `set_config(..., true)` yang aman untuk PgBouncer, dan checklist isolasi Redis/S3/Queue.
