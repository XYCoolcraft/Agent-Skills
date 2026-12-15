---
name: astro-islands-architecture
title: Astro Islands Architecture & Zero-JS Content Sites
category: code
weight: 3
summary: Arsitektur Astro 5+: Content Layer API, Partial Hydration Islands (client:*), Server Islands, View Transitions, dan optimasi aset statis/hybrid.
triggers: astro islands, astrojs, astro content collections, client:visible, client:idle, server:defer, astro.config, astro component
---
# Astro Islands Architecture & Zero-JS Content Sites

Bangun situs konten, dokumentasi, e-commerce, dan web app super cepat dengan prinsip *HTML-first, Zero-JS by default*, lalu aktifkan interaktivitas hanya pada pulau (*islands*) komponen yang benar-benar membutuhkannya.

## 1. Strategi Hydration Islands (`client:*`) yang Disiplin
Jangan pernah memakai `client:load` secara membabi-buta; pilih direktif berdasarkan prioritas interaksi:
- **Tanpa direktif**: render 100% HTML statis di build/server, 0 KB JS dikirim ke browser.
- `client:load`: hanya untuk UI kritis *above-the-fold* yang harus langsung interaktif (mis. search bar utama, checkout button).
- `client:idle`: untuk widget sekunder (chat launcher, cookie banner, newsletter form) setelah main thread idle via `requestIdleCallback`.
- `client:visible={{ rootMargin: '200px' }}`: untuk komponen berat *below-the-fold* (komentar, grafik interaktif, carousel galeri).
- `client:media="(max-width: 768px)"`: muat JS drawer mobile hanya pada viewport mobile.
- `client:only="react"`: hindari kecuali komponen murni bergantung pada `window`/WebGL dan tidak bisa di-SSR.

## 2. Content Layer API & Type-Safe Collections
- Definisikan skema ketat di `src/content.config.ts` dengan `defineCollection`, `glob()` loader (atau custom API loader), dan validasi `zod`:
```ts
import { defineCollection, z } from 'astro:content';
import { glob } from 'astro/loaders';

const blog = defineCollection({
  loader: glob({ pattern: '**/*.{md,mdx}', base: './src/content/blog' }),
  schema: ({ image }) => z.object({
    title: z.string().max(110),
    pubDate: z.coerce.date(),
    cover: image(),
    tags: z.array(z.string()).default([]),
    draft: z.boolean().default(false),
  }),
});
export const collections = { blog };
```
- Validasi gambar dengan helper `image()` agar Astro otomatis mengoptimalkan format WebP/AVIF dan mengisi atribut `width`/`height` (zero CLS).

## 3. Server Islands (`server:defer`), Actions & Hybrid Rendering
- **Server Islands**: di halaman statis yang di-cache CDN, sisipkan komponen personalisasi (status login, stok real-time, keranjang) dengan `<UserCart server:defer><CartSkeleton slot="fallback" /></UserCart>` sehingga shell halaman tetap instan di-cache penuh sementara data dinamis di-stream terpisah.
- **Astro Actions (`src/actions/index.ts`)**: gunakan `defineAction({ accept: 'form', input: z.object(...), handler })` untuk mutasi form type-safe yang tetap bekerja secara progressive enhancement tanpa JS.
- **State Antar-Islands**: karena tiap island React/Svelte/Vue terisolasi, bagikan state lintas island menggunakan **Nano Stores** (`nanostores` + `@nanostores/react`), bukan React Context yang tidak bisa menembus batas island.

## 4. Edge Cases & Failure Modes
- **Script Duplikasi saat `<ClientRouter />`**: script inline di komponen Astro hanya jalan sekali kecuali dipasangi listener `document.addEventListener('astro:page-load', init)` dan dibersihkan pada `astro:before-swap`.
- **Serialisasi Props Island**: props yang dikirim dari `.astro` ke island JS harus serializable (JSON/Date/Map/Set); jangan kirim fungsi callback atau class instance sebagai props.

## 5. Standar Output
- Tentukan output mode (`static` vs `server` adapter), pilihan `client:*` per komponen beserta alasannya, skema Content Collection, dan verifikasi bundle JS klien tetap minimal.
