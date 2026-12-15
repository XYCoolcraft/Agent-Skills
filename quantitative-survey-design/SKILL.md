---
name: quantitative-survey-design
title: Quantitative Survey Design, Likert Scales, Sampling & Validity
category: general
weight: 3
summary: Merancang kuesioner dan survei kuantitatif yang valid & reliabel: operasionalisasi konstruk, skala Likert anti-bias, hitung sampel Cochran/G*Power, dan uji validitas.
triggers: desain kuesioner, survei kuantitatif, skala likert, ukuran sampel, validitas reliabilitas, cronbach alpha
---

# Quantitative Survey Design, Likert Scales, Sampling & Validity

Data statistik paling canggih (SEM-PLS, regresi berganda, ANOVA) tidak dapat menyelamatkan kuesioner yang pertanyaannya ambigu, bias, atau mengukur konstruk yang salah (*garbage in, garbage out*). Survei kuantitatif yang dapat dipertahankan di jurnal maupun keputusan bisnis dimulai dari **operasionalisasi variabel yang ketat**.

## 1. Operasionalisasi Variabel & Kisi-Kisi Instrumen
Jangan langsung menulis pertanyaan secara intuitif. Bangun tabel matriks:
`[Variabel Laten | Definisi Konseptual | Dimensi | Indikator Terukur | Item Pernyataan | Skala | Sumber Adaptasi]`
- **Utamakan Adaptasi Instrumen Tervalidasi**: jika konstruk sudah punya skala baku di literatur (mis. *SUS*, *SERVQUAL*, *UTAUT*, *PHQ-9*), adaptasi lewat prosedur **Forward–Backward Translation** ke bahasa Indonesia dan uji kognitif (*cognitive interview* pada 5–10 responden) daripada mengarang dari nol.
- **Jumlah Item per Konstruk**: siapkan minimal **3–5 indikator per variabel/dimensi** agar reliabilitas internal dapat diuji dan tetap stabil jika 1 item gugur saat uji validitas.

## 2. Anatomi Item Kuesioner Bebas Bias (6 Dosa Besar)
Audit setiap butir pernyataan terhadap 6 cacat berikut:
1. **Double-Barreled Question**: menanyakan dua hal dalam 1 item (*"Aplikasi ini cepat dan mudah digunakan"* — bagaimana jika cepat tapi membingungkan? Pecah jadi 2 item!).
2. **Leading / Loaded Wording**: menggiring jawaban (*"Seberapa besar Anda mendukung layanan unggulan kami yang inovatif?"*).
3. **Double Negative**: membingungkan responden (*"Saya tidak menolak jika sistem tidak diubah"*).
4. **Vague Quantifiers**: kata *"sering/kadang-kadang"* berbeda arti bagi tiap orang—ganti dengan frekuensi konkret (*"3–4 kali per minggu"*).
5. **Skala Likert Tidak Simetris / Tanpa Label**: gunakan skala 5 atau 7 titik yang seimbang dengan label verbal jelas di tiap titik (`1 = Sangat Tidak Setuju` s.d. `5 = Sangat Setuju`). Putuskan sadar apakah butuh titik netral (5/7 poin) atau *forced choice* (4/6 poin).
6. **Urutan & Survey Fatigue**: taruh pertanyaan sensitif/demografi (usia, penghasilan) di **akhir**, kelompokkan topik secara logis, jaga durasi isi ideal <= 8–10 menit, dan sisipkan 1–2 *attention check* untuk survei daring.

## 3. Strategi Sampling, Ukuran Sampel & Pilot Testing
- **Penentuan Ukuran Sampel**:
  - Proporsi populasi besar (**Rumus Cochran**): $n = rac{Z^2 \cdot p(1-p)}{e^2}$ (untuk tingkat kepercayaan 95% [$Z=1.96$], $p=0.5$, margin of error 5% [$e=0.05$] → **$n = 385$**).
  - Regresi / SEM / Uji Beda: gunakan **Power Analysis (G*Power)** (target power $1-eta \ge 0.80$, $lpha = 0.05$, *effect size* realistis) atau aturan 10× panah struktural terbanyak untuk PLS-SEM (idealnya $n \ge 100$–$200$ untuk kestabilan).
- **Uji Coba (Pilot Test, $n = 30$–$50$)**: evaluasi **Validitas Konten** (expert judgment / Aiken's V), **Validitas Konstruk** (EFA/CFA, *outer loading* $\ge 0.70$, AVE $\ge 0.50$, HTMT $< 0.85$–$0.90$), dan **Reliabilitas** (*Cronbach's Alpha* & *Composite Reliability* $\ge 0.70$).

## 4. Standar Output
- Sajikan **Matriks Operasionalisasi Variabel**, **Draft Kuesioner Lengkap Siap Sebar** (termasuk *Informed Consent* & *Screening Questions*), **Perhitungan Ukuran Sampel & Rencana Sampling**, serta **Rencana Analisis Statistik** sesuai skala pengukuran (Nominal/Ordinal/Interval/Rasio).
