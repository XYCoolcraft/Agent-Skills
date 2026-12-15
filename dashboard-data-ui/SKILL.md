---
name: dashboard-data-ui
title: Dashboard & aplikasi data (tabel, grafik, filter)
category: design
weight: 3
summary: Hierarki KPI, tabel responsif, filter, state kosong/galat, grafik jujur, pola admin panel.
triggers: dashboard, admin panel, panel admin, backoffice, back office, analytics, analitik, kpi, laporan visual, tabel data, data table, crm, inventori, pos kasir, aplikasi kasir, monitoring, panel kontrol, control panel
always_with: web
---
# Desain Dashboard, Admin Panel & Aplikasi Data

Bangun antarmuka operasional yang memudahkan pengguna mengambil keputusan dalam 5 detik pertama: hierarki informasi tajam, kepadatan seimbang, angka presisi, dan alur CRUD/filter yang cepat.

## 1. Struktur Tata Letak & Hierarki Visual
1. **Baris Atas (Konteks & Aksi Global)**: judul halaman, pemilih rentang tanggal/filter global, pencarian cepat (`Ctrl+K`), dan 1 tombol aksi primer (*"+ Tambah Produk"*).
2. **Baris KPI (3–5 Kartu Maksimal)**: setiap kartu memuat **label ringkas**, **angka utama** (`font-variant-numeric: tabular-nums`), dan **pembanding bermakna** (mis. `+12,4% vs bulan lalu` dengan ikon arah + warna semantik). Jangan menjejalkan 12 kartu KPI seragam.
3. **Zona Analisis (1–2 Grafik Utama)**: grafik tren/perbandingan yang jujur dengan tooltip interaktif, sumbu jelas, dan legenda yang tidak menutupi data.
4. **Zona Operasional (Tabel Data Interaktif)**: tempat pengguna menyaring, mengurutkan, melihat detail, dan melakukan aksi.

## 2. Standar Tabel Data Produksi
- **Alignment tegas**: teks rata kiri, angka/mata uang/persentase rata kanan (`tabular-nums`), badge status konsisten (pil warna lembut + titik/ikon), aksi di kolom paling kanan.
- **Interaksi lengkap**: pencarian real-time (debounced 200ms), filter chip/dropdown yang bisa di-reset 1 klik, sorting kolom dengan indikator arah, paginasi atau virtual scroll, dan *bulk action bar* saat baris dicentang.
- **Sticky header** saat scroll panjang dan tampilan responsif di mobile (wrapper `overflow-x: auto` dengan indikator scroll atau mode kartu ringkas di `< 640px`).

## 3. Empat State Wajib di Setiap Widget
Jangan pernah hanya mendesain state "data penuh":
- **Loading**: skeleton berbentuk tabel/kartu (bukan satu spinner di tengah layar kosong).
- **Empty (Kosong)**: ilustrasi/ikon tenang + alasan + tombol aksi primer (*"Belum ada transaksi — Catat transaksi pertama"*).
- **No Results (Filter kosong)**: pesan bahwa filter tidak menemukan data + tombol *"Reset semua filter"*.
- **Error**: pesan spesifik tanpa jargon teknis mentah + tombol *"Coba lagi"*.

## 4. Keamanan UX & Verifikasi
- Aksi destruktif (hapus data, batalkan pesanan) wajib memiliki dialog konfirmasi jelas (sebutkan nama item yang akan dihapus) atau mekanisme *Undo* 5 detik.
- Pastikan seluruh angka konsisten antar kartu KPI, grafik, dan total baris tabel; format mata uang sesuai lokal (mis. `Rp 1.250.000`).
