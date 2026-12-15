---
name: email-html-responsive-deliverability
title: Responsive HTML Email & Deliverability Engineering
category: design
weight: 3
summary: Membuat email HTML responsif lintas klien (Gmail, Outlook Desktop, Apple Mail) + optimasi deliverability (SPF/DKIM/DMARC, dark mode, plain-text).
triggers: email html, mjml, template email, newsletter html, outlook email, email deliverability, transactional email
---

# Responsive HTML Email & Deliverability Engineering

HTML email bukan halaman web modern: Outlook Desktop (Windows) merender dengan mesin Word, Gmail menghapus `<style>` tertentu atau memotong email > 102 KB, dan banyak klien membalik warna secara agresif di Dark Mode.

## 1. Aturan Coding HTML Email Lintas Klien
- **Gunakan MJML / React Email** bila memungkinkan; jika menulis HTML murni, wajib gunakan layout **`<table>` ber-`role="presentation"`** dengan lebar kontainer maksimal **600px** dan **inline CSS** untuk semua properti krusial (`font-family`, `font-size`, `color`, `padding`, `background-color`).
- **Hindari CSS Modern yang Sering Gagal**: Jangan andalkan `flexbox`, `grid`, `position: absolute`, `gap`, `margin` negatif, atau `background-image` tanpa VML fallback untuk Outlook.
- **Bulletproof Button**: Gunakan padding di dalam `<td>` + link `<a>` (atau VML `<v:roundrect>` untuk Outlook) agar seluruh tombol bisa diklik dan tidak gepeng.
- **Ukuran & Aset**: Jaga ukuran HTML di bawah **80–90 KB** (Gmail memotong di 102 KB dengan *"Message clipped"*). Semua `<img>` wajib punya atribut `width`, `height`, `alt` deskriptif, `style="display:block;border:0;"`, dan di-host di HTTPS absolut (bukan base64).

## 2. Dark Mode & Aksesibilitas Email
- Sertakan `<meta name="color-scheme" content="light dark">` dan `<meta name="supported-color-schemes" content="light dark">`.
- Gunakan logo PNG transparan dengan outline halus/versi kontras aman agar logo gelap tidak menghilang di latar hitam Dark Mode.
- Selalu sediakan **Preheader text** tersembunyi (35–90 karakter) yang melengkapi Subject Line, serta versi **`text/plain`** paralel (multipart/alternative).

## 3. Deliverability (Agar Masuk Inbox, Bukan Spam)
- Pisahkan subdomain pengirim antara **Transactional** (`mail.domain.com`) dan **Marketing** (`news.domain.com`) agar reputasi blast marketing tidak merusak pengiriman OTP/invoice.
- Wajib terpasang SPF, DKIM (2048-bit), DMARC, serta header `List-Unsubscribe` + `List-Unsubscribe-Post: List-Unsubscribe=One-Click` untuk email promosi (syarat wajib Gmail & Yahoo!).

## 4. Standar Output
- Berikan kode HTML email (atau MJML) yang rapi, responsif mobile, aman di Outlook/Gmail, plus checklist uji render dan deliverability.
