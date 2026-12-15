---
name: regex-text-processing
title: Regex & pemrosesan teks
category: code
weight: 1
summary: Pola regex benar dan aman, parsing teks, ekstraksi, normalisasi Unicode.
triggers: regex, regular expression, ekspresi reguler, parsing teks, ekstrak teks, scraping teks, parse log, text processing, normalisasi teks, split teks, cari pola
---
# Regular Expression & Pemrosesan Teks yang Presisi dan Aman

Tulis pola regex dan parser teks yang akurat, mudah dibaca, mendukung Unicode, dan aman dari serangan *ReDoS* (catastrophic backtracking).

## 1. Kapan Pakai Regex vs Parser Sebenarnya
- **Cocok untuk regex**: validasi format ringkas, ekstraksi log terstruktur, tokenisasi sederhana, pencarian/penggantian teks terpola.
- **JANGAN pakai regex** untuk mem-parse HTML bersarang, JSON, XML, atau CSV kompleks dengan tanda kutip—gunakan parser sejati (`DOMParser`/Cheerio, `JSON.parse`, `csv` module).

## 2. Keamanan Anti-ReDoS & Akurasi Pola
- **Hindari nested quantifiers berbahaya** seperti `(a+)+`, `([a-zA-Z]+)*`, atau `(.*a){x}` yang bisa membekukan CPU secara eksponensial pada input tidak cocok.
- Gunakan kelas karakter spesifik dan negasi (`[^"\n]+`, `\d{4}-\d{2}-\d{2}`) alih-alih `.*` yang terlalu rakus.
- Selalu tambahkan anchor (`^...$` atau batas kata) untuk validasi penuh, dan gunakan flag Unicode (`u` di JS) serta `\p{L}`/`\p{N}` untuk teks multibahasa/aksen.
- Gunakan *named capture groups* `(?<year>\d{4})-(?<month>\d{2})` agar kode ekstraksi terbaca jelas dan tidak rapuh oleh perubahan urutan kurung.
- Waspadai flag `g` di JavaScript: objek `RegExp` dengan `g` menyimpan state `lastIndex`—reset atau gunakan `matchAll()`.

## 3. Normalisasi & Pengujian Wajib
- Normalisasi input sebelum pencocokan bila perlu: `str.normalize('NFC')`, samakan newline (`\r\n` → `\n`), dan trim whitespace.
- Uji setiap regex minimal terhadap: **3 kasus cocok**, **3 kasus tidak cocok**, **string kosong**, dan **input panjang tak cocok** (cek tidak ada lag/backtracking).
