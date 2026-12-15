---
name: computational-fluid-dynamics-cfd
title: Computational Fluid Dynamics (CFD), OpenFOAM & Turbulence Modeling
category: general
weight: 3
summary: Simulasi fluida teknik yang terverifikasi (OpenFOAM/ANSYS Fluent): bilangan Reynolds & rezim aliran, kualitas mesh & y+, pemilihan model turbulensi (k-omega SST/LES), CFL, dan grid independence.
triggers: cfd, openfoam, navier stokes, turbulence model, k-omega sst, y plus mesh, reynolds number, ansys fluent
---

# Computational Fluid Dynamics (CFD), OpenFOAM & Turbulence Modeling

CFD tanpa disiplin fisika dan verifikasi mesh hanya menghasilkan *"Colorful Fluid Dynamics"*—kontur warna indah yang meleset 40–200% dari nilai gaya hambat (*drag*), penurunan tekanan (*pressure drop*), atau perpindahan panas aktual. Setiap simulasi CFD serius wajib bertumpu pada **angka tak berdimensi, kualitas mesh lapis batas ($y^+$), model turbulensi tepat, dan studi independensi grid**.

## 1. Karakterisasi Fisika Sebelum Membuat Mesh
1. **Bilangan Reynolds**: $	ext{Re} = rac{ho U L}{\mu}$ → tentukan rezim aliran (pipa: $	ext{Re} < 2300$ laminar, $> 4000$ turbulen; pelat datar: transisi $\sim 5	imes 10^5$).
2. **Bilangan Mach**: $	ext{Ma} = U / c$. Jika $	ext{Ma} < 0.3$, asumsi **inkompresibel** ($ho = 	ext{konstan}$, `simpleFoam`/`pimpleFoam`) valid dengan galat densitas <5%; jika $	ext{Ma} \ge 0.3$, WAJIB solver **kompresibel** dengan persamaan energi (`rhoSimpleFoam`/`rhoPimpleFoam`).
3. **Aliran Multi-Fasa / Termal**: cek bilangan *Grashof/Rayleigh* (konveksi alami — *Boussinesq approximation* hanya valid untuk $\Delta T$ kecil!) atau *Weber/Capillary* untuk VOF (`interFoam`).

## 2. Kualitas Mesh & Resolusi Lapis Batas ($y^+$)
$$y^+ = rac{u_	au y_1}{
u}, \quad u_	au = \sqrt{rac{	au_w}{ho}}$$
- **Wall-Resolved ($y^+ pprox 1$)**: WAJIB untuk prediksi presisi pemisahan aliran (*flow separation*), airfoil, dan perpindahan panas dinding — buat 10–20 *inflation/prism layers* dengan rasio pertumbuhan $\le 1.2$.
- **Wall Functions ($30 \le y^+ \le 300$)**: efisien untuk aliran internal/eksternal ber-Re sangat tinggi bila fokus pada aliran makro.
- **ZONA TERLARANG (Buffer Layer $5 < y^+ < 30$)**: hindari menempatkan pusat sel pertama di zona ini (kecuali memakai *wall-insensitive / $y^+$-blended wall function* pada $k	ext{-}\omega$ SST)!
- **Metrik Kualitas Mesh (`checkMesh`)**: *max non-orthogonality* $< 70^\circ$ (target $< 60^\circ$), *max skewness* $< 4$ (Fluent $< 0.85$), dan *aspect ratio* terkendali di luar lapis batas.

## 3. Pemilihan Model Turbulensi & Skema Numerik
- **`k-omega SST` (Menter)**: **default industri terbaik** untuk sebagian besar kasus rekayasa — menggabungkan akurasi $k	ext{-}\omega$ di dekat dinding (tahan *adverse pressure gradient* & separasi) dengan ketangguhan $k	ext{-}arepsilon$ di *freestream*.
- **`Realizable k-epsilon`**: cepat dan tangguh untuk aliran *free-shear*, jet, atau pipa sederhana tanpa separasi tajam.
- **LES / DES (DDES)**: gunakan hanya jika struktur pusaran tak tunak (*vortex shedding*, aeroakustik, pencampuran tajam) menjadi target utama — biaya komputasi 100–1000× RANS!
- **Skema Diskretisasi**: mulai 50–100 iterasi awal dengan *1st-order upwind* hanya untuk stabilisasi jika perlu, lalu **WAJIB beralih ke 2nd-order** (`linearUpwind` / `limitedLinear`) untuk solusi akhir (*1st-order* menciptakan *numerical diffusion* besar yang merusak hasil!).
- **Bilangan Courant (CFL)** untuk simulasi transien: $	ext{Co} = rac{U \Delta t}{\Delta x} < 1$ (untuk solver eksplisit/LES idealnya $< 0.5$).

## 4. Verifikasi & Validasi (V&V — Wajib Sebelum Melaporkan Angka!)
1. **Konvergensi**: JANGAN hanya melihat residual turun ke $10^{-4}$–$10^{-5}$! Pantau **monitor besaran terintegrasi** ($C_d$, $C_l$, $\Delta P$, *mass flow imbalance* $< 0.1\%$) hingga stabil datar.
2. **Grid Independence Study (GCI — Roache)**: jalankan minimal **3 resolusi mesh** (kasar, sedang, halus, rasio grid $r \ge 1.3$) dan verifikasi bahwa besaran target berubah $< 1	ext{–}2\%$ antara mesh sedang dan halus.

## 5. Standar Output
Berikan kalkulasi $	ext{Re}$, $	ext{Ma}$, dan ketebalan sel pertama $y_1$ untuk target $y^+$, rekomendasi solver OpenFOAM/Fluent + model turbulensi + syarat batas (*inlet/outlet/wall*), struktur kamus `fvSchemes`/`fvSolution`/`controlDict`, serta protokol cek konvergensi & GCI.
