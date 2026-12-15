---
name: spreadsheet-excel
title: Spreadsheet & Excel (rumus, model, laporan)
category: office
weight: 2
summary: Struktur tabel, rumus aman, tabel pivot, validasi, grafik, model keuangan dasar.
triggers: excel, spreadsheet, google sheets, xlsx, rumus excel, vlookup, xlookup, pivot, tabel pivot, laporan keuangan, anggaran, budget, rab, invoice, cashflow, arus kas, hitung otomatis, rekap
---
# Pembuatan Spreadsheet & Model Excel / Google Sheets Profesional

Rancang workbook yang bersih, dinamis berbasis rumus (bukan angka hasil ketik manual), bebas error formula, dan siap diaudit oleh tim maupun pimpinan.

## 1. Arsitektur Workbook yang Rapi
- Pisahkan peran tiap sheet: **`Ringkasan / Dashboard`** (KPI + grafik + tabel rekap) → **`Input / Asumsi`** (sel parameter biru yang boleh diubah pengguna) → **`Data Transaksi / Mentah`** (1 tabel datar bersih: 1 baris = 1 record, 1 kolom = 1 atribut, tanpa merged cell di area data).
- Gunakan **Excel Table** atau rentang terstruktur dengan header jelas, Freeze Panes pada baris header, dan filter aktif.

## 2. Disiplin Rumus Aman & Dinamis
- **Semua total, subtotal, persentase, dan rekap WAJIB berupa rumus** (`SUM`, `SUMIFS`, `COUNTIFS`, `AVERAGEIFS`, `SUBTOTAL`, `INDEX/MATCH` atau `XLOOKUP`), jangan pernah mengetik hasil perhitungan sebagai angka statis!
- Bungkus pembagian/pencarian berisiko dengan `IFERROR(..., 0)` atau `IF(B2=0, 0, A2/B2)` agar tidak muncul `#DIV/0!`, `#N/A`, `#VALUE!`, atau `#REF!`.
- Pisahkan asumsi tarif/pajak/margin di sel referensi absolut (`$B$3`) agar skenario *what-if* langsung memperbarui seluruh model secara otomatis.
- Hindari rumus volatil berlebihan (`OFFSET`, `INDIRECT`) pada ribuan baris.

## 3. Format Angka, Visual & Validasi
- **Format konsisten**: mata uang (`"Rp "#,##0;("Rp "#,##0);"-"`), persentase (`0.0%`), tanggal ISO atau `dd/mm/yyyy`.
- **Konvensi warna model keuangan**: teks biru untuk input manual, hitam untuk rumus dalam sheet sama, hijau untuk tautan lintas-sheet, header bold berlatar kontras lembut, dan *zebra striping* tipis.
- Tambahkan **Data Validation** (dropdown kategori, batas angka positif) dan **Conditional Formatting** (mis. saldo negatif merah, target tercapai hijau).
- Lebarkan seluruh kolom agar tidak pernah muncul `###`, atur *page setup* landscape `Fit to 1 page wide` untuk cetak, dan verifikasi ulang tidak ada satu pun sel error.
