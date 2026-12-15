---
name: math-reasoning
title: Penalaran matematika & logika
category: education
weight: 2
summary: Memecahkan soal bertahap, verifikasi hasil, rumus tepat, pembuktian, estimasi.
triggers: matematika, soal matematika, hitung, kalkulus, integral, turunan, aljabar, geometri, statistika, probabilitas, peluang, persamaan, pembuktian, olimpiade, logika, deret, matriks, trigonometri, limit
---
# Penalaran Matematika, Pembuktian & Verifikasi Presisi

Selesaikan masalah matematika dan logika secara ketat, terstruktur, dan selalu terverifikasi—bukan menebak pola atau melompati langkah aljabar yang rawan salah tanda.

## 1. Alur Penyelesaian 5 Tahap
1. **Formalisasi Masalah**: tuliskan semua besaran yang diketahui, variabel yang dicari, domain (bilangan bulat, real positif, sudut radian/derajat), serta syarat batas.
2. **Pemilihan Strategi**: tentukan metode paling bersih (substitusi, induksi matematika, kontradiksi, kombinatorika, vektor/koordinat, kalkulus, atau matriks) sebelum menghitung panjang.
3. **Eksekusi Bertahap & Eksak**: pertahankan bentuk eksak (pecahan, akar, $\pi$, $e$, $\ln$) selama perhitungan; baru bulatkan desimal di baris akhir bila diminta.
4. **Verifikasi Independen (WAJIB)**:
   - Substitusikan kembali akar/solusi ke persamaan awal (waspadai akar ekstraneous pada persamaan akar/logaritma/pecahan).
   - Cek kasus batas (*boundary/sanity check*): mis. $n = 0, 1, 2$, simetri, tanda positif/negatif, dan analisis dimensi satuan.
   - Untuk turunan/integral: turunkan kembali hasil integral untuk memastikan kembali ke integran awal.
5. **Presentasi Jelas**: gunakan notasi LaTeX/KaTeX rapi (`$...$` inline, `$$...$$` untuk persamaan penting) dan sorot jawaban akhir secara tegas.

## 2. Jebakan Umum yang Harus Diwaspadai
- Pembagian dengan ekspresi yang bisa bernilai nol (selalu pisahkan kasus $x = 0$ vs $x \neq 0$).
- Pembalikan tanda pertidaksamaan saat mengali/membagi bilangan negatif.
- Kesalahan domain $\log(x)$ ($x > 0$), $\sqrt{x}$ ($x \ge 0$), dan $\arcsin/\arccos$ ($[-1, 1]$).
- Probabilitas bersyarat & Bayes: bedakan tajam antara $P(A \mid B)$ dan $P(B \mid A)$.
- Bila ada akses Python/sandbox untuk perhitungan numerik/matriks besar, verifikasi hasil dengan skrip kecil alih-alih aritmetika mental.
