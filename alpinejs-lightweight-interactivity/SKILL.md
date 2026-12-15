---
name: alpinejs-lightweight-interactivity
title: Alpine.js Lightweight Reactive Interactivity
category: code
weight: 3
summary: Interaktivitas frontend ringan berbasis deklaratif Alpine.js: x-data, Alpine.store, x-teleport, x-model, CSP build, dan integrasi server-rendered.
triggers: alpinejs, alpine.js, x-data, x-bind, x-model, x-teleport, alpine store, alpine csp
---
# Alpine.js Lightweight Reactive Interactivity

Tambahkan interaktivitas UI lokal (dropdown, modal, tabs, filter cepat, multi-select) ke halaman server-rendered (Laravel Blade, Django, Go Templ, Astro, HTMX) tanpa overhead bundler SPA berat.

## 1. Struktur Komponen Bersih (`Alpine.data`) vs Inline Expression
- Hindari menumpuk logika kompleks langsung di atribut HTML `x-data="{ ... }"`. Daftarkan komponen terstruktur via `Alpine.data()` pada event `alpine:init` agar mudah dibaca, diuji, dan dipakai ulang:
```js
document.addEventListener('alpine:init', () => {
  Alpine.data('combobox', (items = []) => ({
    open: false,
    query: '',
    activeIndex: 0,
    items,
    get filtered() {
      const q = this.query.trim().toLowerCase();
      return q ? this.items.filter((i) => i.label.toLowerCase().includes(q)) : this.items;
    },
    init() {
      this.$watch('query', () => { this.activeIndex = 0; });
    },
    select(item) {
      this.query = item.label;
      this.open = false;
      this.$dispatch('combobox-selected', item);
    }
  }));
});
```
- **Global State dengan `Alpine.store`**: gunakan `Alpine.store('toast', { list: [], push(msg) { ... } })` untuk state lintas komponen tanpa prop drilling atau global window pollution.

## 2. Direktif Penting, Modifiers & Plugins Resmi
- **Anti-Flicker (`x-cloak`)**: selalu definisikan `[x-cloak] { display: none !important; }` di CSS utama agar modal/dropdown tidak berkedip sebelum Alpine menginisialisasi DOM.
- **Event Modifiers**: manfaatkan `@click.outside`, `@keydown.escape.window`, `@input.debounce.250ms`, dan `@submit.prevent` untuk interaksi natural.
- **Portal & Aksesibilitas**:
  - Gunakan `<template x-teleport="body">` untuk modal/popover agar bebas dari `overflow: hidden` dan `z-index` parent.
  - Pasang plugin resmi `@alpinejs/focus` (`x-trap.inert.noscroll="open"`) agar fokus keyboard terkurung di dalam modal dan elemen latar menjadi `inert`.
  - Gunakan `@alpinejs/persist` (`$persist(...)`) secara selektif hanya untuk preferensi UI non-sensitif (mis. sidebar collapsed).

## 3. Edge Cases, CSP & Integrasi HTMX/Livewire
- **Strict Content Security Policy (CSP)**: build standar Alpine memakai `new Function()` yang diblokir oleh CSP tanpa `'unsafe-eval'`. Untuk aplikasi produksi ber-CSP ketat, wajib gunakan build `@alpinejs/csp` dan pindahkan seluruh ekspresi kompleks ke method di `Alpine.data`.
- **Reaktivitas Array & `$nextTick`**: saat memodifikasi DOM secara kondisional (`x-show` / `x-if`) lalu perlu memfokuskan input di dalamnya, bungkus pemanggilan `.focus()` di dalam `this.$nextTick(() => this.$refs.searchInput.focus())`.
- **Key pada `x-for`**: selalu sertakan `:key="item.id"` pada `<template x-for="item in list" :key="item.id">` agar DOM node tidak salah direuse saat item dihapus atau diurutkan ulang.
- **Lifecycle & Cleanup**: tambahkan method `destroy()` di dalam `Alpine.data` (otomatis dipanggil Alpine v3 saat elemen dihapus dari DOM, termasuk oleh swap HTMX) untuk membersihkan `IntersectionObserver` atau timer.

## 4. Standar Output
- Sajikan HTML semantik dengan atribut ARIA (`aria-expanded`, `aria-controls`, `role="dialog"`), `x-cloak`, dan registrasi `Alpine.data` yang kompatibel CSP.
