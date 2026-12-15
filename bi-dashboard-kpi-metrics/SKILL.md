---
name: bi-dashboard-kpi-metrics
title: BI Metrics Design, KPI Trees & Executive Dashboards
category: data
weight: 3
summary: Merancang arsitektur metrik bisnis dan dashboard BI (Metabase/Looker/PowerBI): North Star Metric, KPI tree, semantic definition, dan anti vanity metrics.
triggers: kpi dashboard, north star metric, metabase, looker studio, power bi, metric tree, vanity metric
---

# BI Metrics Design, KPI Trees & Executive Dashboards

Dashboard yang berisi 35 grafik warna-warni tanpa hierarki tidak menghasilkan keputusan—hanya menghasilkan kebingungan. Dashboard yang baik menjawab 3 pertanyaan dalam 10 detik: *Apakah kita sehat? Apa yang berubah? Di mana kita harus bertindak?*

## 1. Metric Tree & Anti-Vanity Discipline
- **North Star Metric**: Pilih 1 metrik yang mencerminkan nilai nyata yang diterima pelanggan dan berkorelasi dengan retensi jangka panjang (bukan total pendaftaran kumulatif atau pageview mentah).
- **Driver Tree (Input → Output)**: Pecah metrik utama secara matematis agar tiap tim punya tuas aksi (mis. `Revenue = Active Buyers × Orders/Buyer × AOV`; `Active Buyers = New + Retained + Resurrected - Churned`).
- **Counter-Metrics**: Pasangkan setiap target pertumbuhan dengan metrik penyeimbang (mis. *Conversion Rate* dipasangkan dengan *Refund/Return Rate*; *Ticket Closed/Day* dipasangkan dengan *CSAT & Reopen Rate*) agar tim tidak mengoptimalkan angka sambil merusak kualitas.

## 2. Tata Letak Dashboard & Visualisasi Efektif
- **Hierarki 3 Lapis**:
  1. *Atas (KPI Scorecard)*: 4–6 angka utama dengan **perbandingan konteks wajib** (WoW / MoM / YoY + vs Target + sparkline). Angka tanpa pembanding tidak bermakna.
  2. *Tengah (Tren & Breakdown)*: Tren waktu dan segmentasi pendorong utama (channel, produk, wilayah).
  3. *Bawah (Actionable Detail)*: Tabel terurut untuk drill-down anomali.
- **Waspada Simpson's Paradox & Rata-Rata Menipu**: Tampilkan median/p90 untuk data miring (*skewed* seperti latency atau nilai transaksi), dan izinkan segmentasi agar perubahan komposisi trafik tidak menutupi penurunan performa di segmen inti.

## 3. Kamus Metrik (Semantic Layer)
- Setiap metrik kunci wajib punya definisi tunggal tertulis: *Formula eksak*, *Sumber tabel*, *Filter pengecualian* (test user, transaksi batal/refund), *Timezone*, dan *Owner*.

## 4. Standar Output
- Sajikan KPI Tree, tabel Kamus Metrik (Nama, Formula, Grain, Counter-Metric), wireframe layout dashboard, dan query/model pendukungnya.
