---
name: print-editorial-layout-prepress-cmyk
title: Poster & Print Editorial Layout, Grids & Prepress (CMYK/Bleed)
category: design
weight: 3
summary: Desain tata letak cetak editorial, majalah, buku, dan poster: sistem grid Swiss/baseline, tipografi cetak, profil CMYK/TAC, dan preflight PDF/X-4 bebas cacat.
triggers: layout cetak, prepress cmyk, desain poster cetak, editorial layout, indesign layout, bleed cetak
---

# Poster & Print Editorial Layout, Grids & Prepress (CMYK/Bleed)

Desain yang tampak cemerlang di layar RGB sering keluar kusam, pecah, atau terpotong miring saat dicetak offset/digital. Editorial & poster cetak menuntut disiplin **sistem grid matematis, keterbacaan tipografi fisik, dan manajemen warna CMYK** sejak dokumen pertama kali dibuat.

## 1. Sistem Grid & Proporsi Halaman
- **Pilih Grid Sesuai Konten**:
  - *Manuscript Grid*: buku teks/novel panjang.
  - *Column Grid (3, 4, 6, atau 12 kolom)*: majalah, laporan tahunan, katalog (12 kolom fleksibel dipecah jadi 2, 3, atau 4 blok).
  - *Modular Grid*: poster jadwal, tabel data, pameran.
- **Baseline Grid**: kunci seluruh teks tubuh pada *baseline grid* (mis. body 10 pt / leading 14 pt → baseline 14 pt) agar baris teks antar-kolom dan antar-halaman kiri-kanan (*spread*) selalu sejajar presisi.
- **Margin & Gutter (Jilid Buku)**: untuk dokumen dijilid (*perfect binding / lem panas*), buat **Inside Margin (Gutter) 5–10 mm lebih lebar** daripada *Outside Margin* agar teks tidak terhisap masuk ke lipatan punggung buku.

## 2. Tipografi Cetak & Hierarki Poster
- **Ukuran Baca Fisik**: body text cetak standar **9–11 pt** dengan *leading* 120%–145% dan panjang baris optimal **45–75 karakter** (*measure*). Jangan pernah mencetak teks tubuh di bawah 6,5 pt.
- **Teks Hitam Murni (100% K)**: semua teks hitam kecil (< 18 pt) wajib memakai `C:0 M:0 Y:0 K:100` dengan **Overprint**. Menggunakan *Rich Black* untuk teks kecil menyebabkan bayangan warna meleset (*misregistration*) saat cetak offset!
- **Rich Black untuk Blok Gelap Besar**: gunakan `C:40 M:30 Y:30 K:100` (atau standar percetakan setempat) untuk latar poster hitam pekat agar tidak tampak abu-abu pudar, tetap menjaga **Total Ink Coverage (TAC) <= 300%** (coated) atau **<= 240%** (uncoated/koran).
- **Uji Jarak Poster (3-Tier Hierarchy)**: judul & visual utama terbaca dari **5–10 meter**, subjudul/tanggal dari **2–3 meter**, detail lokasi/QR dari **< 1 meter**.

## 3. Preflight Prepress & Ekspor PDF/X
Sebelum mengirim ke percetakan, jalankan audit 7 titik:
1. **Color Mode & Profile**: konversi semua aset ke **CMYK** dengan profil sesuai kertas (mis. *FOGRA39 / Coated FOGRA51* untuk Art Paper; *PSO Uncoated* untuk HVS/Bookpaper). Pantau warna neon RGB (biru elektrik, hijau stabilo, oranye cerah) yang akan turun saturasi di CMYK—gunakan Spot Pantone bila wajib akurat.
2. **Resolusi Raster**: semua foto minimal **300 PPI pada skala 100%** untuk cetak dekat (buku/brosur), atau 100–150 PPI pada ukuran fisik untuk baliho/spanduk besar.
3. **Bleed & Crop Marks**: bleed standar **3 mm** (5 mm untuk format besar), jangan sertakan *registration marks* berlebihan kecuali diminta percetakan.
4. **Font & Transparansi**: embed seluruh font (atau outline untuk poster pendek) dan ekspor standar **PDF/X-4:2008** (atau **PDF/X-1a** jika mesin RIP percetakan lawas tidak mendukung transparansi live).
5. **Pagination Kelipatan 4**: untuk jilid jahit kawat (*saddle stitch*), total halaman wajib kelipatan 4; hitung *creep* jika halaman > 48.

## 4. Standar Output
- Sajikan **Grid & Typography Spec Sheet**, **Wireframe Layout per Spread/Poster**, **Color & Ink Breakdown (CMYK/Spot)**, dan **Prepress Preflight Checklist** siap kirim ke percetakan.
