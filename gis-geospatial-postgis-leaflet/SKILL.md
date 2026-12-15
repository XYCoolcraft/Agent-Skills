---
name: gis-geospatial-postgis-leaflet
title: GIS, Geospatial Engineering, PostGIS & Web Mapping
category: code
weight: 3
summary: Rekayasa data spasial & peta web performa tinggi: PostGIS GiST index, CRS EPSG:4326 vs 3857, geometry vs geography, PMTiles/MVT, dan MapLibre/Leaflet.
triggers: postgis, geospatial, geojson, leaflet map, maplibre, epsg 4326, pmtiles, vector tiles, gis peta
---

# GIS, Geospatial Engineering, PostGIS & Web Mapping

Bug geospasial paling klasik adalah tertukarnya urutan koordinat (`[lng, lat]` pada GeoJSON/PostGIS/MapLibre vs `[lat, lng]` pada Leaflet/Google Maps!) atau menghitung jarak dalam derajat lintang/bujur memakai `ST_Distance` pada `geometry(4326)` alih-alih meter!

## 1. PostGIS Akurat & Super Cepat
- **`geometry` vs `geography`**:
  - Untuk perhitungan jarak/radius akurat di permukaan bumi (meter) secara global, gunakan tipe **`geography(Point, 4326)`** atau proyeksi lokal UTM/meter (di Indonesia: zona UTM 46S–54S / 46N–52N).
  - Untuk operasi topologi cepat dalam satu wilayah, transformasikan ke proyeksi planar meter (`ST_Transform(geom, 3857)` atau zona UTM setempat).
- **Wajib Indeks Spasial GiST**: `CREATE INDEX idx_places_geom ON places USING GIST (geom);`.
- **Gunakan `ST_DWithin` (Bukan `ST_Distance < R`)**: `ST_DWithin(geom, target, 1000)` memanfaatkan indeks GiST (sub-milidetik), sedangkan `WHERE ST_Distance(...) < 1000` memaksa Sequential Scan seluruh tabel! Untuk *K-Nearest Neighbors*, gunakan operator `<->` di `ORDER BY geom <-> target LIMIT 10`.
- Validasi geometri masuk dengan `ST_IsValid` / `ST_MakeValid` agar poligon self-intersecting tidak memicu error operasi `ST_Intersection`.

## 2. Peta Web Skala Besar (MapLibre GL / Leaflet)
- Jangan kirim file **GeoJSON 30 MB** mentah ke browser!
  - Untuk ribuan titik: gunakan **Supercluster** atau server-side clustering/bounding-box query (`&& ST_MakeEnvelope(...)`).
  - Untuk puluhan ribu–jutaan fitur/poligon: hasilkan **Vector Tiles (MVT)** dengan `tippecanoe` menjadi satu arsip **PMTiles** yang di-host statis di S3/R2 (HTTP Range requests, tanpa tile server mahal!) lalu render di **MapLibre GL JS** (WebGL 60 FPS).

## 3. Standar Output
- Sertakan SQL PostGIS terindeks GiST, perhatian eksplisit urutan `lng, lat`, serta kode MapLibre/Leaflet bersih dengan penanganan viewport/clustering.
