---
name: terraform-iac-cloud
title: Infrastructure as Code (Terraform & OpenTofu)
category: code
weight: 2
summary: Modul reusable, remote state + locking, plan sebelum apply, pemisahan environment, anti-drift.
triggers: terraform, opentofu, infrastructure as code, iac, tfvars, terraform plan, terraform state, aws terraform, gcp terraform
---
# Infrastructure as Code (Terraform / OpenTofu) yang Aman & Modular

Kelola infrastruktur cloud secara deklaratif, dapat diaudit di Git, dan aman dari kesalahan penghapusan resource produksi.

## 1. Struktur & Manajemen State
- **Remote State + Locking wajib**: simpan `terraform.tfstate` di backend terenkripsi (S3 + lock, GCS, atau Cloudflare R2) — JANGAN pernah commit `.tfstate` atau `.tfvars` berisi rahasia ke Git!
- Pisahkan environment (`envs/dev`, `envs/staging`, `envs/prod`) dengan state terpisah agar perubahan di `dev` mustahil menyentuh produksi.
- Bungkus pola berulang ke `modules/` yang berversi, dengan `variables.tf` (validasi tipe & deskripsi) dan `outputs.tf` (tandai `sensitive = true` untuk rahasia).

## 2. Alur Perubahan Aman
- Pin `required_version` dan `required_providers` (`~>`) agar upgrade mayor tidak merusak konfigurasi secara tiba-tiba.
- Selalu jalankan `terraform fmt -check`, `terraform validate`, dan `terraform plan -out=tfplan` (tinjau seksama setiap simbol `-/+` destroy-recreate pada DB/storage!) sebelum `terraform apply tfplan`.
- Pasang `lifecycle { prevent_destroy = true }` pada database produksi, bucket utama, dan zona DNS.
