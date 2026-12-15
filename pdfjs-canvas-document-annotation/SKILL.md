---
name: pdfjs-canvas-document-annotation
title: PDF.js Rendering, Text Layer & Canvas Document Annotation
category: code
weight: 3
summary: Engineering penampil & anotator PDF interaktif di browser: PDF.js Web Worker, HiDPI viewport scaling, selectable TextLayer, koordinat anotasi PDF-space, dan pdf-lib.
triggers: pdf.js, pdfjs-dist, pdf annotation canvas, pdf text layer, pdfjs worker, pdf-lib signature, pdf viewer react, pdf coordinate transform
---
# PDF.js Rendering, Text Layer & Canvas Document Annotation

Bangun PDF viewer dan alat anotasi dokumen (highlight teks, komentar pin, tanda tangan elektronik, redaksi) di browser yang tajam di layar Retina, hemat RAM untuk dokumen 500+ halaman, dan menyimpan anotasi secara presisi lintas zoom.

## 1. Setup PDF.js Worker, HiDPI Rendering & Task Cancellation
- **Wajib Bundled Worker**: konfigurasikan `GlobalWorkerOptions.workerSrc` mengarah ke worker lokal dari bundler (`new URL('pdfjs-dist/build/pdf.worker.min.mjs', import.meta.url).toString()`) — jangan bergantung pada CDN eksternal yang bisa diblokir CSP/intranet.
- **HiDPI Rendering + Batalkan Render Sebelumnya**: saat pengguna melakukan zoom cepat, batalkan `RenderTask` yang sedang berjalan (`renderTask.cancel()`) sebelum memulai render baru (atau PDF.js akan melempar `Cannot use the same canvas during multiple render()`):
```ts
const dpr = Math.min(window.devicePixelRatio || 1, 2);
const viewport = page.getViewport({ scale: zoomScale });
canvas.width = Math.floor(viewport.width * dpr);
canvas.height = Math.floor(viewport.height * dpr);
canvas.style.width = `${viewport.width}px`;
canvas.style.height = `${viewport.height}px`;

const task = page.render({
  canvasContext: ctx,
  viewport,
  transform: dpr !== 1 ? [dpr, 0, 0, dpr, 0, 0] : undefined,
});
await task.promise; // tangkap RenderingCancelledException secara diam
```

## 2. Arsitektur 3-Layer & Sistem Koordinat Anotasi
Susun setiap halaman PDF menjadi 3 lapisan selaras dengan `position: relative`:
1. **Canvas Layer**: hasil raster PDF.js.
2. **Text Layer (`TextLayer`)**: teks transparan di atas canvas agar pengguna dapat memilih, menyalin, dan mencari teks (`Ctrl+F`). Set `--scale-factor: ${zoomScale}` agar posisi span teks 100% presisi.
3. **Annotation Overlay Layer (SVG / Konva / HTML)**: highlight, sticky notes, kotak tanda tangan.

- **Kunci Presisi Zoom & Rotasi**: **JANGAN pernah simpan koordinat anotasi dalam piksel layar (CSS px)!** Konversikan koordinat piksel ke **Normalized PDF Space (0..1)** atau **PDF User Space (points, origin kiri-bawah)** menggunakan `viewport.convertToPdfPoint(x, y)` saat menyimpan, dan `viewport.convertToViewportPoint(pdfX, pdfY)` saat merender ulang. Dengan cara ini, anotasi tetap menempel sempurna pada zoom 50%, 150%, 300%, maupun saat halaman diputar 90°.

## 3. Memori Dokumen Besar & Burn-In Ekspor dengan `pdf-lib`
- **Virtualisasi Halaman**: untuk dokumen > 20 halaman, gunakan `IntersectionObserver` (dengan `rootMargin: '600px'`) untuk me-render hanya halaman terlihat ±2 halaman penyangga, dan panggil `page.cleanup()` + kosongkan `canvas.width = 0` untuk halaman yang jauh di luar viewport agar RAM tidak tembus > 2 GB.
- **Ekspor PDF Teranotasi**: gunakan `pdf-lib` di klien atau server untuk menanamkan (*burn-in*) gambar tanda tangan PNG/SVG dan anotasi langsung ke file PDF menggunakan koordinat PDF User Space yang sama.
- **Range Requests**: aktifkan `disableAutoFetch: true` dan `disableStream: false` agar PDF 100 MB (yang telah di-linearize / Fast Web View dengan header `Accept-Ranges: bytes` di server) langsung menampilkan halaman 1 dalam < 1 detik tanpa mengunduh seluruh file.

## 4. Standar Output
- Sertakan setup worker PDF.js, rendering HiDPI dengan cancel task, konversi koordinat `convertToPdfPoint`/`convertToViewportPoint`, virtualisasi halaman + cleanup memori, dan alur ekspor `pdf-lib`.
