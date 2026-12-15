---
name: marketplace-ads-shopee-tokopedia-tiktok
title: Marketplace Ads Optimization (Shopee, Tokopedia & TikTok Shop)
category: business
weight: 3
summary: Playbook optimasi iklan marketplace Indonesia (Shopee Ads, TopAds Tokopedia, GMV Max TikTok Shop): struktur kampanye, perhitungan ACOS/TACOS/ROAS impas, keyword bidding, dan optimasi listing.
triggers: shopee ads, topads tokopedia, tiktok shop ads, gmv max, roas marketplace, acos tacos, iklan marketplace
---

# Marketplace Ads Optimization (Shopee, Tokopedia & TikTok Shop)

Iklan marketplace yang terlihat "ROAS tinggi" sering kali justru membakar margin jika tidak dihitung terhadap **Total ACOS (TACOS)**, biaya admin platform, dan subsidi ongkir/voucher. Gunakan playbook ini untuk mengelola iklan Shopee, Tokopedia, dan TikTok Shop secara profitabel.

## 1. Rumus Wajib: Break-Even ROAS, ACOS & TACOS
Sebelum menyalakan iklan, hitung batas impas margin produk (*Contribution Margin* sebelum iklan):
- **Net Margin Sebelum Iklan (%)** = `(Harga Jual - HPP - Biaya Admin Marketplace - Biaya Program Gratis Ongkir/Cashback - Biaya Packing) / Harga Jual`
  *Contoh*: Harga Rp100.000, HPP Rp45.000, total potongan platform (admin + gratis ongkir + cashback Xtra) 16% (Rp16.000), packing Rp4.000 → `Net Margin Sebelum Iklan = Rp35.000 (35%)`.
- **Break-Even ACOS (Max ACOS)** = `Net Margin Sebelum Iklan` (`35%`).
- **Break-Even ROAS** = `1 / Net Margin Sebelum Iklan` = `1 / 0,35 = 2,86x`. Jika target profit bersih minimal 15%, maka **Target ROAS Minimum** = `1 / (0,35 - 0,15) = 5,0x`.
- **TACOS (Total Advertising Cost of Sales)** = `(Total Biaya Iklan / Total Omzet Toko Organik + Iklan) × 100%`. Pantau TACOS (target sehat `5% – 12%`) agar iklan benar-benar mengangkat peringkat organik, bukan sekadar memakan pembeli yang sudah mau beli organik.

## 2. Arsitektur Kampanye per Platform

| Platform | Struktur Kampanye Disarankan | Strategi Bidding & Optimasi Kunci |
| :--- | :--- | :--- |
| **Shopee Ads** | 1) **GMV Max / Auto ROAS** untuk hero SKU ber-ulasan tinggi; 2) **Manual Search (Exact + Broad)** untuk kata kunci beli spesifik; 3) **Iklan Serupa / Rekomendasi** untuk retargeting | Pisahkan kata kunci *Brand* vs *Generic*; evaluasi setiap 3–7 hari; matikan keyword dengan `Klik >= 30` tapi `0 konversi` |
| **Tokopedia (TopAds)** | Iklan Produk Manual (Grup Hero SKU vs SKU Baru) + Iklan Toko untuk kata kunci kategori/kompetitor | Maksimalkan *Quality Score* (CTR > 2%, rating >= 4,8, respons chat < 15 menit) agar CPC lebih murah |
| **TikTok Shop (GMV Max)** | **Product GMV Max** (sambungkan 10–30 video affiliate/organik pemenang) + **LIVE GMV Max** untuk mendorong trafik ruang siaran | Kunci bukan di *targeting*, melainkan **volume & rotasi kreatif video** (ganti hook tiap 5–7 hari saat CTR turun) |

## 3. Diagnosis Funnel Listing (Sebelum Menyalahkan Iklan)
Jangan buru-buru menaikkan bid jika iklan boncos; bedah masalah pada 3 tahap funnel:
1. **Impresi Rendah**: Bid terlalu rendah di bawah rata-rata kategori, kata kunci terlalu sempit, atau judul produk tidak mengandung *keyword* pencarian utama pembeli.
2. **Impresi Tinggi tapi CTR Rendah (`< 1,5% – 2%`)**: Masalah di **Foto Utama (Thumbnail)**, harga tampak lebih mahal dari pesaing di halaman pencarian, atau jumlah terjual/rating masih minim. Perbaiki foto dengan *value badge* jelas, perbandingan ukuran, dan pencahayaan kontras.
3. **Klik Tinggi tapi Conversion Rate Rendah (`< 2% – 4%`)**: Masalah di halaman produk—deskripsi tidak menjawab keraguan, variasi stok kosong, ulasan bintang 1–3 terbaru tidak ditanggapi, ongkir mahal, atau voucher toko kalah menarik dibanding pesaing.

## 4. Protokol Skala & Event Kembar (Payday / 11.11 / 12.12)
- **H-7 hingga H-3 Event**: Fokus *Add-to-Cart (ATC)* dan *Warm Traffic*; jangan matikan iklan saat ROAS turun sementara karena pembeli sedang mengumpulkan keranjang.
- **Hari H (00.00–02.00 & 19.00–23.00)**: Naikkan budget harian 2x–3x pada SKU pemenang dan aktifkan *Voucher Ikuti Toko* + *Paket Diskon (Bundle)* untuk mendongkrak *Average Order Value (AOV)*.

## 5. Standar Output
- Sajikan tabel perhitungan **Break-Even ROAS & Target ROAS** per SKU (memasukkan potongan biaya admin & program marketplace aktual), pohon diagnosis masalah funnel, serta jadwal audit optimasi mingguan.
