---
name: saas-pricing-monetization
title: SaaS Pricing, Packaging & Unit Economics
category: business
weight: 3
summary: Strategi monetisasi dan pricing SaaS berbasis data: value metric, tier packaging, usage-based vs seat, LTV/CAC, payback period, dan eksperimen harga.
triggers: saas pricing, strategi harga, unit economics, ltv cac, monetisasi saas, freemium vs trial, pricing tier
---

# SaaS Pricing, Packaging & Unit Economics

Harga bukan sekadar angka di halaman billing—pricing adalah tuas pertumbuhan dengan dampak tertinggi terhadap profitabilitas, jauh lebih kuat daripada sekadar mengejar trafik akuisisi baru.

## 1. Memilih Value Metric & Model Harga
- **Value Metric Ideal**: Tumbuh seiring nilai yang dirasakan pelanggan, mudah diprediksi oleh pembeli, dan tidak menghukum kolaborasi awal (contoh: active contacts, transaksi diproses, kredit AI/compute, workspace, atau seat hanya jika setiap pengguna mendapat nilai langsung).
- **Model Monetisasi**:
  - *Flat/Tiered Seat*: mudah diprediksi, cocok untuk alat kolaborasi tim.
  - *Usage-Based / Hybrid (Base Platform Fee + Usage Credits)*: wajib untuk produk AI/API dengan COGS variabel per pemakaian agar power user tidak membuat gross margin negatif!
- **Freemium vs Free Trial**: Gunakan Freemium hanya jika biaya serving user gratis sangat rendah + ada efek viral/PLG. Untuk produk B2B/AI dengan COGS signifikan, gunakan **Time-boxed Free Trial** atau **Starter Credits terbatas**.

## 2. Arsitektur Packaging (Good – Better – Best)
- Batasi menjadi **3 tier jelas** (+ Enterprise custom) yang masing-masing menargetkan persona pembeli berbeda (mis. Solo/Starter → Team/Pro → Business/Scale).
- Setiap kenaikan tier harus dipicu oleh **fence/kebutuhan nyata** (kolaborasi tim, SSO/audit log, kuota/SLA, integrasi API), bukan dengan memotong fitur inti sampai produk terasa cacat.
- Tawarkan diskon tahunan ~15–20% (*2 bulan gratis*) untuk meningkatkan cashflow dan menurunkan churn secara drastis.

## 3. Unit Economics & Kesehatan Finansial
Hitung dan uji sensitivitas:
- **Gross Margin**: `(Revenue - Hosting - AI/API COGS - Payment Fee - Support) / Revenue` (target SaaS sehat >= 70–80%, AI SaaS >= 55–70%).
- **LTV / CAC**: Target >= 3:1 dengan **CAC Payback Period** <= 12 bulan (SMB) atau <= 18 bulan (Mid-Market).
- **Net Revenue Retention (NRR)**: Target > 100% (ekspansi dari pelanggan lama melebihi churn).

## 4. Standar Output
- Sajikan matriks tier harga konkret (termasuk konteks daya beli IDR & USD jika pasar lokal/global), simulasi margin COGS, dan rencana migrasi pelanggan lama (*grandfathering* atau *sunset notice* yang adil).
