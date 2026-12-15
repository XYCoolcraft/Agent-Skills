---
name: frontend-i18n-rtl-intl-api
title: Internationalization (i18n), RTL Layout & ECMAScript Intl API
category: code
weight: 3
summary: Engineering i18n frontend produksi: ICU MessageFormat plural/gender, ECMAScript Intl formatting, CSS Logical Properties untuk RTL, dan lazy locale loading.
triggers: frontend i18n, rtl layout, intl api, icu messageformat, next-intl, react-i18next, logical properties rtl, Intl.NumberFormat
---
# Internationalization (i18n), RTL Layout & ECMAScript Intl API

Bangun aplikasi multibahasa yang siap berekspansi ke pasar global (termasuk bahasa Arab/Ibrani RTL, bahasa dengan aturan jamak kompleks, dan format mata uang/tanggal lokal) tanpa merusak layout atau membengkakkan ukuran bundle.

## 1. Format Native dengan ECMAScript `Intl` API (Zero Library Bloat)
Jangan impor Moment.js atau menulis regex manual untuk format angka/mata uang/tanggal. Gunakan API standar browser yang berbasis data CLDR:
- `new Intl.NumberFormat('id-ID', { style: 'currency', currency: 'IDR', maximumFractionDigits: 0 })` -> `Rp 150.000`.
- `new Intl.DateTimeFormat(locale, { dateStyle: 'medium', timeStyle: 'short', timeZone })`.
- `new Intl.RelativeTimeFormat(locale, { numeric: 'auto' })` -> `"kemarin"`, `"dalam 3 hari"`.
- `new Intl.ListFormat(locale, { style: 'long', type: 'conjunction' })` -> `"A, B, dan C"`.
- `new Intl.Segmenter(locale, { granularity: 'grapheme' })` untuk memotong teks/emoji dengan aman tanpa membelah karakter Unicode multibyte atau aksara non-Latin (Jepang/Thai).
- **Caching Formatter**: konstruksi `new Intl.DateTimeFormat(...)` relatif mahal di dalam loop 1.000 baris; cache instance formatter per `(locale, optionsKey)`!

## 2. ICU MessageFormat & Aturan Pluralisasi Nyata
- Jangan pernah merangkai kalimat terjemahan dengan konkatenasi string (`t('youHave') + ' ' + count + ' ' + t('items')`) — urutan kata (*word order*) berbeda di tiap bahasa (SOV vs SVO).
- Gunakan **ICU MessageFormat** (`formatjs` / `next-intl` / `i18next-icu`) untuk plural, select, dan parameter bernomor:
```
{count, plural,
  =0 {Belum ada pesan}
  other {# pesan belum dibaca}
}
```
(Bahasa Arab memiliki 6 bentuk plural: `zero`, `one`, `two`, `few`, `many`, `other` — semua ditangani otomatis oleh `Intl.PluralRules` / ICU).

## 3. Arsitektur RTL (Right-to-Left) Tanpa Duplikasi CSS
- Set `<html lang="ar" dir="rtl">` secara dinamis (atau per elemen input pengguna menggunakan `dir="auto"` untuk teks bidireksional/BiDi).
- **Wajib CSS Logical Properties**: ganti `margin-left` -> `margin-inline-start`, `padding-right` -> `padding-inline-end`, `left: 0` -> `inset-inline-start: 0`, `border-left` -> `border-inline-start`, `text-align: left` -> `text-align: start`.
- **Ikon & Arah**: balik hanya ikon yang memiliki makna arah progresif (panah kembali, chevron, ikon daftar) dengan `[dir="rtl"] .icon-directional { transform: scaleX(-1); }`. JANGAN balik ikon jam, tanda centang, logo merek, atau kontrol media play/pause.

## 4. Performa Bundle & Edge Cases
- **Lazy Load per Locale + Namespace**: jangan pernah mengimpor seluruh file JSON 15 bahasa ke bundle awal; muat dinamis `import(`./locales/${locale}/${ns}.json`)`.
- **Ekspansi Teks 30–40%**: terjemahan Jerman/Indonesia bisa 35% lebih panjang dari bahasa Inggris; hindari tombol/tab dengan `width` tetap dan uji dengan *pseudo-localization* (`[!! Ŝḗŧŧīƞɠş !!]`) untuk mendeteksi teks hardcoded atau terpotong sebelum rilis.

## 5. Standar Output
- Sajikan contoh formatter `Intl` yang di-cache, pesan ICU valid, CSS logical properties lengkap, serta strategi routing/loading locale tanpa layout shift.
