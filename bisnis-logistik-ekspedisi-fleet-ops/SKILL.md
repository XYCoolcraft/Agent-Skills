---
name: bisnis-logistik-ekspedisi-fleet-ops
title: Bisnis Logistik, Ekspedisi, Fleet Management & Last-Mile Routing
category: business
weight: 3
summary: Playbook operasional logistik & angkutan: Cost per Km (CPK), utilisasi armada, perhitungan berat volumetrik, manajemen BBM & ban, rute last-mile, dan kontrol SLA pengiriman.
triggers: bisnis logistik, ekspedisi, fleet management, cost per km, berat volumetrik, rute pengiriman, truk angkutan, last mile delivery
---

# Bisnis Logistik, Ekspedisi, Fleet Management & Last-Mile Routing

Profitabilitas bisnis logistik, trucking, dan kurir ditentukan oleh disiplin per kilometer dan utilisasi ruang kargo. Gunakan playbook ini untuk menghitung tarif secara akurat, menekan biaya BBM & perawatan, serta menjaga SLA pengiriman (*On-Time In-Full*).

## 1. Perhitungan Biaya Armada: Cost per Kilometer (CPK)
Sebelum menetapkan tarif ritase (*trip rate*) atau tarif per kg, pecah seluruh biaya armada menjadi **Biaya Tetap** dan **Biaya Variabel**:

| Komponen | Jenis Biaya | Rumus / Parameter Pengukuran |
| :--- | :--- | :--- |
| **Penyusutan / Leasing Truk** | Tetap / Bulan | `(Harga Truk - Nilai Sisa) / Masa Pakai Bulan` atau cicilan leasing |
| **Gaji Tetap Sopir, KIR, Pajak STNK, Asuransi, GPS** | Tetap / Bulan | Total biaya tahunan dibagi 12 |
| **BBM (Solar/Dexlite)** | Variabel / Km | `Harga BBM per Liter / Rasio Konsumsi (km/liter)` |
| **Ban (Tires)** | Variabel / Km | `(Harga 1 Set Ban) / Umur Pakai Km (mis. 40.000–60.000 km)` |
| **Maintenance & Servis Berkala** | Variabel / Km | Estimasi oli, rem, filter, overhaul dibagi jarak tempuh tahunan |
| **Tol, Uang Jalan, Bongkar Muat (TKBM), Retribusi** | Variabel / Trip | Diukur langsung per rute spesifik |

- **Rumus Tarif Minimum per Trip**:
  `Total Cost Trip = (Biaya Tetap Harian × Hari Trip) + (Biaya Variabel/Km × Total Jarak PP*) + Biaya Tol/Uang Jalan/TKBM`
  *\*Wajib masukkan porsi **Empty Backhaul (pulang kosong)** jika tidak ada muatan balik!*
- **Berat Volumetrik (Chargeable Weight)**:
  - Darat/Laut umum: `(P × L × T cm) / 4.000` (beberapa kurir ekspres memakai pembagi `6.000`).
  - Udara (IATA): `(P × L × T cm) / 6.000`.
  - Tagih berdasarkan nilai **terbesar** antara Berat Aktual vs Berat Volumetrik.

## 2. KPI Operasional Armada & Kontrol Kebocoran
- **Fleet Utilization Rate**: `(Hari Armada Beroperasi Menghasilkan Pendapatan / Total Hari Kalender) × 100%` — target `>= 80%`.
- **Load Factor (Cube/Weight Utilization)**: Persentase kapasitas kubikasi/tonase truk yang terisi; target `>= 75%–85%` melalui konsolidasi muatan (*LTL — Less-than-Truckload*).
- **OTIF (On-Time In-Full)**: `(Pengiriman Tepat Waktu & Tanpa Rusak/Kurang / Total Pengiriman) × 100%` — target B2B `>= 95%`.
- **Kontrol Anti-Kebocoran BBM & Suku Cadang**:
  1. Pasang **GPS Tracker + Fuel Sensor** untuk mendeteksi *idling* berlebihan, deviasi rute, dan penyedotan solar (*siphoning*).
  2. Terapkan **Fuel Card / Voucher** (bukan uang tunai bebas) dan bandingkan rasio km/liter aktual tiap sopir terhadap standar rute.
  3. Catat nomor seri ban (*branding tire*) dan lakukan rotasi rutin untuk mencegah penukaran ban baru dengan ban bekas.

## 3. Optimasi Last-Mile & Preventive Maintenance
- **Zone Clustering & Route Sequencing**: Kelompokkan paket berdasarkan klaster kode pos/kecamatan sebelum *dispatch*, urutkan rute dengan pertimbangan *time window* penerima (jam buka toko/kantor) dan aturan ganjil-genap/jam operasional truk kota.
- **Preventive Maintenance (PM)**: Jadwalkan servis berbasis kilometer (tiap 5.000/10.000 km) bukan menunggu mogok (*breakdown maintenance* memicu biaya derek, penalti SLA, dan kehilangan klien).
- **Proof of Delivery (e-POD)**: Wajibkan foto barang di lokasi, tanda tangan digital, timestamp, dan koordinat GPS untuk mempercepat penagihan piutang (*billing cycle*).

## 4. Standar Output
- Sajikan tabel kalkulasi **CPK & Tarif per Trip** (dengan simulasi *backhaul* 0% vs 50%), matriks KPI armada bulanan, serta SOP kontrol BBM, *dispatch*, dan *preventive maintenance*.
