---
name: level-design-player-flow
title: Game Level Design, Sightlines & Player Flow Psychology
category: design
weight: 3
summary: Merancang level game yang intuitif dan memikat: blockout/greyboxing, sightlines & weenie, pacing Csikszentmihalyi Flow, Kishotenketsu, dan navigasi tanpa minimap.
triggers: level design, desain level game, greyboxing, player flow, sightlines game, map design game
---

# Game Level Design, Sightlines & Player Flow Psychology

Level design yang brilian memandu pemain melintasi ruang secara alami **tanpa harus bergantung pada panah kuning raksasa atau dinding teks tutorial**. Jika pemain tersesat bukan karena teka-teki yang disengaja, atau merasa bosan di koridor panjang yang monoton, arsitektur ruangnya belum selesai.

## 1. Proses Greyboxing & Metrik Ruang (Spatial Metrics)
Jangan pernah masuk ke dekorasi aset final (*art pass*) sebelum level terasa seru dalam bentuk balok abu-abu polos (*blockout/greybox*):
- **Kunci Metrik Karakter Lebih Dulu**: tetapkan tinggi karakter (mis. 1,8 m), lebar bahu, jarak lompat horizontal maksimum & aman, tinggi lompat, tinggi *mantle/vault*, serta tinggi *cover* (jongkok ~1,0 m, berdiri ~2,0 m).
- **Clearance Kamera**: koridor sempit yang realistis di dunia nyata (1,2 m) terasa menyesakkan pada game *third-person*—perlebar koridor menjadi 2,5–4 m dan tinggi langit-langit >= 3,5–4,5 m agar kamera tidak menabrak dinding.

## 2. Navigasi Non-Verbal & Affordance Visual
- **Weenies & Landmarks**: letakkan objek siluet mencolok di kejauhan (menara, kincir, cahaya gerbang) yang terlihat dari berbagai sudut agar pemain selalu punya kompas mental.
- **Leading Lines & Lighting Breadcrumbs**: arahkan mata secara bawah sadar lewat kabel di lantai, barisan lampu, bekas ban, atau kontras terang-gelap (manusia secara naluriah berjalan menuju area yang lebih terang di ruang gelap).
- **Framing & Reveal (Deny-and-Reward)**: perlihatkan tujuan dari balik pagar terkunci atau balkon tinggi dulu (*tease*), baru ajak pemain memutar untuk mencapainya—memicu kepuasan spasial (*spatial aha!*).
- **Visual Language Konsisten**: pisahkan secara tegas warna/tekstur permukaan yang bisa dipanjat, dihancurkan, atau dilewati dari latar dekoratif.

## 3. Pacing Emosi, Flow & Struktur Kishotenketsu
- **Teori Flow (Csikszentmihalyi)**: jaga tantangan berada di kanal sempit antara **Bosan** (terlalu mudah) dan **Cemas/Frustrasi** (terlalu sulit tanpa *feedback* adil).
- **Pola 4 Babak Mekanik (Kishotenketsu — Nintendo Design)**:
  1. *Introduction*: kenalkan 1 mekanik baru di lingkungan 100% aman.
  2. *Development*: hadirkan variasi mekanik dengan risiko sedang.
  3. *Twist*: gabungkan dengan mekanik lama atau ubah aturan ruang secara mengejutkan.
  4. *Conclusion*: ujian puncak klimaks yang memuaskan sebelum *cooldown*.
- **Intensity Curve (Tension & Release)**: selang-selingkan arena pertempuran/platforming intens dengan ruang jeda sunyi (*breather room* berisi eksplorasi, cerita lingkungan, atau *checkpoint*) agar emosi tidak kebas.
- **Looping & Shortcuts**: pada peta non-linear/Metroidvania, buka pintu pintas satu arah yang menghubungkan area baru kembali ke titik awal untuk mengurangi *backtracking* melelahkan.

## 4. Standar Output
- Sajikan **Level Design Document (LDD)** berisi: Konsep & Mekanik Utama, **Top-Down 2D Layout Map (ASCII/Mermaid/Skema Zonasi)**, **Intensity & Pacing Chart**, daftar *Sightlines & Landmarks*, penempatan *Checkpoint/Reward*, serta **Playtest Heatmap Checklist** (titik mati, titik bingung, dan waktu tempuh target).
