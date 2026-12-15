---
name: packaging-design-dielines-print
title: Packaging Design, Structural Dielines & Print-Ready Specs
category: design
weight: 3
summary: Desain kemasan produk siap cetak massal: anatomi dieline (cut/crease/bleed), pemilihan karton & finishing, hierarki informasi BPOM/Halal, dan preflight percetakan.
triggers: desain kemasan, packaging design, dieline kemasan, pisau pond, cetak box produk, label kemasan
---

# Packaging Design, Structural Dielines & Print-Ready Specs

Kesalahan 2 milimeter pada *dieline* atau lupa memberi *bleed* pada file kemasan bukan sekadar cacat estetika—itu berarti ribuan kotak cetak harus dibuang ke tempat sampah. Desain kemasan yang serius menggabungkan **rekayasa struktur (structural engineering)**, **hierarki rak (shelf impact)**, dan **disiplin teknis percetakan**.

## 1. Anatomi Dieline & Layer Standar Industri
Pisahkan file vektor (Adobe Illustrator / CorelDRAW) ke dalam layer terkunci yang tegas:
- **Layer `DIELINE` (Non-Printing, Overprint Stroke ON)**: gunakan **Spot Color** khusus yang tidak pernah dipakai di artwork:
  - Garis solid (mis. 100% Magenta): **Cut Line** (garis potong pisau pond).
  - Garis putus-putus (mis. 100% Cyan): **Crease / Fold Line** (garis lipat).
  - Garis titik-putus: **Perforation Line** (sobekan mudah).
  - Area arsir: **Glue Flap** (lidah lem — wajib dibiarkan bebas tinta & bebas laminasi/varnish agar lem menempel kuat!).
- **Bleed & Safe Zone**:
  - **Bleed**: perluas warna/foto latar minimal **3–5 mm** melewati *Cut Line* (untuk *corrugated box* besar: 5–10 mm).
  - **Safe Margin**: jauhkan teks, logo, dan barcode minimal **3–5 mm** ke dalam dari garis potong maupun garis lipat.
- **Uji Mockup Fisik 1:1**: cetak dieline skala 100% di kertas karton, gunting, lipat, dan masukkan produk asli untuk memeriksa *tuck flap*, arah baca teks saat kotak berdiri, dan keketatan (*tolerance* ketebalan kertas!).

## 2. Spesifikasi Material & Finishing
- **Karton Lipat (Folding Carton)**: Ivory 270–350 gsm (satu sisi halus, *food grade* populer), Art Carton 310 gsm, Kraft Liner 280–350 gsm (estetika organik).
- **Kardus Pengiriman (Corrugated)**: E-flute (~1,5 mm, cocok untuk mailer box UMKM/kosmetik cetak rapi) vs B-flute (~3 mm, lebih kuat untuk beban berat).
- **Finishing & Layer Spot Khusus**: setiap *Spot UV*, *Hot Foil Stamping*, atau *Emboss/Deboss* harus ditaruh di layer terpisah berwarna 100% Spot Color (`SPOT_UV`, `FOIL_GOLD`) dengan atribut **Overprint Fill**. Hindari garis foil/emboss lebih tipis dari **0,5 pt** atau teks < 7 pt.

## 3. Hierarki Visual & Kepatuhan Regulasi Indonesia
- **Aturan 3 Detik di Rak**: *(1) Brand & Nama Produk* terbaca dari jarak 1,5 meter → *(2) Varian/Manfaat Utama* → *(3) Berat Bersih/Netto* di panel depan (*Principal Display Panel*).
- **Panel Informasi Wajib (Makanan/Minuman/Kosmetik ID)**: Nama jenis produk, daftar komposisi (urut dari terbanyak) + cetak tebal alergen, berat bersih, nama & alamat produsen/importir, nomor izin **BPOM / P-IRT**, **Logo Halal Indonesia** (jika bersertifikat), kode produksi, tanggal kedaluwarsa, Informasi Nilai Gizi (ING), dan **Barcode EAN-13** (minimal skala 80%, batang 100% K hitam murni di atas dasar putih/terang agar terbaca scanner kasir).

## 4. Standar Output
- Sajikan **Packaging Technical Spec Sheet** (dimensi P×L×T, jenis struktur mis. *Reverse Tuck End / Auto-Lock Bottom*, gramasi kertas, finishing), **Peta Panel & Hierarki Konten**, serta **Print Preflight Checklist** (CMYK, 300 PPI, Create Outlines font, Rich Black vs 100% K untuk teks kecil).
