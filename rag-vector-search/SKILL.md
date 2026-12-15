---
name: rag-vector-search
title: RAG, Embeddings & Pencarian Hibrida (Vector + BM25)
category: code
weight: 3
summary: Pipeline chunking, hybrid retrieval, reranking, grounding sitasi ketat, evaluasi akurasi RAG.
triggers: rag, retrieval augmented, vector database, vector search, embedding, embeddings, pinecone, qdrant, pgvector, chromadb, faiss, chunking dokumen, reranker, hybrid search
---
# Arsitektur RAG (Retrieval-Augmented Generation) Berakurasi Tinggi

Bangun sistem tanya-jawab dokumen berbasis RAG yang akurat, cepat, rendah halusinasi, dan selalu menyertakan sitasi sumber yang dapat diverifikasi.

## 1. Ingestion & Chunking Cerdas
- Jangan memotong teks secara buta di tengah kalimat atau tabel! Gunakan **semantic / structure-aware chunking** (ikuti batas heading Markdown/bab, ukuran ~400–800 token dengan overlap 10–15%).
- Lampirkan **metadata kaya** pada setiap chunk: `doc_id`, `title`, `section_heading`, `page_number`, `updated_at`, dan `access_scope` (wajib untuk filter otorisasi!).
- Prepend konteks dokumen/judul bab di awal tiap chunk (*Contextual Retrieval*) agar chunk pendek tetap bermakna saat berdiri sendiri.

## 2. Hybrid Retrieval + Reranking
- Pencarian vektor saja sering meleset pada kode produk, singkatan, atau nama persis. Gabungkan **Vector Search (dense)** + **BM25/FTS (sparse)** menggunakan **Reciprocal Rank Fusion (RRF)**.
- Ambil top 20–40 kandidat → saring dengan **Cross-Encoder Reranker** menjadi top 5–8 chunk terbaik sebelum masuk ke prompt LLM.
- Terapkan **filter izin (ACL) di level kueri DB** (pre-filtering), bukan setelah LLM menjawab!

## 3. Grounding, Sitasi & Evaluasi
- Instruksikan model menjawab HANYA dari chunk yang diberikan, menyertakan ID sumber `[1]`, dan jujur berkata *"Informasi tidak ditemukan di dokumen"* bila skor relevansi di bawah ambang.
- Evaluasi pipeline dengan dataset uji (20–50 pertanyaan nyata): ukur **Recall@K** (apakah dokumen benar terambil?), **Faithfulness** (apakah jawaban didukung konteks?), dan **Answer Relevancy**.
