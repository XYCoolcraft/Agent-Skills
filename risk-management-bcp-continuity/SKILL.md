---
name: risk-management-bcp-continuity
title: Enterprise Risk Management (ISO 31000) & Business Continuity Plan (BCP)
category: business
weight: 3
summary: Playbook manajemen risiko perusahaan (ISO 31000) dan Business Continuity Plan (ISO 22301): Risk Register 5x5, Business Impact Analysis (BIA), RTO/RPO, mitigasi 4T, dan simulasi krisis.
triggers: risk management, manajemen risiko, business continuity plan, bcp, iso 31000, risk register, rto rpo, disaster recovery
---

# Enterprise Risk Management (ISO 31000) & Business Continuity Plan (BCP)

Banyak bisnis sehat lumpuh permanen dalam hitungan minggu ketika diterpa kebakaran gudang, serangan *ransomware*, banjir besar, gangguan pemasok tunggal, atau pemblokiran akun kanal penjualan utama. Gunakan playbook ini untuk membangun **Enterprise Risk Management (ERM)** dan **Business Continuity Plan (BCP)** yang praktis dan teruji.

## 1. Penyusunan Risk Register & Matriks Penilaian 5×5 (ISO 31000)
Identifikasi risiko pada 5 kategori: **Strategis, Operasional, Keuangan, Kepatuhan/Hukum, & Siber/Teknologi**. Hitung skor risiko sebelum kontrol (*Inherent Risk*) dan sesudah kontrol (*Residual Risk*):
- `Risk Score = Likelihood (1–5) × Impact (1–5)`
  - `15 – 25` (**Ekstrem / Merah**): Wajib mitigasi segera + pemantauan bulanan Direksi.
  - `8 – 14` (**Tinggi-Sedang / Kuning**): Rencana mitigasi terjadwal + pemantauan kuartalan.
  - `1 – 7` (**Rendah / Hijau**): Pantau rutin berkala.

**Empat Strategi Respons Risiko (4T)**:
1. **Terminate (Avoid)**: Hentikan aktivitas berisiko tak tertoleransi.
2. **Treat (Mitigate)**: Pasang kontrol preventif/detektif untuk menurunkan probabilitas atau dampak.
3. **Transfer**: Alihkan dampak finansial lewat asuransi (PAR — *Property All Risk*, *Business Interruption*, *Cyber Insurance*, asuransi pengiriman) atau klausul kontrak.
4. **Tolerate (Accept)**: Terima secara sadar jika biaya mitigasi melebihi potensi kerugian (tetap dalam batas *Risk Appetite*).

## 2. Business Impact Analysis (BIA) & Target Pemulihan (RTO / RPO)
Prioritaskan proses mana yang **harus hidup kembali paling cepat** saat bencana/gangguan terjadi:

| Tier Proses | Contoh Fungsi Kritis | RTO (Max Downtime) | RPO (Max Data Loss) | Strategi Pemulihan Minimum |
| :--- | :--- | :--- | :--- | :--- |
| **Tier 1 (Mission Critical)** | POS/Transaksi pembayaran, produksi inti, akses server utama, CS darurat | `<= 4 jam` | `<= 15 menit – 1 jam` | *Hot/Warm standby*, backup cloud multi-region terenkripsi, genset/UPS, prosedur *manual fallback* |
| **Tier 2 (Vital)** | Pengiriman/gudang, payroll, penagihan piutang, pengadaan bahan inti | `<= 24 – 48 jam` | `<= 24 jam` | Pemasok cadangan (*dual sourcing* minimal 20% volume), lokasi kerja alternatif/WFH |
| **Tier 3 (Important)** | Pelaporan rutin, marketing konten, proyek non-mendesak | `<= 5 – 7 hari` | `<= 7 hari` | Pemulihan standar pasca-stabilisasi Tier 1 & 2 |

## 3. Struktur Dokumen BCP 1-Halaman per Skenario Kritis
Jangan buat manual BCP 200 halaman yang terkunci di server yang justru sedang mati! Simpan salinan **offline + cetak** berisi:
1. **Pemicu Aktivasi & Struktur Tim Krisis (CMT)**: Siapa *Incident Commander*, PIC Operasional, PIC IT, dan PIC Komunikasi Klien/Media.
2. **Call Tree Darurat**: Nomor kontak alternatif (WA, telepon seluler, email pribadi) seluruh pimpinan, vendor IT, asuransi, dan otoritas lokal.
3. **Prosedur Workaround (Mode Darurat)**: Langkah konkret menjalankan operasi minimal saat listrik/internet/ERP/gudang lumpuh.
4. **Aturan Backup 3-2-1-1 (Anti-Ransomware)**: 3 salinan data, di 2 media berbeda, 1 di luar lokasi (*off-site cloud*), dan **1 salinan *immutable/offline*** yang tidak bisa dienkripsi *ransomware*.

## 4. Uji Coba Berkala (Tabletop Exercise)
Rencana BCP yang tidak pernah diuji hanyalah angan-angan. Lakukan **Tabletop Simulation 90 menit** minimal 1–2 kali/tahun (uji skenario nyata: *"Server utama kena ransomware jam 08.00 pagi saat payday"*) dan perbaiki celah yang ditemukan.

## 5. Standar Output
- Sajikan tabel **Risk Register 5×5** (Minimal 8–10 risiko spesifik bisnis user beserta skor Inherent vs Residual & rencana 4T), tabel **BIA (RTO/RPO)**, serta draf **BCP Action Card** untuk 2 skenario gangguan paling mematikan.
