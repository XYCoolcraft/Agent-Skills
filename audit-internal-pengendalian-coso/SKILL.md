---
name: audit-internal-pengendalian-coso
title: Audit Internal, Pengendalian Internal COSO & Anti-Fraud
category: business
weight: 3
summary: Metodologi audit internal berbasis risiko, kerangka COSO Internal Control, Segregation of Duties (SoD), deteksi fraud (Fraud Triangle), dan penyusunan temuan audit CCCE.
triggers: audit internal, pengendalian internal, coso framework, anti fraud, segregation of duties, temuan audit, sop kontrol, kebocoran kas
---

# Audit Internal, Pengendalian Internal COSO & Anti-Fraud

Gunakan playbook ini untuk merancang sistem pengendalian internal yang mencegah kebocoran aset, mendeteksi kecurangan (*occupational fraud*) sejak dini, dan melaksanakan audit internal berbasis risiko (*Risk-Based Internal Audit*) yang konstruktif.

## 1. Lima Komponen Kerangka COSO Internal Control
Setiap proses bisnis kritis (Penjualan, Pembelian, Kas/Bank, Persediaan, Payroll) harus dievaluasi melalui 5 pilar COSO:
1. **Control Environment**: Integritas manajemen, struktur wewenang jelas, kode etik, dan saluran *whistleblowing* anonim.
2. **Risk Assessment**: Identifikasi titik rawan kecurangan, *error*, dan ketidakpatuhan regulasi beserta dampak rupiah & probabilitasnya.
3. **Control Activities**: Otorisasi berjenjang, **Segregation of Duties (SoD)**, rekonsiliasi independen, dan kontrol fisik/akses IT.
4. **Information & Communication**: Pencatatan transaksi tepat waktu, jejak audit (*audit trail*) tidak bisa dihapus diam-diam, dan pelaporan anomali langsung ke manajemen puncak/Komite Audit.
5. **Monitoring Activities**: *Surprise cash/stock count*, tinjauan log transaksi bulanan, dan audit internal periodik.

## 2. Matriks Segregation of Duties (SoD) Wajib
Prinsip emas anti-fraud: **Satu orang tidak boleh memegang lebih dari satu fungsi** dari 4 peran: **Otorisasi (A)**, **Penyimpanan Aset (C)**, **Pencatatan (R)**, dan **Rekonsiliasi (V)**.

| Siklus Bisnis | Risiko Fraud Klasik | Kontrol SoD Minimum | Kontrol Kompensasi (Tim Kecil) |
| :--- | :--- | :--- | :--- |
| **Pembelian & AP** | Vendor fiktif, mark-up harga, *kickback* | Pembuat PO ≠ Penerima Barang ≠ Pembayar Bank | Wajib *3-way matching* (PO + Surat Jalan + Faktur) + approval Owner di token bank |
| **Penjualan & Kas** | *Skimming* (uang tak dicatat), *lapping* piutang | Kasir/Sales ≠ Pencatat Piutang ≠ Rekonsiliasi Bank | Nota bernomor urut cetak/POS, wajib struk ke pelanggan, rekonsiliasi bank harian oleh Owner |
| **Persediaan** | Pencurian stok, manipulasi kartu stok | Kepala Gudang ≠ Pencatat Sistem ≠ Tim Stock Opname | *Blind cycle count* mendadak bulanan untuk item bernilai tinggi (Kelas A) |
| **Payroll** | Karyawan hantu (*ghost employee*), lembur fiktif | HR Pembuat Data ≠ Finance Pembayar ≠ Atasan Approve Lembur | Rekonsiliasi daftar payroll vs absensi biometrik & data BPJS aktif |

## 3. Prosedur Audit & Red Flags Fraud (ACFE)
Lakukan **Data Analytics Audit** sederhana pada data transaksi (Excel/SQL) untuk mendeteksi anomali:
- **Split Purchase**: Banyak transaksi PO tepat di bawah batas otorisasi (mis. limit Rp10 juta, muncul 5 PO Rp9,8 juta ke vendor sama dalam 1 minggu).
- **Duplicate Payment**: Nomor faktur, nominal, atau tanggal identik dibayar ganda.
- **Vendor-Employee Match**: Alamat, nomor rekening, atau nomor HP vendor sama dengan data karyawan.
- **Weekend/After-Hours Entries**: Jurnal manual penyesuaian besar diinput tengah malam atau hari libur.

## 4. Format Penulisan Temuan Audit (Struktur 5C / CCCE)
Setiap temuan audit wajib ditulis objektif, berbasis bukti, dan solutif:
1. **Condition (Kondisi)**: Fakta penyimpangan yang ditemukan + sampel bukti kuantitatif (mis. "14 dari 50 transaksi pembelian tanpa surat jalan").
2. **Criteria (Kriteria)**: Standar/SOP/regulasi yang seharusnya dipatuhi.
3. **Cause (Akar Masalah)**: Mengapa terjadi (sistem lemah, kurang SoD, SOP tidak jelas—bukan sekadar menyalahkan individu).
4. **Consequence / Effect (Dampak)**: Kerugian finansial aktual/potensial, risiko pajak, atau risiko reputasi.
5. **Corrective Action (Rekomendasi)**: Tindakan perbaikan terukur + PIC + tenggat waktu (*due date*).

## 5. Standar Output
- Sajikan **Risk & Control Matrix (RCM)**, daftar prosedur uji petik (*sampling audit program*), matriks SoD spesifik sesuai ukuran tim user, serta draf laporan temuan audit format 5C.
