---
name: advanced-agentic-hyde-rag
title: Advanced RAG: HyDE, Parent-Child, Contextual & Agentic RAG
category: ai
weight: 3
summary: Arsitektur RAG lanjutan melampaui naive chunking: Contextual Retrieval, Parent-Child indexing, HyDE, Query Decomposition, CRAG/Self-RAG, dan evaluasi faithfulness.
triggers: hyde rag, parent child rag, agentic rag, contextual retrieval, crag, self rag, query decomposition, advanced rag
---

# Advanced RAG: HyDE, Parent-Child, Contextual & Agentic RAG

Naive RAG (potong teks 500 token → embed → ambil top-3) rutin gagal pada dokumen panjang, tabel lintas halaman, pertanyaan komparatif multi-hop, atau kueri singkat yang miskin konteks. Sistem RAG tingkat produksi memperbaiki *retrieval* di tiga titik: **saat indexing**, **sebelum retrieval (pre-retrieval)**, dan **setelah retrieval (post-retrieval & agentic loop)**.

## 1. Perbaikan Saat Indexing (Offline Ingestion)
- **Parent-Child (Small-to-Big) Retrieval**: indeks potongan kecil (*child chunks* 150–250 token) agar vektor fokus dan presisi tinggi saat pencarian, namun saat terpilih kembalikan *parent chunk* (800–1.500 token atau satu sub-bab utuh) ke LLM agar konteks klausa/tabel tidak terpotong.
- **Contextual Retrieval (Anthropic Pattern)**: sebelum embedding & BM25, tempelkan ringkasan konteks 1–2 kalimat di awal setiap chunk (mis. *"Chunk ini berasal dari Laporan Keuangan PT X Q3 2025, bagian Liabilitas Jangka Pendek..."*). Mengurangi kegagalan retrieval 35–49% (hingga 67% jika digabung reranker). Gunakan *prompt caching* agar biaya prepending murah.
- **Metadata & Structural Parsing**: ekstrak hierarki judul (`h1 > h2 > h3`), tanggal berlaku, versi dokumen, dan ubah tabel menjadi Markdown + ringkasan natural-language agar kueri numerik tetap tertangkap.

## 2. Pre-Retrieval: Query Transformation
- **HyDE (Hypothetical Document Embeddings)**: saat kueri pengguna sangat pendek/konseptual (mis. *"kenapa kredit macet naik?"*), minta LLM cepat membuat jawaban hipotetis singkat lalu embed jawaban hipotetis tersebut untuk mencari dokumen nyata. **Peringatan**: JANGAN pakai HyDE untuk pencarian nomor SKU, kode error eksak, atau nama entitas spesifik (malah memicu halusinasi!).
- **Multi-Query & Query Decomposition**: pecah pertanyaan multi-hop (*"Bandingkan margin EBITDA PT A dan PT B tahun 2024 vs 2025"*) menjadi 4 sub-kueri paralel independen, lalu gabungkan hasilnya dengan **Reciprocal Rank Fusion (RRF)**:
  $$	ext{RRF}(d) = \sum_{r \in R} rac{1}{k + 	ext{rank}_r(d)}, \quad k = 60$$

## 3. Post-Retrieval & Agentic RAG (CRAG / Self-RAG)
- **Corrective RAG (CRAG)**: evaluator ringan menilai apakah dokumen hasil retrieval `Relevant`, `Ambiguous`, atau `Irrelevant`. Jika `Irrelevant`, agen otomatis mereformulasi kueri (memperluas sinonim/menghapus filter terlalu ketat) atau berpindah ke sumber alternatif (SQL/Web) maksimal 2 iterasi.
- **Lost-in-the-Middle Reordering**: LLM cenderung lebih memperhatikan awal dan akhir konteks; urutkan chunk paling relevan di posisi pertama dan terakhir blok konteks.
- **Inline Grounded Citation**: beri ID eksplisit `[doc_1]`, `[doc_2]` pada setiap chunk konteks dan instruksikan LLM mencantumkan sitasi per klaim serta menjawab *"tidak ditemukan dalam dokumen"* bila bukti tidak cukup.

## 4. Evaluasi Kuantitatif (RAG Triad)
Pisahkan kegagalan *Retriever* dari *Generator* menggunakan framework seperti RAGAS / TruLens / custom eval:
1. **Context Recall & Precision** (Retriever): apakah fakta jawaban benar-benar ada di top-K chunk?
2. **Faithfulness / Groundedness** (Generator): apakah setiap klaim di jawaban didukung konteks (zero hallucination)?
3. **Answer Relevance**: apakah jawaban langsung menjawab pertanyaan pengguna?

## 5. Standar Output
Berikan diagram arsitektur RAG (offline ingestion + online agentic flow), strategi chunking & metadata sesuai tipe dokumen, implementasi RRF + CRAG loop dengan batas iterasi, dan skrip evaluasi golden dataset.
