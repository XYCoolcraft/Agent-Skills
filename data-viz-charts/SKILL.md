---
name: data-viz-charts
title: Visualisasi data & grafik
category: design
weight: 3
summary: Memilih jenis grafik, SVG/Canvas tanpa pustaka, skala, label, animasi, aksesibilitas, grafik jujur.
triggers: grafik, chart, charts, visualisasi data, data visualization, diagram batang, bar chart, line chart, pie chart, diagram lingkaran, heatmap, scatter plot, histogram, plot data, infografis, infographic, d3, chart.js
always_with: web
---
# Visualisasi Data & Grafik Jujur Berstandar Editorial

Buat grafik yang langsung terbaca maknanya, akurat secara matematis, responsif, dan indah—baik menggunakan SVG/Canvas murni tanpa dependensi eksternal maupun pustaka (Chart.js, ECharts, D3, Matplotlib).

## 1. Memilih Jenis Grafik yang Tepat
- **Tren dari waktu ke waktu**: *Line chart* atau *Area chart* (hindari bar chart untuk 30+ titik waktu).
- **Perbandingan antar kategori**: *Horizontal bar chart* (terutama bila label kategori panjang—jangan memutar label miring 45° jika bisa horizontal!).
- **Komposisi / proporsi**: *Stacked bar* atau *Donut chart* (**maksimal 5–6 irisan**; gabungkan sisanya ke "Lainnya"). Jangan pernah pakai 3D pie chart.
- **Distribusi**: *Histogram* atau *Box plot*; **Korelasi 2 variabel**: *Scatter plot*; **Matriks intensitas**: *Heatmap*.

## 2. Aturan Kejujuran Visual (Anti-Misleading)
- **Bar chart wajib mulai dari nol (`y = 0`)**: memotong sumbu Y pada diagram batang mendistorsi perbandingan luas secara visual.
- **Line chart** boleh menyesuaikan rentang Y untuk fluktuasi kecil, namun wajib menandai sumbu Y dengan jelas.
- Hindari sumbu Y ganda (*dual axis*) kecuali hubungan satuan sangat jelas dan warna garis dipasangkan tegas dengan warna sumbunya.
- Tampilkan satuan dan konteks pada judul atau subjudul (*"Pendapatan Bulanan (Juta Rp), Jan–Des 2026"*).

## 3. Kualitas Desain, Interaksi & Aksesibilitas
- **Direct labeling**: bila seri ≤ 4, taruh label langsung di ujung garis atau di atas batang alih-alih memaksa mata bolak-balik ke legenda jauh.
- **Gridlines tipis & tenang**: warna netral kontras rendah (1px), biarkan data menjadi bintang utama.
- **Palet ramah buta warna**: gunakan kontras luminositas berbeda (mis. biru tua, oranye hangat, teal, abu netral) — jangan hanya merah vs hijau.
- **Interaktivitas**: tooltip yang mengikuti pointer (tidak terpotong tepi layar), highlight seri saat hover, dan angka terformat rapi (`tabular-nums`, pemisah ribuan).
- **Aksesibilitas**: beri `<svg role="img" aria-label="...">` + `<title>` dan `<desc>`, atau sediakan toggle ringkas "Lihat tabel data".

## 4. Presisi Teknis SVG / Canvas
- Di SVG: pakai `viewBox` responsif, hitung skala dengan margin eksplisit (`{ top, right, bottom, left }`) dan *nice tick numbers* (kelipatan 1, 2, 5 × 10^n).
- Tangani kasus tepi: data kosong, semua nilai 0, nilai negatif, dan 1 titik data tunggal tanpa menghasilkan `NaN` atau `Infinity`.
