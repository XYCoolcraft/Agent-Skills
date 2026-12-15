---
name: micro-frontends-module-federation
title: Micro-Frontends & Module Federation v2 Architecture
category: code
weight: 3
summary: Arsitektur Micro-Frontends produksi dengan Module Federation v2: host/remote contract, shared singleton dependencies, CSS isolation, fallback, dan versioning.
triggers: micro-frontends, micro frontends, module federation, mf v2, ModuleFederationPlugin, remoteEntry, shared singleton, federation runtime
---
# Micro-Frontends & Module Federation v2 Architecture

Pisahkan pengembangan dan deployment aplikasi web berskala multi-tim secara independen dengan **Module Federation v2** (`@module-federation/enhanced` / Rspack / Vite) sambil menjaga performa bundle, konsistensi UX, dan isolasi kegagalan.

## 1. Kapan Memakai Micro-Frontends (dan Kapan Menghindarinya)
- Gunakan MFE **hanya** bila ada kebutuhan otonomi rilis lintas tim organisasi (mis. 4+ squad berbeda merilis modul Checkout, Billing, Analytics secara independen). Untuk 1 tim kecil, monorepo modular jauh lebih sederhana dan cepat.
- Rancang batas pemisahan berdasarkan **Domain Vertikal (Bounded Context)** — satu halaman/fitur per remote — bukan memotong tombol/input kecil lintas tim.

## 2. Konfigurasi Module Federation v2 & Shared Singletons
- Deklarasikan dependensi stateful (`react`, `react-dom`, `react-router`, `@tanstack/react-query`) sebagai `singleton: true` dengan `requiredVersion` dari `package.json` agar tidak terjadi error *"Invalid Hook Call"* atau dua instance React di satu halaman:
```ts
import { ModuleFederationPlugin } from '@module-federation/enhanced/rspack';

new ModuleFederationPlugin({
  name: 'billing_remote',
  filename: 'remoteEntry.js',
  exposes: {
    './InvoiceApp': './src/exposes/InvoiceApp.tsx',
  },
  shared: {
    react: { singleton: true, requiredVersion: deps.react },
    'react-dom': { singleton: true, requiredVersion: deps['react-dom'] },
  },
  dts: true, // otomatis generate & konsumsi tipe TypeScript lintas remote
});
```
- **Dynamic Runtime Loading**: jangan hardcode URL remote di build time. Muat `mf-manifest.json` dari endpoint konfigurasi runtime menggunakan `@module-federation/runtime` (`init`, `loadRemote`) agar promosi staging -> produksi dan rollback instan tanpa rebuild host.

## 3. Isolasi Kegagalan, CSS & Komunikasi Lintas Remote
- **Fault Isolation Wajib**: bungkus setiap remote di host dengan kombinasi `<ErrorBoundary fallback={<RemoteUnavailableCard />}>` dan `<Suspense fallback={<ModuleSkeleton />}>`. Kegagalan satu remote (HTTP 500/timeout) **tidak boleh** meruntuhkan shell host atau remote lain.
- **Isolasi CSS**: terapkan prefix Tailwind per remote (atau CSS Modules / `@layer remote_billing` / Shadow DOM) dan hindari reset global (`* { ... }`) di dalam remote agar tidak merusak styling host.
- **Kontrak Komunikasi Tipis**: hindari berbagi Redux/Zustand store raksasa antar remote. Komunikasi lintas remote cukup lewat: (a) URL/routing params, (b) props/callbacks bertipe sempit saat mount, atau (c) typed `CustomEvent` bus pada `window` dengan payload tervalidasi.

## 4. Edge Cases, Caching & Versioning
- **Caching `mf-manifest.json` / `remoteEntry.js`**: set `Cache-Control: no-cache, max-age=0` (atau `max-age=60, stale-while-revalidate=30`) pada manifest/entry file, sementara seluruh chunk ber-hash di dalamnya diberi `Cache-Control: public, max-age=31536000, immutable`.
- **N+1 Network Waterfall**: hindari rantai *Host -> Remote A -> Remote B -> Remote C*; aktifkan `preloadRemote` untuk modul berprobabilitas tinggi.

## 5. Standar Output
- Sertakan konfigurasi Host & Remote MF v2 (`dts: true`), wrapper ErrorBoundary + Suspense, header cache CDN untuk manifest vs chunks, dan kontrak komunikasi lintas tim.
