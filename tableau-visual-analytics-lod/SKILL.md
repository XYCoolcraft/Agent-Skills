---
name: tableau-visual-analytics-lod
title: Tableau Visual Analytics, LOD Expressions & Workbook Optimization
category: data
weight: 3
summary: Analitik visual tingkat lanjut di Tableau: Order of Operations, Level of Detail (FIXED/INCLUDE/EXCLUDE), Table Calculations, Parameter Actions, dan tuning Hyper Extract.
triggers: tableau, lod expression, tableau fixed include exclude, table calculation, tableau dashboard, hyper extract, order of operations tableau
---

# Tableau Visual Analytics, LOD Expressions & Workbook Optimization

Kesalahan paling sering di Tableau—angka persentase meleset saat filter diubah, rata-rata dari rata-rata yang salah, atau dashboard memuat 20 detik—hampir semuanya berakar dari ketidakpahaman terhadap **Tableau Order of Operations** dan pemilihan antara **LOD Expressions vs Table Calculations**.

## 1. Tableau Order of Operations (Wajib Hafal!)
Urutan eksekusi filter dan kalkulasi dari atas ke bawah:
1. **Extract Filters** → 2. **Data Source Filters** → 3. **Context Filters** (abu-abu di rak Filter)
4. **Sets, Conditional Filters, Top N, `FIXED` LOD**
5. **Dimension Filters** (biru standar)
6. **`INCLUDE` / `EXCLUDE` LOD**, Data Blending
7. **Measure Filters** (hijau)
8. **Table Calculations** (`RUNNING_SUM`, `WINDOW_AVG`, `RANK`, `LOOKUP`) & **Table Calc Filters** (`LOOKUP(MIN([Date]), 0)` — menyembunyikan baris visual **tanpa** merusak kalkulasi berjalan!)

**Implikasi Kritis**: `FIXED` LOD dieksekusi **SEBELUM** Dimension Filter! Jika Anda ingin Dimension Filter (mis. `Region = 'Jawa'`) memengaruhi `FIXED` LOD atau `Top 10`, klik kanan filter tersebut → **Add to Context**.

## 2. Menguasai LOD Expressions (`FIXED`, `INCLUDE`, `EXCLUDE`)
- **`FIXED`**: menghitung pada granularitas eksak terlepas dari dimensi di tampilan (ideal untuk analisis *cohort acquisition date*, frekuensi order per pelanggan, atau rasio terhadap total grup).
  ```sql
  // Tanggal pembelian pertama tiap pelanggan (untuk Cohort Retention Analysis)
  { FIXED [Customer ID] : MIN([Order Date]) }
  ```
- **`INCLUDE`**: menambah dimensi lebih detail daripada yang tampil di visual (mis. menghitung rata-rata *total belanja per order* di level kategori tanpa menaruh `Order ID` di view: `AVG({ INCLUDE [Order ID] : SUM([Sales]) })`).
- **`EXCLUDE`**: mengabaikan dimensi yang sedang tampil di visual (mis. membandingkan kontribusi sub-kategori terhadap total kategori pada satu sumbu).
- **Aturan Kinerja**: jika kalkulasi bisa diselesaikan dengan **Table Calculation** (`% of Total`, `Moving Average`, `YoY Difference`) di level visual, gunakan Table Calc daripada `FIXED` LOD karena tidak memicu *sub-query* tambahan ke database!

## 3. Interaktivitas Modern & Prinsip Desain Dashboard
- **Dynamic Zone Visibility (DZV)** + **Parameter Actions**: bangun *sheet swapping*, toggle KPI, dan *drill-down* asimetris tanpa *container hack* lawas.
- **Relationships (Noodles) vs Physical Joins**: gunakan **Logical Relationships** (default Tableau modern) agar tabel dengan granularitas berbeda (mis. `Actual Sales` harian vs `Target` bulanan) tidak mengalami *fan-out / double counting*!
- **Desain Anti-Clutter**: maksimal 3–4 visual kohesif per layar (*BANs / KPI Cards* di atas → tren di tengah → rincian/drill-down di bawah), warna semantik konsisten (abu-abu untuk konteks, 1 warna aksen untuk fokus), hindari pie chart >4 irisan dan tabel ribuan baris.

## 4. Optimasi Performa Workbook (Target Load < 3 Detik)
- Gunakan **Hyper Extract** (`.hyper`) dengan *aggregate to visible dimensions* dan *hide unused fields* bila tidak butuh live query.
- **Hindari `COUNTD()` berlebih & String Regex/Contains berat** pada jutaan baris; dorong kalkulasi string/klasifikasi statis ke lapis SQL/dbt sebelum masuk Tableau.
- Batasi jumlah *Quick Filters* dengan opsi *"Only Relevant Values"* (memicu query kaskade tiap klik) dan gunakan **Performance Recorder** (`Help → Settings and Performance`) untuk mengisolasi worksheet/query terlama.

## 5. Standar Output
Berikan desain data model (Relationships vs Joins), formula LOD / Table Calc lengkap beserta pengaturan *Compute Using* dan *Context Filters* sesuai Order of Operations, rancangan wireframe layout dashboard, dan checklist optimasi performa.
