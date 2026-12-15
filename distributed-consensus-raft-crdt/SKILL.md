---
name: distributed-consensus-raft-crdt
title: Distributed Consensus (Raft/Paxos), Linearizability & CRDTs
category: code
weight: 3
summary: Arsitektur sistem terdistribusi tahan partisi: protokol konsensus Raft (leader election, log replication, safety), trade-off CAP/PACELC, fencing tokens, dan Strong Eventual Consistency dengan CRDT.
triggers: raft consensus, paxos, crdt, distributed consensus, linearizability, split brain, fencing token, cap theorem
---

# Distributed Consensus (Raft/Paxos), Linearizability & CRDTs

Dalam sistem terdistribusi, jaringan pasti terpartisi, paket datang terlambat/duplikat, jam dinding (*wall-clock*) melenceng, dan node berhenti sejenak karena *GC pause*. Membangun koordinasi klaster hanya dengan "lock Redis + timeout" atau "pemilihan leader sederhana" hampir pasti memicu **split-brain** dan korupsi data diam-diam.

## 1. Kapan Konsensus Kuat (Raft/Paxos) vs CRDT (AP)?
Gunakan kerangka **PACELC** (*if Partition: Availability vs Consistency; Else: Latency vs Consistency*):
- **Strong Consistency / Linearizability (Raft / Multi-Paxos — etcd, CockroachDB, TiKV)**: WAJIB untuk metadata klaster, saldo finansial, inventori ketat, *leader election*, dan *distributed locks*. Membutuhkan kuorum mayoritas $\lfloor N/2 floor + 1$ (klaster 3 node tahan 1 mati; 5 node tahan 2 mati — **JANGAN pernah bangun klaster 2 atau 4 node**, toleransi kegagalannya tidak naik tapi risiko partisi imbang meningkat!).
- **Strong Eventual Consistency (CRDT — Automerge, Yjs, Riak, Redis Enterprise)**: ideal untuk kolaborasi lokal-pertama (*offline-first docs/whiteboard*), keranjang belanja, counter/like global, dan replikasi multi-region berlatensi nol tanpa koordinasi kuorum!

## 2. Mekanisme Keselamatan Raft (Safety Guarantees)
Raft menjamin **State Machine Safety** melalui 3 mekanisme tak terpisahkan:
1. **Monotonic Term & Leader Election**: node hanya memberi suara 1× per `term` dan menolak kandidat yang log-nya kurang mutakhir (*Election Restriction*: `lastLogTerm` lebih tinggi, atau sama dengan `lastLogIndex` lebih panjang).
2. **Log Replication & Commit Rule**: leader hanya meng-commit entri dari **`currentTerm`** setelah direplikasi ke mayoritas (entri term lama hanya ikut ter-commit secara tidak langsung setelah satu entri `currentTerm` ter-commit — mencegah *Figure 8 bug* Raft!).
3. **Linearizable Reads (Anti-Stale Leader!)**: leader yang terisolasi partisi mungkin tidak sadar dirinya sudah digulingkan! JANGAN layani *linearizable read* langsung dari memori leader tanpa **ReadIndex** (konfirmasi heartbeat mayoritas) atau **Leader Lease** (hanya aman bila batas *clock drift* terjamin ketat).

## 3. Fencing Tokens & Bahaya Distributed Locks
Jika proses A memegang lock lalu mengalami *GC pause* 30 detik sehingga lock kedaluwarsa dan diambil proses B, lalu proses A bangun dan tetap menulis ke storage → **data korup**!
- **Solusi Mutlak (Kleppmann)**: layanan konsensus mengeluarkan **Fencing Token** yang naik monotonik (mis. `token = 33` untuk A, `token = 34` untuk B), dan **storage server WAJIB menolak** setiap penulisan dengan token lebih kecil dari token terakhir yang diterimanya (`33 < 34 → REJECT`).

## 4. Memilih & Merancang CRDT
CRDT menjamin seluruh replika yang menerima himpunan pembaruan sama pasti konvergen ke state identik karena operasi penggabungan bersifat **Komutatif, Asosiatif, dan Idempoten (Join-Semilattice)**:
- **State-based (CvRDT)**: mengirim state penuh/delta (`merge(A, B)`), tahan paket hilang/duplikat namun payload lebih besar (optimalkan dengan **Delta-State CRDT**).
- **Operation-based (CmRDT)**: mengirim operasi ringkas, butuh transport *causal broadcast* tepat-sekali.
- **Tipe Praktis**: `G-Counter` / `PN-Counter` (penghitung), `OR-Set` (*Observed-Remove Set* — menang saat add-remove konkuren), `LWW-Element-Set` (memakai **Hybrid Logical Clock / HLC**, BUKAN jam lokal mentah!), dan `RGA / YATA` (teks kolaboratif — `Yjs` / `Automerge`).

## 5. Standar Output
Berikan analisis kebutuhan konsistensi (Linearizable vs Causal vs Eventual), desain protokol/state machine (Raft + ReadIndex/Fencing Token atau tipe CRDT + HLC), skenario *failure injection* (partisi, GC pause, crash-recovery, clock skew), serta strategi pengujian deterministik (*Jepsen / Porcupine linearizability checker / DST*).
