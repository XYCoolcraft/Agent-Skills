---
name: hashicorp-vault-secrets-ops
title: HashiCorp Vault Secrets Management & PKI Operations
category: security
weight: 4
summary: Operasional produksi HashiCorp Vault: Raft HA, Auto-Unseal KMS, dynamic database credentials, PKI internal, Kubernetes Auth, dan rotasi secret otomatis.
triggers: hashicorp vault, vault secrets, vault pki, dynamic credentials, vault raft, auto unseal, external secrets vault
---

# HashiCorp Vault Secrets Management & PKI Operations

**HashiCorp Vault** menghilangkan rahasia statis (*long-lived credentials*) yang tersebar di file `.env` atau CI/CD dengan menyediakan **dynamic short-lived secrets**, **encryption-as-a-service (Transit)**, dan **internal PKI** yang teraudit penuh.

## 1. Arsitektur Produksi HA & Auto-Unseal
- **Integrated Storage (Raft)**: Jalankan cluster 3 atau 5 node melintasi 3 AZ (jangan genap agar kuorum Raft jelas). Aktifkan snapshot Raft berkala ke S3/GCS terenkripsi.
- **Auto-Unseal**: Gunakan AWS KMS, GCP Cloud KMS, atau Azure Key Vault agar Vault otomatis unseal saat restart/failover tanpa menunggu 3 pemegang Shamir key memasukkan kunci manual. Simpan **Recovery Keys** secara terpisah (PGP-encrypted) pada pemegang kunci berbeda.
- **Root Token Hygiene**: Setelah inisialisasi dan setup metode auth (OIDC/Kubernetes/AppRole) + policy admin, **revoke root token** (`vault token revoke <root>`). Jika butuh aksi darurat, gunakan `vault operator generate-root` dengan kuorum recovery keys.

## 2. Dynamic Secrets & Auth Methods
- **Kubernetes Auth / AWS IAM Auth**: Aplikasi membuktikan identitas lewat ServiceAccount JWT (Kubernetes) atau signed STS request (AWS) — tanpa pernah menyimpan `VAULT_TOKEN` statis di disk!
- **Dynamic Database Credentials**: Aktifkan `database` secrets engine (PostgreSQL/MySQL/MongoDB). Saat aplikasi start, Vault membuat user DB unik dengan `default_ttl="1h"` dan `max_ttl="24h"`; jika aplikasi atau container kompromi, kredensial otomatis kadaluarsa dan dicabut Vault.
- **Transit Engine**: Gunakan untuk mengenkripsi kolom PII (KTP/rekening) tanpa aplikasi pernah melihat kunci enkripsi mentah, lengkap dengan rotasi kunci berversi (`convergent_encryption` atau key rotation tanpa downtime).

```hcl
# Policy least-privilege untuk microservice payment-api
path "secret/data/prod/payment-api/*" {
  capabilities = ["read"]
}
path "database/creds/payment-rw" {
  capabilities = ["read"]
}
path "transit/encrypt/pii-key" {
  capabilities = ["update"]
}
```

## 3. Integrasi Kubernetes (ESO vs Vault Agent Injector)
- **External Secrets Operator (ESO)**: Sinkronkan secret Vault ke Kubernetes Secret secara periodik (cocok untuk aplikasi standar yang membaca env var/file, tanpa menambah sidecar di setiap pod).
- **Vault Agent Injector / CSI Provider**: Wajib dipilih jika memakai **dynamic DB credentials** yang butuh auto-renewal lease dan SIGHUP reload aplikasi, atau jika kebijakan keamanan melarang rahasia tersimpan di etcd Kubernetes.

```bash
# Audit & rotasi: cek lease aktif dan revoke darurat berdasarkan prefix
vault list sys/leases/lookup/database/creds/payment-rw
vault lease revoke -prefix database/creds/payment-rw
```

## 4. Failure Modes & Mitigasi
- **Audit Device Penuh -> Vault Berhenti Merespons**: Secara desain, jika semua audit device gagal menulis (disk penuh), Vault menolak seluruh request demi keamanan! Solusi: pasang minimal 2 audit device (file dengan logrotate + syslog/socket) dan alert disk < 70%.
- **Token/Lease Exhaustion**: Aplikasi membuat dynamic credential per HTTP request bukan per-startup. Selalu cache dan perbarui lease sebelum TTL habis.

## 5. Standar Output
- Sajikan konfigurasi `vault.hcl` (Raft + Auto-Unseal + TLS), HCL policy least-privilege, konfigurasi auth method (K8s/AppRole), serta prosedur backup snapshot Raft dan darurat revoke lease.
