---
name: bisnis-konstruksi-rab-scurve-proyek
title: Bisnis Konstruksi: Penyusunan RAB, AHSP, Kurva-S & Kontrol Proyek
category: business
weight: 3
summary: Playbook manajemen proyek konstruksi & kontraktor: struktur BoQ/RAB berbasis AHSP, perhitungan koefisien upah/bahan, Kurva-S & Earned Value (CPI/SPI), termin, dan retensi.
triggers: rab konstruksi, kurva s, ahsp, kontraktor proyek, earned value, retensi proyek, bill of quantities, manajemen proyek konstruksi
---

# Bisnis Konstruksi: Penyusunan RAB, AHSP, Kurva-S & Kontrol Proyek

Dalam bisnis konstruksi, keuntungan proyek hilang bukan di akhir proyek, melainkan sejak kesalahan hitung koefisien **RAB**, lemahnya pengawasan material di lapangan, dan keterlambatan pencairan termin. Gunakan playbook ini untuk menyusun anggaran proyek yang presisi serta mengendalikan biaya dan jadwal secara terukur.

## 1. Struktur Penyusunan RAB & AHSP (Analisa Harga Satuan Pekerjaan)
Bangun RAB secara *bottom-up* dari gambar kerja (*DED — Detail Engineering Design*):
1. **Work Breakdown Structure (WBS) & BoQ**: Pecah pekerjaan menjadi item terukur (Pekerjaan Persiapan, Tanah & Pondasi, Struktur Beton/Baja, Arsitektur/Finishing, MEP — Mekanikal Elektrikal Plumbing) beserta volume (`m³`, `m²`, `m'`, `kg`, `unit`, `ls`).
2. **Harga Satuan Pekerjaan (HSP)** berbasis **AHSP PUPR** atau data produktivitas aktual kontraktor:
   `HSP = (Σ Koefisien Bahan × Harga Bahan) + (Σ Koefisien Upah × Upah Harian) + (Σ Koefisien Alat × Sewa Alat)`
3. **Overhead, Profit & Pajak**:
   - Tambahkan **Overhead Proyek & Kantor Pusat** (`8% – 12%`) serta **Profit Kontraktor** (`10% – 15%`) di atas biaya langsung (*Direct Cost*) untuk membentuk **RAP vs RAB**.
   - **RAP (Rencana Anggaran Pelaksanaan)** adalah plafon biaya internal tim lapangan (harus 10%–20% lebih ketat dari RAB kontrak dengan Owner).
   - Perhitungkan **PPN 11%** dan pemotongan **PPh Final Jasa Konstruksi Pasal 4(2)** (tarif bervariasi 1,75%–4% tergantung kualifikasi SBU/non-SBU dan jenis pekerjaan sesuai PP 9/2022).

## 2. Pengendalian Jadwal & Biaya: Kurva-S & Earned Value Management (EVM)
Hitung bobot tiap item pekerjaan: `Bobot Item (%) = (Nilai Item / Total Nilai Kontrak) × 100%`, lalu distribusikan per minggu untuk membentuk **Kurva-S Rencana (Planned Value / PV)**. Pantau setiap minggu dengan 3 metrik EVM:

| Metrik EVM | Rumus | Interpretasi Kritis |
| :--- | :--- | :--- |
| **SPI (Schedule Performance Index)** | `EV / PV` (`Bobot Aktual / Bobot Rencana`) | `< 1,0` = Proyek **terlambat** (butuh *crashing*/lembur/tambah tim) |
| **CPI (Cost Performance Index)** | `EV / AC` (`Nilai Progres / Biaya Aktual Keluar`) | `< 1,0` = Proyek **over-budget** (audit waste material & produktivitas tukang) |
| **EAC (Estimate at Completion)** | `BAC / CPI` (Total Anggaran / CPI saat ini) | Proyeksi total biaya akhir jika tren inefisiensi tidak diperbaiki |

- **Batas Kritis Deviasi**: Jika deviasi progres aktual tertinggal `> 5%–10%` dari Kurva-S rencana, segera terbitkan **Show Cause Meeting (SCM)** internal dan rencana percepatan (*recovery plan*).

## 3. Manajemen Cashflow Konstruksi: Termin, Retensi & Addendum
- **Struktur Termin Sehat**: Negosiasikan **Uang Muka (DP) 20%–30%** agar kontraktor tidak menalangi modal kerja terlalu besar; ikuti dengan termin progres (mis. 25%, 50%, 75%, 95% saat BAST-1) dan **Retensi 5%** selama masa pemeliharaan (3–6 bulan hingga BAST-2).
- **Kontrol Pekerjaan Tambah-Kurang (Variation Order / CCO)**: **DILARANG** mengeksekusi perubahan desain/spesifikasi permintaan Owner secara lisan. Wajib buat *Site Instruction* + persetujuan harga & perpanjangan waktu (*EOT — Extension of Time*) tertulis sebelum dikerjakan.
- **Kontrol Material & Mandor**: Gunakan sistem *Material Request* berbasis volume RAP; bayar mandor berdasarkan **opname volume terpasang yang lolos QC**, bukan sekadar harian tanpa target output.

## 4. Standar Output
- Sajikan tabel struktur RAB/BoQ dengan kolom `Uraian | Volume | Satuan | Harga Satuan | Total | Bobot %`, simulasi RAP vs RAB & pajak konstruksi, format evaluasi mingguan Kurva-S/EVM, serta checklist mitigasi sengketa *Variation Order*.
