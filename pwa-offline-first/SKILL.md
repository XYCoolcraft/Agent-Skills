---
name: pwa-offline-first
title: Progressive Web App (PWA) & Offline-First
category: code
weight: 2
summary: Web App Manifest, Service Worker, strategi cache Workbox, IndexedDB, sinkronisasi offline, instalabilitas.
triggers: service worker, offline first, offline-first, web app manifest, manifest.json, workbox, indexeddb, installable web app, cache storage, background sync
---
# Membangun Progressive Web App (PWA) & Arsitektur Offline-First

Ubah aplikasi web menjadi pengalaman setara aplikasi native yang dapat diinstal, terbuka instan, dan tetap berguna meski sinyal internet putus.

## 1. Fondasi Instalabilitas & Manifest
- Sajikan di HTTPS dengan `manifest.webmanifest` valid: `name`, `short_name`, `start_url`, `display: "standalone"`, `theme_color`, `background_color`, serta ikon PNG `192×192` dan `512×512` (termasuk `purpose: "maskable"`).
- Sediakan halaman/banner fallback `offline.html` ramah dan indikator status jaringan (`navigator.onLine` + event `online`/`offline`).

## 2. Strategi Cache Service Worker yang Tepat
- **App Shell & Aset Ber-hash**: *Cache-First* (instan, diperbarui saat versi cache berubah).
- **Halaman HTML / Navigasi**: *Network-First* dengan fallback cache + `offline.html` agar konten selalu segar saat online.
- **API Read (Katalog/Profil)**: *Stale-While-Revalidate* (tampil instan dari cache sambil memperbarui diam-diam di latar).
- **Selalu bersihkan cache versi lama** di event `activate`, dan sediakan banner *"Versi baru tersedia — Muat ulang"* alih-alih me-reload paksa saat pengguna sedang mengetik.

## 3. Penyimpanan Offline & Sinkronisasi
- Simpan data terstruktur dan antrean mutasi offline di **IndexedDB** (lebih andal dan berkapasitas jauh lebih besar dari `localStorage`), lengkap dengan *idempotency key* untuk mencegah duplikasi saat sinkronisasi ulang.
