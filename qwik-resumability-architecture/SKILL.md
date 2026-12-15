---
name: qwik-resumability-architecture
title: Qwik Resumability & O(1) Hydration Engineering
category: code
weight: 3
summary: Arsitektur Qwik & Qwik City: resumability tanpa hydration, Optimizer $ boundary, useSignal/useStore, routeLoader$, server$, dan serialization rules.
triggers: qwikjs, qwik city, resumability, component$, useVisibleTask$, routeLoader$, server$, qwik optimizer
---
# Qwik Resumability & O(1) Hydration Engineering

Bangun aplikasi web berskala besar dengan Time-to-Interactive instan (O(1) JavaScript saat boot) melalui *resumability*: Qwik menyerialisasi state aplikasi dan lokasi listener langsung ke HTML tanpa menjalankan ulang seluruh pohon komponen di browser.

## 1. Memahami `$` Boundary & Lazy Code Splitting
- Setiap akhiran `$` (`component$`, `useTask$`, `$()`, `onClick$`) adalah sinyal bagi **Qwik Optimizer** untuk mengekstrak closure tersebut menjadi chunk JS terpisah yang baru diunduh saat benar-benar dibutuhkan (event klik, perubahan signal, dll.).
- **Aturan Serialisasi Ketat**: semua variabel yang di-capture oleh fungsi `$` harus serializable (JSON primitives, `Signal`, `Store`, `QRL`, `Date`, `URL`, `RegExp`, `Map`, `Set`). Class instance kustom, fungsi biasa non-QRL, dan DOM node **tidak bisa** di-capture melintasi batas `$`.
- Kirim fungsi callback sebagai `PropFunction<() => void>` dengan akhiran `$` pada nama prop (`onSubmit$={$(() => ...)}`).

## 2. State, Lifecycle & Menghindari Anti-Pattern `useVisibleTask$`
- **`useSignal` vs `useStore`**: gunakan `useSignal` untuk primitif atau DOM ref; gunakan `useStore` untuk objek/array reaktif (set `{ deep: true }` hanya bila mutasi nested benar-benar diperlukan).
- **`useTask$` (Isomorphic)**: berjalan di server saat SSR dan di klien saat dependensi `track(() => sig.value)` berubah. Cocok untuk komputasi reaktif dan side effect non-DOM.
- **Hindari `useVisibleTask$`**: `useVisibleTask$` memaksa browser mengunduh dan mengeksekusi JS segera setelah elemen terlihat (menghancurkan keunggulan resumability). Gunakan hanya sebagai jalan terakhir untuk library browser-only (Canvas/WebGL/chart pihak ketiga) dengan `strategy: 'intersection-observer'`.

## 3. Qwik City Data Loading, Actions & `server$` RPC
- **Server-First Data (`routeLoader$`)**: muat data rahasia/DB di server tanpa membocorkan kredensial ke klien:
```tsx
export const useProduct = routeLoader$(async ({ params, status }) => {
  const product = await db.products.findUnique({ where: { slug: params.slug } });
  if (!product) {
    status(404);
    return null;
  }
  return product;
});
```
- **Mutasi Form (`routeAction$` + `zod$`)**: validasi input secara deklaratif dengan `zod$` dan render dengan `<Form action={action}>` agar bekerja secara progressive enhancement bahkan sebelum JS termuat.
- **RPC Ringan (`server$`)**: bungkus fungsi yang harus selalu dieksekusi di server (mis. memanggil LLM API atau menandatangani URL) dengan `server$(async function(arg) { ... })` — selalu validasi autentikasi dari `this.cookie` di dalamnya.

## 4. Edge Cases & Debugging
- **Qwikloader & Prefetching**: pastikan Service Worker / Speculation Rules atau prefetching Qwik aktif agar klik pertama pengguna tidak mengalami latensi jaringan saat mengambil chunk handler.
- **Non-Serializable Third-Party Instances**: simpan instance seperti Chart.js/Mapbox di dalam `noSerialize(instance)` pada `useSignal<NoSerialize<Chart>>()` agar Qwik tidak gagal saat serialisasi SSR.

## 5. Standar Output
- Sertakan komponen `component$` dengan penamaan prop `$` yang benar, `routeLoader$`/`routeAction$` + `zod$`, serta verifikasi nol penggunaan `useVisibleTask$` yang tidak perlu.
