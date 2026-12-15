---
name: progressive-enhancement-zero-js
title: Progressive Enhancement, HTML-First & Zero-JS Fallbacks
category: code
weight: 3
summary: Arsitektur web tangguh berprinsip HTML-first: native HTML5/CSS primitives (<dialog>, Popover API, <details>), form server fallback, dan resilient feature layering.
triggers: progressive enhancement, zero-js fallback, popover api, html dialog element, details accordion, html-first, no-js fallback, resilient web design
---
# Progressive Enhancement, HTML-First & Zero-JS Fallbacks

Bangun fitur web yang tetap berfungsi pada lapisan dasar (HTML semantik + HTTP form + CSS) bahkan saat JavaScript gagal diunduh, terblokir jaringan korporat, atau lambat di ponsel murah — lalu tingkatkan (*enhance*) secara halus dengan JS saat tersedia.

## 1. Manfaatkan Primitif HTML & CSS Modern Pengganti JS Berat
Sebelum memasang library JavaScript 30 KB, cek apakah browser modern sudah menyediakan fitur native dengan aksesibilitas built-in:
- **Accordion Eksklusif Zero-JS**: gunakan `<details name="faq-group"><summary>Pertanyaan</summary>...</details>` — atribut `name` yang sama otomatis menutup item lain saat satu dibuka!
- **Tooltip, Dropdown & Menu (`Popover API` + CSS Anchor Positioning)**:
```html
<button popovertarget="profile-menu" popovertargetaction="toggle">Akun Saya</button>
<div id="profile-menu" popover="auto">
  <a href="/settings">Pengaturan</a>
  <form method="post" action="/logout"><button type="submit">Keluar</button></form>
</div>
```
`popover="auto"` otomatis memberi *light-dismiss* (klik luar / tombol Escape menutup), promosi ke **Top Layer** (kebal dari bug `z-index` dan `overflow: hidden`!), serta manajemen fokus standar tanpa 1 baris JS pun.
- **Modal Dialog Native**: gunakan `<dialog>` + `dialog.showModal()` untuk top-layer, `::backdrop`, Esc-to-close, dan `inert` otomatis pada konten belakang.
- **Validasi Dasar & Input**: `required`, `pattern`, `minlength`, `type="email"`, dan `<datalist>` untuk autocomplete ringan sebelum validasi JS/server.

## 2. Arsitektur 3-Lapis yang Tangguh
1. **Lapisan 1 — HTML & HTTP Semantik**: setiap navigasi memakai `<a href="...">` asli (mendukung klik tengah/buka tab baru/SEO), setiap mutasi data memakai `<form method="post" action="...">` yang mengembalikan respons HTML atau `303 See Other` redirect di server.
2. **Lapisan 2 — CSS Adaptif**: gunakan `@supports` untuk fitur modern (Container Queries, Subgrid, Scroll-Driven Animations) dan `scripting` media query (`@media (scripting: none)`) untuk menyesuaikan tampilan kontrol yang memang khusus JS.
3. **Lapisan 3 — JavaScript Enhancement**: intercept `submit` form dengan `event.preventDefault()` untuk menambahkan validasi inline instan, optimistic UI, atau swap parsial tanpa reload — tetapi jika JS crash atau belum terhidrasi, klik tombol submit tetap mengirim form ke server secara utuh!

## 3. Pola Pengujian & Edge Cases
- **Uji "Disable JavaScript" di DevTools**: pastikan alur kritis bisnis (membaca konten utama, navigasi menu, login, pencarian, checkout/submit form utama) tetap dapat diselesaikan tanpa layar putih kosong.
- **Hydration Gap**: pada aplikasi SSR/Islands, pengguna sering mengklik tombol 0.5 detik sebelum bundle JS selesai di-hydrate. Karena `<a href>` dan `<form action>` bekerja secara native, klik awal tersebut tidak terbuang sia-sia (*dead click*).
- **Kapan JS Memang Wajib**: untuk aplikasi kanvas/editor grafis (Figma-like, WebGL, video editor), tampilkan `<noscript>` informatif yang jujur menjelaskan kebutuhan JavaScript, bukan layar putih kosong.

## 4. Standar Output
- Sajikan implementasi dimulai dari markup HTML + endpoint form server yang bekerja tanpa JS, lapisan CSS modern (`popover`/`<details>`/`@supports`), baru lapisan enhancement JS opsional yang aman jika gagal dimuat.
