---
name: printing-sablon-konveksi-production-ops
title: Bisnis Printing, Sablon & Konveksi: Penjadwalan Produksi, Waste & QC
category: business
weight: 3
summary: Playbook operasional percetakan, sablon DTF/plastisol, dan konveksi garmen: perhitungan konsumsi kain/bahan, penjadwalan SPK anti-telat, kontrol reject/waste, dan skema upah borongan.
triggers: bisnis konveksi, bisnis percetakan, bisnis sablon, jadwal produksi spk, hitung kebutuhan kain, qc konveksi, upah borongan jahit
---

# Bisnis Printing, Sablon & Konveksi: Penjadwalan Produksi, Waste & QC

Bisnis percetakan (*digital/offset*), sablon, dan konveksi/garmen bersifat **make-to-order** dengan ribuan detail kustomisasi (ukuran, warna, bahan, desain). Tiga pembunuh utama margin di industri ini adalah: **(1) Salah cetak/salah potong (*reject*) karena tidak ada persetujuan *proofing***, **(2) Bahan terbuang (*waste/perca*) tak terukur**, dan **(3) Janji tenggat (*deadline*) meleset akibat penjadwalan SPK kacau**.

## 1. Perhitungan HPP Presisi & Kebutuhan Bahan
- **Konveksi / Garmen (Kaos/Kemeja/Jaket)**:
  - Hitung kebutuhan kain per lusin berdasarkan *marker layout* (mis. 1 kg kain Cotton Combed 30s ≈ `3,5 – 4 pcs` kaos ukuran rata-rata M–XL; tambahkan **toleransi *cutting waste* 5%–8%** dan rib/kerah terpisah).
  - Masukkan seluruh biaya detail: Kain + Rib + Pola/Cutting + Jahit Borongan + Obras/Overdeck + Sablon/Bordir + Aksesoris (label, kancing, resleting, hangtag, plastik) + Steam/Packing + Overhead Listrik/Sewa.
- **Percetakan / Sablon DTF & Plastisol**:
  - Hitung luas efektif cetak (*gang-sheet nesting*) agar ruang kosong film/kertas minimal (`Waste < 10%`), plus depresiasi *printhead* / tinta / *heatpress* / *screen film* + *setup cost* (terapkan **Minimum Order Quantity / MOQ** atau *setup fee* terpisah untuk pesanan kecil).

## 2. Alur Kontrol SPK (Surat Perintah Kerja) & Anti-Reject

| Tahap Produksi | Gate Kontrol Wajib (Dilarang Lompat!) | Risiko yang Dicegah |
| :--- | :--- | :--- |
| **1. Pre-Production Proofing** | **Wajib Mockup Approval tertulis + DP minimal 50%** (cek ejaan teks, kode warna Pantone/CMYK, ukuran *size chart*, posisi logo) | Salah ejaan/warna pada 500 pcs yang memaksa cetak ulang 100% rugi |
| **2. Penerbitan SPK Fisik/Digital** | 1 Nomor SPK unik memuat spesifikasi lengkap, sampel kain/warna, rincian size (S/M/L/XL), & *target deadline* per stasiun | Instruksi lisan via chat yang berubah-ubah di lantai produksi |
| **3. First-Article Inspection (FAI)** | Cek **unit pertama yang keluar** dari mesin cetak/sablon/jahit sebelum menjalankan sisa batch | Kesalahan setting suhu/posisi terulang pada seluruh batch pesanan |
| **4. In-Line & Final QC (AQL)** | Cek jahitan loncat, noda tinta, daya rekat sablon (*stretch test*), kerapian benang (*trimming*), & hitung ulang jumlah per ukuran | Komplain klien besar & denda keterlambatan/retur massal |

## 3. Penjadwalan Kapasitas Produksi (Production Scheduling)
- **Kapasitas Nyata per Stasiun**: Ketahui kapasitas harian riil tiap pos (mis. *Cutting* 300 pcs/hari, *Sablon* 200 pcs/hari, *Jahit* 150 pcs/hari → **Bottleneck = Jahit 150 pcs/hari**). Jangan pernah menerima *deadline* melebihi antrean kapasitas *bottleneck* tanpa konfirmasi lembur/CMT subkontrak!
- **Buffer Waktu Pengiriman**: Janjikan tenggat ke klien dengan **buffer +2 hingga +3 hari kerja** dari jadwal selesai produksi internal untuk mengantisipasi mati listrik, kain terlambat, atau *rework* QC.
- **Papan Visual Kanban (WIP Board)**: Tampilkan status setiap SPK (`Antre Bahan → Cutting → Sablon/Print → Jahit → QC & Packing → Siap Kirim`) agar admin sales bisa langsung menjawab pertanyaan klien tanpa mengganggu kepala produksi.

## 4. Sistem Upah Borongan vs Harian & Kontrol Sisa Bahan
- Pada konveksi, terapkan **upah borongan berbasis output lolos QC** (bukan asal jahit cepat; jahitan cacat wajib diperbaiki penjahit bersangkutan sebelum dihitung).
- Timbang sisa bahan/kain perca per SPK vs standar *yield* untuk mencegah penyalahgunaan bahan dan memonetisasi kain sisa menjadi produk kecil (aksesoris/lap industri).

## 5. Standar Output
- Sajikan tabel **Kalkulasi HPP & Margin per Batch/Pcs**, template **SPK (Surat Perintah Kerja) & Lembar Persetujuan Proofing**, jadwal kapasitas produksi mingguan, serta checklist *QC Pass/Fail* sebelum packing.
