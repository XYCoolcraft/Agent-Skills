---
name: pixel-art-sprite-animation
title: Pixel Art Craft & Game Sprite Animation
category: design
weight: 3
summary: Seni pixel art dan animasi sprite game produksi: kanvas & resolusi konsisten, anti-jaggies/banding, hue shifting palet, dan siklus animasi karakter (Aseprite).
triggers: pixel art, sprite animation, aseprite, spritesheet, game pixel, animasi karakter 2d
---

# Pixel Art Craft & Game Sprite Animation

Pixel art yang kuat bukan soal menggambar di kanvas kecil secara acak—setiap satu piksel adalah keputusan informasi. Kesalahan pemula seperti *mixels* (mencampur ukuran piksel berbeda), *pillow shading*, dan palet terlalu banyak langsung membuat game terlihat amatir.

## 1. Resolusi Kanvas, Skala & Aturan Garis
- **Kunci Pixel Density (No Mixels)**: tentukan satu ukuran tile dasar—**16×16** (retro cepat, NES/GBC), **32×32** (standar indie modern, ekspresif), atau **48×48 / 64×64** (detail tinggi, biaya animasi jauh lebih mahal). Semua karakter, UI, dan partikel wajib berbagi ukuran piksel 1:1.
- **Base Resolution Layar**: gunakan faktor pembagi bulat dari 1080p agar *integer scaling* tajam tanpa distorsi—misalnya **320×180** (×6), **480×270** (×4), atau **640×360** (×3).
- **Garis Bersih (Anti-Jaggies & Anti-Doubles)**:
  - Hapus piksel ganda di sudut kurva (*doubles*) agar garis 1px tetap ramping.
  - Susun segmen garis lengkung secara progresif (mis. `4 → 2 → 1 → 1 → 2 → 4`), bukan loncat acak (`3 → 1 → 4 → 1`) yang menimbulkan *jaggies*.
  - Hindari **Banding** (lapisan shading sejajar mengikuti kontur garis yang membuat permukaan terlihat buram) dan **Pillow Shading** (cahaya dari tengah ke tepi tanpa arah sumber cahaya jelas).

## 2. Teori Warna & Hue Shifting
- **Palet Terbatas & Terkurasi**: mulai dengan 16–32 warna terpadu (seperti Lospec Endesga-32 atau PICO-8) daripada memilih warna baru tiap objek.
- **Hue Shifting (Kunci Warna Hidup)**: jangan membuat bayangan hanya dengan menggeser *Value* ke hitam (hasilnya kusam/kotor).
  - Saat menuju **Bayangan (Shadow)**: turunkan Value, naikkan sedikit Saturasi, dan geser Hue ke arah dingin (**biru/ungu**).
  - Saat menuju **Highlight**: naikkan Value, turunkan sedikit Saturasi, dan geser Hue ke arah hangat (**kuning/oranye**).
- **Kontras Nilai & Siluet**: karakter harus terbaca jelas di atas latar belakang! Buat latar (*background*) ber-kontras lebih rendah dan warna lebih desaturasi dibanding karakter dan objek interaktif (*foreground*).

## 3. Animasi Sprite Game & Ekspor Spritesheet
- **Siklus Wajib Karakter**:
  - *Idle* (4–6 frame, 6–8 fps): bernapas halus, hindari seluruh tubuh bergeser kaku.
  - *Run / Walk* (6–8 frame, 10–14 fps): kunci *Contact → Down → Passing → Up*; tambahkan *sub-pixel animation* (menggeser warna/bayangan 1 piksel) untuk kehalusan tanpa menambah resolusi.
  - *Attack / Action* (3 fase tegas): **Anticipation** (1–2 frame tahan) → **Active / Smear Frame** (1–2 frame cepat dengan *motion smear* menyapu) → **Recovery** (2–3 frame).
- **Pipeline Ekspor (Aseprite → Engine)**: pisahkan layer jika butuh *equipment swap*, ekspor PNG spritesheet ber-padding 1–2 px (*extrude* untuk tileset agar tidak ada garis *seam* saat kamera bergerak), plus file metadata JSON (durasi per frame + tag animasi).

## 4. Standar Output
- Sajikan **Art Direction & Pixel Spec** (resolusi base, ukuran tile/sprite, aturan outline *sel-out/black/lineless*), **Palet Warna Hex dengan Ramp Hue-Shifting**, **Breakdown Frame-by-Frame Animasi**, serta checklist ekspor ke Godot/Unity/Web Canvas.
