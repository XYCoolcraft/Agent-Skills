---
name: cryptography-zero-knowledge-zk
title: Zero-Knowledge Proofs (ZK-SNARK/STARK), Circom, Noir & Halo2
category: code
weight: 3
summary: Rekayasa sirkuit Zero-Knowledge Proofs yang aman secara kriptografis: R1CS/PLONKish arithmetization, Circom & Noir, pencegahan under-constrained circuit bugs, Poseidon hash, dan verifikasi on-chain.
triggers: zero knowledge proof, zk snark, zk stark, circom, noir lang, halo2, groth16, plonk, r1cs
---

# Zero-Knowledge Proofs (ZK-SNARK/STARK), Circom, Noir & Halo2

Zero-Knowledge Proof memungkinkan *Prover* membuktikan kebenaran suatu komputasi $y = f(x, w)$ kepada *Verifier* tanpa membocorkan *private witness* $w$—dan dengan ukuran bukti serta waktu verifikasi super ringkas (*succinct*). Namun menulis sirkuit ZK berbeda total dengan pemrograman biasa: **bug paling mematikan di ZK bukan crash, melainkan *Under-Constrained Circuit*** yang memungkinkan penyerang memalsukan bukti valid untuk pernyataan palsu!

## 1. Memilih Sistem Bukti & DSL Modern
- **Groth16 (BN254)**: bukti terkecil (~192–256 byte) dan verifikasi on-chain termurah (~200k gas di EVM), namun membutuhkan **circuit-specific Trusted Setup (Powers of Tau + Phase 2)** setiap kali sirkuit berubah.
- **PLONK / UltraHonk (Noir / Halo2)**: *Universal & Updatable Trusted Setup* (atau tanpa setup dengan IPA/FRI), mendukung *custom gates* & *lookup tables* (sangat mempercepat operasi bitwise/SHA/range-check).
- **STARK / zkVM (RISC Zero, SP1, Cairo)**: tanpa *trusted setup* & *post-quantum resistant* (berbasis hash FRI), memungkinkan menulis logika langsung dalam **Rust** biasa, meski ukuran bukti lebih besar (sering dibungkus *STARK-to-Groth16 wrapper* untuk verifikasi EVM murah).
- **Memilih Bahasa**: **Noir** (ergonomis seperti Rust, otomatis menghasilkan *range checks* tipe integer) untuk pengembangan cepat & aman; **Circom** untuk kontrol R1CS tingkat rendah & ekosistem *snarkjs/rapidsnark* matang; **Halo2** untuk kustomisasi performa ekstrem.

## 2. Bug Paling Mematikan di Circom/ZK: `signal <--` vs `<==`
Di Circom, operator `<--` hanya menghitung nilai *witness* (tidak menambah persamaan polinomial R1CS!), sedangkan `===` menambah *constraint*, dan `<==` melakukan keduanya sekaligus.
```circom
// BUG FATAL (UNDER-CONSTRAINED):
signal inv <-- 1 / in; // Penyerang bisa mengisi inv = 99999 tanpa melanggar constraint!

// BENAR (CONSTRAINED — IsZero idiom):
signal inv <-- in != 0 ? 1 / in : 0;
out <== -in * inv + 1;
in * out === 0; // Memaksa secara matematis: jika in != 0, maka out WAJIB 0!
```
- **Perangkap Field Overflow (Aritmetika Modulo Prima $p$)**: semua sinyal adalah elemen *finite field* $\mathbb{F}_p$ (BN254: $p pprox 2^{254}$). Jika Anda membandingkan `a < b` tanpa **Range Check** eksplisit (`Num2Bits(n)`), penyerang dapat memasukkan angka negatif modulo $p$ ($p - 1$) yang melampaui batas dan membobol logika saldo!

## 3. Desain Sirkuit Efisien (ZK-Friendly Primitives)
- **Hash ZK-Friendly**: SHA-256 memakan ~25.000–30.000 R1CS constraints; **Poseidon / Poseidon2** hanya ~250–300 constraints (~100× lebih cepat di prover!). Gunakan Poseidon untuk *Merkle Tree membership*, *nullifier*, dan *commitment* internal; pakai SHA-256/Keccak hanya bila terpaksa kompatibel dengan data eksternal (TLS/EVM/e-Passport).
- **Private vs Public Inputs & Nullifier**: untuk mencegah *double-spending* tanpa membuka identitas, publikasikan `nullifier = Poseidon(secret, scope)` sebagai *public output* dan simpan di *nullifier set* on-chain/backend.

## 4. Protokol Audit & Verifikasi Sirkuit
1. Uji *positive cases* (valid witness → proof diterima) **DAN** *negative/adversarial cases* (manipulasi witness langsung di level JSON/prover untuk memastikan constraint benar-benar menolak bukti palsu!).
2. Jalankan *static analyzer* (`circomspect`, `Picus`, `ZKP-Audit`) untuk mendeteksi *unconstrained signals*, *unused outputs*, dan *non-deterministic witness*.
3. Verifikasi ukuran constraint, waktu proving (RAM & CPU/GPU), dan biaya gas `Verifier.sol` di testnet.

## 5. Standar Output
Berikan spesifikasi pernyataan ZK (*public inputs*, *private witness*, relasi matematis & nullifier), kode sirkuit Noir atau Circom lengkap bebas *under-constrained bugs*, skrip compile–prove–verify + verifier contract, dan checklist audit keamanan sirkuit.
