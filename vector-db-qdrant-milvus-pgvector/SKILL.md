---
name: vector-db-qdrant-milvus-pgvector
title: Vector Database Tuning (Qdrant, Milvus, pgvector)
category: data
weight: 3
summary: Optimasi basis data vektor skala juta–miliar: tuning HNSW (M, ef_construction, ef_search), IVF/DiskANN, kuantisasi skalar/biner, pre-filtering, dan arsitektur hybrid search.
triggers: qdrant, milvus, pgvector, hnsw tuning, vector database, binary quantization, diskann, ann index
---

# Vector Database Tuning (Qdrant, Milvus, pgvector)

Default index vektor sering bekerja mulus di 10.000 dokumen, tetapi langsung melambat hingga 2 detik/query atau memakan ratusan GB RAM begitu melewati 5–50 juta vektor. Performa vector DB ditentukan oleh tiga sumbu trade-off: **Recall**, **Latency (QPS)**, dan **Memory Footprint**.

## 1. Memilih Engine Sesuai Skala & Operasional
- **pgvector (`pgvectorscale` / HNSW / DiskANN)**: pilihan terbaik untuk <5–20 juta vektor bila data utama sudah di PostgreSQL dan membutuhkan transaksi ACID, JOIN relasional kuat, dan RBAC baris (RLS) tanpa sinkronisasi dua sistem.
- **Qdrant (Rust)**: unggul untuk latensi ultra-rendah, *payload filtering* terindeks yang sangat efisien (*filterable HNSW*), dukungan bawaan *sparse + dense* (BM25/SPLADE + embedding), *multitenancy* (`is_tenant: true`), serta *binary/scalar quantization* dengan rescoring otomatis.
- **Milvus / Zilliz**: dirancang untuk skala masif (100 juta – miliaran vektor) dengan pemisahan *compute–storage* (S3/MinIO + Pulsar/Kafka + etcd), dukungan GPU index (CAGRA), dan *DiskANN*.

## 2. Parameter Kunci HNSW & Estimasi RAM
Rumus estimasi RAM indeks HNSW (FP32):
`RAM_HNSW ≈ N × (dim × 4 + M × 8) × 1.3` (overhead struktur graf)
Contoh: 10 juta vektor, `dim=1536`, `M=16` → `10M × (6144 + 128) × 1.3 ≈ 81.5 GB RAM`!
- **`M` (16–32)**: jumlah koneksi per node graf. Lebih besar = recall lebih tinggi pada dimensi tinggi, tapi RAM & waktu build naik.
- **`ef_construction` (100–256)**: ukuran daftar kandidat saat membangun graf. Naikkan untuk kualitas graf lebih baik (hanya berdampak saat indexing).
- **`ef_search` (64–256)**: parameter runtime per query — tuas utama antara recall (mis. 0.95 → 0.99) dan latensi.

## 3. Kuantisasi & Kompresi Memori (Wajib di Skala Besar)
- **Scalar Quantization (INT8)**: memotong RAM 4× (81 GB → ~20 GB) dengan kehilangan recall <1% jika dikombinasikan dengan **oversampling 2× + rescoring** menggunakan vektor asli dari disk (NVMe mmap).
- **Binary Quantization (1-bit)**: memotong RAM hingga **32×** dan mempercepat jarak Hamming dengan instruksi SIMD! Sangat efektif untuk embedding berdimensi tinggi (`dim >= 1024`, seperti OpenAI/Cohere/BGE-M3) dengan oversampling 3–4× + rescoring.

## 4. Perangkap Filtering & Multitenancy
```sql
-- pgvector: pastikan index HNSW dibuat + cek iterative scan (pgvector >= 0.8) untuk filter selektif!
CREATE INDEX idx_docs_emb ON documents USING hnsw (embedding vector_cosine_ops)
  WITH (m = 16, ef_construction = 128);
SET hnsw.ef_search = 100;
SET hnsw.iterative_scan = relaxed_order; -- Mencegah hasil kosong saat WHERE tenant_id = X sangat selektif!
```
- **Post-Filtering Disaster**: mencari top-10 vektor dulu lalu memfilter `WHERE tenant_id = 'A'` menghasilkan 0–2 baris jika tenant A hanya 1% dari total data. Pastikan memakai **Pre-filtering / Filterable HNSW** (indeks payload di Qdrant, `iterative_scan` di pgvector 0.8+, atau partisi per tenant besar).
- **Hindari 1 Koleksi per Tenant**: membuat 10.000 koleksi terpisah menghancurkan memori metadata. Gunakan 1 koleksi dengan `tenant_id` payload index (`is_tenant: true` di Qdrant / partition key di Milvus).

## 5. Standar Output
Berikan kalkulasi RAM & disk (FP32 vs INT8 vs Binary), konfigurasi skema koleksi + payload index + HNSW parameters, strategi hybrid dense+sparse, dan skrip benchmark recall@10 vs P99 latency terhadap *exact brute-force search*.
