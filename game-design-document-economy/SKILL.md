---
name: game-design-document-economy
title: Game Design Document (GDD), Core Loops & Economy Balancing
category: design
weight: 3
summary: Menyusun Game Design Document (GDD) yang dapat dieksekusi tim: core/meta loop, 3C controls, keseimbangan ekonomi (sources vs sinks), dan metrik retensi.
triggers: game design document, gdd game, desain game, balancing ekonomi game, core loop game, mekanik game
---

# Game Design Document (GDD), Core Loops & Economy Balancing

GDD setebal 150 halaman yang penuh lore tapi tidak menjelaskan bagaimana pemain menang di 30 detik pertama tidak akan dibaca programmer maupun artist. GDD produksi modern adalah **dokumen hidup yang ringkas, terukur secara matematis, dan langsung menjawab pertanyaan implementasi**.

## 1. Struktur GDD Produksi (Executable GDD)
1. **High Concept & Design Pillars (3–4 Pilar)**: satu kalimat *elevator pitch* + 3 pilar tak tergoyahkan (mis. *"Pertarungan taktis cepat"*, *"Setiap sumber daya punya trade-off"*, *"Eksplorasi tanpa panah penunjuk"*). Semua fitur baru diuji terhadap pilar ini—jika bertentangan, potong!
2. **Core Loop (30 Detik) & Meta Loop (Sesi & Mingguan)**:
   - *Micro/Core Loop*: `Aksi (Lawan/Kumpul) → Reward (Loot/XP) → Upgrade/Keputusan → Tantangan Lebih Tinggi`.
   - *Meta Loop*: progresi jangka panjang, *unlock* sistem baru, koleksi, atau tujuan akhir musim.
3. **The 3Cs (Character, Camera, Controls)**:
   - Spesifikasi responsivitas (*input buffering*, *coyote time* 80–120 ms pada platformer, kecepatan gerak unit/detik, sudut kamera, dan skema tombol).
4. **Systems & Edge-Case Specs**: aturan tiap sistem (combat, crafting, AI state machine, UI HUD) lengkap dengan *failure states* dan kondisi batas.

## 2. Ekonomi Game & Matematika Balancing (Sources vs Sinks)
Ekonomi game rusak bila mata uang membanjir tanpa saluran pembuangan (*hyperinflation*) atau terlalu pelit hingga pemain berhenti (*paywall/grind wall*):
- **Petakan Faucets (Sources) vs Drains (Sinks)**:
  - *Faucets*: hadiah quest, drop monster, login harian, penjualan item.
  - *Sinks*: biaya upgrade eksponensial, *repair/durability*, *consumables*, pajak lelang, kosmetik *end-game*, *reroll* stat.
- **Kurva Progresi & Rumus**:
  - Hindari angka tebakan manual; gunakan rumus eksplisit seperti `XP_needed(L) = Base * (L ^ 1.8)` atau `Cost(L) = C0 * (1.15 ^ L)` dan simulasikan **Time-to-Kill (TTK)** serta **Time-to-Upgrade** di spreadsheet dari Level 1 hingga Level 50.
- **Pencegahan Eksploitasi**: periksa *arbitrage loop* (beli bahan murah → craft → jual ke NPC lebih mahal), *degenerate strategy* (satu senjata/build dominan yang membuat 90% mekanik lain tak terpakai), dan *power creep*.

## 3. Onboarding (FTUE) & Kurva Kesulitan
- **First-Time User Experience (5 Menit Pertama)**: ajarkan mekanik lewat **bermain langsung di lingkungan aman** (*show, don't wall-of-text tutorial*), beri kemenangan memuaskan pertama dalam < 2 menit.
- **Scope & Vertical Slice**: definisikan batas **MVP / Vertical Slice** (1 level representatif dengan seluruh sistem inti menyala) dan daftar eksplisit *Out-of-Scope / Cut List* agar proyek tidak terjebak *feature creep*.

## 4. Standar Output
- Sajikan **GDD Terstruktur Siap Produksi**, **Diagram Core & Meta Loop**, **Tabel Parameter Balancing & Rumus Ekonomi** (Sources, Sinks, TTK, kurva biaya), dan **Vertical Slice Milestone Plan**.
