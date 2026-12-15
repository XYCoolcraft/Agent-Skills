---
name: product-discovery-opportunity-trees
title: Product Discovery, Continuous Interviewing & Opportunity Solution Trees
category: business
weight: 3
summary: Kerangka Product Discovery modern (Teresa Torres & Marty Cagan): Opportunity Solution Trees (OST), wawancara berbasis cerita masa lalu, 4 risiko produk, dan assumption testing cepat.
triggers: product discovery, opportunity solution tree, continuous discovery, assumption testing, validasi fitur, product trio, user interview produk
---

# Product Discovery, Continuous Interviewing & Opportunity Solution Trees

Kesalahan paling mahal tim produk (*feature factory*) adalah langsung membangun solusi selama 3 bulan hanya berdasarkan permintaan 1 pemangku kepentingan tanpa memvalidasi apakah masalahnya nyata dan solusinya dipakai pengguna. Gunakan playbook **Continuous Product Discovery** untuk menurunkan risiko gagal produk sebelum menulis kode mahal.

## 1. Struktur Opportunity Solution Tree (OST)
Visualisasikan keputusan produk secara terstruktur dari atas ke bawah agar setiap fitur terhubung langsung dengan dampak bisnis:
1. **Desired Outcome (Akar Tunggal)**: Tetapkan 1 metrik produk terukur yang bisa dipengaruhi tim (mis. *"Menaikkan aktivasi hari ke-7 dari 28% ke 40%"* — bukan output seperti *"Rilis fitur X"*).
2. **Opportunities (Kebutuhan, Pain Points, Desires Pelanggan)**: Ditemukan dari wawancara pengguna nyata, **bukan** rekaan ruang rapat. Pecah menjadi sub-peluang spesifik hingga cukup kecil untuk dipecahkan.
3. **Solutions (Ide Solusi)**: Hasilkan minimal **3 alternatif solusi berbeda** untuk 1 peluang terpilih (hindari jebakan "apakah kita bangun fitur A atau tidak?" → ubah menjadi "mana di antara A, B, atau C yang paling efektif?").
4. **Assumption Tests (Eksperimen Cepat)**: Uji asumsi paling berisiko dari solusi dalam hitungan hari, bukan bulan.

## 2. Empat Risiko Produk (Marty Cagan) & Uji Asumsi Cepat

| Jenis Risiko | Pertanyaan Kritis | Metode Uji Cepat (Low-Cost Experiment) |
| :--- | :--- | :--- |
| **Value Risk** | Apakah pelanggan benar-benar mau membeli/memakainya? | *Fake Door / Painted Door Test*, *Landing Page Pre-Order*, *Concierge MVP* manual |
| **Usability Risk** | Apakah pengguna bisa memahaminya tanpa diajari? | *Clickable Prototype Test* (Figma) pada 5 pengguna target dengan tugas nyata |
| **Feasibility Risk** | Bisakah tim teknik membangunnya sesuai batas waktu/biaya/skala? | *Technical Spike* 1–3 hari oleh Tech Lead sebelum masuk sprint |
| **Business Viability Risk** | Apakah cocok dengan margin, legal, CS, & strategi bisnis kita? | Review cepat bersama Finance, Legal, Sales, & Ops (*Product Trio + Stakeholders*) |

## 3. Protokol Wawancara Penemuan (Anti-Bias / The Mom Test)
- **Aturan Emas**: Jangan pernah bertanya *"Apakah Anda akan memakai fitur X?"* atau *"Menurut Anda ide ini bagus tidak?"* (orang akan menjawab sopan tapi bohong).
- **Gali Cerita Nyata Masa Lalu**: Tanyakan *"Ceritakan terakhir kali Anda mengalami [masalah X]—apa yang persisnya Anda lakukan langkah demi langkah? Alat apa yang dipakai? Bagian mana yang paling bikin frustrasi?"*
- **Kadensi Tim (*Product Trio*)**: Product Manager, Product Designer, dan Tech Lead idealnya berinteraksi dengan **1–2 pengguna setiap minggu** secara bergilir, lalu meringkas temuan dalam **Interview Snapshot** 1 halaman (Fakta, Kutipan Kunci, Peluang Baru).

## 4. Pitfall Product Discovery yang Sering Terjadi
- Menjadikan *Opportunity* sebagai solusi terselubung (salah: *"Pengguna butuh tombol ekspor PDF"* → benar: *"Pengguna kesulitan membagikan laporan bulanan ke atasan yang tidak punya akun aplikasi"*).
- Terlalu lama di tahap riset (*analysis paralysis*) tanpa batasan waktu; tetapkan *timebox* 1–2 minggu untuk eksperimen sebelum keputusan *Go / Pivot / Kill*.

## 5. Standar Output
- Sajikan diagram/struktur hierarki **Opportunity Solution Tree (OST)** untuk kasus user, daftar 5 pertanyaan wawancara bebas bias, tabel **Assumption Mapping** (Pentingnya Asumsi vs Tingkat Bukti Saat Ini), serta rancangan 2–3 eksperimen validasi cepat lengkap dengan kriteria sukses (*pass/fail threshold*).
