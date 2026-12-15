---
name: formal-verification-tlaplus-alloy
title: Formal Verification, Model Checking & Specification (TLA+ / Alloy)
category: code
weight: 3
summary: Verifikasi formal protokol konkuren & sistem kritis sebelum menulis kode: spesifikasi TLA+ / PlusCal, model checking TLC (Safety & Liveness invariants), Alloy relational modeling, dan analisis counterexample.
triggers: tla+, formal verification, alloy analyzer, model checking, pluscal, safety liveness invariant, tlc model checker
---

# Formal Verification, Model Checking & Specification (TLA+ / Alloy)

Unit test dan integration test hanya menguji skenario yang terpikirkan oleh programmer—sehingga *race condition* halus, *deadlock*, atau pelanggaran invarian pada interaksi 3–5 proses konkuren baru muncul berbulan-bulan kemudian di produksi. **Formal Verification** (TLA+ dan Alloy) mengeksplorasi secara sistematis **seluruh ruang state** desain Anda untuk menemukan *counterexample* (jejak langkah tepat menuju bug) **sebelum satu baris kode produksi pun ditulis**.

## 1. Memilih Alat: TLA+ vs Alloy
- **TLA+ (dengan PlusCal & TLC Model Checker)**: pilihan utama untuk **sistem konkuren, protokol terdistribusi, mesin status (state machines), konsensus, transaksi, dan pipeline asinkron** (dipakai AWS DynamoDB/S3, CosmosDB, MongoDB). Fokus pada evolusi state seiring waktu (*temporal logic*).
- **Alloy Analyzer**: pilihan utama untuk **model struktural & relasional** (aturan RBAC/IAM kompleks, integritas skema database, kebijakan izin, topologi jaringan, aturan akuntansi). Memakai SAT solver untuk mencari contoh struktur kecil (*small-scope hypothesis*) yang melanggar asersi.

## 2. Anatomi Spesifikasi TLA+ (Safety vs Liveness)
Setiap spesifikasi TLA+ memisahkan **apa yang boleh dilakukan sistem** dari **apa yang harus selalu benar**:
- **State Variables & `Init`**: mendefinisikan semua himpunan keadaan awal yang sah.
- **Next-State Relation (`Next`)**: disjungsi aksi atomik `Action1 \/ Action2 \/ ...` di mana variabel pasca-transisi ditandai petik (`x' = x + 1`) dan variabel tak berubah WAJIB dinyatakan eksplisit (`UNCHANGED <<y, z>>`).
- **Safety Properties (Invariants — "Hal buruk TIDAK PERNAH terjadi")**: dievaluasi di setiap state (mis. `NoNegativeBalance == \A a \in Accounts : balance[a] >= 0`, `AtMostOneLeaderPerTerm`, `TypeOK`).
- **Liveness Properties ("Hal baik PADA AKHIRNYA terjadi")**: dievaluasi pada jalur eksekusi (*behaviors*), mis. `EventualDelivery == \A m \in Sent : <>(m \in Delivered)`. **WAJIB tambahkan asumsi Fairness** (`WF_vars(Next)` / `SF_vars(Action)`) — tanpa fairness, sistem bisa diam selamanya (*stuttering*) dan melanggar semua properti liveness!

## 3. Pola Praktis TLA+ & Pengendalian State Space Explosion
```tla
---- MODULE Transfer ----
EXTENDS Naturals, TLC
CONSTANTS Accounts, MaxBal
VARIABLES bal

TypeOK == bal \in [Accounts -> 0..MaxBal]
Init == bal = [a \in Accounts |-> MaxBal]

Transfer(src, dst, amt) ==
    /\ src # dst /\ amt > 0 /\ bal[src] >= amt
    /\ bal' = [bal EXCEPT ![src] = @ - amt, ![dst] = @ + amt]

Next == \E s, d \in Accounts, amt \in 1..MaxBal : Transfer(s, d, amt)
Spec == Init /\ [][Next]_bal
Conservation == (\A a \in Accounts : bal[a] >= 0) /\ (Sum(bal) = Cardinality(Accounts) * MaxBal)
====
```
- **Mengatasi State Space Explosion**: model kecil (2–3 node, 2–3 pesan, 2 nilai) sudah menangkap >95% bug protokol! Terapkan: (1) **`TypeOK` ketat**, (2) **Symmetry Sets** untuk konstanta simetris (node/klien), (3) **State Constraint** (`Len(msgs) <= 3`) untuk memotong kedalaman tak relevan, dan (4) **Apalache** (symbolic model checker berbasis Z3) bila ruang state diskrit terlalu besar untuk TLC.

## 4. Failure Modes & Membaca Counterexample
- **Vacuous Truth**: properti liveness/safety lulus hanya karena aksi `Next` ternyata selalu `FALSE` (tidak pernah bisa jalan!). Selalu cek **state count & distinct states** di output TLC, periksa *deadlock checking* tetap aktif, dan sengaja tanamkan 1 bug kecil untuk memastikan TLC benar-benar menangkapnya!
- **Over-Abstraction**: jangan menyembunyikan langkah yang sebenarnya non-atomik di kode nyata (mis. `read` → `check` → `write` di database tanpa lock harus dimodelkan sebagai **2–3 langkah terpisah**, bukan 1 aksi atomik!).

## 5. Standar Output
Berikan pemodelan formal lengkap (`.tla` + `.cfg` atau `.als` Alloy), definisi eksplisit `TypeOK`, *Safety Invariants*, dan *Liveness* (+ fairness), panduan eksekusi TLC (`java -jar tla2tools.jar`), serta interpretasi *error trace* jika bug terdeteksi.
