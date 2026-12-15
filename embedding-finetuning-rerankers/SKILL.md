---
name: embedding-finetuning-rerankers
title: Embedding Model Fine-Tuning & Cross-Encoder Rerankers
category: ai
weight: 3
summary: Meningkatkan recall & precision retrieval domain spesifik: contrastive learning (InfoNCE/MNRL), Matryoshka Representation Learning, hard negative mining, dan reranker BGE/Cohere/ColBERT.
triggers: embedding fine tuning, reranker, cross encoder, matryoshka embedding, hard negative mining, sentence transformers, colbert
---

# Embedding Model Fine-Tuning & Cross-Encoder Rerankers

Model embedding umum (*off-the-shelf*) sering gagal pada jargon medis, hukum Indonesia, kode internal, atau katalog SKU karena menganggap istilah berbeda namun mirip permukaan sebagai sinonim. Fine-tuning bi-encoder + memasang reranker dua tahap adalah cara paling efektif (dan murah) untuk melompatkan *Recall@10* dan *NDCG@5* sebesar 15–35%.

## 1. Arsitektur Retrieval Multi-Tahap
1. **Tahap 1 — Candidate Generation (Bi-Encoder + BM25 Hybrid)**: mengambil top-50 s.d. top-100 kandidat dalam <20 ms. Bi-encoder menghitung vektor query dan dokumen secara terpisah (bisa di-index di ANN).
2. **Tahap 2 — Reranking (Cross-Encoder / Late Interaction)**: membaca pasangan `(query, document)` bersama-sama melalui *full self-attention* (mis. `bge-reranker-v2-m3`, `jina-reranker-v2`, Cohere Rerank) atau *MaxSim* level token (**ColBERTv2**), lalu menyaring top-5 s.d. top-10 untuk konteks LLM. Latensi 50 dokumen di GPU ~15–40 ms.

## 2. Fine-Tuning Embedding dengan Contrastive Learning
Gunakan `sentence-transformers` v3+ dengan **MultipleNegativesRankingLoss (InfoNCE)**:
$$\mathcal{L} = -\log rac{\exp(	ext{sim}(q_i, d_i^+) / 	au)}{\exp(	ext{sim}(q_i, d_i^+) / 	au) + \sum_{j 
eq i} \exp(	ext{sim}(q_i, d_j^-) / 	au)}$$
- **Hard Negative Mining (Kunci Lonjakan Kualitas)**: *in-batch random negatives* terlalu mudah. Ambil top-20 dokumen hasil BM25 atau embedding awal yang **bukan** jawaban benar sebagai *hard negatives*, lalu saring *false negatives* (dokumen yang sebenarnya relevan!) menggunakan ambang skor cross-encoder (mis. buang negatif jika skor cross-encoder > 0.85 × skor positif, atau teknik *margin-based filtering*).
- **Matryoshka Representation Learning (MRL)**: latih loss secara simultan pada dimensi terpotong `[768, 512, 256, 128, 64]`. Hasilnya, vektor dapat dipotong ke 256 dimensi (hemat storage & RAM 3×) dengan kehilangan NDCG <1–2%.

## 3. Contoh Pipeline Training (`sentence-transformers` v3)
```python
from sentence_transformers import SentenceTransformer, SentenceTransformerTrainer, losses
from sentence_transformers.training_args import SentenceTransformerTrainingArguments

model = SentenceTransformer("BAAI/bge-m3")
base_loss = losses.CachedMultipleNegativesRankingLoss(model, mini_batch_size=16)  # GradCache untuk batch besar!
loss = losses.MatryoshkaLoss(model, base_loss, matryoshka_dims=[1024, 512, 256, 128])

args = SentenceTransformerTrainingArguments(
    output_dir="./bge-m3-legal-id", num_train_epochs=2,
    per_device_train_batch_size=128, learning_rate=2e-5, warmup_ratio=0.1,
    bf16=True, eval_strategy="steps", eval_steps=200
)
```
- **GradCache (`CachedMultipleNegativesRankingLoss`)**: memungkinkan *effective batch size* 256–1024 di satu GPU 24 GB tanpa OOM—kritis karena InfoNCE sangat bergantung pada jumlah negatif per batch.

## 4. Evaluasi & Failure Modes
- **Metrik Wajib**: `Recall@5`, `Recall@20`, `MRR@10`, dan `NDCG@10` pada *golden query set* nyata (minimal 200–500 kueri dengan label relevansi berjenjang 0/1/2).
- **Asymmetric Query/Passage Prefix**: model seperti E5 (`query: `, `passage: `) atau Nomic (`search_query: `, `search_document: `) wajib memakai prefix identik saat training dan inferensi; melupakannya menjatuhkan akurasi drastis.
- **Re-indexing Cost**: setiap kali model embedding berubah, **seluruh korpus wajib di-re-embed** (vektor lama tidak kompatibel dengan ruang vektor baru). Simpan `embedding_model_version` di metadata koleksi untuk migrasi *blue-green* tanpa downtime.

## 5. Standar Output
Berikan desain dataset pasangan `(query, positive, hard_negatives)`, skrip mining & filtering hard negatives, kode training MRL + GradCache, strategi integrasi reranker, dan skrip benchmark `InformationRetrievalEvaluator`.
