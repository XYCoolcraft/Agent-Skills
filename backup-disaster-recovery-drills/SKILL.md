---
name: backup-disaster-recovery-drills
title: Backup Strategy & Disaster Recovery (RPO/RTO) Drills
category: ops
weight: 4
summary: Desain backup tahan ransomware (aturan 3-2-1-1-0) dan pengujian Disaster Recovery (RPO/RTO): PITR database, immutable cross-region backup, restore automation, dan DR game days.
triggers: disaster recovery, backup drill, rpo rto, 3-2-1 backup, pitr restore, immutable backup, ransomware recovery, dr plan
---

# Backup Strategy & Disaster Recovery (RPO/RTO) Drills

**Backup yang tidak pernah diuji restore-nya bukanlah backup — melainkan harapan.** Banyak perusahaan menemukan saat krisis (ransomware, salah `DROP TABLE`, atau outage region) bahwa dump backup mereka 0 byte, kunci enkripsinya hilang, atau proses restore memakan waktu 18 jam padahal SLA menuntut 1 jam.

## 1. Menetapkan RPO, RTO & Aturan 3-2-1-1-0
- **RPO (Recovery Point Objective)**: Maksimal data yang boleh hilang (mis. `5 menit` untuk fintech -> butuh WAL/Binlog archiving kontinu + PITR; `24 jam` untuk CMS -> nightly snapshot cukup).
- **RTO (Recovery Time Objective)**: Maksimal durasi layanan boleh mati hingga pulih penuh (menentukan strategi: *Backup & Restore* jam-an, *Pilot Light* 15–30 menit, *Warm Standby* 5–10 menit, atau *Multi-Region Active-Active* < 1 menit).
- **Aturan 3-2-1-1-0 Modern**:
  - **3** salinan data (1 produksi + 2 backup).
  - **2** media/lokasi penyimpanan berbeda.
  - **1** salinan offsite / **cross-region & cross-account** terpisah!
  - **1** salinan **Immutable / Air-Gapped** (S3 Object Lock `COMPLIANCE` / GCP Bucket Lock) sehingga attacker yang memegang akses admin produksi tidak bisa menghapus backup.
  - **0** error pada hasil uji restore otomatis berkala.

## 2. Praktik Backup Database & State yang Benar
- **PostgreSQL / MySQL**: Jangan hanya mengandalkan `pg_dump` / `mysqldump` harian untuk database > 20GB (restore lambat & RPO 24 jam). Gunakan physical basebackup + continuous WAL/Binlog archiving (**pgBackRest**, **WAL-G**, atau Managed RDS/Cloud SQL Automated PITR) ke bucket immutable lintas region.
- **Jangan Lupakan State Non-Database**: Sertakan backup deklaratif untuk: konfigurasi IaC/Terraform, Secrets (KMS/Vault Raft snapshot terenkripsi), Object Storage (S3 Cross-Region Replication + Versioning), DNS Zone export, dan container images di registry kedua.
- **Kunci Enkripsi Terpisah**: Jika backup dienkripsi dengan KMS key di akun/region yang sama dan region itu mati, backup tidak bisa didekripsi! Gunakan **Multi-Region KMS Key** atau replikasi kunci ke akun DR terpisah.

## 3. Otomasi Uji Restore & DR Drill Berkala
```bash
# Contoh verifikasi restore otomatis mingguan (cron/CI di sandbox DR terisolasi)
# 1. Restore snapshot/PITR terbaru ke instance sementara dr-verify-<date>
# 2. Jalankan smoke-check integritas baris & schema checksum
psql "$DR_VERIFY_URL" -c "SELECT count(*) AS users_cnt, max(created_at) AS latest_tx FROM transactions;"
# 3. Catat durasi aktual (Actual RTO) & lag data (Actual RPO) ke metrik Prometheus/log audit
# 4. Hapus instance sementara agar biaya tidak membengkak
```
- **Jadwal Drill**: Uji restore otomatis tiap minggu (verifikasi checksum & waktu), dan jalankan **Full DR Failover Drill** (termasuk DNS cutover & smoke test E2E) minimal setiap 6 bulan.

## 4. Failure Modes & Mitigasi
- **Logical Corruption Ikut Tereplikasi**: Read replica langsung menyalin perintah `DELETE FROM users` tanpa `WHERE` dalam milidetik! Replica adalah untuk High Availability (HA), **bukan pengganti Backup/PITR**!
- **Credential & Runbook Bergantung pada Sistem yang Mati**: Jika dokumentasi DR hanya ada di Notion/Confluence internal yang ikut down atau butuh VPN kantor yang mati, tim lumpuh. Simpan salinan runbook DR offline/terpisah + daftar kontak darurat.

## 5. Standar Output
- Sajikan matriks tier RPO/RTO & arsitektur DR sesuai anggaran, desain 3-2-1-1-0 + enkripsi lintas akun, skrip otomasi verifikasi restore, dan runbook langkah-demi-langkah DR Failover & Failback.
