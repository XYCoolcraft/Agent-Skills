---
name: a11y-wcag
title: Aksesibilitas (WCAG 2.2 AA)
category: design
weight: 2
summary: Semantik HTML, keyboard, fokus, kontras, ARIA seperlunya, gerak, formulir, pembaca layar.
triggers: aksesibilitas, accessibility, a11y, wcag, screen reader, pembaca layar, ramah disabilitas, keyboard navigation, aria, kontras warna
always_with: web
---
# Aksesibilitas Web Standar WCAG 2.2 Level AA

Aksesibilitas bukan fitur tambahan di akhir proyek, melainkan fondasi kualitas HTML, CSS, dan interaksi. Semua antarmuka web harus dapat digunakan secara setara oleh pengguna keyboard, pembaca layar (NVDA, VoiceOver, TalkBack), pengguna low-vision, dan pengguna sensitif gerak.

## 1. Semantik HTML Pertama (Aturan Pertama ARIA)
- Gunakan elemen HTML asli sebelum menyentuh `role` atau `aria-*`: `<button>` untuk aksi, `<a href="...">` untuk navigasi, `<nav>`, `<main>`, `<header>`, `<footer>`, `<aside>`, `<section aria-labelledby="...">`.
- Jangan pernah menaruh `onClick` pada `<div>` atau `<span>` tanpa alasan darurat; jika terpaksa, wajib tambahkan `role="button"`, `tabindex="0"`, dan handler `Enter` + `Space`.
- Pastikan hierarki heading berurutan (`<h1>` satu per halaman, lanjut `<h2>` → `<h3>`, jangan melompat level demi ukuran font).
- Sediakan tautan lewati navigasi (*skip link*): `<a href="#main" class="skip-link">Lewati ke konten utama</a>` yang muncul saat fokus keyboard.

## 2. Navigasi Keyboard & Manajemen Fokus
- Semua elemen interaktif harus dapat dijangkau lewat `Tab` / `Shift+Tab` dengan urutan DOM yang logis (hindari `tabindex > 0`).
- **Indikator fokus wajib terlihat jelas**: gunakan `:focus-visible { outline: 2px solid var(--focus); outline-offset: 2px; }` dengan kontras ≥ 3:1 terhadap latar. Jangan pernah menulis `outline: none` tanpa pengganti yang setara.
- **Modal / Dialog / Drawer**:
  - Pakai elemen `<dialog>` asli atau terapkan *focus trap* ketat saat terbuka.
  - Tutup dengan `Escape` dan kembalikan fokus ke tombol pemicu saat modal ditutup.
  - Set `inert` pada latar belakang saat modal aktif agar pembaca layar tidak keluar dari dialog.
- **Area sentuh (WCAG 2.2 Target Size)**: minimal `24×24px` (rekomendasi ergonomis `44×44px`) dengan jarak aman antar tombol.

## 3. Kontras Warna, Tipografi & Gerak
- **Kontras teks**: minimal `4.5:1` untuk teks normal (< 18pt / 24px), minimal `3:1` untuk teks besar (≥ 24px atau ≥ 18.66px bold) dan komponen UI/border/ikon aktif.
- Jangan mengandalkan warna saja untuk menyampaikan status (mis. error form atau status tren); kombinasikan dengan ikon, label teks, atau pola.
- Mendukung zoom browser hingga **200%** dan lebar viewport **320px** tanpa teks terpotong atau scroll horizontal.
- **Sensitivitas gerak**: hormati `@media (prefers-reduced-motion: reduce)` dengan mematikan parallax, auto-scroll, dan transisi panjang (sisakan fade halus ≤ 150ms atau instan).

## 4. Formulir, Media & Live Region
- Setiap `<input>`, `<select>`, `<textarea>` wajib terhubung ke `<label for="id">` yang terlihat (placeholder bukan pengganti label).
- Hubungkan pesan bantuan dan error dengan `aria-describedby` serta tandai input bermasalah dengan `aria-invalid="true"`.
- Gunakan `role="status"` (`aria-live="polite"`) untuk notifikasi non-kritis (mis. "Tersimpan") dan `role="alert"` (`aria-live="assertive"`) untuk galat mendesak.
- Gambar informatif wajib punya `alt` deskriptif singkat; gambar dekoratif pakai `alt=""` dan `aria-hidden="true"` pada SVG ikon hiasan.

## 5. Daftar Periksa Audit Pra-Penyerahan
- [ ] Seluruh alur utama bisa diselesaikan 100% hanya dengan keyboard (`Tab`, `Shift+Tab`, `Enter`, `Space`, `Escape`, panah).
- [ ] Fokus selalu terlihat jelas dan tidak pernah terjebak atau menghilang.
- [ ] Kontras teks & tombol lulus 4.5:1 (termasuk mode gelap dan state `:disabled` / placeholder).
- [ ] `<html lang="id">` (atau bahasa sesuai konten) dan `<title>` halaman unik terisi.
- [ ] Formulir memiliki label eksplisit, pesan error spesifik, dan `autocomplete` yang sesuai.
