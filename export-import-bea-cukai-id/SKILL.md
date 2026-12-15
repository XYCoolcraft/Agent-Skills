---
name: export-import-bea-cukai-id
title: Operasional Ekspor-Impor, Incoterms & Kepabeanan Indonesia
category: business
weight: 3
summary: Panduan operasional perdagangan internasional Indonesia: HS Code, Incoterms 2020, dokumen PEB/PIB, SKA/COO, metode bayar L/C vs T/T, dan kalkulasi landed cost.
triggers: ekspor impor, incoterms, hs code, bea cukai, landed cost, letter of credit, dokumen peb pib, fob cif
---

# Operasional Ekspor-Impor, Incoterms & Kepabeanan Indonesia

Kesalahan satu digit **HS Code**, salah pilih **Incoterms**, atau kurang satu dokumen Lartas dapat membuat kontainer tertahan di pelabuhan berminggu-minggu dan memicu biaya *demurrage/detention* yang menggerus seluruh margin.

## 1. Incoterms 2020 & Pembagian Risiko/Biaya
Jelaskan batas tanggung jawab penjual vs pembeli secara presisi:
- **EXW (Ex Works)**: Pembeli menanggung seluruh angkut, bea ekspor, dan risiko sejak gudang penjual.
- **FOB (Free On Board — khusus laut)**: Penjual tanggung hingga barang naik kapal di pelabuhan muat; setelah itu risiko & freight di pembeli (paling umum untuk ekspor UMKM/komoditas).
- **CIF (Cost, Insurance, Freight)**: Penjual bayar freight & asuransi minimal hingga pelabuhan tujuan, namun **risiko tetap berpindah saat barang naik kapal di pelabuhan muat**.
- **DDP (Delivered Duty Paid)**: Penjual menanggung semua biaya termasuk bea masuk & pajak negara tujuan (berisiko tinggi jika belum punya entitas/broker terpercaya di negara tujuan).

## 2. Dokumen Inti, Lartas & Landed Cost
- **Dokumen Wajib**: Commercial Invoice, Packing List, Bill of Lading (B/L) / Air Waybill (AWB), PEB (ekspor) atau PIB (impor), Insurance Certificate, serta dokumen khusus (**SKA/COO** Form D/E/AK/IJ untuk tarif bea 0% FTA, Phytosanitary, Fumigasi ISPM-15 untuk palet kayu, Health Certificate, SVLK untuk kayu).
- **Wajib Cek HS Code & Lartas di INSW (`insw.go.id`)**: Periksa tarif Bea Masuk, PPN Impor, PPh 22 Impor (dengan API vs non-API), serta syarat perizinan Larangan/Pembatasan (PI, LS/Surveyor Report, BPOM, SNI, Postel/SDPPI) **sebelum** barang dikirim!
- **Metode Pembayaran Aman**: Hindari mengirim barang tanpa jaminan ke pembeli baru. Gunakan **T/T bertahap** (mis. 30–50% DP + pelunasan terhadap copy B/L sebelum telex release) atau **Irrevocable L/C at Sight** untuk nilai besar.

## 3. Standar Output
- Sajikan tabel simulasi **Landed Cost** (FOB + Freight + Asuransi → CIF → Bea Masuk + PPN + PPh 22 + Handling/Trucking → HPP per unit), checklist dokumen lengkap, dan mitigasi risiko kepabeanan.
