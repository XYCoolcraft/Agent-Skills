---
name: powerbi-dax-data-modeling
title: Power BI Star Schema Data Modeling & Advanced DAX
category: data
weight: 3
summary: Rekayasa analitik Power BI berkinerja tinggi: Star Schema VertiPaq, evaluasi Filter vs Row Context, CALCULATE/Time Intelligence, Calculation Groups, dan optimasi DAX Studio.
triggers: power bi, dax, star schema, vertipaq, calculate dax, time intelligence, power query, dax studio
---

# Power BI Star Schema Data Modeling & Advanced DAX

90% masalah performa lambat dan rumus DAX yang berbelit 40 baris di Power BI bukan disebabkan DAX itu sendiri, melainkan **model data yang salah** (tabel tunggal datar raksasa / *snowflake* berantai / relasi *many-to-many* dua arah). Di atas **Star Schema** yang bersih, DAX menjadi pendek, cepat, dan mudah dipelihara.

## 1. Aturan Emas Data Modeling (VertiPaq Engine)
- **Star Schema Murni**: pisahkan **Fact Tables** (transaksi/event, kolom sempit: *foreign keys* + angka ukuran) dan **Dimension Tables** (`DimDate`, `DimProduct`, `DimCustomer`, *unique primary key*, relasi **1-to-Many single-direction** dari Dim → Fact).
- **Hindari Bi-Directional Filtering & Many-to-Many**: relasi dua arah menyebabkan ambiguitas jalur filter dan lonjakan biaya query; aktifkan hanya secara eksplisit di dalam measure tertentu via `CROSSFILTER(...)`.
- **Kompresi VertiPaq**: kompresi kolom bergantung pada **kardinalitas** (jumlah nilai unik). Pisahkan kolom `DateTime` menjadi `Date` dan `Time` terpisah, hapus kolom ID/GUID yang tidak dipakai relasi/visual, dan matikan **Auto Date/Time** di opsi Power BI (selalu buat tabel `DimDate` eksplisit dan tandai *Mark as Date Table*!).
- **Calculated Columns vs Measures**: JANGAN buat *Calculated Column* untuk rasio/agregasi (memakan RAM permanen dan tidak merespons filter!). Lakukan transformasi struktural di **SQL / Power Query (Query Folding)** dan seluruh agregasi dinamis di **Measures**.

## 2. Memahami Evaluation Context & Pola DAX Produksi
- **Row Context** (iterasi baris per baris pada `SUMX`, `FILTER`, calculated column) vs **Filter Context** (himpunan filter dari slicer, visual, dan `CALCULATE`).
- **`CALCULATE`** adalah satu-satunya fungsi yang dapat memodifikasi *Filter Context* dan melakukan **Context Transition** (mengubah *Row Context* menjadi *Filter Context* ekuivalen).
- **Filter Kolom, BUKAN Seluruh Tabel!**:
```dax
-- BENAR: filter kolom spesifik + pakai VAR agar tidak dihitung berulang (materialisasi 1x)
Revenue YoY % =
VAR CurrentRev = [Total Revenue]
VAR PrevYearRev =
    CALCULATE(
        [Total Revenue],
        SAMEPERIODLASTYEAR(DimDate[Date])
    )
RETURN
    DIVIDE(CurrentRev - PrevYearRev, PrevYearRev)

-- SALAH (LAMBAT): FILTER(FactSales, FactSales[Status] = "Paid") memuat seluruh tabel ke memori!
-- BENAR:
Paid Revenue =
CALCULATE(
    [Total Revenue],
    KEEPFILTERS(FactSales[Status] = "Paid")
)
```
- **Calculation Groups (Tabular Editor)**: daripada membuat 50 measure duplikat (`Sales YTD`, `Sales YoY`, `Cost YTD`, `Cost YoY`, `Margin YTD`...), buat **1 Calculation Group** `Time Intelligence` (`YTD`, `MTD`, `YoY %`, `Rolling 12M`) menggunakan `SELECTEDMEASURE()`.

## 3. Optimasi Performa & Diagnostik (DAX Studio / Performance Analyzer)
- **Formula Engine (FE) vs Storage Engine (SE)**: SE multithreaded dan super cepat; FE single-threaded. Cek *Server Timings* di DAX Studio: hindari `CallbackDataID` (tanda ekspresi kompleks seperti `IF` bersarang di dalam iterator memaksa SE memanggil FE jutaan kali!).
- **DirectQuery vs Import vs Direct Lake**: default ke **Import Mode** untuk kecepatan sub-detik; pakai **Direct Lake (Fabric)** atau **Composite + Aggregations** hanya saat ukuran data melebihi kapasitas memori atau butuh *near real-time*.

## 4. Standar Output
Berikan diagram Star Schema (Fact/Dim + arah relasi), langkah Power Query M dengan *query folding*, rumus DAX bersih berpola `VAR`/`DIVIDE`/`KEEPFILTERS` (termasuk Time Intelligence & semi-additive balance), serta checklist audit VertiPaq Analyzer.
