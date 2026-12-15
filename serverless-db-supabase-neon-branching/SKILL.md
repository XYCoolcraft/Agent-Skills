---
name: serverless-db-supabase-neon-branching
title: Supabase & Neon Serverless Postgres Branching & Pooling
category: data
weight: 3
summary: Operasional produksi Neon dan Supabase Postgres: copy-on-write database branching per PR, PgBouncer/Supavisor transaction pooling, RLS, dan cold-start tuning.
triggers: neon db, neon postgres, supabase branching, supavisor, pgbouncer transaction mode, serverless postgres, neonctl
---

# Supabase & Neon Serverless Postgres Branching & Pooling

**Neon** (storage-compute separated Postgres) dan **Supabase** membawa alur kerja modern ala Git ke database produksi melalui **Copy-on-Write Database Branching**, autoscaling compute, dan connection pooling terkelola (**Supavisor / PgBouncer**) yang krusial untuk arsitektur serverless/edge.

## 1. Connection Pooling: Transaction vs Session Mode
Workload serverless (Vercel Functions, Cloudflare Workers, AWS Lambda) membuka ratusan koneksi pendek bersamaan dan cepat menghabiskan `max_connections` Postgres.
- **Selalu gunakan Pooled URL (`-pooler` di Neon, port `6543` Supavisor di Supabase)** untuk aplikasi runtime dalam **Transaction Pooling Mode**.
- **Aturan Wajib Transaction Mode**:
  - Matikan atau sesuaikan *named prepared statements* di driver/ORM (di Prisma tambahkan `?pgbouncer=true`; di `pg` Node.js / `psycopg` gunakan protocol-level unnamed statements atau `prepare: false` pada `postgres.js`).
  - Jangan andalkan `SET LOCAL` di luar blok transaksi eksplisit (`BEGIN ... COMMIT`), dan jangan gunakan `LISTEN/NOTIFY` atau `advisory locks` session-level melalui transaction pooler.
- **Direct URL (Port `5432`)**: Wajib digunakan khusus untuk **CLI migrasi skema** (`prisma migrate deploy`, `drizzle-kit migrate`, `pg_dump`) agar advisory lock migrasi berjalan aman.

## 2. Database Branching Workflow untuk CI/CD & Preview PR
Neon memanfaatkan *Copy-on-Write* halaman storage sehingga membuat branch dari database 500GB selesai dalam **< 2 detik** tanpa menggandakan biaya storage!
- **Preview Environment per Pull Request**: Saat PR dibuka di GitHub Actions, buat branch DB terisolasi (`neonctl branches create --parent staging --name pr-412`), jalankan migrasi + E2E test di sana, lalu hapus otomatis saat PR ditutup (`neonctl branches delete pr-412`).
- **PII Anonymization**: Jangan pernah membuat preview branch developer langsung dari data `prod` berisi PII mentah! Buat branch `staging-sanitized` berkala yang sudah menjalankan skrip anonimisasi PII, lalu buat branch PR dari sana.
- **Instant Point-in-Time Restore**: Buat branch dari timestamp tepat sebelum bug migrasi terjadi (`--parent main --timestamp 2026-12-15T01:40:00Z`) untuk mengambil data yang terhapus tanpa merestore seluruh cluster!

```bash
# GitHub Actions: buat branch preview terisolasi & ambil pooled/direct connection string
neonctl branches create --project-id $NEON_PROJECT_ID --parent staging --name "pr-${PR_NUM}" --expires-at "+24h"
DIRECT_URL=$(neonctl connection-string "pr-${PR_NUM}" --project-id $NEON_PROJECT_ID)
POOLED_URL=$(neonctl connection-string "pr-${PR_NUM}" --project-id $NEON_PROJECT_ID --pooled)
```

## 3. Supabase Production Guardrails (RLS & Edge)
- **Wajib Aktifkan RLS (`ENABLE ROW LEVEL SECURITY`)** pada seluruh tabel di skema `public` yang terekspos PostgREST. Buat indeks pada kolom yang dipakai di ekspresi policy RLS (mis. `user_id`, `org_id`) agar evaluasi RLS tidak memicu Sequential Scan!
- Bungkus fungsi `auth.uid()` di dalam subquery `(SELECT auth.uid())` pada policy RLS agar Postgres mengevaluasinya sekali per query (InitPlan), bukan berulang per baris (bisa mempercepat query hingga 100x!).
- **Scale-to-Zero Cold Start (Neon)**: Di lingkungan produksi interaktif, matikan `suspend_timeout` (atau set `min_cu >= 1`) agar pengguna pertama setelah jeda tidak mengalami cold start 500ms–1.5s.

## 4. Failure Modes & Mitigasi
- **`prepared statement "s0" already exists` Error**: Aplikasi memakai prepared statements pada Transaction Pooler -> set `prepare: false` atau `?pgbouncer=true`.
- **Branch Sprawl & Compute Cost**: Preview branch PR lupa dihapus -> wajib gunakan `--expires-at` (Neon TTL) dan workflow cleanup `on: pull_request: [closed]`.

## 5. Standar Output
- Berikan konfigurasi dual connection string (`DATABASE_URL` pooled + `DIRECT_URL`), workflow GitHub Actions branching + cleanup, serta optimasi policy RLS dan indeksnya.
