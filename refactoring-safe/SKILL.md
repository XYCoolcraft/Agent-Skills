---
name: refactoring-safe
title: Refactoring aman tanpa merusak perilaku
category: code
weight: 2
summary: Langkah kecil, jaring pengaman tes, pola ekstrak, hapus duplikasi, migrasi bertahap.
triggers: refactor, refactoring, rapikan kode, bersihkan kode, clean code, kode berantakan, spaghetti code, pecah file, modularisasi, ubah struktur kode, migrasi ke typescript, upgrade versi
---
# Protokol Refactoring Aman (Zero-Regression)

Ubah struktur internal kode agar lebih bersih, modular, dan mudah dipelihara **tanpa mengubah perilaku eksternal yang sudah bekerja**.

## 1. Jaring Pengaman Sebelum Menyentuh Kode
1. **Jangan mencampur refactoring dengan penambahan fitur baru** dalam satu langkah besar—pisahkan agar mudah melacak sumber bug bila ada yang rusak.
2. **Pastikan ada tes pengaman (*characterization tests*)**: jalankan seluruh tes yang ada; jika area yang akan di-refactor belum punya tes, tulis dulu tes perilaku saat ini sebelum mengubah struktur.
3. Identifikasi semua pemanggil (*callers*) dengan `grep`/`rg` agar perubahan signature atau ekspor modul tidak memutus file lain.

## 2. Teknik Refactoring Bernilai Tinggi
- **Extract Function / Module**: pecah fungsi raksasa (> 50–80 baris) berdasarkan satu tanggung jawab logis dengan nama yang menjelaskan niat (*intention-revealing name*).
- **Replace Nested Conditionals with Guard Clauses**: balik kondisi gagal di awal (*early return*) untuk menghilangkan piramida `if/else` 4–5 tingkat.
- **Parameter Object**: ubah fungsi dengan > 4 parameter posisional menjadi objek opsi `{ url, timeout, retries }`.
- **Rule of Three**: jangan buru-buru membuat abstraksi rumit untuk 2 baris yang mirip; ekstrak ketika pola yang sama benar-benar berulang ≥ 3 kali dengan alasan perubahan yang sama.
- **Strangler Fig Pattern** (untuk migrasi besar): bangun modul baru di samping modul lama, alihkan pemanggil satu per satu, baru hapus kode lama setelah seluruh tes lulus.

## 3. Verifikasi Tiap Langkah Kecil
- Lakukan perubahan dalam langkah-langkah kecil dan jalankan `node --check` / typecheck / unit test setelah setiap perubahan penting.
- Audit diff akhir: pastikan tidak ada variabel/impor mati (*dead code*), tidak ada perubahan tak sengaja pada API publik, dan seluruh tes lama maupun baru lulus 100%.
