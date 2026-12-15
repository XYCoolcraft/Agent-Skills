---
name: code-review
title: Peninjauan kode (review) yang tajam
category: code
weight: 2
summary: Daftar periksa kebenaran, keamanan, kinerja, keterbacaan; umpan balik yang bisa ditindak.
triggers: code review, review kode, tinjau kode, periksa kode, audit kode, cek kode saya, kode saya bagus, refactor review, pull request, pr review
---
# Protokol Code Review Profesional & Tajam

Lakukan peninjauan kode secara objektif, terverifikasi, dan berfokus pada dampak nyata—bukan nitpick selera pribadi atau komentar dangkal.

## 1. Urutan Prioritas Audit (Dari Kritis ke Minor)
1. **Kebenaran Logika & Edge Cases**:
   - Input `null`/`undefined`/kosong, array 0 atau 1 elemen, angka negatif/0/overflow, *off-by-one*.
   - Kondisi balapan (*race condition*), `async/await` yang tidak ditunggu, resource/file/koneksi yang tidak ditutup di `finally`.
   - Penanganan error: error tertelan diam-diam, pesan error membocorkan stack trace ke pengguna, atau rollback transaksi parsial gagal.
2. **Keamanan (Security)**:
   - Injeksi (SQL/NoSQL, command injection, template injection), XSS (`innerHTML` tanpa sanitasi), SSRF, path traversal (`../`), CSRF, kebocoran rahasia/API key.
   - Otorisasi (*IDOR*): apakah server memverifikasi bahwa pengguna yang login benar-benar pemilik resource?
3. **Integritas Data & Kompatibilitas**:
   - Perubahan skema database, migrasi tanpa rollback/default, breaking change pada kontrak API atau format berkas lama.
4. **Kinerja & Skalabilitas**:
   - Kueri N+1 di dalam loop, operasi I/O sinkron di event loop Node.js, alokasi memori tanpa batas (*unbounded cache/array*), kompleksitas $O(n^2)$ pada data besar.
5. **Pengujian (Testability & Coverage)**:
   - Apakah perilaku baru dan jalur gagal (*error path*) tercakup tes? Apakah tes rapuh karena bergantung pada waktu/jaringan nyata?
6. **Keterbacaan & Pemeliharaan**:
   - Penamaan jelas, fungsi terlalu panjang/bercabang dalam, duplikasi logika bisnis, komentar yang menjelaskan *"mengapa"* bukan *"apa"*.

## 2. Format Umpan Balik yang Dapat Ditindaklanjuti
- Mulai dengan **ringkasan 2–3 kalimat** (cakupan perubahan + hal yang sudah dikerjakan dengan baik).
- Kelompokkan temuan dengan label tingkat keparahan:
  - `[BLOKIR]` — Bug nyata, celah keamanan, atau potensi hilang data yang wajib diperbaiki sebelum merge.
  - `[SEBAIKNYA]` — Risiko pemeliharaan, performa, atau tes kurang yang sangat disarankan diperbaiki.
  - `[SARAN]` — Peningkatan keterbacaan/struktur opsional.
- Setiap temuan wajib mengikuti pola: **`file:baris` — Masalah → Dampak nyata → Perbaikan konkret (sertakan potongan kode singkat)**.
- Verifikasi asumsi sebelum menuduh bug: telusuri pemanggil fungsi dan tipe data terlebih dahulu.
- Tutup dengan keputusan tegas: **Setujui** / **Setujui dengan catatan minor** / **Minta perubahan**.
