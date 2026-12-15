---
name: culinary-recipe-dev-food-costing
title: Pengembangan Resep Kuliner, Standarisasi Gramasi & Food Costing HPP
category: general
weight: 3
summary: Merancang resep kuliner skala rumahan hingga kafe/UMKM F&B: standarisasi gramasi & Baker's Percentage, keseimbangan 5 rasa, hitung HPP/Yield Factor, dan penetapan harga jual.
triggers: resep kuliner, food costing, hitung hpp makanan, standarisasi resep, harga jual kuliner, baker percentage
---

# Pengembangan Resep Kuliner, Standarisasi Gramasi & Food Costing HPP

Banyak usaha kuliner ramai pembeli tetapi uang kasnya selalu habis karena **resep tidak distandarisasi** (takaran "secukupnya" berubah tiap koki berbeda) dan **HPP dihitung keliru**—lupa menghitung penyusutan bahan (*yield loss*), kemasan, minyak/gas, dan potongan komisi aplikasi pesan-antar.

## 1. Ilmu Pengembangan & Standarisasi Resep (R&D Dapur)
- **Wajib Gramasi (Berat), Bukan Volume**: "1 cup tepung" bisa bervariasi 110–150 gram tergantung cara menyendok! Standarkan seluruh bahan padat dan cair dalam **gram (g)** (termasuk bumbu halus dan minyak) agar konsisten saat *scaling* dari 1 porsi ke 50 porsi.
- **Baker's Percentage (Untuk Roti & Pastry)**: nyatakan semua bahan sebagai persentase dari total berat tepung (`Tepung = 100%`, mis. Air 65% hidrasi, Garam 2%, Ragi 1,2%, Gula 8%, Mentega 10%) sehingga skala produksi ke berat adonan berapa pun tinggal dikalikan instan.
- **Keseimbangan 5 Pilar Rasa & Tekstur**: saat sebuah masakan terasa "ada yang kurang" padahal sudah asin, biasanya yang hilang adalah **Asam** (jeruk nipis, cuka, tomat — mencerahkan rasa berlemak!), **Umami** (kaldu, kecap ikan, jamur, ebi), **Manis halus** (menyeimbangkan pedas/asam), atau **Kontras Tekstur** (elemen renyah di atas hidangan lembut).
- **SOP Kartu Resep Standar**: wajib memuat *Berat Kotor (AP)*, *Berat Bersih (EP)*, suhu & durasi masak eksak, ukuran sendok porsi (*portion scoop*), suhu simpan, dan *shelf life* maksimal.

## 2. Matematika Food Costing & HPP Anti-Bocor
Jangan pernah menghitung biaya bahan berdasarkan harga beli mentah tanpa memperhitungkan **Yield Factor (Rendemen)**:
- **Rumus Yield & Edible Portion Cost**:
  $$	ext{Yield \%} = rac{	ext{Berat Bersih Siap Pakai (EP)}}{	ext{Berat Beli Kotor (AP)}} 	imes 100\%$$
  $$	ext{Harga Efektif per Gram (EP)} = rac{	ext{Harga Beli (AP)}}{	ext{Berat Bersih (EP)}}$$
  *Contoh*: 1 kg ayam utuh (Rp38.000) setelah dibuang tulang & menyusut saat dimasak tersisa 580 g daging matang (Yield 58%) → biaya riilnya **Rp65,5/g**, BUKAN Rp38/g!
- **Komponen HPP Lengkap per Porsi**:
  1. Total biaya seluruh bahan utama (pakai harga EP) + **Spice/Oil/Seasoning Factor (3–5%)** untuk bumbu mikro & minyak goreng.
  2. **Biaya Kemasan Lengkap**: wadah, tutup, sendok, stiker, kantong, segel.
  3. **Target Food Cost % Sehat F&B**: umumnya **25–35%** dari harga jual menu (*dine-in/langsung*).
  $$	ext{Harga Jual Dasar} = rac{	ext{Total HPP (Bahan + Kemasan)}}{	ext{Target Food Cost \%}}$$
- **Penyesuaian Harga Ojol (GoFood/GrabFood/ShopeeFood)**: jika komisi + promo platform memotong $c\%$ (mis. 20–25%), **jangan** menaikkan harga hanya $+20\%$ (karena 20% dipotong dari harga baru!). Gunakan rumus eksak:
  $$	ext{Harga Platform} = rac{	ext{Harga Nett Diinginkan}}{1 - c}$$

## 3. Standar Output
- Sajikan **Standardized Recipe Card** (gramasi eksak, langkah CCP/suhu kritis, estimasi *yield* & porsi), **Tabel Kalkulasi HPP & Yield Factor Lengkap**, serta **Simulasi Harga Jual (Dine-in vs Delivery App)** beserta margin kotor per porsi.
