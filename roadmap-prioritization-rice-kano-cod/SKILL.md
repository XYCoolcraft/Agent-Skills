---
name: roadmap-prioritization-rice-kano-cod
title: Roadmap Prioritization: RICE, Kano Model & Cost of Delay (WSJF)
category: business
weight: 3
summary: Kerangka prioritas roadmap produk & proyek objektif: skoring RICE, Cost of Delay / WSJF, Kano Model, alokasi portfolio (Now-Next-Later), dan cara menolak permintaan pemangku kepentingan secara elegan.
triggers: roadmap prioritization, rice score, kano model, cost of delay, wsjf, prioritas fitur, product roadmap, now next later
---

# Roadmap Prioritization: RICE, Kano Model & Cost of Delay (WSJF)

Ketika semua permintaan dari CEO, Sales, CS, dan Engineering diberi label "Urgent P0", artinya tidak ada prioritas sama sekali. Gunakan playbook ini untuk mengevaluasi inisiatif secara transparan, menyeimbangkan pertumbuhan vs utang teknis (*tech debt*), dan menyusun roadmap yang dipercaya seluruh organisasi.

## 1. Memilih Kerangka Prioritas yang Tepat

| Kerangka | Rumus / Mekanisme | Paling Cocok Untuk | Kelemahan yang Perlu Diwaspadai |
| :--- | :--- | :--- | :--- |
| **RICE** | `(Reach × Impact × Confidence) / Effort` | Backlog fitur pertumbuhan/optimasi dengan data trafik jelas | Bisa bias terhadap fitur cepat-kecil (*quick wins*) dan mengabaikan taruhan strategis besar |
| **WSJF (Cost of Delay)** | `(User/Business Value + Time Criticality + Risk Reduction) / Job Size` | Proyek dengan tenggat pasar/regulasi ketat atau *enterprise B2B* | Membutuhkan kalibrasi skala Fibonacci (`1, 2, 3, 5, 8, 13`) bersama lintas tim |
| **Kano Model** | Klasifikasi fitur: *Must-Be (Basic)*, *Performance (Linear)*, *Delighter (Excitement)* | Desain produk baru atau diferensiasi terhadap pesaing | Fitur *Delighter* hari ini akan turun menjadi *Must-Be* dalam 2 tahun |
| **Impact vs Effort 2×2** | Matriks kuadran: *Quick Wins*, *Big Bets*, *Fill-ins*, *Money Pit* | Diskusi cepat di tim kecil atau lokakarya awal | Terlalu subjektif jika tidak didukung data kuantitatif |

## 2. Kalibrasi Skala RICE Agar Tidak Dimanipulasi
- **Reach**: Jumlah pengguna/transaksi nyata yang terdampak dalam **1 kuartal** (ambil dari analitik, jangan menebak).
- **Impact**: Skala tetap: `3` = Masif, `2` = Tinggi, `1` = Sedang, `0,5` = Rendah, `0,25` = Minimal.
- **Confidence**: `100%` (ada data eksperimen & wawancara), `80%` (ada data pendukung parsial), `50%` (firasat/asumsi murni — sinyal butuh *discovery* dulu!).
- **Effort**: Total *person-months* atau *person-weeks* (gabungan Product, Design, Backend, Frontend, QA).

## 3. Alokasi Kapasitas Portfolio (Mencegah Kelumpuhan Tech Debt)
Jangan alokasikan 100% kapasitas engineering hanya untuk fitur baru. Terapkan aturan pembagian kuota kapasitas per kuartal (contoh standar sehat):
- **50%–60% Core & Growth Bets**: Inisiatif penggerak North Star Metric & pendapatan.
- **20%–25% Customer Delight & Retention**: Perbaikan friksi utama dari tiket CS & umpan balik pengguna.
- **20%–25% Platform, Tech Debt & Security**: Keandalan infrastruktur, *refactoring*, dan keamanan (tidak bisa diganggu gugat agar kecepatan rilis tidak melambat 6 bulan kemudian).

## 4. Format Roadmap: Now – Next – Later (Outcome-Based)
Hindari mempublikasikan roadmap bertanggal rilis pasti 12 bulan ke depan ke eksternal (pasti meleset dan merusak kepercayaan). Gunakan **Now – Next – Later**:
- **NOW (Kuartal Berjalan)**: Ruang lingkup terkunci, *discovery* selesai, sedang dieksekusi dengan target dampak jelas.
- **NEXT (1–2 Kuartal Depan)**: Masalah/peluang sudah diprioritaskan, sedang dalam tahap *discovery* & validasi solusi.
- **LATER (3+ Kuartal)**: Arah strategis jangka panjang, fleksibel mengikuti pembelajaran pasar.

## 5. Cara Mengatakan "Tidak / Belum Sekarang" ke Stakeholder
Gunakan prinsip **Trade-Off Transparan**: *"Permintaan X sangat masuk akal (skor RICE 45), namun kapasitas sprint kuartal ini sudah penuh oleh Inisiatif A (skor 120) dan B (skor 95). Jika X harus masuk sekarang, inisiatif mana di antara A atau B yang bersedia kita tunda?"*

## 6. Standar Output
- Sajikan tabel skoring **RICE atau WSJF** yang sudah dihitung tuntas untuk daftar fitur user, pembagian kuota kapasitas kuartalan, tampilan roadmap **Now-Next-Later** berbasis *outcome*, serta catatan *trade-off* untuk item yang ditolak/ditunda.
