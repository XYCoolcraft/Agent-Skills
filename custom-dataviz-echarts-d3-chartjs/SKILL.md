---
name: custom-dataviz-echarts-d3-chartjs
title: Custom Data Visualization: D3.js, Apache ECharts & Chart.js
category: code
weight: 3
summary: Engineering visualisasi data kustom produksi: D3.js scales/SVG-Canvas hybrid, Apache ECharts 100K titik Canvas/dataZoom, Chart.js tree-shaking, dan aksesibilitas.
triggers: d3.js, apache echarts, chart.js, echarts option, d3 scaleLinear, lttb downsampling, custom data visualization, svg canvas chart
---
# Custom Data Visualization: D3.js, Apache ECharts & Chart.js

Pilih engine visualisasi yang sesuai volume data dan tingkat kustomisasi, bangun grafik responsif yang tajam pada HiDPI, tetap 60 FPS pada puluhan ribu titik data, serta aksesibel bagi pengguna tunanetra warna maupun pembaca layar.

## 1. Memilih Engine Berdasarkan Skala & Kustomisasi
- **Chart.js v4**: paling ringan (~20–30 KB dengan tree-shaking `Chart.register(LineController, LineElement, ...)`), cocok untuk bar/line/doughnut standar di dashboard admin.
- **Apache ECharts**: standar emas untuk analitik BI & finansial (candlestick, heatmap, geo map, treemap, sankey, linked brushing, `dataZoom` interaktif) karena mendukung **Canvas renderer** berkecepatan tinggi, **LTTB downsampling** (`sampling: 'lttb'`) untuk 100K+ titik, dan ekspor gambar built-in.
- **D3.js v7 (Modular)**: gunakan sub-modul murni (`d3-scale`, `d3-shape`, `d3-array`, `d3-axis`, `d3-delaunay`) untuk grafik editorial/bespoke (force-directed graph, chord diagram, timeline kustom). Di React/Vue/Svelte, biarkan **D3 menghitung matematika** (scales, path `d`, ticks) dan **framework merender SVG** agar tidak terjadi konflik kepemilikan DOM.

## 2. Performa Dataset Besar (Canvas Hybrid & Downsampling)
- **Batas SVG ~1.500–3.000 Elemen**: merender 20.000 `<circle>` di SVG akan melumpuhkan layout & paint browser. Di atas ambang tersebut, beralihlah ke **Canvas 2D** (atau ECharts Canvas / `large: true, largeThreshold: 2000`) dan gunakan **Delaunay / Quadtree (`d3.Delaunay.from(...)`)** untuk hover hit-testing O(log N) tanpa merender elemen DOM per titik!
- **ECharts Tree-Shaking Wajib**: jangan impor `import * as echarts from 'echarts'` (>1 MB!). Impor hanya komponen yang dipakai dari `echarts/core`, `echarts/charts`, `echarts/components`, dan `echarts/renderers` (`CanvasRenderer`).
```ts
import * as echarts from 'echarts/core';
import { LineChart } from 'echarts/charts';
import { GridComponent, TooltipComponent, DataZoomComponent } from 'echarts/components';
import { CanvasRenderer } from 'echarts/renderers';
echarts.use([LineChart, GridComponent, TooltipComponent, DataZoomComponent, CanvasRenderer]);
```

## 3. Desain Informatif, Responsif & Aksesibilitas Grafik
- **Responsive Container**: gunakan `ResizeObserver` pada wrapper (di-debounce 100ms) yang memanggil `chart.resize()`, dan panggil `chart.dispose()` saat unmount.
- **Aksesibilitas Warna & Screen Reader**:
  - Gunakan palet ramah buta warna (*Okabe-Ito* atau *Viridis/Cividis* untuk skala kontinu) dan bedakan seri dengan pola garis (`solid` vs `dashed`) atau bentuk marker, bukan warna semata.
  - Berikan `role="img"`, `aria-label` ringkasan tren utama, serta toggle **"Lihat Tabel Data"** yang bisa dibaca screen reader dan disalin ke Excel. Di ECharts, aktifkan `aria: { enabled: true, decal: { show: true } }`.
- **Integritas Visual**: grafik batang (*bar chart*) **wajib mulai dari baseline 0** agar proporsi tidak menipu; tampilkan unit satuan eksplisit di label sumbu/tooltip dengan `Intl.NumberFormat`.

## 4. Standar Output
- Sertakan alasan pemilihan engine, kode impor tree-shakeable lengkap dengan `ResizeObserver` + cleanup `dispose()`, konfigurasi tooltip/format angka lokal, dan strategi downsampling bila titik data > 2.000.
