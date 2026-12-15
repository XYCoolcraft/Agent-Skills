---
name: postgres-ha-replication-backup
title: PostgreSQL High Availability, Replication & PITR Backup
category: data
weight: 4
summary: Arsitektur PostgreSQL High Availability produksi: streaming replication, Patroni/etcd failover, WAL archiving, PITR (pgBackRest), dan disaster recovery.
triggers: postgres replication, patroni, pgbackrest, pitr backup, wal archiving, postgres failover, high availability database
---

# PostgreSQL High Availability, Replication & PITR Backup

Backup yang tidak pernah diuji restore-nya bukanlah backup—melainkan harapan palsu. Sistem database produksi wajib mendefinisikan **RPO** (maksimal data boleh hilang) dan **RTO** (maksimal waktu pemulihan).

## 1. Backup Andal: Logical vs Physical PITR
- **`pg_dump` (Logical)**: Cocok hanya untuk DB kecil (< 20–50 GB) atau migrasi lintas major version. Tidak mendukung pemulihan ke detik tertentu (*Point-in-Time Recovery*).
- **Physical Backup + WAL Archiving (`pgBackRest` / `WAL-G` / `Barman`)**: Wajib untuk produksi serius. Menyimpan base backup + aliran segmen WAL terkompresi & terenkripsi ke S3/R2/GCS sehingga bisa mengembalikan database tepat ke 1 detik sebelum kecelakaan `DELETE FROM users` tanpa `WHERE`!
- **Uji Restore Otomatis**: Jadwalkan restore drill bulanan ke instance staging terisolasi dan verifikasi integritas tabel + waktu pemulihan aktual.

## 2. Streaming Replication & Automated Failover
- Gunakan **Replication Slots** (dengan batas `max_slot_wal_keep_size` agar disk primary tidak pernah penuh total jika replica mati lama!).
- **Cegah Split-Brain**: Jangan menulis skrip bash failover sendiri! Gunakan **Patroni + etcd/Consul** (memakai distributed consensus leader lock + watchdog) atau layanan managed (Cloud SQL / RDS / Supabase HA) dengan PgBouncer/HAProxy untuk routing trafik baca-tulis otomatis.
- Pahami trade-off `synchronous_commit`: `on` / `remote_write` / `remote_apply` (RPO ≈ 0, latensi write naik sesuai RTT antar AZ) vs `async` (latensi rendah, risiko kehilangan beberapa milidetik transaksi terakhir saat primary hancur mendadak).

## 3. Monitoring Kesehatan Replikasi
- Pantau `pg_stat_replication` (`write_lag`, `flush_lag`, `replay_lag`), ukuran direktori `pg_wal`, rasio `dead_tuples` / autovacuum freeze age (`age(datfrozenxid)` untuk mencegah transaction ID wraparound!), dan status archiving di `pg_stat_archiver`.

## 4. Standar Output
- Sajikan arsitektur HA sesuai target RPO/RTO, konfigurasi `pgbackrest.conf` / `postgresql.conf` esensial, dan runbook langkah-demi-langkah simulasi PITR restore.
