---
name: prisma-drizzle-orm
title: Prisma & Drizzle ORM Production Engineering
category: code
weight: 3
summary: Pemodelan skema, migrasi aman, pencegahan N+1, transaksi, indexing, dan performa query tinggi pada Prisma dan Drizzle ORM.
triggers: prisma, drizzle, drizzle-orm, prisma schema, prisma migrate, orm typescript
---

# Prisma & Drizzle ORM Production Engineering

ORM memberikan type-safety yang kuat, tetapi abstraksi yang salah dapat menghasilkan query N+1, select kolom berlebih, atau connection pool exhaustion di serverless.

## 1. Desain Skema & Indeks
- **Explicit Indexes**: Selalu tambahkan index pada foreign key, kolom filter (`tenantId`, `status`), dan composite index yang mengikuti urutan *Equality → Sort → Range* (`@@index([tenantId, createdAt(sort: Desc)])` di Prisma atau `index('idx_...').on(t.tenantId, t.createdAt)` di Drizzle).
- **Tipe Data Akurat**: Gunakan `Decimal`/`numeric` atau integer minor-unit (`amountCents`/`amountIdr` BigInt/Int) untuk uang—jangan pernah `Float`. Gunakan `timestamptz` untuk seluruh waktu.
- **Soft Delete vs Audit**: Jika memakai `deletedAt`, pastikan unique constraint mendukungnya (partial unique index `WHERE deleted_at IS NULL` via raw SQL migration) agar email/slug yang dihapus dapat dipakai ulang.

## 2. Performa Query & Anti-N+1
- **Project Hanya Kolom Perlu**: Gunakan `select` eksplisit daripada mengambil seluruh kolom (terutama kolom `text`/`jsonb` besar atau `passwordHash`).
- **Hindari N+1**: Gunakan `include`/relational queries (`db.query.orders.findMany({ with: { items: true } })`) atau `JOIN` eksplisit di Drizzle daripada query di dalam loop `for`/`map`.
- **Keyset Pagination**: Untuk tabel besar, gunakan cursor/keyset pagination (`WHERE (created_at, id) < ($1, $2)`) ketimbang `OFFSET` besar yang memaksa database memindai dan membuang ribuan baris.
- **Raw SQL Escape Hatch**: Untuk agregasi kompleks, CTE, window functions, atau `INSERT ... ON CONFLICT DO UPDATE` massal, gunakan `sql` template tag (Drizzle) atau `$queryRaw` tagged template (Prisma)—selalu terparameterisasi untuk mencegah SQL injection.

## 3. Transaksi & Serverless Pooling
- Jaga transaksi (`$transaction` / `db.transaction`) tetap singkat; jangan jalankan pemanggilan HTTP/AI di dalam transaksi DB.
- Di lingkungan serverless (Vercel/Cloudflare/Lambda), pisahkan **pooled URL** (PgBouncer/Supavisor transaction mode) untuk runtime dan **direct URL** untuk menjalankan migrasi. Gunakan singleton client di dev agar hot-reload tidak menghabiskan koneksi.

## 4. Standar Output
- Tunjukkan definisi skema, query teroptimasi, serta catatan SQL yang dihasilkan dan migrasi aman untuk produksi.
