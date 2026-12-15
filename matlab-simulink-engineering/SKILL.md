---
name: matlab-simulink-engineering
title: MATLAB & Simulink Engineering Modeling, Control & Codegen
category: code
weight: 3
summary: Rekayasa sistem & simulasi industri di MATLAB/Simulink: vektorisasi matriks, pemilihan solver stiff/fixed-step, Simscape physical modeling, Stateflow, dan Embedded Coder C/C++.
triggers: matlab, simulink, simscape, stateflow, embedded coder, fixed step solver, matlab script, control system toolbox
---

# MATLAB & Simulink Engineering Modeling, Control & Codegen

MATLAB & Simulink adalah standar industri di otomotif, kedirgantaraan, otomasi pabrik, dan sistem tenaga listrik karena mendukung alur lengkap **Model-Based Design (MBD)**: pemodelan fisik → desain kontrol → simulasi SIL/PIL/HIL → generasi kode C/C++ tertanam bersertifikasi (MISRA-C / ISO 26262).

## 1. MATLAB Berkinerja Tinggi (Vektorisasi & Pre-Allocation)
- **Pre-allocation Wajib**: memperbesar matriks di dalam loop (`x(end+1) = val`) memicu realokasi $O(N^2)$ yang mematikan performa. Selalu inisialisasi `x = zeros(N, 1)` atau `NaN(N, 1)`.
- **Vektorisasi & Implicit Expansion**: manfaatkan operasi matriks BLAS/LAPACK bawaan dan *backslash operator* `x = A \ b` (memilih LU/Cholesky/QR secara otomatis — **JANGAN pernah menghitung `inv(A) * b`** karena lebih lambat dan tidak stabil secara numerik!).
- **Struktur Kode Modern**: gunakan `arguments ... end` block (MATLAB R2019b+) untuk validasi tipe, dimensi, dan nilai default otomatis di setiap fungsi rekayasa; profil bottleneck dengan `profile on; ...; profile viewer`.

## 2. Pemilihan Solver Simulink (Kunci Akurasi & Stabilitas)
Membiarkan solver default tanpa memahami dinamika sistem menyebabkan simulasi macet atau berosilasi palsu:
- **Variable-Step (untuk Simulasi Desain Desktop)**:
  - `ode45` (Dormand-Prince): default sistem halus non-stiff.
  - `ode15s` / `ode23tb`: **WAJIB untuk sistem stiff** (elektronika daya switching, sirkuit RLC, hidrolika, reaksi kimia dengan konstanta waktu berbeda 3+ orde magnitudo) atau sistem dengan *algebraic loops*.
  - `daessc`: optimal untuk model fisik **Simscape** (persamaan diferensial-aljabar / DAE).
- **Fixed-Step (WAJIB untuk Real-Time HIL & Embedded Code Generation)**:
  - `ode4` (RK4) atau `ode1` (Euler) dengan *fundamental sample time* $T_s$ minimal $\le rac{1}{10}$ hingga $rac{1}{20}$ dari konstanta waktu tercepat sistem (atau frekuensi Nyquist sinyal switching).

## 3. Arsitektur Model Simulink Bersih & Siap Codegen
- **Modularitas**: pecah model besar menjadi **Model References** (`.slx` terpisah, mendukung kompilasi inkremental & Git merge lebih rapi) dan simpan parameter kalibrasi di **Simulink Data Dictionary (`.sldd`)**, BUKAN variabel liar di *base workspace*!
- **Bus Objects**: gabungkan puluhan sinyal antarmuka menjadi `Simulink.Bus` bertipe eksplisit agar *wire spaghetti* hilang dan struct C hasil codegen rapi.
- **Stateflow**: gunakan untuk logika mode operasi (*Startup → Run → Fault → Safe-Shutdown*) daripada tumpukan blok `Switch`/`Relay` yang mustahil diverifikasi.
- **Verifikasi MBD**: jalankan **MIL** (Model-in-the-Loop) → **SIL** (Software-in-the-Loop, uji kode C hasil *Embedded Coder* melawan referensi MIL dengan toleransi numerik ketat) → **HIL** (Hardware-in-the-Loop).

## 4. Failure Modes Kritis di Simulink
1. **Algebraic Loops**: umpan balik langsung (*direct feedthrough*) tanpa state/integrator memperlambat simulasi drastis dan memblokir codegen. Pecahkan dengan `Unit Delay` (jika secara fisik valid pada sistem diskrit) atau formulasikan ulang persamaan fisik secara eksplisit.
2. **Zero-Crossing Chattering**: blok `Relay`/`Sign`/`Saturation` dengan transisi sangat cepat memicu *consecutive zero-crossing error*. Tambahkan histeresis fisik realistis atau *low-pass filter*.

## 5. Standar Output
Berikan skrip MATLAB ter-vektorisasi dengan `arguments` block (dan `A \ b`), arsitektur blok Simulink/Simscape/Stateflow yang direkomendasikan, pengaturan solver (`ode15s`/`ode4`, $T_s$, toleransi RelTol/AbsTol), serta panduan validasi MIL/SIL.
