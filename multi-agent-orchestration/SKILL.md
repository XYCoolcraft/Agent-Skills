---
name: multi-agent-orchestration
title: Orkestrasi banyak agen & pekerjaan paralel
category: agent
weight: 3
summary: Membagi tugas ke sub-agen/peran, kontrak antarmuka, papan tugas, integrasi, tinjauan silang.
triggers: multi agent, multi-agent, banyak agen, paralel, parallel agent, orkestrasi, orchestration, papan tugas, task board, kanban agen, agen riset, agen admin, agen konten, sub-agent, subagent, workflow agen, bridge agen, city ai
---
# Orkestrasi Multi-Agen & Dekomposisi Tugas Paralel

Rancang sistem multi-agen (baik arsitektur perangkat lunak maupun pembagian kerja sub-agen) yang terukur, deterministik, bebas konflik antar-agen, dan memiliki mekanisme verifikasi hasil yang jelas.

## 1. Pola Arsitektur Multi-Agen yang Terbukti
- **Orchestrator–Worker (Manager–Specialist)**: 1 koordinator memecah pekerjaan, menentukan kontrak output (skema JSON/berkas), menjalankan worker spesialis secara paralel (Riset, Kode, QA, Konten), lalu menyintesis hasil akhir.
- **Pipeline / Assembly Line**: output agen A menjadi input tervalidasi agen B (mis. Riset → Penulis → Editor/Fact-Checker → Formatter).
- **Evaluator–Optimizer Loop**: agen generator menghasilkan draf, agen reviewer mengkritik berdasarkan rubrik eksplisit, dan loop berhenti saat lolos ambang skor atau mencapai batas iterasi (maks. 2–3 putaran agar tidak boros token/waktu).

## 2. Kontrak Antarmuka & Pencegahan Konflik
- **Batas Kepemilikan Jelas**: dua agen paralel TIDAK BOLEH menulis ke berkas atau record database yang sama secara bersamaan; pisahkan per modul/folder atau gunakan kunci/antrean atomik.
- **Kontrak Output Terstruktur**: setiap sub-agen wajib mengembalikan skema eksplisit (`status`, `artifacts`, `summary`, `warnings`, `evidence`) agar koordinator tidak perlu menebak dari prosa panjang.
- **Konteks Terisolasi & Ringkas**: berikan ke tiap sub-agen hanya konteks yang dibutuhkan untuk perannya + kriteria selesai + batasan (hemat konteks, kurangi halusinasi).

## 3. Ketahanan, Batas Biaya & Observabilitas
- Terapkan **timeout**, **max steps / max tokens**, **retry dengan backoff** untuk kegagalan sementara, dan **fallback** bila satu sub-agen gagal agar seluruh sistem tidak macet.
- Catat papan tugas (*task board*: `pending → running → review → done/failed`) dan jejak eksekusi (*trace ID*, durasi, alat yang dipanggil) agar mudah di-debug.
- Sebelum finalisasi, lakukan **tinjauan silang integrasi**: pastikan output seluruh agen konsisten dalam penamaan, tipe data, dan tidak saling bertentangan.
