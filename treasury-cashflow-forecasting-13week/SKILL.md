---
name: treasury-cashflow-forecasting-13week
title: Treasury, Manajemen Likuiditas & Cashflow Forecasting 13-Week
category: business
weight: 3
summary: Sistem manajemen kas mingguan (13-Week Direct Cash Flow Forecast), pengelolaan working capital, credit line, kas minimum buffer, dan protokol krisis likuiditas.
triggers: cashflow forecast, 13 week cashflow, treasury, manajemen kas, arus kas mingguan, runway bisnis, likuiditas perusahaan
---

# Treasury, Manajemen Likuiditas & Cashflow Forecasting 13-Week

Perusahaan yang mencetak laba di laporan laba rugi tetap bisa bangkrut karena kehabisan kas (*cash crunch*). Gunakan **13-Week Direct Cash Flow Forecast** sebagai radar operasional mingguan untuk menjaga likuiditas, mengoptimalkan modal kerja, dan mengantisipasi defisit sebelum terjadi.

## 1. Mengapa 13 Minggu (1 Kuartal Penuh)?
- Horizon 13 minggu cukup panjang untuk menangkap seluruh siklus pembayaran (gaji bulanan, setoran pajak masa, termin kredit vendor 30–60 hari, cicilan utang kuartalan, hingga THR), namun cukup dekat untuk diprediksi berdasarkan faktur nyata (*bottom-up*), bukan asumsi makro.
- Gunakan **metode langsung (*direct method*)**: catat kas masuk dan kas keluar riil yang menyentuh rekening bank, **bukan** angka akrual laba rugi.

## 2. Struktur Tabel 13-Week Cash Flow Forecast

| Pos Arus Kas | W1 | W2 | W3 | ... | W13 | Sumber Data Utama |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Saldo Kas Awal (Opening Cash)** | `Rp...` | `=W1 Akhir` | `=W2 Akhir` | ... | `=W12 Akhir` | Rekening koran seluruh bank operasional |
| **(+) Kas Masuk Operasional** | | | | | | |
| - Penjualan Tunai / Settlement POS & Marketplace | | | | | | Tren historis 4 minggu + jadwal pencairan T+1/T+3 |
| - Penagihan Piutang (AR Collections) | | | | | | Daftar faktur jatuh tempo × probabilitas bayar klien |
| **(-) Kas Keluar Operasional** | | | | | | |
| - Pembayaran Supplier / Bahan Baku (AP) | | | | | | Daftar PO & faktur vendor jatuh tempo |
| - Gaji, BPJS & Komisi Karyawan | | | | | | Jadwal payroll tanggal 25–30 + iuran BPJS tgl 10–15 |
| - Sewa, Utilitas, Iklan & Operasional Rutin | | | | | | Kontrak sewa, tagihan rutin, limit kartu iklan |
| - Pajak (PPN, PPh 21/23/Final) | | | | | | Estimasi kas pajak masa & tahunan |
| **Arus Kas Operasional Bersih (Net Operating CF)** | | | | | | `Kas Masuk - Kas Keluar` |
| **(+/-) Investasi & Pendanaan (CapEx, Pinjaman, Dividen)** | | | | | | Jadwal angsuran bank & pembelian aset |
| **Saldo Kas Akhir (Ending Cash)** | | | | | | `Opening + Net Operating + Inv/Fin` |
| **Minimum Cash Buffer (Target Aman)** | | | | | | Mis. `>= 1,5x` total biaya tetap bulanan |
| **Surplus / (Defisit) di atas Buffer** | | | | | | Pemicu aksi penarikan fasilitas kredit / efisiensi |

## 3. Rumus & Metrik Treasury Harian
- **Cash Runway (Bulan)** = `Total Kas Tersedia (Unrestricted) / Rata-rata Net Burn Rate Bulanan`.
- **Liquidity Coverage**: Pertahankan *operating cash buffer* minimal **4–8 minggu biaya operasional wajib** (gaji + sewa + bahan pokok) di rekening likuid.
- **Forecast Variance Check**: Setiap Senin pagi, bandingkan `Forecast Minggu Lalu vs Aktual Bank`. Jika varians > 10% pada pos tertentu, perbaiki asumsi *collection timing* atau disiplin approval PO.

## 4. Tuas Cepat Saat Proyeksi Menunjukkan Defisit (Liquidity Playbook)
1. **Percepat Kas Masuk (Accelerate AR)**: Berikan diskon pelunasan cepat (mis. `2/10 net 30`), ubah syarat klien baru menjadi DP 30%–50%, aktifkan penagihan otomatis H-7, H-1, H+3, dan cairkan saldo mengendap di *payment gateway*/marketplace.
2. **Perlambat Kas Keluar Secara Etis (Stretch AP)**: Negosiasikan termin vendor utama dari 14 hari ke 30/45 hari, hentikan pembelian stok *slow-moving*, dan terapkan **Payment Run Mingguan** (bayar vendor hanya tiap Jumat setelah disetujui CFO/Owner).
3. **Prioritas Pembayaran Krisis (Triage Tier)**:
   - *Tier 1 (Wajib)*: Payroll inti, bahan baku untuk pesanan yang langsung menghasilkan kas, listrik/server produksi, pajak berisiko denda.
   - *Tier 2 (Negosiasi)*: Sewa, cicilan bank (ajukan restrukturisasi), vendor strategis.
   - *Tier 3 (Tunda/Stop)*: CapEx ekspansi, iklan non-profitable, langganan SaaS tidak terpakai.

## 5. Standar Output
- Sajikan template tabel 13-week rolling forecast siap pakai, analisis *cash trough* (minggu dengan saldo terendah), daftar 5 aksi konkret perbaikan modal kerja, serta kebijakan *cash sweep* untuk menempatkan kas menganggur pada instrumen likuid aman (deposito on-call/RDPU).
