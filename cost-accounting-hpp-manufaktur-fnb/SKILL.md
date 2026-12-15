---
name: cost-accounting-hpp-manufaktur-fnb
title: Cost Accounting, Perhitungan HPP Manufaktur & F&B
category: business
weight: 3
summary: Panduan akuntansi biaya dan perhitungan HPP akurat untuk pabrik, UMKM manufaktur, dan F&B: Bill of Materials, yield/waste, overhead allocation, ABC, dan analisis varians.
triggers: cost accounting, hitung hpp, harga pokok produksi, bill of materials, food cost, biaya overhead, break even point, variance analysis
---

# Cost Accounting, Perhitungan HPP Manufaktur & F&B

Gunakan playbook ini untuk menghitung **Harga Pokok Produksi (COGM)** dan **Harga Pokok Penjualan (COGS/HPP)** secara presisi agar penetapan harga jual tidak gerogoti margin oleh biaya tersembunyi (*overhead*, susut bahan, atau *rework*).

## 1. Struktur Tiga Komponen Biaya Produksi
Setiap unit produk jadi wajib menyerap tiga elemen biaya berikut:
1. **Bahan Baku Langsung (Direct Material / DM)**: Bahan utama yang secara fisik membentuk produk dan mudah ditelusuri melalui **Bill of Materials (BoM)** atau resep standar.
2. **Tenaga Kerja Langsung (Direct Labor / DL)**: Upah operator mesin, koki, penjahit, atau perakit yang langsung mengubah bahan baku menjadi produk jadi (termasuk porsi BPJS & THR prorata).
3. **Overhead Pabrik/Dapur (Manufacturing Overhead / MOH)**: Biaya produksi tidak langsung—listrik mesin, gas, air, penyusutan mesin, sewa area produksi, supervisor, bahan penolong (minyak goreng, benang, kemasan primer), dan perawatan alat.

## 2. Rumus Wajib: Yield, Waste, COGM & Break-Even
- **Biaya Bahan Efektif (Yield-Adjusted Cost)**:
  `Biaya Bersih per Gram = Harga Beli per Gram / Yield%`
  *Contoh*: Daging sapi dibeli Rp140.000/kg, setelah trimming & penyusutan masak tersisa 700 gr (`Yield = 70%`). Biaya riil per kg siap saji adalah `Rp140.000 / 0,70 = Rp200.000/kg`—bukan Rp140.000!
- **Harga Pokok Produksi (COGM)**:
  `COGM = Saldo WIP Awal + (DM Terpakai + DL + MOH Terbebankan) - Saldo WIP Akhir`
- **Tarif Overhead Predetermined**:
  `Overhead Rate = Estimasi Total MOH Bulanan / Basis Alokasi (Jam Mesin atau Jam Kerja Langsung atau Total Unit)`
- **Margin Kontribusi & Titik Impas (BEP)**:
  - `Contribution Margin per Unit (CM) = Harga Jual - Biaya Variabel per Unit`
  - `BEP (Unit) = Total Biaya Tetap Bulanan / CM per Unit`
  - `BEP (Rupiah) = Total Biaya Tetap Bulanan / (CM / Harga Jual)`

## 3. Pemilihan Metode Kalkulasi Biaya

| Metode | Cocok Untuk | Mekanisme Inti | Kelebihan |
| :--- | :--- | :--- | :--- |
| **Job Order Costing** | Konveksi custom, bengkel, percetakan, proyek konstruksi | Biaya diakumulasi per nomor SPK/Job Card | Margin akurat per pesanan klien |
| **Process Costing** | Pabrik makanan kemasan, kosmetik, minuman massal | Biaya dibagi rata per departemen & *equivalent units* | Cepat untuk produksi kontinu homogen |
| **Activity-Based Costing (ABC)** | Pabrik multi-SKU dengan kompleksitas setup berbeda | Alokasi MOH berdasarkan *cost driver* (jumlah setup, inspeksi QC) | Mencegah subsidi silang produk rumit oleh produk simpel |
| **Standard Costing** | Bisnis skala menengah-besar dengan target efisiensi | Bandingkan biaya standar vs aktual tiap akhir bulan | Langsung mendeteksi pemborosan harga vs kuantitas |

## 4. Analisis Varians (Variance Analysis) untuk Kontrol Kebocoran
Setiap akhir bulan, pecah selisih biaya aktual vs standar agar manajemen tahu siapa yang bertanggung jawab:
- **Material Price Variance (MPV)** = `(Harga Aktual - Harga Standar) × Kuantitas Dibeli` → Tanggung jawab tim **Purchasing**.
- **Material Usage Variance (MUV)** = `(Kuantitas Aktual - Kuantitas Standar) × Harga Standar` → Tanggung jawab tim **Produksi/Dapur** (indikasi *spoilage*, pencurian, atau takaran meleset).
- **Labor Efficiency Variance** = `(Jam Aktual - Jam Standar) × Tarif Standar` → Indikasi *bottleneck* mesin atau kurangnya pelatihan.

## 5. Kesalahan Umum yang Merusak Profitabilitas
- Menggunakan **harga jual** sebagai basis perhitungan tanpa memperhitungkan potongan komisi marketplace/aplikasi ojol (20%–30%) dan biaya kemasan pengiriman.
- Mengabaikan **persediaan barang dalam proses (WIP)** di akhir bulan sehingga HPP bulan berjalan tampak terlalu tinggi.
- Menggunakan metode penilaian stok sembarangan; pilih **FIFO** (wajib untuk F&B/kadaluarsa) atau **Weighted Average** secara konsisten sesuai PSAK 202.

## 6. Standar Output
- Sajikan tabel **Cost Sheet / BoM** lengkap (Bahan, Qty Bruto, Yield%, Qty Netto, Harga Satuan, Total Biaya), alokasi DL & MOH, HPP per unit, simulasi harga jual pada beberapa target Gross Margin (mis. 40%, 55%, 65%), serta perhitungan BEP bulanan.
