---
name: bundle-size-tree-shaking-audit
title: Bundle Size Reduction, Tree-Shaking & Code Splitting Audit
category: code
weight: 3
summary: Audit sistematis ukuran JavaScript & CSS produksi: analisis treemap, sideEffects tree-shaking, barrel file elimination, lazy route splitting, dan CI size-limit budget.
triggers: bundle size audit, tree shaking, size-limit, bundle analyzer, barrel file performance, code splitting audit, sideEffects package.json, javascript bloat
---
# Bundle Size Reduction, Tree-Shaking & Code Splitting Audit

Pangkas ukuran JavaScript dan CSS initial load secara sistematis untuk mempercepat waktu download, parse, dan eksekusi di perangkat mobile kelas menengah serta menjaga anggaran performa tetap terkunci di CI.

## 1. Audit Visual & Pengukuran Berbasis Gzip/Brotli
- Jangan pernah mengukur ukuran mentah (*parsed/uncompressed*) saja — selalu evaluasi **Brotli/Gzip transfer size** DAN **parsed JS size** (karena JS 1 MB tetap harus di-parse & di-compile oleh V8 meski terkompresi menjadi 250 KB!).
- Bangun peta bundel dengan:
  - Vite/Rollup: `rollup-plugin-visualizer` (`template: 'treemap'`, `gzipSize: true`, `brotliSize: true`).
  - Webpack/Next.js: `@next/bundle-analyzer` atau `webpack-bundle-analyzer` + `source-map-explorer`.
- Target anggaran awal sehat untuk halaman publik/app shell: **<= 150–200 KB JS (gzip)** dan **<= 50 KB CSS (gzip)**.

## 2. 6 Penyebab Terbesar Pembengkakan Bundle & Solusinya
1. **Barrel Files (`index.ts` re-export semua)**: `import { Button } from '@/components'` sering menarik modul lain yang punya side-effect. Impor langsung dari submodule atau pastikan `"sideEffects": false` di `package.json` paket internal.
2. **Paket Legacy Non-Tree-Shakeable (CJS)**:
   - Ganti `moment` (70+ KB + semua locale!) -> `date-fns` / `dayjs` / `Intl.DateTimeFormat` (0 KB).
   - Ganti `lodash` (CJS penuh) -> `lodash-es` atau utilitas native ES2023 (`Object.groupBy`, `structuredClone`, `Array.prototype.at`).
   - Impor ikon secara individual (`lucide-react` ESM) — jangan impor seluruh icon pack sebagai namespace `import * as Icons`.
3. **Duplikasi Versi Dependensi**: jalankan `pnpm why <pkg>` / `npm ls <pkg>` untuk menemukan 2 versi berbeda dari `zod`, `date-fns`, atau `tslib` yang ikut ter-bundle ganda, lalu selaraskan versi via `pnpm.overrides` / `resolutions`.
4. **Heavy Client Dependencies yang Seharusnya Lazy**: chart library, PDF viewer, rich-text editor, syntax highlighter, dan modal admin **wajib** dimuat via `dynamic import()` (`React.lazy` / `defineAsyncComponent`) tepat saat rute atau tab dibuka.
5. **Polyfill Berlebihan (`browserslist`)**: targetkan browser modern (`defaults and supports es6-module`) agar Babel/SWC tidak menyuntikkan polyfill `regenerator-runtime` atau `core-js` lawas ke 96% pengguna modern.
6. **Data/Locale/JSON Statis Besar di Bundle**: pindahkan kamus besar, daftar kota/kode pos, atau file GeoJSON ke `fetch('/data/...')` statis di CDN (dapat di-cache terpisah).

## 3. Penjaga Otomatis di CI (`size-limit`)
- Pasang `size-limit` (dengan `@size-limit/preset-app` atau `@size-limit/file`) di GitHub Actions agar setiap Pull Request menampilkan delta ukuran (+KB / -KB) dan **otomatis gagal** bila melampaui anggaran performa:
```json
[
  { "name": "Main App Entry", "path": "dist/assets/index-*.js", "limit": "160 kB", "brotli": true }
]
```

## 4. Standar Output
- Sajikan tabel temuan pembengkakan (modul penyebab, estimasi penghematan KB, pengganti/solusi), langkah verifikasi `"sideEffects"`, dan konfigurasi budget CI `size-limit`.
