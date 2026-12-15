---
name: decision-making-premortem-daci
title: Decision Making Frameworks: Pre-Mortem, DACI, RAPID & Expected Value
category: business
weight: 3
summary: Kerangka pengambilan keputusan bisnis berisiko tinggi: One-Way vs Two-Way Door, DACI/RAPID governance, Pre-Mortem Analysis, Decision Tree & Expected Value (EV), serta mitigasi bias kognitif.
triggers: decision making, pre mortem, daci framework, pengambilan keputusan, one way door, expected value, bias kognitif bisnis, decision matrix
---

# Decision Making Frameworks: Pre-Mortem, DACI, RAPID & Expected Value

Keputusan bisnis yang lambat membunuh momentum, tetapi keputusan besar yang tergesa-gesa tanpa struktur bisa menghancurkan perusahaan. Gunakan playbook ini untuk memilah kecepatan keputusan yang tepat, memperjelas siapa pemegang hak putus, dan mencegah titik buta sebelum eksekusi.

## 1. Klasifikasi Kecepatan: Type 1 (One-Way Door) vs Type 2 (Two-Way Door)
- **Type 1 (One-Way Door — Sulit/Mahal Dibalik)**: Akuisisi, pindah kantor/pabrik, ganti arsitektur inti, kontrak eksklusif 5 tahun, PHK massal → Wajib analisis mendalam, *Pre-Mortem*, dan persetujuan level tertinggi.
- **Type 2 (Two-Way Door — Mudah Dibalik)**: Uji coba *landing page*, paket promo 2 minggu, perubahan SOP internal tim kecil → **Jangan rapat berminggu-minggu!** Putuskan cepat dengan 70% informasi oleh pemilik proses di lapangan, lalu koreksi bila meleset.

## 2. Kejelasan Akuntabilitas: Kerangka DACI (Anti-Rapat Tanpa Keputusan)
Setiap keputusan lintas fungsi wajib menetapkan 4 peran ini secara tertulis sebelum rapat dimulai:
- **D — Driver (1 Orang)**: Penggerak proses, mengumpulkan data, menyusun opsi, dan memastikan keputusan tercapai sesuai tenggat.
- **A — Approver (1 Orang Saja!)**: Pemegang keputusan final (*single decision maker*). **Dilarang** membuat komite 5 orang sebagai Approver bersama (memicu kebuntuan).
- **C — Contributors (2–5 Orang)**: Pakar lintas fungsi (Finance, Legal, Tech, Ops) yang memiliki hak memberi masukan & data, namun **tidak memiliki hak veto**.
- **I — Informed**: Pihak yang wajib diberitahu setelah keputusan final ditetapkan beserta alasannya.

## 3. Analisis Pre-Mortem (Gary Klein) — Menjinakkan Optimisme Palsu
Sebelum menyetujui proyek besar, luangkan 30 menit bersama tim inti untuk melakukan **Pre-Mortem**:
1. **Skenario Imajinatif**: *"Bayangkan sekarang sudah 12 bulan ke depan, dan proyek ini mengalami **kegagalan total yang memalukan**. Tuliskan secara diam-diam dalam 5 menit seluruh alasan mengapa proyek ini gagal."*
2. **Kumpulkan & Kelompokkan**: Karena kegagalan diasumsikan sudah terjadi, anggota tim junior merasa aman mengungkapkan risiko nyata yang sebelumnya sungkan disampaikan (*psychological safety*).
3. **Konversi ke Rencana Mitigasi & Tripwires**: Untuk 5 penyebab kegagalan teratas, tetapkan tindakan pencegahan hari ini DAN **Kill Criteria / Tripwire** (ambang angka objektif kapan proyek harus dihentikan/diubah haluan agar terhindar dari *Sunk Cost Fallacy*).

## 4. Evaluasi Kuantitatif: Weighted Decision Matrix & Expected Value (EV)

| Opsi Keputusan | Probabilitas Sukses (`p`) | Nilai Dampak Sukses (`V+`) | Probabilitas Gagal (`1-p`) | Biaya Kegagalan (`V-`) | Expected Value (`EV`) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Opsi A (Ekspansi Cepat)** | `40%` | `+Rp2.000jt` | `60%` | `-Rp600jt` | `Rp440jt` |
| **Opsi B (Pilot 1 Kota)** | `70%` | `+Rp800jt` | `30%` | `-Rp150jt` | `Rp515jt` |

- `EV = (p × V+) + ((1 - p) × V-)`. Selalu periksa juga **Downside Ruin Risk**: meskipun EV tinggi, tolak opsi yang jika gagal dapat membuat perusahaan bangkrut (*asymmetric ruin*).

## 5. Standar Output
- Sajikan klasifikasi Type 1/Type 2, penetapan peran **DACI**, tabel **Weighted Decision Matrix / Expected Value**, hasil simulasi **Pre-Mortem (Top 5 Mode Kegagalan + Mitigasi)**, serta *Decision Log* singkat lengkap dengan *Kill Criteria*.
