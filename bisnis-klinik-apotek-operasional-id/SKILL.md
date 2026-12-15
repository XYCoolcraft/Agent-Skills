---
name: bisnis-klinik-apotek-operasional-id
title: Bisnis Klinik & Apotek: Operasional, Stok FEFO & Tata Kelola Layanan
category: business
weight: 3
summary: Playbook manajemen bisnis klinik pratama/utama dan apotek Indonesia: perizinan operasional, sistem FEFO & kontrol obat kadaluarsa, skema bagi hasil dokter, klaim BPJS, dan KPI layanan.
triggers: bisnis klinik, bisnis apotek, manajemen klinik, stok obat fefo, bagi hasil dokter, operasional apotek, rekam medis elektronik
---

# Bisnis Klinik & Apotek: Operasional, Stok FEFO & Tata Kelola Layanan

Bisnis klinik dan apotek berada di persimpangan antara **kepatuhan regulasi kesehatan yang ketat** dan **efisiensi bisnis layanan/ritel**. Gunakan playbook ini untuk mengelola tata kelola operasional, profitabilitas layanan medis, serta pengendalian persediaan obat dan BMHP (Bahan Medis Habis Pakai).

## 1. Fondasi Kepatuhan & Tata Kelola Operasional (Indonesia)
Pastikan persyaratan dasar berikut aktif sebelum dan selama beroperasi:
- **Klinik (Pratama/Utama)**: NIB & Sertifikat Standar OSS-RBA terverifikasi Dinkes, penanggung jawab medis ber-STR & SIP aktif, seluruh tenaga kesehatan (dokter, perawat, bidan) memiliki SIP di fasilitas tersebut, kerja sama pengelolaan **Limbah B3 Medis** dengan transporter berizin, serta kewajiban **Rekam Medis Elektronik (RME)** terintegrasi **SATUSEHAT Kemenkes**.
- **Apotek**: Wajib memiliki **Apoteker Penanggung Jawab (APJ)** dengan SIPA aktif, pencatatan khusus untuk **Obat Narkotika, Psikotropika, & Prekursor (OOT)** dengan pelaporan SIPNAP bulanan, serta pemisahan ruang penyimpanan suhu kamar (`15°C–25°C`) vs *cold chain* vaksin/insulin (`2°C–8°C`).

## 2. Unit Economics Klinik & Apotek

| Metrik Kunci | Klinik Pratama / Estetika | Apotek Ritel | Catatan Optimasi |
| :--- | :--- | :--- | :--- |
| **Gross Margin Obat/BMHP** | `35% – 55%` (tindakan bisa `60%–75%`) | `18% – 28%` (OTC lebih tipis, generik/resep bervariasi) | Hindari perang diskon pada obat paten ber-margin tipis |
| **Jasa Medis / Fee Dokter** | `30% – 45%` dari jasa konsultasi/tindakan + uang duduk | Gaji APJ + TTK (`8% – 14%` dari omzet) | Gunakan skema *progressive tier* untuk memacu retensi pasien |
| **Inventory Turnover** | `6x – 10x / tahun` | `8x – 12x / tahun` | Stok obat macet > 90 hari langsung mengancam kadaluarsa |
| **Expired / Damaged Loss** | `< 0,5%` dari total pembelian | `< 0,5%` dari total pembelian | Wajib sistem peringatan H-180 & H-90 sebelum ED |

- **Model Kapitasi BPJS (FKTP)**: Pendapatan tetap per peserta terdaftar per bulan. Kunci profitabilitas: fokus pada **promotif-preventif** (Prolanis), kendalikan rasio rujukan non-spesialistik agar kapitasi berbasis kinerja (KBK) cair 100%, dan jaga rasio biaya obat terhadap kapitasi tetap sehat.

## 3. Pengendalian Stok Obat: FEFO & Analisis Pareto-VEN
Kelola ribuan SKU obat menggunakan matriks **ABC (Nilai Rupiah) × VEN (Vital, Esensial, Non-esensial)**:
1. **Vital (V)**: Obat gawat darurat/penyelamat jiwa (epinefrin, cairan infus, insulin) — **dilarang keras stockout**, wajib *safety stock* tinggi.
2. **Esensial (E)**: Obat penyakit umum terbanyak di wilayah klinik (antibiotik standar, antipiretik, antihipertensi) — reorder otomatis berdasarkan rata-rata pemakaian harian (*lead time × daily usage + safety stock*).
3. **Non-Esensial (N)**: Vitamin, kosmetik, suplemen komplementer — kendalikan ketat agar tidak menumpuk modal kerja; jadikan mesin margin tambahan via *bundling* konsultasi.
4. **Protokol FEFO (First-Expired, First-Out)**: Catat nomor *batch* dan tanggal kedaluwarsa (*ED*) di sistem POS saat barang masuk dari PBF resmi. Pasang stiker warna untuk obat berumur < 6 bulan ED agar diprioritaskan keluar atau diretur ke PBF sesuai perjanjian retur.

## 4. Pengalaman Pasien & Retensi (Patient Journey)
- Ukur **Waiting Time** (target < 15 menit pendaftaran ke periksa, < 10 menit antrean farmasi).
- Bangun sistem pengingat kontrol ulang (*follow-up reminder*) via WhatsApp untuk pasien kronis, perawatan gigi/estetika berkala, dan jadwal imunisasi anak (tetap jaga kerahasiaan data medis pasien).

## 5. Standar Output
- Sajikan model proyeksi P&L klinik/apotek (skenario kunjungan harian & rata-rata *ticket size*), struktur skema remunerasi dokter/APJ, matriks kontrol stok ABC-VEN + FEFO, serta checklist audit kepatuhan operasional bulanan.
