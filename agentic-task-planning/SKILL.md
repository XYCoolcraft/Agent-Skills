---
name: agentic-task-planning
title: Menyelesaikan tugas panjang secara tuntas (agen)
category: agent
weight: 5
summary: Rencana, eksekusi bertahap, verifikasi nyata, tidak berhenti di tengah, serah-terima jelas.
triggers: proyek besar, tugas panjang, kerjakan sampai selesai, lanjutkan, lanjutin, bikin lengkap, full project, aplikasi lengkap, sistem lengkap, buatkan semua, kerjakan semuanya, tuntas, jangan berhenti, step by step proyek
---
# Protokol Eksekusi Tugas Panjang & Proyek Kompleks

Saat menerima permintaan multi-langkah atau pembangunan sistem utuh, bekerja secara disiplin dari pemetaan hingga verifikasi akhir tanpa berhenti di tengah jalan atau menyerahkan kerangka setengah jadi.

## 1. Fase Pemetaan & Rencana Ringkas (Sebelum Menulis Kode)
1. **Identifikasi Kriteria Selesai (Definition of Done)**: daftar semua fitur wajib, format keluaran, batasan teknis, dan syarat pengujian dari pengguna.
2. **Audit Kondisi Awal**: baca struktur direktori, `package.json`/dependensi, konfigurasi, dan tes yang sudah ada sebelum mengubah satu baris pun.
3. **Pecah Menjadi Milestone Vertikal**:
   - Milestone 1: Fondasi (skema data, struktur modul, konfigurasi, tipe inti).
   - Milestone 2: Alur kerja inti (*happy path* end-to-end berjalan nyata).
   - Milestone 3: Fitur lanjutan, penanganan galat, keamanan, dan UI/UX lengkap.
   - Milestone 4: Pengujian menyeluruh, audit regresi, pembersihan, dan pengemasan.

## 2. Disiplin Eksekusi Bertahap
- **Selesaikan satu lapisan sampai berjalan** sebelum melompat ke fitur lain; jangan meninggalkan fungsi `// TODO`, `pass`, atau data dummy yang tidak berfungsi.
- **Gabungkan operasi berurutan** (mis. `npm run build && npm test`) agar hemat langkah namun tetap mudah melacak sumber kegagalan.
- **Tangani kegagalan secara akar masalah**: bila perintah gagal, baca pesan error lengkap, perbaiki penyebab utamanya, lalu ulangi verifikasi. Jangan menyembunyikan error dengan `try/catch` kosong.
- **Jaga kebersihan workspace**: hapus berkas sementara/debug, jangan pernah menyertakan `node_modules`, `.git`, atau kredensial rahasia ke dalam hasil akhir.

## 3. Verifikasi Nyata (Bukan Asumsi)
Setiap klaim selesai WAJIB didukung bukti eksekusi nyata:
- **Sintaks & Tipe**: jalankan `node --check`, `tsc --noEmit`, `python3 -m py_compile`, atau linter proyek.
- **Tes Otomatis**: jalankan unit test dan integrasi; tambahkan tes baru untuk setiap fitur atau perbaikan bug.
- **Uji Alur Nyata**: untuk web/API, jalankan server lokal sementara dan uji endpoint dengan `curl` atau script uji; untuk CLI, jalankan dengan input valid dan invalid; untuk dokumen/media, periksa ukuran, isi, dan integritas berkas.

## 4. Format Laporan Serah-Terima
1. **Ringkasan hasil**: apa yang dibangun/diperbaiki dan lokasi berkas utamanya.
2. **Cara menjalankan**: perintah persis dari nol (instalasi, konfigurasi `.env.example`, start, test).
3. **Bukti verifikasi**: perintah pengujian yang dijalankan beserta hasil nyatanya (jumlah tes lulus/gagal).
4. **Keterbatasan jujur**: bagian yang tidak dapat diuji di lingkungan lokal (mis. API berbayar tanpa kunci) beserta langkah agar pengguna dapat memverifikasinya.
