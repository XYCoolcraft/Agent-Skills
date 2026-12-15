---
name: analisis-laporan-keuangan-rasio-dcf
title: Analisis Laporan Keuangan (Rasio Likuiditas, ROE, DuPont & DCF)
category: business
weight: 3
summary: Kerangka analisis fundamental laporan keuangan: rasio likuiditas/solvabilitas/profitabilitas, dekomposisi DuPont ROE, Cash Conversion Cycle, dan valuasi DCF/EV-EBITDA.
triggers: analisis laporan keuangan, rasio keuangan, roe, roa, current ratio, dcf valuation, dupont analysis, ebitda, cash conversion cycle
---

# Analisis Laporan Keuangan (Rasio Likuiditas, ROE, DuPont & DCF)

Gunakan kerangka ini untuk membedah kesehatan finansial, kualitas laba, efisiensi modal kerja, dan nilai intrinsik perusahaan secara objektif—baik untuk evaluasi internal manajemen, analisis kredit perbankan, maupun investasi saham/bisnis privat.

## 1. Matriks Rasio Keuangan Utama & Benchmark Sehat
Jangan pernah menilai satu rasio secara terisolasi; bandingkan secara **tren historis (3–5 tahun)** dan **peer industri**.

| Kategori | Rasio | Rumus Eksak | Zona Sehat Umum* | Indikasi Risiko |
| :--- | :--- | :--- | :--- | :--- |
| **Likuiditas** | Current Ratio | `Aset Lancar / Liabilitas Lancar` | `1,5x – 2,5x` | `< 1,0x` risiko gagal bayar jangka pendek; `> 3,5x` kas/stok menganggur |
| **Likuiditas** | Quick Ratio | `(Kas + Piutang + Investasi Lancar) / Liabilitas Lancar` | `>= 1,0x` | Ketergantungan tinggi pada likuidasi stok lambat |
| **Solvabilitas** | Debt-to-Equity (DER) | `Total Utang Berbunga / Total Ekuitas` | `< 1,5x` (non-bank) | Leverage agresif rentan kenaikan suku bunga |
| **Solvabilitas** | Interest Coverage (ICR) | `EBIT / Beban Bunga` | `>= 3,0x` | `< 1,5x` sinyal *financial distress* |
| **Profitabilitas** | Gross Profit Margin | `(Pendapatan - HPP) / Pendapatan` | Tergantung sektor | Tren turun menandakan perang harga atau inflasi COGS |
| **Profitabilitas** | EBITDA Margin | `(EBIT + Depresiasi + Amortisasi) / Pendapatan` | `15% – 35%` | Proxy kas operasional sebelum struktur modal & pajak |
| **Efisiensi** | Cash Conversion Cycle | `DIO + DSO - DPO` | Semakin rendah semakin baik | Siklus panjang menyedot modal kerja saat omzet tumbuh |

*\*Benchmark bervariasi: ritel modern sering memiliki Current Ratio < 1,0x namun tetap sehat karena CCC negatif.*

## 2. Dekomposisi DuPont & Kualitas Laba (Earnings Quality)
Bedah sumber **Return on Equity (ROE)** menggunakan persamaan DuPont 3-faktor:
- `ROE = Net Profit Margin × Asset Turnover × Equity Multiplier`
- `ROE = (Laba Bersih / Pendapatan) × (Pendapatan / Total Aset) × (Total Aset / Ekuitas)`
- **Uji Kualitas Laba**: Hitung `Cash Flow Conversion Ratio = Arus Kas Operasi (CFO) / Laba Bersih`. Jika rasio `< 0,8x` selama 2 tahun berturut-turut, selidiki penumpukan piutang fiktif, kapitalisasi beban agresif, atau lonjakan persediaan tak terjual.
- **Komponen Modal Kerja**:
  - `DSO (Days Sales Outstanding) = (Piutang Usaha / Pendapatan Kredit) × 365`
  - `DIO (Days Inventory Outstanding) = (Persediaan / HPP) × 365`
  - `DPO (Days Payable Outstanding) = (Utang Usaha / HPP) × 365`

## 3. Valuasi Intrinsik: Discounted Cash Flow (DCF) & Multiples
1. **Free Cash Flow to the Firm (FCFF)**:
   `FCFF = EBIT × (1 - Tarif Pajak) + D&A - CapEx - ΔNet Working Capital`
2. **Weighted Average Cost of Capital (WACC)**:
   `WACC = (E / (D+E)) × Ke + (D / (D+E)) × Kd × (1 - t)`
   Di mana `Ke = Rf + β × ERP + Country Risk Premium` (gunakan yield SUN 10-tahun Indonesia sebagai proksi `Rf` dalam Rupiah).
3. **Terminal Value (Gordon Growth)**:
   `TV = FCFF_(n+1) / (WACC - g)` — pastikan pertumbuhan terminal `g` **tidak melebihi** pertumbuhan PDB nominal jangka panjang (umumnya 3%–5% untuk IDR).
4. **Enterprise Value ke Equity Value**:
   `Equity Value = Enterprise Value - Total Utang Berbunga - Kepentingan Nonpengendali + Kas & Setara Kas`.
5. **Cross-Check Relatif**: Bandingkan hasil DCF dengan *EV/EBITDA*, *P/E*, dan *P/BV* perusahaan pembanding (*comparable peers*).

## 4. Pitfall Analisis yang Wajib Dihindari
- Menggunakan **EBITDA** sebagai pengganti kas bebas pada bisnis padat modal (manufaktur/logistik) yang membutuhkan *maintenance CapEx* besar setiap tahun.
- Mencampur mata uang nominal (IDR vs USD) antara proyeksi arus kas dan tingkat diskonto WACC.
- Mengabaikan pos *one-off* (keuntungan penjualan aset, revaluasi properti) saat menghitung laba inti.

## 5. Standar Output
- Sajikan tabel ringkasan rasio multi-periode, interpretasi 3–5 temuan utama (kekuatan & *red flags*), serta analisis sensitivitas 2 arah (WACC vs `g`) apabila menyusun valuasi DCF.
