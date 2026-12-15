---
name: llm-evaluation-benchmarks
title: LLM Evaluation, Evals Pipeline & Quality Gates
category: ai
weight: 4
summary: Membangun sistem evaluasi LLM yang objektif: golden dataset, deterministic assertions, LLM-as-a-Judge terkalibrasi, RAG metrics, dan CI regression gate.
triggers: llm eval, evaluasi llm, llm as a judge, ragas, eval dataset, benchmark ai, hallucination rate
---

# LLM Evaluation, Evals Pipeline & Quality Gates

"Vibe check" pada 3 prompt tidak cukup untuk merilis perubahan model atau system prompt ke produksi. Setiap aplikasi AI serius membutuhkan harness eval yang repeatable dan terukur.

## 1. Piramida Evaluasi (Murah ke Mahal)
1. **Deterministic / Code-Based Checks (Gratis, Cepat)**: Validasi JSON Schema, pemanggilan tool yang tepat, tidak mengandung string terlarang/PII, batas panjang, dan regex/exact match untuk tugas terstruktur.
2. **Reference-Based / Semantic Checks**: Recall@K, MRR untuk retrieval RAG; embedding similarity / ROUGE / BLEU hanya sebagai sinyal pendukung (bukan satu-satunya).
3. **LLM-as-a-Judge Terkalibrasi**: Gunakan model frontier terpisah dengan **rubrik biner atau skala 1–3 eksplisit** (lebih konsisten daripada skala 1–10) + wajib keluarkan alasan (*chain-of-thought*) sebelum skor. Kurangi *position bias* pada pairwise comparison dengan menukar urutan A/B.

## 2. Merancang Golden Dataset & Failure Taxonomy
- Kumpulkan minimal 50–150 kasus nyata dari log produksi + edge cases (input ambigu, bahasa campuran ID-EN, prompt injection, pertanyaan di luar cakupan yang harus ditolak).
- Lakukan **Error Analysis** dulu: baca 30–50 kegagalan nyata, kelompokkan jadi taksonomi kegagalan spesifik (mis. *retrieval miss*, *hallucinated citation*, *wrong tool arg*, *format drift*), lalu bangun metrik untuk tiap kategori.
- Untuk RAG, pisahkan evaluasi **Retrieval** (*Context Recall*, *Context Precision*) dari **Generation** (*Faithfulness / Groundedness*, *Answer Relevance*) agar tahu apakah yang harus diperbaiki chunking-nya atau prompt-nya.

## 3. Pareto & Regression Gate di CI
- Laporkan 3 dimensi bersama: **Pass Rate (Kualitas)**, **p95 Latency**, dan **Biaya per 1.000 request**.
- Tetapkan threshold blokir rilis (mis. regression > 2% pada kategori kritis = fail CI).

## 4. Standar Output
- Berikan struktur dataset eval (JSONL), skrip runner evaluasi paralel, rubrik judge yang tajam, dan format laporan perbandingan Model A vs Model B.
