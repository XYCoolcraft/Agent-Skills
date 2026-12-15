---
name: payroll-bpjs-ketenagakerjaan-kesehatan-id
title: Payroll, BPJS Ketenagakerjaan/Kesehatan & PPh 21 TER Indonesia
category: business
weight: 3
summary: Panduan teknis perhitungan gaji karyawan Indonesia: komponen upah, iuran BPJS Kesehatan & Ketenagakerjaan (JKK/JKM/JHT/JP), PPh 21 TER (PP 58/2023), lembur, dan THR.
triggers: payroll indonesia, hitung gaji, bpjs ketenagakerjaan, bpjs kesehatan, pph 21 ter, slip gaji, upah lembur, thr keagamaan
---

# Payroll, BPJS Ketenagakerjaan/Kesehatan & PPh 21 TER Indonesia

Gunakan playbook ini untuk menghitung komponen penggajian (*payroll*), iuran jaminan sosial wajib, pajak PPh Pasal 21, lembur, dan THR secara akurat serta sesuai regulasi ketenagakerjaan & perpajakan Indonesia. *(Catatan edukatif: pastikan selalu mengecek pembaruan batas upah maksimum BPJS dan UMR/UMP tahun berjalan).*

## 1. Tabel Tarif Iuran BPJS Wajib (Perusahaan vs Karyawan)

| Program Jaminan | Ditanggung Perusahaan | Ditanggung Karyawan | Batas Upah Maksimum (Cap)* | Pengaruh ke Bruto PPh 21 |
| :--- | :--- | :--- | :--- | :--- |
| **BPJS Kesehatan** | `4,0%` | `1,0%` | Rp12.000.000 / bulan | Iuran perusahaan **menambah** penghasilan bruto pajak |
| **JKK (Kecelakaan Kerja)** | `0,24% – 1,74%` (5 tingkat risiko) | `0%` | Tidak ada batas atas | Iuran perusahaan **menambah** penghasilan bruto pajak |
| **JKM (Kematian)** | `0,30%` | `0%` | Tidak ada batas atas | Iuran perusahaan **menambah** penghasilan bruto pajak |
| **JHT (Hari Tua)** | `3,70%` | `2,00%` | Tidak ada batas atas | Iuran perusahaan **tidak** menambah bruto; iuran karyawan pengurang di Desember |
| **JP (Pensiun)** | `2,00%` | `1,00%` | Diperbarui tiap Maret oleh BPJS TK | Sama seperti JHT (pengurang pajak di perhitungan ulang Desember) |

*\*Gunakan dasar perhitungan = Gaji Pokok + Tunjangan Tetap. Cek angka cap JP terbaru di portal SIPP BPJS Ketenagakerjaan setiap tahun.*

## 2. Perhitungan PPh 21 Skema TER (PP 58/2023 & PMK 168/2023)
- **Masa Januari – November**:
  1. Hitung **Penghasilan Bruto Bulanan** = `Gaji Pokok + Tunjangan Tetap/Tidak Tetap + Lembur + Bonus/THR + Premi BPJS Kesehatan (4%) + JKK + JKM`.
  2. Tentukan **Kategori TER** berdasarkan status PTKP awal tahun:
     - **TER A**: `TK/0`, `TK/1`, `K/0`
     - **TER B**: `TK/2`, `TK/3`, `K/1`, `K/2`
     - **TER C**: `K/3`
  3. `PPh 21 Bulanan = Penghasilan Bruto Bulanan × Tarif % TER sesuai bracket`.
- **Masa Desember (atau Bulan Berhenti Kerja)**:
  Hitung ulang pajak setahun penuh menggunakan tarif progresif Pasal 17 UU HPP (5%, 15%, 25%, 30%, 35%) dikurangi Biaya Jabatan (5%, maks Rp6 juta/tahun), iuran JHT+JP yang dibayar karyawan, dan PTKP. `PPh 21 Desember = Pajak Setahun - Total PPh 21 yang sudah dipotong Jan–Nov`.
- **Metode Tunjangan Pajak**: Pahami beda **Gross** (dipotong dari gaji), **Net** (ditanggung perusahaan, non-deductible secara fiskal), dan **Gross-Up** (perusahaan memberi tunjangan pajak yang sama persis dengan PPh 21, *deductible* secara fiskal).

## 3. Rumus Lembur (PP 35/2021) & THR Keagamaan
- **Upah Sejam**: `1 / 173 × Upah Sebulan` (Gaji Pokok + Tunjangan Tetap; jika ada tunjangan tidak tetap, dasar minimal 75% dari total upah sepanjang gaji pokok+tunjangan tetap < 75%).
- **Tarif Lembur Hari Kerja Biasa**: Jam ke-1 = `1,5x` upah sejam; Jam ke-2 dst = `2x` upah sejam (maksimal 4 jam/hari, 18 jam/minggu).
- **Tarif Lembur Hari Istirahat/Libur Resmi** (pola 5 hari kerja): Jam ke-1 s.d. ke-8 = `2x`; Jam ke-9 = `3x`; Jam ke-10 s.d. ke-12 = `4x`.
- **THR Keagamaan**: Masa kerja >= 12 bulan = `1 bulan upah`; masa kerja 1–11 bulan = `(Masa Kerja Bulan / 12) × 1 bulan upah`. Wajib dibayar paling lambat **H-7** hari raya, tidak boleh dicicil.

## 4. Checklist Siklus Payroll Bulanan
1. **Cut-Off Absensi & Lembur** (mis. tanggal 20): Validasi cuti, sakit ber-surat dokter, lembur disetujui atasan, dan perubahan status karyawan.
2. **Rekonsiliasi & Dual Approval**: Bandingkan total payroll bulan ini vs bulan lalu (*variance report*); setiap perubahan > 5% wajib dijelaskan sebelum transfer.
3. **Disbursement & Slip Gaji**: Kirim transfer bank massal + distribusikan slip gaji terenkripsi.
4. **Kepatuhan Pasca-Payroll**: Bayar BPJS Kesehatan (maks tgl 10), BPJS TK (maks tgl 15), setor PPh 21 (maks tgl 10 bulan berikutnya), dan lapor SPT Masa PPh 21 (maks tgl 20).

## 5. Standar Output
- Sajikan tabel rincian slip gaji langkah demi langkah (`Penghasilan Bruto | Potongan BPJS Karyawan | PPh 21 | Take Home Pay | Total Cost to Company (CTC)`), beserta penjelasan metode pajak yang dipilih.
