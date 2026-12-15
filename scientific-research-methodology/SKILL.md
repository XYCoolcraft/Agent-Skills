---
name: scientific-research-methodology
title: Scientific Research Design, Statistics & PRISMA Reviews
category: writing
weight: 3
summary: Metodologi riset ilmiah yang ketat: desain eksperimen/kuasi-eksperimen, kontrol bias/confounding, uji statistik tepat, PRISMA systematic review, dan reproducibility.
triggers: metodologi penelitian, desain eksperimen, prisma systematic review, uji statistik, confounding bias, p-hacking, hipotesis penelitian
---

# Scientific Research Design, Statistics & PRISMA Reviews

Riset ilmiah yang kredibel melindungi kesimpulan dari bias seleksi, variabel perancu (*confounding*), *p-hacking*, dan salah pilih uji statistik—bukan mencari-cari cara agar p-value turun di bawah 0.05.

## 1. Memilih Desain Riset & Uji Statistik yang Tepat
- Rumuskan pertanyaan riset tajam (**PICO / FINER**: Feasible, Interesting, Novel, Ethical, Relevant) dan nyatakan hipotesis $H_0$ vs $H_1$ beserta definisi operasional setiap variabel sebelum pengumpulan data.
- **Pemilihan Uji Statistik Dasar**:
  - 2 kelompok independen kontinu: *Welch's t-test* (lebih aman daripada Student's t-test) atau *Mann-Whitney U* jika sangat miring/ordinal.
  - 2 pengukuran berpasangan: *Paired t-test* / *Wilcoxon signed-rank*.
  - >= 3 kelompok: *ANOVA (Welch/One-way) + post-hoc Tukey/Games-Howell* atau *Kruskal-Wallis + Dunn*.
  - Data kategorikal: *Chi-Square* (atau *Fisher's Exact Test* bila expected cell count < 5).
- Selalu laporkan **Effect Size** (Cohen's $d$, Odds Ratio, $\eta^2$, $R^2$) dan **95% Confidence Interval** berdampingan dengan p-value! Signifikansi statistik tanpa ukuran efek tidak bermakna praktis.

## 2. Systematic Review (PRISMA 2020) & Reproducibility
- Untuk tinjauan pustaka sistematis, ikuti alur **PRISMA 2020**: string pencarian Boolean eksplisit di minimal 2–3 database (Scopus, PubMed, IEEE, Web of Science), kriteria inklusi/eksklusi objektif, proses skrining 2 tahap (Judul/Abstrak → Full-text), diagram alir PRISMA, serta penilaian risiko bias (*RoB 2 / NOS*).
- Hindari HARKing (*Hypothesizing After Results are Known*) dan dokumentasikan kode analisis (R/Python) + seed agar 100% reproducible.

## 3. Standar Output
- Sajikan rancangan metodologi, perhitungan ukuran sampel (*power analysis*), pemilihan uji statistik terjustifikasi + asumsi yang harus dicek, dan batas keterbatasan (*limitations*) yang jujur.
