---
name: angular-signals-standalone
title: Angular Signals, Standalone Components & Zoneless
category: code
weight: 3
summary: Arsitektur Angular 18–20 modern: Standalone Components, Signals (input/computed/linkedSignal/resource), @defer blocks, dan Zoneless change detection.
triggers: angular signals, angular standalone, zoneless angular, linkedSignal, angular resource, @defer angular, rxjs interop, toSignal
---
# Angular Signals, Standalone Components & Zoneless

Rancang aplikasi Angular modern yang ringan, bebas boilerplate `NgModule`, dan siap menjalankan *zoneless change detection* dengan reaktivitas deterministik berbasis Signals.

## 1. Standalone Architecture & Built-in Control Flow
- Tinggalkan `NgModule`: setiap komponen, directive, dan pipe harus `standalone: true` (default di Angular 19+) dengan `imports` eksplisit agar tree-shaking optimal.
- Gunakan **Built-in Control Flow** (`@if`, `@for (item of items(); track item.id) { ... } @empty { ... }`, `@switch`) — wajib `track` berbasis ID unik (jangan `$index` untuk daftar yang bisa diubah/diurutkan).
- **Deferrable Views (`@defer`)**: tunda pemuatan komponen berat secara deklaratif langsung di template:
```html
@defer (on viewport; prefetch on idle) {
  <app-analytics-chart [series]="metrics()" />
} @placeholder (minimum 200ms) {
  <div class="chart-skeleton"></div>
} @loading (after 100ms; minimum 300ms) {
  <app-spinner />
} @error {
  <p>Gagal memuat grafik.</p>
}
```

## 2. Signal-First Component API & State Management
- Gunakan signal primitives modern alih-alih decorator `@Input`/`@Output`/`@ViewChild`:
  - `id = input.required<string>()` dan `disabled = input(false, { transform: booleanAttribute })`.
  - `saved = output<Invoice>()` dan two-way binding `checked = model(false)`.
  - `canvas = viewChild.required<ElementRef<HTMLCanvasElement>>('canvas')`.
  - `computed(() => ...)` untuk derivasi murni, dan `linkedSignal(() => ...)` untuk state lokal yang bisa ditulis namun otomatis reset saat source signal berubah (mis. reset pilihan halaman saat filter berganti).
- **Async Data dengan `resource()` / `rxResource()`**: muat data reaktif terhadap signal parameter tanpa manual `subscribe()` + `ngOnDestroy`.
- **RxJS Interop**: gunakan RxJS untuk event stream kompleks (debounce search, WebSocket retry, switchMap cancellation), lalu jembatan ke template via `toSignal(obs$, { initialValue: [] })` dan dari signal ke stream via `toObservable(sig)`.

## 3. Zoneless Change Detection & Performance
- Aktifkan `provideExperimentalZonelessChangeDetection()` (atau `provideZonelessChangeDetection()` di Angular 20+) dan hapus `zone.js` dari `polyfills` untuk mengurangi bundle ~35 KB serta menghilangkan re-check global pada setiap timer/event.
- Terapkan `changeDetection: ChangeDetectionStrategy.OnPush` pada seluruh komponen; dengan Signals, Angular otomatis menandai hanya komponen konsumen signal yang berubah.

## 4. Edge Cases & Anti-Patterns
- **Jangan Menulis Signal di dalam `effect()` untuk Sinkronisasi State**: `effect()` hanya untuk side effect eksternal (sync `localStorage`, panggil API Canvas/DOM, logging). Untuk state turunan yang bisa di-override, pakai `linkedSignal`, bukan `effect()`.
- **Injection Context**: `inject()`, `toSignal()`, dan `effect()` harus dipanggil dalam injection context (constructor/field initializer) atau lewat `runInInjectionContext(this.injector, ...)`.
- **Memory Leak RxJS**: bila terpaksa memakai `.subscribe()` manual, wajib pipe dengan `takeUntilDestroyed(this.destroyRef)`.

## 5. Standar Output
- Gunakan TypeScript strict mode, `inject()` function alih-alih constructor DI, Signal inputs/outputs, built-in `@for`/`@if`, dan jelaskan boundary RxJS vs Signals secara tegas.
