---
name: supply-chain-inventory-ops
title: Supply Chain, Inventory & Demand Operations
category: business
weight: 3
summary: Optimasi rantai pasok dan stok operasional: klasifikasi ABC/XYZ, Reorder Point, Safety Stock, EOQ, lead time variability, dan scorecard supplier.
triggers: supply chain, inventory, manajemen stok, safety stock, reorder point, eoq, abc xyz, gudang logistik
---

# Supply Chain, Inventory & Demand Operations

Manajemen stok adalah keseimbangan antara dua biaya mahal: **Stockout** (kehilangan penjualan & kepercayaan pelanggan) vs **Overstock** (modal kerja macet, biaya simpan, dan barang kedaluwarsa/usang).

## 1. Rumus Inti Kontrol Stok (Wajib Presisi)
- **Reorder Point (ROP)**: $	ext{ROP} = (ar{D} 	imes ar{L}) + 	ext{SS}$ di mana $ar{D}$ = permintaan rata-rata harian dan $ar{L}$ = lead time rata-rata (hari).
- **Safety Stock (SS)** saat permintaan & lead time sama-sama berfluktuasi:
  $$	ext{SS} = Z 	imes \sqrt{ar{L}\sigma_D^2 + ar{D}^2\sigma_L^2}$$
  ($Z = 1.65$ untuk Service Level 95%, $Z = 2.33$ untuk 99%). Jangan hanya memakai "buffer 20% asal tebak"!
- **EOQ (Economic Order Quantity)**: $	ext{EOQ} = \sqrt{rac{2DS}{H}}$ ($D$ = permintaan tahunan, $S$ = biaya pesan per PO, $H$ = biaya simpan per unit/tahun) sebagai acuan awal sebelum menyesuaikan MOQ & diskon volume supplier.

## 2. Segmentasi ABC–XYZ
- **ABC (Nilai Omzet/COGS — Pareto)**: A = top 80% nilai (kontrol harian ketat), B = 15% berikutnya, C = 5% terbawah (otomatisasi sederhana).
- **XYZ (Stabilitas Permintaan — Coefficient of Variation $CV = \sigma/\mu$)**: X = stabil ($CV < 0.5$, cocok auto-replenishment), Y = musiman/sedang ($0.5–1.0$), Z = fluktuatif/sporadis ($> 1.0$, pertimbangkan *Make-to-Order* / dropship agar tidak menumpuk *dead stock*).

## 3. Kesehatan Gudang & Supplier Scorecard
- Pantau 4 KPI utama: **Inventory Turnover**, **Days Inventory Outstanding (DIO)**, **OTIF (On-Time In-Full)** supplier, dan **Fill Rate / Stockout Rate**.
- Terapkan **FEFO** (*First Expired, First Out*) untuk produk kedaluwarsa dan **Cycle Counting** rutin (kelas A tiap minggu/bulan) ketimbang stock opname total setahun sekali.

## 4. Standar Output
- Sertakan perhitungan angka konkret (atau formula spreadsheet Excel/Sheets siap pakai), matriks aksi ABC-XYZ, dan rekomendasi kebijakan pemesanan per kategori SKU.
