---
name: diagram-mermaid-architecture
title: Diagram Arsitektur & Alur Teknis (Mermaid)
category: code
weight: 2
summary: Flowchart, sequence diagram, ERD, state machine, C4, Gantt dengan sintaks Mermaid bebas error render.
triggers: mermaid, diagram arsitektur, architecture diagram, flowchart, sequence diagram, state diagram, gantt chart, diagram alur, buat diagram, bikin diagram
---
# Pembuatan Diagram Teknis & Arsitektur dengan Mermaid

Visualisasikan alur sistem, interaksi API, skema database, dan jadwal proyek menggunakan diagram Mermaid yang langsung ter-render bersih tanpa error sintaks.

## 1. Memilih Tipe Diagram Paling Tepat
- **Alur proses / arsitektur komponen**: `flowchart TD` (atas-bawah) atau `flowchart LR` (kiri-kanan).
- **Interaksi API / autentikasi / webhook**: `sequenceDiagram` (dengan `autonumber`, `alt/else`, `opt`, dan `Note over`).
- **Skema database**: `erDiagram` (dengan kardinalitas `||--o{`, tipe kolom, dan `PK`/`FK`).
- **Siklus hidup entitas (order/pembayaran)**: `stateDiagram-v2`.
- **Jadwal proyek**: `gantt`.

## 2. Aturan Sintaks Anti-Gagal Render (WAJIB)
- **Selalu kutip label node** yang mengandung spasi, tanda kurung `()`, kurung siku `[]`, titik dua `:`, atau tanda miring `/`:
  - Benar: `A["Gateway API (Nginx)"] --> B["Auth Service: JWT"]`
  - Salah: `A[Gateway API (Nginx)] --> B[Auth Service: JWT]` (sering gagal parse!)
- Gunakan ID node pendek alfanumerik (`api`, `db`, `worker`) tanpa spasi atau simbol.
- Jaga keterbacaan: kelompokkan layanan dengan `subgraph`, batasi 10–18 node per diagram (pecah menjadi 2 diagram jika terlalu padat), dan beri label panah singkat yang menjelaskan protokol atau data (`HTTPS / JSON`, `Publish Event`).
