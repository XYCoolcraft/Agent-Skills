---
name: bundler-vite-webpack-rollup-esbuild
title: Frontend Bundler Tuning: Vite, Webpack, Rollup & esbuild
category: code
weight: 3
summary: Optimasi build & output bundler frontend: manualChunks Rollup/Vite, Webpack persistent cache & splitChunks, esbuild target/externals, dan library mode.
triggers: vite config, webpack config, rollup config, esbuild config, manualChunks, splitChunks, bundler optimization, rolldown
---
# Frontend Bundler Tuning: Vite, Webpack, Rollup & esbuild

Optimalkan kecepatan development build (HMR < 50ms), waktu CI build, dan granularitas cache bundle produksi pada Vite (Rollup/Rolldown), Webpack 5/Rspack, dan esbuild.

## 1. Vite & Rollup Production Tuning (`vite.config.ts`)
- **Strategic Chunk Splitting (`manualChunks`)**: hindari memecah setiap paket npm menjadi 200 file mikro (overhead HTTP/2 header & waterfall) ataupun menggabungkan semua ke 1 file raksasa 2 MB. Kelompokkan berdasarkan frekuensi perubahan (cache lifetime):
```ts
export default defineConfig({
  build: {
    target: 'baseline-widely-available',
    sourcemap: 'hidden', // upload ke Sentry tanpa mengekspos .map ke browser publik
    rollupOptions: {
      output: {
        manualChunks(id) {
          if (id.includes('node_modules/react') || id.includes('node_modules/react-dom')) return 'vendor-react';
          if (id.includes('node_modules/echarts') || id.includes('node_modules/d3')) return 'vendor-charts';
        },
      },
    },
  },
});
```
- **HMR & Cold Start Dev**: cegah *barrel file explosion* (`import { Icon } from 'huge-icons'`) yang memaksa Vite memproses ribuan file saat dev; tambahkan paket CJS besar yang lambat terdeteksi ke `optimizeDeps.include`.

## 2. Webpack 5 / Rspack Enterprise Optimization
- **Filesystem Persistent Cache**: aktifkan `cache: { type: 'filesystem', buildDependencies: { config: [__filename] } }` untuk memangkas rebuild CI/lokal hingga 70–85%.
- **Deterministic Module/Chunk IDs**: pastikan `optimization.moduleIds = 'deterministic'` dan `runtimeChunk: 'single'` aktif agar perubahan 1 baris di kode aplikasi tidak membatalkan hash cache `vendor` chunk.
- **Migrasi Drop-In ke Rspack**: untuk repo Webpack 5 yang waktu build-nya > 2 menit, evaluasi Rspack (berbasis Rust, kompatibel loader/plugin Webpack utama) untuk percepatan 5–10x tanpa rewrite total.

## 3. Library Bundling (Rollup / tsup / unbuild) & esbuild
- Saat mem-bundle **library npm** (bukan app):
  - Tandai semua `dependencies` dan `peerDependencies` sebagai `external` agar tidak ikut ter-bundle dan menduplikasi instance di konsumen.
  - Keluarkan dual ESM (`.mjs`) + `.d.ts` (dan CJS `.cjs` hanya bila diperlukan), set `"sideEffects": false` (atau array file CSS spesifik `["*.css"]`) di `package.json` agar bundler konsumen bisa melakukan tree-shaking agresif.
  - Gunakan `preserveModules: true` di Rollup untuk UI kit agar konsumen dapat mengimpor komponen individual tanpa menarik keseluruhan paket.

## 4. Edge Cases & Failure Modes
- **Circular Chunk Dependency**: kesalahan fungsi `manualChunks` bisa menciptakan siklus `vendor-a <-> vendor-b` yang memicu `ReferenceError: Cannot access 'X' before initialization` di runtime! Selalu jalankan uji preview produksi (`vite preview`) dan cek warning Rollup `CIRCULAR_DEPENDENCY`.
- **Environment Variable Leakage**: di Vite hanya `VITE_*` yang masuk ke klien; jangan pernah menaruh secret API di `define: { 'process.env': process.env }` yang membocorkan seluruh env CI ke bundle publik.

## 5. Standar Output
- Sertakan konfigurasi bundler siap pakai, penjelasan strategi caching/splitting, setting sourcemap produksi aman, dan perintah inspeksi ukuran bundle (`rollup-plugin-visualizer` / `webpack-bundle-analyzer`).
