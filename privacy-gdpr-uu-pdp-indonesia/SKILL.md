---
name: privacy-gdpr-uu-pdp-indonesia
title: Data Privacy Engineering (GDPR & UU PDP No. 27/2022 Indonesia)
category: security
weight: 4
summary: Implementasi teknis privasi data sesuai UU PDP No. 27/2022 Indonesia dan GDPR: klasifikasi data spesifik, consent ledger, DSAR/Right to Erasure, crypto-shredding, dan breach 3x24 jam.
triggers: uu pdp, gdpr, data privacy, right to erasure, dsar, crypto shredding, consent management, pii encryption, perlindungan data pribadi
---

# Data Privacy Engineering (GDPR & UU PDP No. 27/2022 Indonesia)

**UU No. 27 Tahun 2022 tentang Pelindungan Data Pribadi (UU PDP)** di Indonesia dan **GDPR** di Uni Eropa bukan sekadar dokumen kebijakan privasi dari tim legal—keduanya menuntut arsitektur rekayasa perangkat lunak konkret (*Privacy by Design & Default*) agar hak subjek data dapat dipenuhi otomatis tanpa merusak integritas sistem.

## 1. Klasifikasi Data & Enkripsi Berlapis
- **Data Pribadi Umum** (nama, email, nomor HP, IP) vs **Data Pribadi Spesifik / Sensitif** (UU PDP Pasal 4: data kesehatan, biometrik, genetika, catatan kejahatan, data anak, **data keuangan pribadi**, dll.).
- **Data Minimization & Envelope Encryption**: Hanya kumpulkan kolom yang memiliki dasar pemrosesan sah. Enkripsi kolom sensitif (NIK, NPWP, rekening, rekam medis) di level aplikasi dengan **Envelope Encryption (DEK per-tenant/per-user dibungkus KEK di KMS/Vault)** dan gunakan *blind index* (`HMAC-SHA256(pepper, normalized_nik)`) bila kolom tersebut perlu dicari exact-match tanpa membuka plaintext!

## 2. Consent Ledger & Purpose Limitation
- Simpan setiap persetujuan pengguna secara immutable dalam tabel `consent_records` berisi: `user_id`, `purpose_code` (mis. `marketing_email`, `credit_scoring`), `policy_version`, `granted_at`, `revoked_at`, `source_ip`, dan `proof_hash`.
- **Granular & Dapat Dicabut Semudah Diberikan**: Jangan bundel persetujuan marketing dengan syarat layanan utama; saat `revoked_at` terisi, publikasikan event ke seluruh sistem downstream (CRM, email blast, analytics) dalam hitungan menit.

## 3. Memenuhi Hak Subjek Data (DSAR, Portability & Erasure)
UU PDP menetapkan batas waktu ketat (**3x24 jam** sejak permintaan diterima untuk pembaruan/penghapusan/penarikan persetujuan tertentu, dan **3x24 jam** notifikasi tertulis untuk insiden kegagalan pelindungan data pribadi!):
- **Automasi DSAR Export**: Bangun job asinkron yang mengumpulkan data pengguna lintas layanan menjadi arsip JSON/CSV terenkripsi dengan tautan unduh presigned ber-TTL pendek (24 jam).
- **Right to Erasure vs Retensi Hukum (Pajak/Fintech)**: Data transaksi/faktur pajak yang wajib disimpan 5–10 tahun menurut UU Perpajakan/OJK tidak boleh dihapus mentah-mentah. Solusi teknis: **Anonymization / Pseudonymization** (hapus nama/email/HP/alamat di profil dan ganti referensi menjadi `deleted_user_<hash>`) sambil menjaga integritas nominal ledger.
- **Crypto-Shredding untuk Backup & Event Log Immutable**: Bagaimana menghapus data pengguna yang sudah masuk ke backup S3 atau Kafka log? Enkripsi PII pengguna dengan kunci khusus per-subjek (`user_dek_id`); saat permintaan penghapusan dieksekusi, **musnahkan DEK pengguna tersebut di KMS/Vault** sehingga seluruh salinan di arsip/backup otomatis menjadi ciphertext tak terbaca selamanya!

## 4. Transfer Data Lintas Batas & Kesiapan Insiden 3x24 Jam
- **Data Map / RoPA (Record of Processing Activities)**: Pelihara inventaris otomatis (kode/YAML di repo) seluruh database, bucket S3, dan vendor pihak ketiga (SaaS analytics, payment, LLM API) yang menerima PII beserta region penyimpanan dan DPA/SCC-nya.
- **Breach Response Playbook**: Siapkan pipeline deteksi eksfiltrasi (SIEM/DLP), template notifikasi **3x24 jam** (fakta data terpapar, waktu & cara terungkap, langkah mitigasi) untuk subjek data dan lembaga pengawas PDP.

## 5. Standar Output
- Sajikan skema klasifikasi PII + `consent_records`, desain alur otomasi DSAR & Crypto-Shredding, pola blind-index enkripsi kolom sensitif, serta checklist kepatuhan teknis UU PDP & GDPR (dengan catatan untuk verifikasi akhir oleh DPO/tim legal).
