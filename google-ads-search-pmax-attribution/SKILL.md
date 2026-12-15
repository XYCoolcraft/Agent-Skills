---
name: google-ads-search-pmax-attribution
title: Google Ads Search, Performance Max & ROAS Attribution
category: business
weight: 3
summary: Playbook Google Ads berbasis intent tinggi: struktur Search STAG, match types & negative keywords, Performance Max (PMax) asset groups, Quality Score, dan atribusi konversi.
triggers: google ads, google search ads, performance max, pmax, quality score, negative keywords, cpc google, roas google ads
---

# Google Ads Search, Performance Max & ROAS Attribution

Berbeda dari media sosial yang menginterupsi perhatian, **Google Search Ads** menangkap audiens yang sedang aktif mencari solusi (*high intent*). Kesalahan paling mahal di Google Ads adalah membiarkan *Broad Match* tanpa daftar *Negative Keywords* dan gagal memisahkan pencarian *Brand* vs *Non-Brand*.

## 1. Struktur Kampanye Search Modern (STAG — Single Theme Ad Groups)
Tinggalkan pola lama SKAG (1 keyword per ad group) yang memecah data algoritma; gunakan **STAG** dengan 5–15 kata kunci ber-intent identik per Ad Group:
1. **Brand Campaign (Terpisah!)**: Khusus kata kunci nama merek sendiri. CPC sangat murah; wajib dipisah agar ROAS Brand yang tinggi tidak menutupi performa buruk kampanye *Non-Brand*.
2. **High-Intent Non-Brand (Commercial/Transactional)**: Kata kunci mengandung niat beli langsung (*"jasa pembuatan PT Jakarta"*, *"harga genset 20 kva"*, *"software payroll terbaik"*). Gunakan kombinasi **Exact Match `[...]`** dan **Phrase Match `"..."`** saat awal; aktifkan *Broad Match* **hanya** setelah *Smart Bidding* (tCPA/tROAS) memiliki >= 30–50 konversi bersih per bulan.
3. **Competitor Campaign (Opsional)**: Target nama pesaing dengan *landing page* perbandingan objektif (hindari memakai merek dagang pesaing secara melanggar kebijakan di teks iklan).

## 2. Pengendalian Kebocoran: Negative Keywords & Quality Score
- **Audit Search Terms Mingguan**: Buka laporan *Search Terms* setiap minggu. Masukkan istilah pencari kerja (*"lowongan"*, *"gaji"*), pencari gratisan (*"gratis"*, *"pdf"*, *"cara buat sendiri"*), dan wilayah di luar jangkauan layanan ke **Shared Negative Keyword List**.
- **Optimasi Quality Score (1–10)** untuk menurunkan CPC hingga 30%–50%:
  `Ad Rank = Max CPC Bid × Quality Score (Expected CTR + Ad Relevance + Landing Page Experience)`
  - Pastikan kata kunci tema utama muncul di **Headline 1**, **URL Path**, dan **H1 Landing Page**.
  - Lengkapi seluruh **Ad Assets (Extensions)**: minimal 4 *Sitelinks*, 4 *Callouts*, *Structured Snippets*, *Call/WhatsApp Asset*, dan *Location Asset* (terhubung Google Business Profile).

## 3. Strategi Performance Max (PMax) Tanpa Kanibalisasi
| Elemen PMax | Praktik Terbaik Produksi | Bahaya Jika Diabaikan |
| :--- | :--- | :--- |
| **Brand Exclusions** | Wajib tambahkan daftar *Brand Exclusion* di pengaturan PMax | PMax akan mencuri klik pencarian nama merekmu sendiri demi ROAS palsu |
| **Asset Groups** | Pisahkan per kategori produk/layanan + lengkapi 15 headline, 5 deskripsi, gambar berbagai rasio, & **video asli** | Google akan membuat video slideshow jelek otomatis yang memboroskan budget YouTube |
| **Audience Signals** | Masukkan *Customer Match List* (daftar pembeli lama), pengunjung website, & *Custom Segments* kata kunci pembeli | Algoritma butuh waktu jauh lebih lama untuk menemukan profil pembeli tepat |
| **URL Expansion** | Matikan atau kecualikan halaman blog, karir, & login | Trafik berbayar terbuang ke halaman non-komersial |

## 4. Tracking Konversi & Value-Based Bidding (Khusus Lead Gen & E-Commerce)
- **Jangan optimasi hanya untuk "Submit Form" mentah** pada bisnis B2B/jasa bernilai tinggi (rawan spam/bot). Implementasikan **Offline Conversion Tracking (OCT)** dengan menangkap `GCLID` saat prospek masuk CRM, lalu unggah kembali status *Qualified Lead (SQL)* atau *Closed-Won* beserta nilai rupiahnya ke Google Ads.
- Gunakan **Data-Driven Attribution (DDA)** dan aktifkan **Enhanced Conversions** agar sinyal konversi tetap akurat.

## 5. Standar Output
- Sajikan struktur kampanye & Ad Group (STAG), daftar kata kunci inti (Exact/Phrase) beserta **Starter Negative Keyword List**, draf **Responsive Search Ad (RSA)** lengkap (10–15 headline + 4 deskripsi + sitelinks), serta rekomendasi strategi bidding berdasarkan volume konversi bulanan.
