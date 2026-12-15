---
name: vue-nuxt-patterns
title: Vue 3 Composition API, Pinia & Nuxt 3
category: code
weight: 3
summary: Script setup, reaktivitas ref/computed, composables, Pinia store, Nuxt SSR/Nitro server routes.
triggers: vue, vue 3, vuejs, nuxt, nuxt 3, pinia, composition api, script setup, vuetify, primevue, composable vue
---
# Pengembangan Aplikasi Vue 3 & Nuxt 3 Modern

Tulis aplikasi Vue 3 / Nuxt 3 yang reaktif, terstruktur rapi, bebas kebocoran reaktivitas, dan optimal untuk SSR.

## 1. Composition API & Disiplin Reaktivitas
- Gunakan `<script setup lang="ts">` secara konsisten dengan `defineProps<Props>()` dan `defineEmits<Emits>()`.
- Pilih `ref()` sebagai default (aman di-reassign); gunakan `computed()` untuk semua nilai turunan (hindari `watch` untuk menyalin state yang sebenarnya bisa dihitung).
- Jangan men-destructure `props` atau store Pinia secara langsung tanpa `storeToRefs()` / `toRefs()` agar reaktivitas tidak putus.
- Ekstrak logika lintas komponen ke *composables* (`useAuth.ts`, `useDebounce.ts`) dengan pembersihan otomatis di `onUnmounted` / `onScopeDispose`.

## 2. Pinia & Nuxt 3 Full-Stack (Nitro)
- Di Pinia, gunakan *Setup Store* untuk fleksibilitas penuh dan hindari menyimpan state global yang hanya milik satu halaman.
- Di Nuxt 3: gunakan `useFetch` / `useAsyncData` dengan key unik agar data SSR terhidrasi tanpa *double fetch* di browser; letakkan endpoint API privat di `server/api/` (Nitro) dengan validasi input dan `runtimeConfig` (rahasia di server, bukan `public`).
- Optimasi daftar besar dengan `v-for` memakai `:key` unik stabil dan `v-memo` bila diperlukan.
