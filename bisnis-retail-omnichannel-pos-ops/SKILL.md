---
name: bisnis-retail-omnichannel-pos-ops
title: Bisnis Retail, Omnichannel POS & Merchandising Operations
category: business
weight: 3
summary: Playbook operasional toko ritel modern & omnichannel: GMROI, Open-to-Buy (OTB), klasifikasi ABC stok, sinkronisasi POS-marketplace, pencegahan shrinkage, dan KPI toko.
triggers: bisnis retail, operasional toko, omnichannel pos, gmroi, open to buy, shrinkage stok, merchandising, stock opname retail
---

# Bisnis Retail, Omnichannel POS & Merchandising Operations

Gunakan playbook ini untuk mengelola toko ritel fisik sekaligus kanal online (omnichannel) secara menguntungkan—memastikan modal kerja tidak terjebak di stok mati (*dead stock*), rak toko menghasilkan penjualan maksimal per meter persegi, dan selisih inventaris (*shrinkage*) terkendali.

## 1. KPI Inti Ritel & Rumus Merchandising
Jangan hanya mengejar omzet; pantau 6 metrik profitabilitas rak berikut setiap bulan:
- **GMROI (Gross Margin Return on Investment)**:
  `GMROI = Gross Margin Tahunan (Rp) / Rata-rata Nilai Persediaan pada Harga Pokok (Rp)`
  *Target sehat*: `>= 2,0x – 3,0x` (artinya setiap Rp1 yang ditanam di stok menghasilkan Rp2–Rp3 laba kotor per tahun).
- **Sales per Square Meter**: `Total Penjualan Bulanan / Luas Area Jual (m²)` — untuk evaluasi kelayakan sewa lokasi/mal.
- **Sell-Through Rate (STR)**: `(Unit Terjual / (Stok Awal + Pembelian)) × 100%` — target `>= 65%–80%` untuk produk musiman/fashion sebelum periode diskon.
- **Basket Size (UPT) & Average Transaction Value (ATV)**:
  `UPT = Total Item Terjual / Jumlah Transaksi` | `ATV = Total Omzet / Jumlah Transaksi`.
- **Conversion Rate Toko**: `(Jumlah Transaksi / Jumlah Pengunjung Masuk) × 100%` (ukur dengan *people counter* sederhana).
- **Inventory Shrinkage**: `((Stok Buku - Stok Fisik) / Total Penjualan) × 100%` — jaga di bawah **0,5%–1,0%**.

## 2. Perencanaan Pembelian: Open-to-Buy (OTB) & Klasifikasi ABC
Gunakan anggaran **Open-to-Buy (OTB)** agar tim buyer tidak kalap belanja stok baru saat gudang masih penuh:
- `OTB (Rp Harga Pokok) = Proyeksi Penjualan (Cost) + Target Stok Akhir - Stok Awal - Pesanan Dalam Perjalanan (On-Order)`.
- **Segmentasi Stok ABC-XYZ**:

| Kelas | Kontribusi Omzet | Strategi Stok & Display | Frekuensi Cycle Count |
| :--- | :--- | :--- | :--- |
| **A (Fast-Moving)** | ~70–80% omzet (20% SKU) | *Zero stockout*! Safety stock tinggi, taruh di *eye-level* rak | Mingguan / Bi-weekly |
| **B (Medium)** | ~15–20% omzet (30% SKU) | Reorder otomatis berbasis *min-max level* di POS | Bulanan |
| **C (Slow-Moving)** | ~5–10% omzet (50% SKU) | Evaluasi kuartalan; jika *Days of Supply > 120 hari*, lakukan *markdown/bundling* | Kuartalan |

## 3. Arsitektur Omnichannel & Sinkronisasi POS
1. **Single Source of Truth**: Hubungkan POS toko fisik dengan seluruh kanal online (Shopee, Tokopedia, TikTok Shop, Webstore) melalui *Omnichannel Inventory Sync* agar stok real-time terpotong serentak dan mencegah penalti pembatalan (*overselling*).
2. **Buffer Stock Online**: Pasang *safety buffer* (mis. 2 unit untuk SKU cepat laku) khusus kanal online saat toko fisik sedang ramai di akhir pekan.
3. **Alur Click & Collect (BOPIS) & Ship-from-Store**: Manfaatkan toko cabang sebagai *micro-fulfillment center* untuk memangkas ongkir dan mempercepat pengiriman instan (GoSend/GrabExpress) ke pelanggan sekitar.
4. **Database Pelanggan Terpadu**: Satukan nomor HP/WhatsApp pembeli offline di kasir dengan data online untuk program poin loyalti dan pengingat *restock*.

## 4. Kontrol Anti-Shrinkage & Operasional Kasir
- Wajibkan **Blind Cash Count** saat pergantian shift (kasir menghitung uang fisik & menyetor tanpa melihat angka target sistem terlebih dahulu; supervisor mencocokkan dengan *X/Z-Report* POS).
- Batasi hak akses *void*, *refund*, dan diskon manual di POS hanya menggunakan PIN/kartu otorisasi Manager Toko.
- Lakukan *markdown* terencana secara bertahap (mis. diskon 20% → 40% → *bundle clearance*) untuk stok berusia > 90 hari guna membebaskan kas bagi produk baru.

## 5. Standar Output
- Sajikan dashboard KPI ritel, perhitungan anggaran OTB bulanan, rencana penataan kategori ABC, serta SOP operasional shift kasir & sinkronisasi stok omnichannel.
