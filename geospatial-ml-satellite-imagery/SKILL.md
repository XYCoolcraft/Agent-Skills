---
name: geospatial-ml-satellite-imagery
title: Geospatial ML, Remote Sensing & Satellite Imagery (GeoAI)
category: ai
weight: 3
summary: Deep learning untuk citra satelit & drone (Sentinel-2, Landsat, SAR): Cloud-Optimized GeoTIFF, indeks spektral, TorchGeo, spatial CV anti-leakage, dan segmentasi lahan.
triggers: satellite imagery, remote sensing, sentinel-2, torchgeo, ndvi, geoai, sar radar, geospatial ml, cog rasterio
---

# Geospatial ML, Remote Sensing & Satellite Imagery (GeoAI)

Citra satelit (Sentinel-2 multispektral 12-band, Sentinel-1 SAR radar, PlanetScope, UAV orthomosaic) bukan gambar RGB 8-bit biasa. Memperlakukannya seperti foto ImageNet—mengabaikan proyeksi CRS, skala reflektansi 16-bit, tutupan awan tropis, dan autokorelasi spasial—menghasilkan model yang tampak akurat di validasi namun gagal total saat diterapkan ke wilayah baru.

## 1. Pra-Pemrosesan Citra & Indeks Spektral Fisik
- **Format Cloud-Native**: simpan raster sebagai **COG (Cloud-Optimized GeoTIFF)** dan katalogkan dengan **STAC API** (`pystac-client` + `odc-stac`/`rasterio`) agar data dapat di-stream per jendela spasial tanpa mengunduh arsip 10 GB utuh.
- **Reflektansi & Normalisasi**: Sentinel-2 Level-2A (Surface Reflectance) berskala `0–10000` (16-bit uint, perhatikan *processing baseline* 04.00+ punya offset `-1000`!). Jangan lakukan min-max per tile (merusak perbandingan antar musim); normalisasi per band memakai statistik global atau persentil ke-2–98.
- **Cloud Masking & SAR Fusion**: di wilayah tropis (Indonesia), awan menutupi >60% waktu. Gunakan band `SCL` / **CloudScore+** / `s2cloudless` untuk komposit bebas awan (*median temporal composite*), atau gabungkan dengan **Sentinel-1 SAR (VV/VH backscatter dalam dB)** yang menembus awan untuk deteksi banjir, sawah, dan deforestasi.
- **Indeks Spektral Kunci**:
  - Vegetasi: $	ext{NDVI} = rac{B8 - B4}{B8 + B4}$, $	ext{EVI} = 2.5 rac{B8 - B4}{B8 + 6 B4 - 7.5 B2 + 1}$
  - Air/Banjir: $	ext{NDWI} = rac{B3 - B8}{B3 + B8}$, $	ext{MNDWI} = rac{B3 - B11}{B3 + B11}$
  - Area Terbangun / Kebakaran: $	ext{NDBI} = rac{B11 - B8}{B11 + B8}$, $	ext{NBR} = rac{B8 - B12}{B8 + B12}$

## 2. Arsitektur Model & Pipeline (`TorchGeo` / `segmentation-models-pytorch`)
- **Input Multi-Channel & Pretrained Geo-Foundation Models**: alih-alih melatih dari nol, gunakan backbone yang dilatih pada data satelit (mis. **Prithvi-EO**, **Clay**, **SatMAE**, **DOFA**, atau ResNet/Swin dengan *weight inflation* pada konvolusi kanal pertama di `torchgeo`).
- **Tiling & Overlapping Inference**: potong raster besar menjadi patch $256	imes 256$ atau $512	imes 512$ piksel. Saat inferensi, WAJIB pakai **sliding window dengan overlap 25–50%** + *Hann/Gaussian blending weights* untuk menghilangkan artefak garis kotak (*seams*) di tepi tile!

## 3. Spatial Cross-Validation (Wajib Anti-Leakage!)
**Hukum Tobler**: lokasi yang berdekatan sangat mirip (*spatial autocorrelation*). Memecah patch secara acak (*random train/val split*) menyebabkan patch train dan val bertetangga 50 meter—metrik IoU terinflasi palsu dari 0,60 menjadi 0,92!
- Gunakan **Spatial Block CV** (grid kotak 10–50 km atau pisahkan per kabupaten/pulau, mis. `verde` / `scikit-learn GroupKFold` berbasis H3/S2 spatial index) dan **Temporal Split** (uji di tahun/musim berbeda).

## 4. Failure Modes & Standar Output
1. **CRS & Pixel Alignment Mismatch**: selalu reproject dan resample label vektor (`GeoParquet`/`GeoJSON`) ke CRS dan transformasi afine (`rasterio.warp.reproject`) identik dengan raster (pakai `Resampling.nearest` untuk mask kelas, `bilinear/cubic` untuk band kontinu).
2. **Evaluasi**: laporkan **mIoU**, **Boundary F1**, dan *confusion matrix* per kelas tutupan lahan (serta konversi luas hektar dengan proyeksi *equal-area* seperti UTM / EPSG:6933, BUKAN EPSG:4326 derajat!).
- **Standar Output**: skrip STAC/COG ingestion + cloud masking, pipeline `TorchGeo`/PyTorch dengan spatial block split, kode sliding-window inference ber-blending, dan ekspor hasil ke GeoTIFF/GeoParquet ter-georeferensi.
