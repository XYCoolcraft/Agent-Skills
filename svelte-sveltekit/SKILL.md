---
name: svelte-sveltekit
title: Svelte 5 Runes & SvelteKit Full-Stack
category: code
weight: 3
summary: Runes ($state/$derived/$effect), load functions, form actions, progressive enhancement, SSR.
triggers: svelte, svelte 5, sveltekit, svelte kit, runes svelte, form actions svelte
---
# Svelte 5 (Runes) & SvelteKit Full-Stack

Bangun antarmuka super ringan dengan Svelte 5 Runes dan aplikasi full-stack progresif dengan SvelteKit.

## 1. Reaktivitas Svelte 5 Runes yang Bersih
- Gunakan `$state()` untuk state lokal reaktif, `$derived()` / `$derived.by()` untuk nilai turunan murni, `$props()` untuk properti komponen, dan `$bindable()` hanya bila two-way binding benar-benar dibutuhkan.
- Batasi `$effect()` ketat untuk sinkronisasi ke dunia luar (Canvas, DOM pihak ketiga, WebSocket) — jangan memakai `$effect` untuk memutasi state lain yang seharusnya `$derived`.

## 2. Arsitektur SvelteKit & Progressive Enhancement
- Pisahkan `+page.server.ts` (akses DB, rahasia, auth) dari `+page.ts` (universal). Gunakan `event.locals` dari `hooks.server.ts` untuk sesi pengguna.
- Manfaatkan **Form Actions** + `use:enhance` agar formulir tetap bekerja mulus tanpa JS sekaligus memberi umpan balik instan saat JS aktif.
- Tangani error dengan `fail(400, { ... })` untuk validasi form dan `error(404, '...')` untuk resource tidak ditemukan; gunakan `redirect(303, ...)` setelah mutasi berhasil.
