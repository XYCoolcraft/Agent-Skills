---
name: meta-tiktok-ads-performance-marketing
title: Meta Ads & TikTok Ads: Performance Marketing & Creative Testing
category: business
weight: 3
summary: Playbook iklan berbayar Meta (Facebook/Instagram) & TikTok Ads: struktur kampanye konsolidasi, creative testing matrix, analisis hook/hold rate, CAPI/Pixel tracking, dan scaling.
triggers: meta ads, facebook ads, instagram ads, tiktok ads, performance marketing, creative testing, hook rate, cpa roas
---

# Meta Ads & TikTok Ads: Performance Marketing & Creative Testing

Di era algoritma modern (Advantage+ / Smart Performance), **kreatif iklan adalah targeting baru**. Struktur kampanye yang terpecah-pecah justru merusak *learning phase*. Gunakan playbook ini untuk membangun mesin akuisisi Meta & TikTok Ads yang stabil, terukur, dan bisa di-scale.

## 1. Struktur Akun Modern (Consolidated Account Architecture)
Hindari membuat puluhan *ad set* dengan budget kecil; satukan budget agar tiap *ad set* mencapai minimal **50 konversi/minggu** untuk keluar dari *Learning Phase*:
1. **Campaign 1 — Creative Testing (ABO / Ad Set Budget)**:
   - Gunakan *Broad Targeting* (usia, gender, lokasi saja—biarkan kreatif menyaring audiens).
   - Tiap *ad set* berisi 1 konsep baru (3–4 variasi *hook* dalam format video/gambar). Budget per *ad set* = `1x – 2x Target CPA` per hari selama 3–5 hari.
2. **Campaign 2 — Scaling / Winners (CBO atau Advantage+ Shopping / ASC)**:
   - Pindahkan hanya iklan pemenang (*Post ID* dipertahankan agar *social proof* komentar/like tidak hilang) yang sudah lolos ambang Target CPA/ROAS.
   - Jangan ubah budget lebih dari **20%–30% setiap 48–72 jam** agar algoritma tidak *reset* ke *learning phase*.
3. **Campaign 3 — Retargeting Ringan (Opsional, 10%–15% Total Budget)**:
   - Khusus audiens *View Content / Add-to-Cart / Initiate Checkout* 14–30 hari terakhir dengan materi *social proof*, testimoni nyata, garansi, dan penawaran terbatas.

## 2. Diagnostik Metrik Kreatif (Funnel Iklan Video)

| Metrik | Rumus | Benchmark Sehat | Diagnosis Jika Di Bawah Target |
| :--- | :--- | :--- | :--- |
| **Hook Rate (Thumbstop)** | `3-Second Video Plays / Impressions` | `>= 25% – 35%` | 3 detik pertama lemah! Ubah visual pembuka, teks layar, atau kalimat pemicu masalah |
| **Hold Rate** | `ThruPlays (15s) / 3-Second Plays` | `>= 15% – 25%` | Isi video membosankan/terlalu lambat; pangkas intro, percepat *pacing* potong adegan tiap 2–3 detik |
| **Outbound CTR (Link)** | `Outbound Clicks / Impressions` | `>= 1,0% – 2,0%` | Penawaran (*offer*) atau Call-to-Action kurang mendesak/kurang jelas |
| **LP View Rate** | `Landing Page Views / Link Clicks` | `>= 75% – 85%` | Website lambat (> 3 detik) atau salah kirim trafik ke halaman berat |
| **Conversion Rate (CVR)** | `Purchases / Landing Page Views` | `>= 2,0% – 4,0%` | Ketidaksesuaian pesan iklan vs *landing page* (*message mismatch*), harga/ongkir mengejutkan, atau checkout rumit |

## 3. Kerangka Produksi Kreatif (4 Sudut Wajib)
Jangan hanya mengandalkan 1 gaya iklan; produksi minimal 4–8 variasi baru per bulan dari 4 sudut berbeda:
- **Problem-Agitation-Solution (PAS) / UGC**: Konten bergaya autentik pengguna nyata yang memperlihatkan masalah spesifik dan demonstrasi produk langsung.
- **Us vs Them / Comparison**: Perbandingan visual jelas antara produk kamu vs solusi lama yang merepotkan/mahal.
- **Founder Story / Behind the Scenes**: Membangun kepercayaan tinggi untuk produk harga menengah-tinggi atau B2B/jasa.
- **Direct Offer / Static Infographic**: Gambar statis bersih berfokus pada 3 manfaat utama, testimoni bintang 5, dan promo jelas (sering kali sangat efisien di Instagram Feed/Reels).

## 4. Infrastruktur Tracking & Attribution Hygiene
- Wajib pasang **Meta Pixel + Conversions API (CAPI)** atau **TikTok Pixel + Events API** (*server-side*) dengan parameter *Event Match Quality (EMQ) >= 7/10* (email/HP ter-hash) untuk melawan pemblokiran cookie iOS/browser.
- Gunakan **MER (Marketing Efficiency Ratio)** = `Total Omzet Bisnis / Total Belanja Iklan Semua Kanal` sebagai kompas utama di samping ROAS dashboard platform (karena platform sering mengklaim konversi ganda).

## 5. Standar Output
- Sajikan arsitektur kampanye + alokasi budget harian, **Creative Testing Brief** (3 hook pembuka, body, CTA per sudut), tabel diagnosis metrik funnel, serta aturan *kill/scale* berbasis data CPA & MER.
