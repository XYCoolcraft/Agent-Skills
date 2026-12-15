---
name: testing-strategy
title: Strategi pengujian otomatis
category: code
weight: 2
summary: Piramida tes, unit/integrasi/e2e, mock seperlunya, kasus tepi, tes yang stabil.
triggers: unit test, unit testing, tes otomatis, testing, test case, jest, vitest, pytest, node:test, playwright test, tdd, coverage, mock, e2e test, uji coba kode
---
# Strategi Pengujian Otomatis yang Cepat, Stabil & Bermakna

Bangun suite pengujian (Node `node:test`, Vitest/Jest, Pytest, Playwright) yang menangkap bug nyata dengan cepat, tidak rapuh (*non-flaky*), dan memberi rasa aman saat refactoring.

## 1. Piramida Tes & Fokus Nilai Tertinggi
- **Unit Test (banyak, < 5ms/tes)**: uji fungsi murni, parser, validator, kalkulasi bisnis, dan mesin state.
- **Integration Test (menengah)**: uji interaksi nyata antar modul (route API + DB SQLite in-memory/temp, middleware auth, migrasi skema).
- **End-to-End / E2E Test (terfokus pada alur kritis)**: login, transaksi inti, alur utama pengguna di browser nyata (Playwright).

## 2. Menulis Tes yang Tajam (Bukan Sekadar Kejar Coverage)
- Ikuti struktur **Arrange – Act – Assert (AAA)** dengan nama tes yang menjelaskan perilaku + kondisi (*"menolak pembayaran duplikat dengan Idempotency-Key yang sama"*).
- **Uji perilaku, bukan detail implementasi internal**: tes tidak boleh rusak hanya karena nama variabel privat diubah.
- **Wajib cakup kasus tepi**: input kosong/`null`, batas min/max, duplikat, izin ditolak (`401`/`403`), timeout/kegagalan dependensi eksternal, dan data Unicode/karakter khusus.
- **Mock seperlunya di batas sistem**: stub hanya jaringan eksternal, jam sistem, atau layanan berbayar—jangan mem-mock modul yang justru sedang diuji.

## 3. Anti-Flaky & Isolasi Total
- Setiap tes harus independen dan aman dijalankan dalam urutan acak: buat direktori sementara (`fs.mkdtempSync` / `tmp_path`) dan bersihkan di `after`/`finally`.
- Jangan gunakan `sleep(1000)` untuk menunggu operasi async; tunggu kondisi/event/selector nyata.
- Selalu jalankan suite tes penuh setelah menulis tes dan pastikan tes gagal bila logika sengaja dirusak (*sanity check*).
