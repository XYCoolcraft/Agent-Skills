---
name: mapbox-deckgl-geospatial-layers
title: Mapbox GL JS, MapLibre & Deck.gl WebGL Data Layers
category: code
weight: 3
summary: Visualisasi peta WebGL performa tinggi dengan MapLibre/Mapbox GL JS dan Deck.gl: vector tiles (MVT/PMTiles), MapboxOverlay interleaved, clustering, dan GPU layers.
triggers: mapbox gl js, maplibre gl, deck.gl, deckgl, pmtiles, vector tiles, MapboxOverlay, geospatial webgl
---
# Mapbox GL JS, MapLibre & Deck.gl WebGL Data Layers

Bangun peta interaktif dan visualisasi data geospasial skala ratusan ribu hingga jutaan titik/poligon di browser dengan **MapLibre GL JS / Mapbox GL JS** dan **Deck.gl** berakselerasi WebGL2/WebGPU.

## 1. Memilih Stack Peta & Sumber Tile
- **MapLibre GL JS** (open-source BSD, gratis tanpa biaya MAU) vs **Mapbox GL JS** (proprietary, fitur 3D globe/standard style matang). Keduanya berbagi spesifikasi Mapbox Style & GeoJSON/Vector Tile yang sangat mirip.
- **Skala Data & Format Penyimpanan**:
  - **< 20.000 fitur dinamis**: GeoJSON Source + clustering built-in (`cluster: true, clusterMaxZoom: 14, clusterRadius: 50`).
  - **> 50.000 fitur / seluruh Indonesia**: konversi ke **Vector Tiles (MVT)** atau **PMTiles** (`protomaps` single-file archive di S3/Cloudflare R2 tanpa server tile khusus!) menggunakan `tippecanoe` agar browser hanya mengunduh potongan tile pada zoom aktif.

## 2. Integrasi MapLibre/Mapbox + Deck.gl (`MapboxOverlay`)
- Gunakan `MapboxOverlay` dengan `interleaved: true` agar layer Deck.gl berbagi WebGL context yang sama dengan peta dasar — hasilnya label jalan/kota dari peta dasar tetap tampil **di atas** poligon/heatmap Deck.gl tanpa tertutup!
```ts
import maplibregl from 'maplibre-gl';
import { MapboxOverlay } from '@deck.gl/mapbox';
import { ScatterplotLayer } from '@deck.gl/layers';

const overlay = new MapboxOverlay({
  interleaved: true,
  layers: [
    new ScatterplotLayer({
      id: 'outlets-layer',
      data: outletsBinaryOrArray,
      beforeId: 'waterway_label', // sisipkan tepat di bawah label peta
      getPosition: (d) => [d.lng, d.lat],
      getFillColor: (d) => (d.active ? [16, 185, 129, 200] : [239, 68, 68, 180]),
      getRadius: (d) => Math.sqrt(d.revenue) * 2,
      radiusMinPixels: 4,
      radiusMaxPixels: 32,
      pickable: true,
      updateTriggers: { getFillColor: [selectedMetric] },
    }),
  ],
});
map.addControl(overlay);
```
- **Deck.gl `updateTriggers` & Binary Data**: Deck.gl hanya me-recompute buffer GPU bila referensi `data` berubah atau key di `updateTriggers` berubah. Untuk > 100K titik, kirim typed array biner (`Float32Array` positions, `Uint8Array` colors) alih-alih array objek JS agar waktu parsing turun 10x dan bebas GC stutter.

## 3. Interaksi, Proyeksi & Edge Cases Produksi
- **Urutan Koordinat GeoJSON**: selalu `[longitude, latitude]` (Bujur dulu, baru Lintang — contoh Surabaya: `[112.7521, -7.2575]`). Tertukarnya lat/lng adalah bug #1 peta kosong!
- **Cleanup WebGL Context**: browser membatasi maksimal ~8–16 WebGL context aktif. Wajib panggil `overlay.finalize()` dan `map.remove()` di cleanup `useEffect` agar navigasi antar-halaman tidak memicu error `Too many active WebGL contexts`.
- **Keamanan Token & Biaya**: batasi Mapbox Public Token (`pk.*`) dengan *URL restrictions* di dashboard; untuk MapLibre + PMTiles/OpenFreeMap, pastikan atribusi OpenStreetMap (`© OpenStreetMap contributors`) selalu terlihat sesuai lisensi ODbL.

## 4. Standar Output
- Sertakan inisialisasi MapLibre/Mapbox + `MapboxOverlay({ interleaved: true })`, strategi data (GeoJSON vs PMTiles/MVT), `updateTriggers` yang benar, dan cleanup `map.remove()`.
