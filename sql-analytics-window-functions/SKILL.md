---
name: sql-analytics-window-functions
title: Advanced Analytical SQL & Window Functions
category: data
weight: 3
summary: Query analitik SQL tingkat lanjut: cohort retention, funnel conversion, sessionization, rolling metrics, deduplikasi, dan optimasi CTE.
triggers: window function, cohort retention sql, funnel sql, sessionization, sql analitik, over partition by, rolling average sql
---

# Advanced Analytical SQL & Window Functions

SQL analitik yang baik mudah dibaca, modular, bebas dari jebakan fan-out join, dan menangani kasus pinggiran (NULL, timezone, tanggal kosong/gap) dengan presisi.

## 1. Pola Analitik Inti yang Wajib Dikuasai
- **Deduplikasi Terakhir**: Gunakan `ROW_NUMBER() OVER (PARTITION BY entity_id ORDER BY updated_at DESC, id DESC) = 1` (atau `QUALIFY` di BigQuery/Snowflake/DuckDB) ketimbang subquery `MAX(updated_at)` yang rapuh terhadap timestamp kembar.
- **Cohort Retention**: Tetapkan `cohort_month` per user dari event pertama (`MIN(event_date)`), hitung selisih periode (`period_number`), bagi `active_users` pada periode $N$ dengan ukuran kohor periode 0.
- **Funnel Conversion Berurutan**: Verifikasi urutan waktu antar langkah (`t_step1 <= t_step2 <= t_step3`) dalam jendela konversi yang jelas (mis. 7 hari), bukan sekadar menghitung apakah user pernah memicu kedua event secara acak.
- **Sessionization (Gaps & Islands)**: Gunakan `LAG(event_ts)` untuk menandai batas sesi baru jika jeda > 30 menit (`CASE WHEN diff > INTERVAL '30 minutes' THEN 1 ELSE 0 END`), lalu akumulasikan dengan `SUM(...) OVER (PARTITION BY user_id ORDER BY event_ts)` sebagai `session_id`.
- **Rolling Window Akurat**: Bedakan `ROWS BETWEEN 6 PRECEDING AND CURRENT ROW` (7 baris—salah jika ada hari tanpa transaksi!) vs `RANGE BETWEEN INTERVAL '6 days' PRECEDING AND CURRENT ROW` atau `LEFT JOIN` dengan **date spine** (`generate_series`).

## 2. Guardrail Akurasi Data
- **Waspada Fan-Out Join**: Sebelum men-join dua tabel transaksional (mis. `orders` JOIN `order_items` JOIN `payments`), agregasi masing-masing tabel ke grain yang sama di CTE terpisah agar `SUM(order_total)` tidak tergandakan!
- **Pembagian Aman**: Selalu gunakan `NULLIF(denominator, 0)` dan cast ke floating/numeric (`1.0 * num / NULLIF(den, 0)`) agar tidak terkena integer division truncation atau division by zero.

## 3. Standar Output
- Tulis SQL terstruktur menggunakan CTE bernamakan deskriptif, nyatakan dialek target (PostgreSQL / BigQuery / MySQL 8+ / DuckDB), dan jelaskan grain output setiap CTE.
