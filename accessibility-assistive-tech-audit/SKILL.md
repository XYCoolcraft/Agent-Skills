---
name: accessibility-assistive-tech-audit
title: Deep Assistive Technology & Screen Reader Accessibility Audit
category: design
weight: 3
summary: Audit aksesibilitas tingkat lanjut di luar automated linter: pengujian NVDA/VoiceOver/TalkBack, SPA focus management, ARIA live regions, dan dukungan low-vision.
triggers: screen reader, nvda voiceover, aria live, focus management spa, assistive tech, audit aksesibilitas mendalam
---

# Deep Assistive Technology & Screen Reader Accessibility Audit

Alat otomatis seperti Lighthouse atau axe-core hanya menangkap ~30–40% masalah aksesibilitas nyata. Situs dengan skor Lighthouse 100 masih bisa benar-benar tidak dapat digunakan oleh pengguna keyboard atau pembaca layar (*NVDA, JAWS, VoiceOver, TalkBack*).

## 1. Aturan ARIA & Semantik (No ARIA is Better Than Bad ARIA)
- Gunakan elemen HTML native (`<button>`, `<a href>`, `<input>`, `<dialog>`, `<details>`) sebagai prioritas mutlak. Hanya tambahkan ARIA untuk pola widget kompleks (combobox, tabs, listbox, treegrid) sesuai **WAI-ARIA Authoring Practices Guide (APG)**.
- **Jangan Pernah** memasang `aria-hidden="true"` pada elemen yang masih bisa difokuskan oleh keyboard (membuat fokus "menghilang" bagi pengguna screen reader!).
- Gunakan **ARIA Live Regions** (`role="status"` / `aria-live="polite"` untuk toast/hasil pencarian/counter; `role="alert"` / `aria-live="assertive"` hanya untuk error kritis mendesak) — pastikan container live region sudah ada di DOM *sebelum* teksnya disuntikkan!

## 2. Manajemen Fokus di SPA & Modal
- **Perpindahan Rute SPA**: Saat halaman berpindah tanpa reload penuh, perbarui `document.title`, pindahkan fokus secara programatik ke `<main>` atau `<h1>` (`tabindex="-1"`), atau umumkan judul halaman baru lewat live region.
- **Modal / Dialog / Drawer**: Saat dibuka → pindahkan fokus ke dalam dialog & kunci *focus trap* (gunakan atribut `inert` pada latar belakang!). Saat ditutup (`Escape` atau tombol tutup) → **kembalikan fokus tepat ke tombol pemicu awal**.
- **Dropdown & Listbox Kustom**: Wajib dukung `ArrowDown`/`ArrowUp`, `Home`/`End`, `Enter`/`Space` untuk memilih, dan `Escape` untuk menutup dengan `aria-expanded` & `aria-activedescendant` yang sinkron.

## 3. Pengujian Manual Wajib (Low-Vision & Motorik)
- Uji navigasi **100% tanpa mouse** (hanya `Tab`, `Shift+Tab`, `Enter`, `Space`, `Arrow`, `Escape`) — fokus visual `:focus-visible` wajib jelas (>= 3:1 contrast) di setiap elemen.
- Uji **Zoom 200% & Reflow 320px** tanpa scroll horizontal atau teks terpotong, serta dukungan `prefers-reduced-motion` dan `forced-colors` (Windows High Contrast Mode).

## 4. Standar Output
- Sajikan laporan audit per kriteria WCAG 2.2 AA/AAA, skrip uji manual screen reader (NVDA/VoiceOver), dan patch HTML/ARIA/JS yang terverifikasi.
