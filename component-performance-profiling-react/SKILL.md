---
name: component-performance-profiling-react
title: Component Render Profiling, React Compiler & Memoization Audit
category: code
weight: 3
summary: Audit & optimasi performa render komponen React 18/19: React Profiler flamegraph, React Compiler auto-memoization, state colocation, useTransition, dan anti-re-render.
triggers: react profiler, react compiler, react memoization, wasted render, unnecessary re-render, useTransition performance, state colocation, react-scan
---
# Component Render Profiling, React Compiler & Memoization Audit

Diagnosa dan hilangkan bottleneck render komponen React berdasarkan data nyata dari **React DevTools Profiler** dan **Chrome Performance Trace** — bukan menabur `useMemo`/`useCallback` secara membabi-buta di seluruh kode.

## 1. Protokol Profiling Berbasis Bukti
1. Rekam interaksi lambat (ketikan filter, buka drawer, sort tabel) di **React DevTools Profiler** dengan opsi *"Record why each component rendered"* aktif (dan gunakan `react-scan` saat dev untuk menyorot render panas secara visual).
2. Urutkan berdasarkan **Flamegraph / Ranked Chart**: fokus hanya pada komponen dengan *self-duration* tinggi (> 4ms) atau yang memicu *cascading re-render* pada ratusan anak.
3. Ukur metrik **INP (Interaction to Next Paint)** sebelum dan sesudah perbaikan (target < 200ms, ideal < 100ms pada CPU throttling 4x).

## 2. Optimasi Struktural (Jauh Lebih Ampuh dari `React.memo`)
Sebelum menulis `React.memo`, terapkan 3 pola arsitektur berikut yang menyelesaikan akar penyebabnya:
- **State Colocation (Turunkan State)**: pindahkan state yang sering berubah (mis. input search, hover index, posisi tooltip) ke komponen daun terkecil agar komponen saudara/tabel besar tidak ikut ter-render.
- **Composition (`children` / Slot Pattern)**: jika wrapper punya state scroll/mouse, terima konten berat sebagai prop `children` — referensi elemen `children` yang dibuat di parent tidak berubah saat state wrapper berubah!
- **Split Context (State vs Dispatch)**: memisahkan `StateContext` dan `DispatchContext` (atau beralih ke Zustand/Jotai selector) mencegah komponen yang hanya memanggil `dispatch()` ikut re-render setiap kali data berubah.

## 3. Concurrent Rendering & React Compiler (React 19)
- **Non-Blocking UI dengan `useTransition` & `useDeferredValue`**: saat mengetik filter untuk 5.000 item, jaga nilai input tetap sinkron sementara pembaruan daftar berat dibungkus `useDeferredValue(query)` + `<HeavyList query={deferredQuery} />` yang di-memo, sehingga browser tetap responsif di setiap ketikan:
```tsx
const [query, setQuery] = useState('');
const deferredQuery = useDeferredValue(query);
const isStale = query !== deferredQuery;
```
- **React Compiler (`babel-plugin-react-compiler`)**: secara otomatis me-memoize nilai, callback, dan JSX pada komponen yang mematuhi **Rules of React** (fungsi render murni, tidak memutasi props/state in-place). Jalankan `npx react-compiler-healthcheck` dan aktifkan `eslint-plugin-react-compiler` untuk menemukan komponen yang gagal dioptimasi (*bailout*) akibat mutasi ilegal atau membaca `ref.current` saat render.

## 4. Jebakan Umum Memoization Manual
- `React.memo` **langsung rusak** jika parent mengirim objek/array/fungsi literal baru (`style={{ padding: 8 }}`, `onClick={() => select(id)}`) atau `children` JSX baru setiap render!
- Jangan membungkus ekspresi murah (`const fullName = a + ' ' + b`) dengan `useMemo` — biaya perbandingan array dependensi dan alokasi memori justru lebih mahal daripada kalkulasinya.

## 5. Standar Output
- Sajikan hasil analisis penyebab re-render (state owner, prop referensi berubah, context blast radius), refactoring struktural prioritas utama, pemanfaatan `useDeferredValue`/React Compiler, serta metrik target render time & INP.
