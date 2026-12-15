---
name: legacy-migration-strangler
title: Legacy System Migration & Zero-Downtime Cutover
category: code
weight: 3
summary: Strategi migrasi sistem legacy tanpa downtime: Strangler Fig, Expand-and-Contract schema DB, dual-write, shadow traffic, dan rollback aman.
triggers: legacy migration, strangler fig, zero downtime migration, migrasi database, expand and contract, dual write, migrasi sistem lama
---

# Legacy System Migration & Zero-Downtime Cutover

Membuang sistem lama dan menulis ulang semuanya sekaligus (*Big Bang Rewrite*) hampir selalu terlambat, melebihi anggaran, dan membawa regresi bisnis. Gunakan migrasi inkremental yang terukur dan selalu dapat di-rollback.

## 1. Strangler Fig Pattern (Aplikasi)
1. **Karakterisasi & Golden Tests**: Sebelum menyentuh kode legacy, pasang characterization test / rekaman kontrak HTTP di boundary luar untuk menangkap perilaku aktual (termasuk quirk bisnis lama).
2. **Routing Proxy / Facade**: Tempatkan reverse proxy / API gateway di depan sistem lama. Pindahkan satu slice domain berisiko rendah lebih dulu (mis. read-only catalog atau notifikasi).
3. **Shadow Traffic / Dark Launch**: Gandakan request produksi secara asinkron ke layanan baru (tanpa mengembalikan responsnya ke user), bandingkan diff hasil & latency hingga 99.9%+ identik.
4. **Canary Cutover**: Alihkan trafik bertahap (1% → 10% → 50% → 100%) dengan feature flag yang bisa dikembalikan dalam detik.

## 2. Expand-and-Contract (Database Tanpa Downtime)
Jangan pernah langsung melakukan `RENAME COLUMN`, `ALTER COLUMN TYPE` blocking, atau `DROP COLUMN` saat versi aplikasi lama masih berjalan:
1. **Expand**: Tambah kolom/tabel baru yang nullable, deploy kode yang membaca lama+baru dan menulis ke keduanya (dual-write).
2. **Backfill**: Jalankan migrasi data historis dalam batch kecil (mis. 1.000–5.000 baris per transaksi dengan sleep singkat) agar tidak memicu lock panjang, replication lag, atau lonjakan WAL/IOPS.
3. **Verify**: Jalankan skrip rekonsiliasi checksum/count antara sumber lama dan baru hingga zero discrepancy.
4. **Switch Read**: Alihkan pembacaan ke skema baru; pantau error rate selama minimal satu siklus bisnis penuh.
5. **Contract**: Hentikan penulisan ke kolom lama, lalu hapus kolom/tabel lama pada rilis berikutnya.

## 3. Standar Output
- Sajikan rencana migrasi bertahap (Phase 1..N) lengkap dengan kriteria Go/No-Go tiap fase, perintah verifikasi data, dan prosedur rollback instan jika terjadi anomali.
