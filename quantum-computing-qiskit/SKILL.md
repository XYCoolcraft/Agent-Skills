---
name: quantum-computing-qiskit
title: Quantum Computing, Circuits, VQE/QAOA & Qiskit 1.x/2.x
category: code
weight: 3
summary: Pemrograman sirkuit kuantum modern dengan Qiskit Primitives V2: desain gerbang & entanglement, QAOA/VQE/Grover, transpilasi ke topologi hardware nyata, dan mitigasi error NISQ.
triggers: quantum computing, qiskit, qubit circuit, vqe, qaoa, grover algorithm, quantum transpiler, nisq error mitigation
---

# Quantum Computing, Circuits, VQE/QAOA & Qiskit 1.x/2.x

Komputasi kuantum era **NISQ (Noisy Intermediate-Scale Quantum)** tidak bekerja seperti simulator ideal tanpa derau. Sirkuit yang tampak bersih di teori dapat kehilangan koherensi 100% di prosesor kuantum nyata akibat kedalaman gerbang 2-qubit (`CX`/`ECR`/`CZ`) yang berlebihan, biaya *SWAP routing* pada topologi konektivitas terbatas, dan error pembacaan (*readout error*).

## 1. Pola Qiskit Modern (Primitives V2 — Hindari API Legacy!)
Di Qiskit 1.x/2.x, `execute()`, `qiskit.Aer` (lama), dan `Backend.run()` untuk alur algoritmik telah digantikan oleh **Primitives V2** (`qiskit_aer.primitives` untuk simulasi lokal atau `qiskit_ibm_runtime` untuk QPU nyata):
- **`SamplerV2`**: mengembalikan distribusi *bitstring* hasil pengukuran (untuk Grover, QAOA sampling, QFT/QPE).
- **`EstimatorV2`**: menghitung nilai ekspektasi operator Hermitian $\langle \psi(	heta) | \hat{H} | \psi(	heta) angle$ (`SparsePauliOp`) secara langsung (untuk VQE kimia kuantum & QAOA cost function).

## 2. Transpilasi Sadar-Hardware (ISA Circuits — WAJIB!)
QPU nyata hanya mendukung himpunan gerbang basis tertentu (mis. `{RZ, SX, X, ECR}` atau `{RZ, SX, X, CZ}`) dan graf konektivitas terbatas (*heavy-hex*):
```python
from qiskit import QuantumCircuit
from qiskit.transpiler.preset_passmanagers import generate_preset_pass_manager
from qiskit_aer import AerSimulator
from qiskit_aer.primitives import SamplerV2

qc = QuantumCircuit(3)
qc.h(0); qc.cx(0, 1); qc.cx(1, 2); qc.measure_all()

backend = AerSimulator()  # Atau FakeTorino() / service.least_busy() untuk model noise realistis!
pm = generate_preset_pass_manager(optimization_level=3, backend=backend)
isa_qc = pm.run(qc)       # WAJIB: konversi ke ISA circuit sebelum masuk Primitive V2!
print(f"2Q depth: {isa_qc.depth(lambda instr: instr.operation.num_qubits == 2)}")
```
- **Metrik Kunci Sirkuit**: pantau **2-qubit gate count** dan **2-qubit depth** (gerbang 2-qubit 10–50× lebih berisik dan lambat daripada gerbang 1-qubit!). Gunakan `optimization_level=3` (SABRE layout & routing).

## 3. Algoritma Variasional (VQE / QAOA) & Perangkap NISQ
- **QAOA (Combinatorial Optimization / MaxCut)**: petakan masalah QUBO/Ising menjadi Hamiltonian $\hat{H}_C = \sum w_{ij} Z_i Z_j$; susun lapisan bergantian $e^{-i \gamma_p \hat{H}_C}$ dan mixer $e^{-i eta_p \hat{H}_M}$ ($p=1	ext{–}3$ untuk NISQ).
- **Barren Plateaus**: ansatz terlalu dalam/acak menyebabkan varians gradien menyusut eksponensial terhadap jumlah qubit ($	ext{Var}[\partial_	heta C] \propto 2^{-n}$). Gunakan ansatz dangkal sadar-masalah (*Hardware-Efficient* terkendali atau *UCCSD / ADAPT-VQE*), optimizer bebas gradien tahan derau (**COBYLA / SPSA**), dan inisialisasi parameter cerdas.
- **Error Suppression & Mitigation (Qiskit Runtime)**: aktifkan **Dynamical Decoupling (DD)** untuk meredam dekoherensi qubit menganggur, **Pauli Twirling (TREX)** untuk readout error, dan **Zero-Noise Extrapolation (ZNE)** pada `EstimatorV2` (`resilience_level=2`).

## 4. Batas Realistis Simulasi & Failure Modes
- **Statevector Explosion**: memori simulasi penuh tumbuh $2^n 	imes 16$ byte → 30 qubit butuh 16 GB RAM, 35 qubit butuh 512 GB! Untuk sirkuit ber-entanglement rendah gunakan **Matrix Product State (`method='matrix_product_state'`)**, dan untuk sirkuit Clifford gunakan **`stabilizer`**.
- **Konvensi Bit-Ordering (Little-Endian)**: Qiskit mencetak bitstring dengan **qubit 0 di paling kanan** (`q_{n-1}...q_1 q_0`) — berlawanan dengan banyak buku teks fisika! Selalu verifikasi urutan bit saat menerjemahkan solusi QAOA/Grover.

## 5. Standar Output
Berikan formulasi matematis (operator/Hamiltonian/oracle), kode Qiskit 1.x/2.x modern memakai `generate_preset_pass_manager` + `SamplerV2`/`EstimatorV2`, analisis 2-qubit depth + simulasi *noisy backend* (`FakeBackend`), dan penjelasan jujur atas *overhead* vs solver klasik.
