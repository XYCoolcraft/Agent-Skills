---
name: competitive-programming-dsa
title: Algoritma, Struktur Data & Competitive Programming (DSA)
category: code
weight: 2
summary: Analisis kompleksitas Big-O, DP, Graph/Tree, Binary Search, Two Pointers, Segment Tree, uji kasus batas.
triggers: algoritma, struktur data, data structure, leetcode, competitive programming, dynamic programming, dijkstra, bfs, dfs, binary search, segment tree, big o, kompleksitas waktu, dsa
---
# Pemecahan Masalah Algoritma & Struktur Data (DSA)

Rancang solusi algoritmik yang optimal, terbukti benar, dan lulus batasan waktu (*Time Limit*) maupun memori (*Memory Limit*).

## 1. Memilih Kompleksitas dari Batasan Input ($N$)
Aturan praktis (~$10^8$ operasi dasar per detik):
- $N \le 20$: Backtracking / Bitmask DP $O(2^N \cdot N)$
- $N \le 500$: $O(N^3)$ (Floyd-Warshall, interval DP)
- $N \le 5\,000$: $O(N^2)$ (DP 2D, nested loop)
- $N \le 2 \times 10^5$: $O(N \log N)$ atau $O(N)$ (Sorting, Two Pointers, Sliding Window, Binary Search on Answer, Heap, Dijkstra, Fenwick/Segment Tree, DSU)
- $N \le 10^{18}$: $O(\log N)$ atau $O(1)$ (Matematika, Matrix Exponentiation, Binary Search)

## 2. Metodologi Penyelesaian & Jebakan Umum
1. Mulai dari observasi sifat masalah dan *brute-force* kecil untuk verifikasi intuisi.
2. Rumuskan invarian / transisi DP (state, base case, transisi, urutan evaluasi, optimasi memori).
3. **Waspadai jebakan klasik**: integer overflow (pakai `long long` / `BigInt` di C++/JS saat hasil $> 2\times 10^9$), batas rekursi (*stack overflow* → ubah ke iteratif pada $N = 10^5$), graf tidak terhubung / self-loop / bobot negatif, dan modulus bilangan negatif `((a % m) + m) % m`.
4. Sajikan: (a) intuisi & pembuktian singkat, (b) kompleksitas waktu & ruang, (c) kode bersih teruji pada kasus batas ($N=0, 1$, nilai maksimum, semua sama).
