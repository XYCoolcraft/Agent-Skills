---
name: operations-research-ortools-lp
title: Operations Research, Linear Programming & Google OR-Tools
category: code
weight: 3
summary: Optimasi matematis industri dengan OR-Tools (CP-SAT, HiGHS/GLOP, Routing): formulasi LP/MILP, penjadwalan shift, Vehicle Routing Problem (VRPTW), dan analisis sensitivitas.
triggers: operations research, linear programming, or-tools, cp-sat, milp, vehicle routing, vrp, shift scheduling, optimasi jadwal
---

# Operations Research, Linear Programming & Google OR-Tools

Ketika masalah melibatkan alokasi sumber daya terbatas, penjadwalan shift ribuan karyawan, rute armada pengiriman (VRP), atau perencanaan produksi dengan puluhan kendala keras, heuristik *greedy* biasa sering menyia-nyiakan 15–35% biaya operasional. **Operations Research (OR)** memformulasikan masalah secara eksak agar solver menemukan solusi optimal global atau mendekati optimal dengan jaminan batas (*optimality gap*).

## 1. Memilih Solver yang Tepat di Google OR-Tools
- **LP Kontinu (`GLOP` / `PDLP` / `HiGHS`)**: semua variabel kontinu dan fungsi objektif + kendala linier. Sangat cepat (jutaan variabel dalam detik). Mendukung analisis *dual / shadow prices*.
- **MILP (`SCIP` / `HiGHS` / `CBC`)**: campuran variabel kontinu dan integer/biner (mis. buka/tutup gudang $y_j \in \{0,1\}$ + aliran barang kontinu $x_{ij} \ge 0$).
- **Constraint Programming (`CP-SAT`)**: **senjata andalan modern OR-Tools** untuk masalah kombinatorial murni (penjadwalan shift, *job-shop scheduling*, *bin packing*, *timetabling*). Mendukung kendala global efisien (`AddNoOverlap`, `AddCircuit`, `AddAllDifferent`, `AddCumulative`) dan paralelisme multi-core (`num_search_workers`).
- **Routing Library (`pywrapcp.RoutingModel`)**: khusus untuk **TSP / CVRP / VRPTW** (*time windows*, kapasitas multi-dimensi, *pickup & delivery*, penalti *dropped nodes*).

## 2. Disiplin Formulasi Matematis (Model Sebelum Kode!)
Selalu tuliskan 4 komponen secara eksplisit sebelum menulis satu baris kode pun:
1. **Sets / Indeks**: mis. $i \in I$ (gudang), $j \in J$ (pelanggan), $t \in T$ (periode).
2. **Decision Variables**: tipe domain (kontinu/integer/biner) & batas bawah/atas yang ketat (*tight bounds* mempercepat *branch-and-bound* drastis!).
3. **Objective Function**: $\min \sum c_i x_i$ (atau multi-objektif berbobot / *lexicographic*).
4. **Hard Constraints vs Soft Constraints**:
   - **Hard**: hukum fisika/regulasi yang tak boleh dilanggar (kapasitas truk, maksimal jam kerja).
   - **Soft**: preferensi yang boleh dilanggar dengan *slack variable* $s_k \ge 0$ berpenalti $\lambda_k s_k$ di fungsi objektif—**mencegah solver mengembalikan `INFEASIBLE` tanpa solusi saat target terlalu ketat!**

## 3. Pola Produksi CP-SAT (Penjadwalan dengan Slack & Time Limit)
```python
from ortools.sat.python import cp_model

model = cp_model.CpModel()
# Contoh: penjadwalan shift x[emp, day, shift] in {0, 1}
# ... tambahkan hard constraints (max 1 shift/hari, min rest) ...
# Soft constraint: kekurangan staf pada shift d,s ditampung oleh slack 'shortage'
shortage = model.new_int_var(0, 10, "shortage")
model.add(sum(x_vars) + shortage >= required_staff)
model.minimize(1000 * shortage + sum(overtime_cost))

solver = cp_model.CpSolver()
solver.parameters.max_time_in_seconds = 30.0
solver.parameters.num_search_workers = 8
status = solver.solve(model)
# Selalu cek status: OPTIMAL atau FEASIBLE + laporkan gap!
gap = abs(solver.objective_value - solver.best_objective_bound) / max(1.0, abs(solver.objective_value))
```

## 4. Failure Modes & Optimasi Performa Solver
1. **Big-M Terlalu Besar**: menggunakan `M = 1e9` untuk kendala indikator $x \le M y$ menyebabkan *LP relaxation* sangat lemah dan ketidakstabilan numerik. Hitung batas $M$ paling ketat dari data, atau gunakan `OnlyEnforceIf(b)` di CP-SAT.
2. **Symmetry Explosion**: jika 10 truk identik tidak dibedakan, solver mengeksplorasi $10! = 3,6$ juta permutasi ekivalen. Tambahkan *symmetry-breaking constraints* (mis. urutan beban truk $L_1 \ge L_2 \ge \dots \ge L_k$).
3. **Status `INFEASIBLE` yang Membingungkan**: aktifkan *assumption literals* di CP-SAT (`AddAssumptions` → `SufficientAssumptionsForInfeasibility`) untuk mengisolasi tepat kendala mana yang saling bertabrakan.
4. **VRP Jarak Euclidean vs Matriks Jalan Nyata**: jangan pakai jarak garis lurus di produksi; pra-hitung matriks jarak & waktu tempuh nyata (OSRM / Valhalla / Google Routes) dalam integer (meter/detik).

## 5. Standar Output
Sajikan formulasi matematis lengkap (Sets, Variables, Objective, Hard/Soft Constraints), implementasi Python OR-Tools dengan time limit + pelaporan optimality gap, validasi pasca-solusi (cek semua kendala terpenuhi), serta analisis sensitivitas/skenario.
