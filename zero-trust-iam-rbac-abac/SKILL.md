---
name: zero-trust-iam-rbac-abac
title: Zero Trust Architecture, IAM, RBAC, ABAC & ReBAC
category: security
weight: 4
summary: Perancangan sistem otorisasi Zero Trust skala enterprise: RBAC, ABAC, ReBAC (OpenFGA/SpiceDB), mTLS, short-lived tokens, dan prinsip least privilege.
triggers: zero trust, rbac, abac, rebac, openfga, spicedb, mtls, least privilege, iam policy, authorization engine
---

# Zero Trust Architecture, IAM, RBAC, ABAC & ReBAC

Autentikasi (siapa pengguna) hanyalah langkah pertama; sebagian besar kebocoran data enterprise terjadi karena **otorisasi (apa yang boleh dilakukan)** yang bocor, terlalu longgar, atau hanya diperiksa di frontend.

## 1. Memilih Model Otorisasi yang Tepat
- **RBAC (Role-Based Access Control)**: Cocok untuk struktur izin statis per peran (`admin`, `editor`, `viewer`). Kelemahan: *role explosion* ketika organisasi memiliki ratusan kombinasi proyek × tim × wilayah.
- **ABAC (Attribute-Based Access Control)**: Keputusan berdasarkan atribut subjek, resource, aksi, dan konteks (`user.dept == doc.dept && request.ip in corp_cidr && time in work_hours`). Sangat fleksibel namun sulit diaudit *"siapa saja yang bisa akses dokumen X?"*.
- **ReBAC (Relationship-Based Access Control — Google Zanzibar / OpenFGA / SpiceDB)**: Standar emas untuk aplikasi kolaboratif modern (Google Docs, GitHub, multi-tenant SaaS) di mana izin diwariskan lewat graf relasi (`user:A -> member -> team:eng -> editor -> folder:1 -> parent -> doc:9`).

## 2. Prinsip Zero Trust di Level Layanan
- **Never Trust, Always Verify**: Jaringan internal (VPC/Kubernetes pod network) tidak boleh dianggap tepercaya. Terapkan **mTLS** (SPIFFE/SPIRE, Istio, Envoy) untuk identitas workload-to-workload.
- **Short-Lived & Scoped Credentials**: Ganti static API key permanen dengan token berumur pendek (JWT/OIDC 5–15 menit, AWS STS / GCP Workload Identity Federation) dengan scope minimal (*Least Privilege*).
- **Default Deny & Explicit Tenant Isolation**: Setiap query database multi-tenant wajib memfilter `tenant_id` yang diambil dari token terverifikasi (bukan dari body/query parameter request user!). Enforce juga di lapisan Postgres RLS sebagai *defense-in-depth*.

## 3. Audit, Revocation & Edge Cases
- Catat setiap keputusan otorisasi sensitif (terutama *deny* dan perubahan hak akses) ke **Immutable Audit Log** berisi `actor_id`, `tenant_id`, `resource_id`, `action`, `decision`, `policy_version`, dan `trace_id`.
- Tangani pencabutan akses instan (*revocation*) saat karyawan keluar atau role diturunkan: gunakan token TTL pendek + Redis revocation/epoch check untuk aksi berisiko tinggi (export data, ubah billing, hapus org).

## 4. Standar Output
- Sajikan model otorisasi konkret (skema tabel RBAC / model DSL OpenFGA / policy OPA Rego), middleware enforcement di backend, serta matriks uji akses positif & negatif (IDOR/BOLA/BFLA tests).
