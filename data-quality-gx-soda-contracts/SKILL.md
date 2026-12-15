---
name: data-quality-gx-soda-contracts
title: Data Quality Engineering: Great Expectations, Soda & Data Contracts
category: data
weight: 3
summary: Menjamin integritas pipeline data & ML: Open Data Contract Standard (ODCS), validasi Great Expectations/SodaCL/dbt tests, circuit breaker Write-Audit-Publish (WAP), dan deteksi anomali volume.
triggers: data quality, great expectations, soda core, data contracts, write audit publish, data observability, schema drift
---

# Data Quality Engineering: Great Expectations, Soda & Data Contracts

Satu kolom harga yang berubah diam-diam dari Rupiah ke sen, duplikasi baris akibat *retry* ETL, atau 40% nilai `NULL` baru karena bug aplikasi hulu dapat merusak laporan keuangan direksi dan meracuni model ML selama berminggu-minggu. **Data Quality Engineering** memindahkan deteksi dari "komplain user di dashboard" ke **gerbang otomatis di hulu** (*shift-left*).

## 1. Data Contracts (Perjanjian Produsen–Konsumen)
Sebelum membangun ratusan aturan ad-hoc, tetapkan **Data Contract** (YAML versi Git, mis. Open Data Contract Standard / `datacontract-cli`) antara tim aplikasi produsen dan tim data konsumen yang mencakup 4 komponen:
1. **Schema & Semantics**: nama kolom, tipe data ketat, `NOT NULL`, *primary key*, enum valid, satuan (IDR, UTC ISO-8601).
2. **Quality Rules**: batas rentang numerik, integritas referensial, aturan lintas kolom (`net_amount <= gross_amount`).
3. **SLA / Freshness**: tabel harus terbarui sebelum 06:00 WIB dengan keterlambatan maksimal 15 menit.
4. **Evolution Policy**: perubahan *breaking* (hapus/ubah tipe kolom) wajib lewat periode depresiasi 30 hari & versi baru, dicek otomatis di CI/CD PR!

## 2. Pola Write–Audit–Publish (WAP) — Circuit Breaker
JANGAN validasi data *setelah* menimpa tabel produksi! Gunakan pola **WAP** (sangat mulus dengan Iceberg branching / dbt staging):
1. **Write**: tulis batch baru ke tabel staging atau *Iceberg branch* `audit_20261215`.
2. **Audit**: jalankan suite validasi **Great Expectations (GX)** / **Soda Core** / **dbt tests**.
   - **Hard Failures (Quarantine / Halt)**: pelanggaran PK unik, *schema breaking*, null > 0% pada ID/amount, baris = 0 → **STOP publish**, kirim data gagal ke tabel *dead-letter/quarantine*, picu alert PagerDuty/Slack!
   - **Soft Warnings (Alert Only)**: pergeseran distribusi ringan (mis. rata-rata nilai transaksi naik 20%), anomali musiman → tetap publish, catat metrik & notifikasi tim.
3. **Publish**: lakukan *atomic swap / fast-forward merge* ke tabel produksi hanya jika seluruh Hard Check lulus.

## 3. Contoh Aturan SodaCL (Deklaratif & Terbaca Bisnis)
```yaml
checks for fact_orders:
  - row_count > 0
  - missing_count(order_id) = 0
  - duplicate_count(order_id) = 0
  - invalid_count(currency) = 0:
      valid values: [IDR, USD, SGD]
  - failed rows:
      name: net_exceeds_gross
      fail query: |
        SELECT order_id FROM fact_orders WHERE net_amount > gross_amount
  - freshness(created_at) < 2h
  - anomaly score for row_count < default   # Deteksi drop/spike volume otomatis
```

## 4. Enam Dimensi Kualitas Data & Failure Modes
Pantau keenam dimensi secara terukur: **Completeness**, **Uniqueness**, **Validity**, **Accuracy**, **Consistency**, dan **Timeliness/Freshness**.
- **Alert Fatigue (Kegagalan #1)**: memasang 200 aturan sensitif tanpa *severity tier* membuat tim mengabaikan semua notifikasi Slack. Mulai dari 10–15 *Tier-1 Critical Tables* dengan maks 5–8 cek tajam ber-owner jelas.
- **Biaya Scan Warehouse**: pada tabel miliaran baris (BigQuery/Snowflake), JANGAN jalankan full-table scan tiap jam! Jalankan validasi secara **inkremental hanya pada partisi baru** (`WHERE event_date = CURRENT_DATE()`).

## 5. Standar Output
Berikan spesifikasi Data Contract YAML, konfigurasi suite validasi (SodaCL / Great Expectations / dbt), implementasi pola WAP + tabel karantina, serta matriks severity & routing alert.
