---
name: htmx-hypermedia-architecture
title: HTMX & Hypermedia-Driven Web Architecture
category: code
weight: 3
summary: Arsitektur web berbasis HTML-over-the-wire dengan HTMX: hx-swap, out-of-band updates, HX-Trigger, CSRF, validasi form, dan polling/SSE.
triggers: htmx, hx-get, hx-post, hx-swap, hx-target, hx-swap-oob, hypermedia driven, html over the wire
---
# HTMX & Hypermedia-Driven Web Architecture

Bangun aplikasi web interaktif cepat dengan kompleksitas frontend minimal menggunakan prinsip HATEOAS: server tetap menjadi sumber kebenaran tunggal yang mengembalikan fragmen HTML siap pakai.

## 1. Pola Inti Request, Target & Swap Strategy
- **Pemilihan `hx-swap` yang Presisi**:
  - `innerHTML` (default): mengganti isi kontainer target.
  - `outerHTML`: mengganti seluruh elemen target (ideal untuk baris tabel atau form dengan pesan error inline).
  - `beforeend` / `afterbegin`: append/prepend untuk infinite scroll atau feed item baru.
  - `morph` (via ekstensi `idiomorph`): mempertahankan fokus input, scroll position, dan state video/CSS transition saat pembaruan parsial.
- **Optimasi Interaksi & Pencarian**: kombinasikan `hx-trigger="input changed delay:300ms, search"` dengan `hx-sync="this:abort"` agar request pencarian lama otomatis dibatalkan saat pengguna mengetik cepat:
```html
<input type="search" name="q"
  hx-get="/contacts/search"
  hx-trigger="input changed delay:300ms, search"
  hx-target="#contacts-tbody"
  hx-sync="this:abort"
  hx-indicator="#search-spinner">
```
- **Progressive Enhancement dengan `hx-boost="true"`**: pasang di `<body>` atau `<nav>` agar tautan dan form standar tetap bekerja tanpa JavaScript, tetapi di-upgrade menjadi transisi AJAX cepat saat HTMX aktif.

## 2. Out-of-Band (OOB) Swaps & Response Headers
- **Sinkronisasi Multi-Area dalam Satu Response**: saat menambahkan item ke keranjang, kembalikan fragmen utama ditambah elemen `hx-swap-oob="true"` untuk memperbarui badge counter navbar dan toast notifikasi dalam satu round-trip HTTP:
```html
<li id="cart-item-99">Kopi Gayo — Rp85.000</li>
<span id="cart-badge" hx-swap-oob="true">4</span>
```
- **Kontrol Klien via HTTP Headers**:
  - `HX-Trigger`: memicu custom event di browser (mis. `{"showToast": {"msg": "Tersimpan"}, "refreshStats": true}`).
  - `HX-Retarget` & `HX-Reswap`: ubah target/swap dari server saat terjadi error validasi 422 (mis. ganti target ke `#form-errors`).
  - `HX-Redirect` / `HX-Push-Url`: sinkronkan URL browser dan history API secara eksplisit.
- **Deteksi Request di Server**: cek header `HX-Request: true` (dan `HX-Boosted`) untuk menentukan apakah server merender layout penuh atau hanya partial template.

## 3. Keamanan, Error Handling & Edge Cases
- **Status HTTP 4xx/5xx**: secara default HTMX tidak men-swap response 422/400. Konfigurasikan `htmx.config.responseHandling` atau gunakan event `htmx:beforeSwap` untuk mengizinkan swap pada HTTP 422 Unprocessable Entity (validasi form) sambil tetap memblokir 500 ke toast error global.
- **CSRF Protection**: kirim token CSRF otomatis di setiap mutasi dengan `hx-headers='{"X-CSRF-Token": "..."}'` pada `<body>` atau listener `htmx:configRequest`.
- **Caching & Back Button (`Vary: HX-Request`)**: WAJIB kirim header `Vary: HX-Request` dari server! Tanpa header ini, browser/CDN bisa menyajikan fragmen partial HTML dari cache ketika pengguna menekan tombol Back atau membuka halaman penuh.

## 4. Standar Output
- Tampilkan pasangan lengkap: markup HTML atribut HTMX + handler server (yang membedakan partial vs full layout) + header `Vary: HX-Request` + penanganan error 422.
