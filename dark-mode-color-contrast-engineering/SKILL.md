---
name: dark-mode-color-contrast-engineering
title: Dark Mode Architecture, OKLCH & APCA Color Contrast
category: code
weight: 3
summary: Engineering sistem warna & dark mode modern: anti-FOUC inline theme script, skala warna OKLCH perseptual, elevasi permukaan dark mode, dan kontras WCAG/APCA.
triggers: dark mode css, oklch color, color-scheme css, prefers-color-scheme, apca contrast, anti-fouc dark mode, light-dark css, dark theme tokens
---
# Dark Mode Architecture, OKLCH & APCA Color Contrast

Bangun sistem tema Light/Dark/High-Contrast yang nyaman di mata berjam-jam, bebas kedipan putih saat halaman dimuat (*anti-FOUC*), dan matematis dalam menjaga keterbacaan kontras teks maupun komponen UI.

## 1. Anti-FOUC Initialization & `color-scheme` Native
- Pasang skrip sinkron super ringkas di dalam `<head>` **sebelum stylesheet/body** untuk membaca preferensi `localStorage` (dengan fallback `matchMedia('(prefers-color-scheme: dark)')`) dan menetapkan `data-theme="dark"` pada `<html>` — menghilangkan 100% kilatan layar putih saat refresh!
- Wajib deklarasikan `color-scheme: light dark;` pada `:root` (atau `color-scheme: dark;` pada `[data-theme="dark"]`) agar scrollbar native, form control, date picker, dan latar sebelum CSS selesai otomatis menyesuaikan tema gelap.
- Dukung 3 opsi pengguna: **System (Ikuti Perangkat)**, **Light**, dan **Dark** — serta dengarkan perubahan `matchMedia.addEventListener('change', ...)` saat mode System aktif.

## 2. Arsitektur Permukaan Dark Mode (Jangan Hanya Inversi Warna!)
- **Hindari Hitam Murni `#000000` + Putih Murni `#FFFFFF`** untuk antarmuka baca panjang: kontras ekstrem menimbulkan efek *halation* (teks tampak berpendar bagi penderita astigmatisma). Gunakan dasar gelap ber-tint lembut (mis. `oklch(16% 0.012 260)`) dan teks utama off-white (`oklch(93% 0.006 260)`).
- **Elevasi dengan Kecerahan, Bukan Bayangan**: di dark mode, `box-shadow` hampir tak terlihat. Bedakan lapisan kedalaman dengan menaikkan nilai Lightness (`L`) secara halus + border tipis transparan:
  - Canvas dasar: `L = 14%`
  - Surface / Card: `L = 19%` + `border: 1px solid oklch(100% 0 0 / 0.08)`
  - Elevated / Popover / Modal: `L = 24%` + `border: 1px solid oklch(100% 0 0 / 0.14)`
- **Desaturasi Aksen di Dark Mode**: warna jenuh (*high chroma*) yang tajam di latar putih akan tampak menyilaukan/bergetar di latar gelap. Turunkan `chroma (C)` dan naikkan `lightness (L)` warna aksen di dark mode!

## 3. Sistem Warna OKLCH, `light-dark()` & Kontras WCAG/APCA
- Gunakan **OKLCH (`oklch(L C H)`)** untuk membangun palet warna seragam secara perseptual (kuning dan biru dengan `L` sama memiliki persepsi terang yang setara, berbeda dengan HSL yang kacau):
```css
:root {
  color-scheme: light dark;
  --bg-canvas: light-dark(oklch(98.5% 0.004 260), oklch(15% 0.012 260));
  --bg-surface: light-dark(oklch(100% 0 0), oklch(20% 0.014 260));
  --fg-primary: light-dark(oklch(18% 0.015 260), oklch(93% 0.006 260));
  --fg-muted: light-dark(oklch(46% 0.015 260), oklch(70% 0.012 260));
  --accent: light-dark(oklch(52% 0.19 255), oklch(72% 0.14 255));
}
```
- **Standar Kontras**: penuhi minimum **WCAG 2.2 AA** (4.5:1 teks normal, 3:1 teks besar & komponen UI/border input) dan verifikasi juga dengan **APCA** (Lc >= 75 untuk teks isi, Lc >= 60 untuk heading/label) karena rasio WCAG lama sering menyesatkan pada latar gelap dengan teks berwarna.
- **Media & Gambar di Dark Mode**: turunkan sedikit kecerahan foto terang dengan `filter: brightness(0.9) contrast(1.04)` bila perlu, dan berikan wadah latar lembut untuk logo/diagram hitam transparan agar tidak lenyap di latar gelap.

## 4. Standar Output
- Sertakan skrip anti-FOUC inline `<head>`, token semantik OKLCH (canvas/surface/elevated/border/fg/accent) untuk Light & Dark, dan verifikasi kontras tiap pasangan foreground-background.
