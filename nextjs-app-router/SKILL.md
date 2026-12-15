---
name: nextjs-app-router
title: Next.js App Router, RSC & Server Actions
category: code
weight: 3
summary: Arsitektur Server/Client Components, Server Actions, caching/revalidation, streaming Suspense, SEO metadata.
triggers: app router, server components, rsc, server actions, next.js app, nextjs app, next config, revalidatepath, generateMetadata, middleware nextjs
---
# Arsitektur Next.js App Router (RSC, Server Actions & Caching)

Bangun aplikasi Next.js App Router modern yang cepat di *First Byte*, aman dari kebocoran rahasia server ke bundel klien, dan bersih dalam pemisahan data fetching vs interaktivitas.

## 1. Batas Server Components vs Client Components
- **Default Server Component**: biarkan halaman, layout, dan komponen pembaca data tetap di server agar akses DB/API langsung tanpa membengkakkan JavaScript browser.
- **Dorong `'use client'` ke daun (*leaf*)**: tandai hanya komponen yang butuh `useState`, `useEffect`, event handler, atau browser API; kirim komponen server sebagai `children` bila diperlukan.
- Pasang `import 'server-only'` di modul database/rahasia agar mustahil terimpor secara tidak sengaja ke Client Component.

## 2. Data Fetching, Streaming & Caching Eksplisit
- Hindari *waterfall*: jalankan kueri independen paralel dengan `Promise.all([...])`.
- Bungkus bagian lambat dalam `<Suspense fallback={<Skeleton />}>` dan sediakan `loading.tsx` + `error.tsx` + `not-found.tsx` per segmen rute.
- Pahami dan atur strategi cache secara sadar (`revalidate`, `cacheTag` + `revalidateTag` / `revalidatePath`, atau `dynamic = 'force-dynamic'` untuk data personal real-time).

## 3. Server Actions, Auth & SEO Metadata
- Perlakukan setiap Server Action layaknya endpoint HTTP publik: **wajib verifikasi sesi/otorisasi + validasi input Zod** di dalam fungsi action, dan kembalikan objek `{ ok, error, fieldErrors }` (jangan melempar error mentah untuk validasi form).
- Gunakan `generateMetadata` untuk title/description/OpenGraph dinamis per halaman, `next/image` dengan `sizes` tepat, dan `next/font` untuk zero-CLS font loading.
