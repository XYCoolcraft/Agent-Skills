---
name: audit-logging-soc2-iso27001
title: Tamper-Evident Audit Logging & Compliance (SOC 2 / ISO 27001)
category: security
weight: 4
summary: Desain sistem audit log tahan manipulasi untuk kepatuhan SOC 2 & ISO 27001: skema 5W1H, cryptographic hash chaining, WORM S3 Object Lock, dan pemisahan log aplikasi.
triggers: audit log, audit trail, soc2, soc 2, iso 27001, tamper evident, worm storage, compliance logging
---

# Tamper-Evident Audit Logging & Compliance (SOC 2 / ISO 27001)

Log debug aplikasi (`console.log` / stdout) **bukanlah Audit Log**. Untuk lolos audit **SOC 2 Type II**, **ISO 27001 (A.8.15)**, atau audit perbankan/OJK, organisasi wajib memiliki jejak audit terstruktur, lengkap, tidak dapat diubah (*tamper-evident/immutable*), dan terisolasi dari akses admin aplikasi biasa.

## 1. Skema Audit Event Standar (5W + 1H + Diff)
Setiap aksi sensitif (login, gagal login, perubahan RBAC/role, ekspor data, perubahan konfigurasi pembayaran, penghapusan entitas, akses admin/impersonation) wajib mencatat payload terstruktur:
```json
{
  "event_id": "01JFK8Z9Q2M4X...",
  "occurred_at": "2026-12-15T06:30:12.482Z",
  "tenant_id": "t_9821",
  "actor": { "id": "u_441", "type": "user", "email": "ops@acme.id", "impersonated_by": null },
  "action": "rbac.role.updated",
  "resource": { "type": "user", "id": "u_772" },
  "outcome": "SUCCESS",
  "context": { "ip": "203.0.113.45", "user_agent": "Mozilla/5.0...", "request_id": "req_abc123" },
  "changes": { "before": { "role": "viewer" }, "after": { "role": "admin" } },
  "prev_hash": "e3b0c44298fc1c14...",
  "entry_hash": "9f86d081884c7d65..."
}
```
- **Zero Secrets di Audit Log**: Wajib redaksi password, API key, token sesi, CVV kartu, dan data sensitif mentah sebelum log ditulis.

## 2. Arsitektur Tamper-Evident & Immutability (WORM)
- **Append-Only Role**: Kredensial database aplikasi hanya diberi hak `INSERT` dan `SELECT` pada tabel `audit_logs` — **cabut total `UPDATE` dan `DELETE`**!
- **Cryptographic Hash Chaining**: Setiap entri menyimpan `entry_hash = SHA256(prev_hash || canonical_json(event))` per tenant/partisi, dan secara berkala (tiap jam) anchor root hash ke KMS/external ledger sehingga penghapusan atau pengeditan 1 baris di tengah langsung terdeteksi oleh skrip verifikasi.
- **Cross-Account Immutable Archive (WORM)**: Alirkan salinan audit log dalam hitungan menit ke **Akun AWS/GCP Security Terpisah** di S3 Bucket dengan **S3 Object Lock (`COMPLIANCE` mode)** (retensi 1–7 tahun sesuai regulasi) — bahkan root/admin akun produksi tidak bisa menghapus bukti forensik!

## 3. Kontrol Kunci SOC 2 & ISO 27001 yang Sering Gagal Audit
- **Sinkronisasi Waktu (NTP/Chrony)**: Seluruh server wajib memakai UTC dengan NTP tersinkronisasi agar kronologi lintas sistem akurat.
- **Administrative & Infrastructure Audit Trail**: Jangan hanya log aplikasi! Wajib aktifkan **AWS CloudTrail** (multi-region + Log File Validation), **Kubernetes Audit Logs**, **PostgreSQL `pgaudit`**, dan log perubahan GitHub/CI-CD (branch protection + PR approval).
- **Evidence Automation**: Simpan bukti review akses kuartalan, hasil vulnerability scan, dan pengujian DR dalam repositori bukti terindeks agar audit Type II tidak mengganggu sprint engineering.

## 4. Failure Modes & Mitigasi
- **Audit Write Gagal Diam-Diam**: Jika pencatatan audit pada aksi finansial/izin gagal, putuskan secara eksplisit: **fail-closed** (batalkan transaksi dalam DB yang sama via *transactional outbox* untuk aksi kritis) atau antrekan ke local WAL buffer dengan alert kritis.
- **Tabel `audit_logs` Membengkak Menjatuhkan DB Utama**: Gunakan range partitioning bulanan dan pindahkan partisi > 90 hari ke Parquet/S3 Object Lock + Athena/ClickHouse untuk query historis.

## 5. Standar Output
- Sajikan skema JSON + DDL tabel terpartisi append-only, fungsi hash-chaining + skrip verifier, konfigurasi S3 Object Lock WORM, dan matriks pemetaan event wajib untuk SOC 2 / ISO 27001.
