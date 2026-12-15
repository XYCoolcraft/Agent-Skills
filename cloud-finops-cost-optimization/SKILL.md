---
name: cloud-finops-cost-optimization
title: Cloud FinOps & Infrastructure Cost Optimization
category: ops
weight: 3
summary: Audit dan efisiensi biaya cloud (AWS/GCP/Azure/Cloudflare): right-sizing, egress/NAT reduction, storage tiering, dan unit economics.
triggers: cloud cost, finops, tagihan aws, biaya gcp, hemat biaya server, egress cost, right-sizing
---

# Cloud FinOps & Infrastructure Cost Optimization

Pemborosan biaya cloud paling besar jarang berasal dari satu server mahal—melainkan dari biaya tersembunyi (egress, NAT Gateway, log ingestion tak terkontrol, resource idle, dan over-provisioning).

## 1. Audit 5 Kebocoran Biaya Terbesar
1. **Compute Over-Provisioning & Idle**: Instance dengan utilisasi CPU/RAM rata-rata < 15%, environment dev/staging menyala 24/7 (matikan di luar jam kerja → hemat ~65%), dan unattached EBS volumes / old snapshots / idle Elastic IP.
2. **Network Egress & NAT Gateway**: Trafik S3/GCS/API internal yang melewati NAT Gateway membayar biaya per-GB yang mahal—pasang **VPC Gateway/Interface Endpoints** dan taruh aset statis di belakang **CDN** (Cloudflare R2/CDN dengan zero egress).
3. **Observability & Log Explosion**: Debug log aktif di produksi, high-cardinality metrics label (`user_id` di Prometheus), atau retensi log 1 tahun di hot storage. Terapkan sampling trace (1–10% untuk sukses, 100% untuk error) dan retensi berjenjang.
4. **Database & Cache Sizing**: Read replica menganggur, IOPS provisioned berlebih, dan query tanpa index yang memaksa upgrade tier DB.
5. **Storage Tiering**: Terapkan Lifecycle Policy otomatis (Standard → Infrequent Access setelah 30 hari → Archive/Glacier setelah 90 hari → expire objek temp/multipart upload gagal dalam 7 hari).

## 2. Strategi Commitment & Unit Economics
- **Commitment Ladder**: Lakukan right-sizing lebih dulu, baru beli **Savings Plans / Committed Use Discounts** untuk baseline stabil (60–70% beban), gunakan **Spot/Preemptible** untuk batch/worker stateless yang tahan interupsi.
- **Cost Allocation Tagging**: Wajibkan tag `env`, `service`, `owner`, `team` di Terraform/IaC agar biaya dapat dipetakan menjadi **Unit Cost** (mis. biaya infra per 1.000 request atau per active user).

## 3. Standar Output
- Sajikan tabel temuan penghematan yang diurutkan berdasarkan *Estimasi Penghematan/Bulan × Kemudahan Eksekusi (Quick Win vs Architectural)* lengkap dengan risiko dan langkah verifikasi.
