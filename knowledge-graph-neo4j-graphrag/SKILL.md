---
name: knowledge-graph-neo4j-graphrag
title: Knowledge Graphs, Neo4j Cypher & GraphRAG Systems
category: ai
weight: 3
summary: Pemodelan Knowledge Graph dengan Neo4j/Cypher dan arsitektur GraphRAG: ontologi entitas-relasi, entity resolution, traversal cepat, dan hybrid retrieval.
triggers: neo4j, cypher, knowledge graph, graphrag, graph database, entity resolution, graph retrieval
---

# Knowledge Graphs, Neo4j Cypher & GraphRAG Systems

Vector RAG standar unggul menjawab pertanyaan lokal dalam 1 paragraf, tetapi gagal pada pertanyaan *multi-hop* (*"Perusahaan mana saja yang terafiliasi dengan direktur X dan pernah menang tender di sektor Y?"*). Knowledge Graph + GraphRAG memecahkan masalah relasi lintas dokumen.

## 1. Pemodelan Ontologi & Cypher yang Sehat
- **Desain Skema Terkendali**: Definisikan daftar tertutup *Node Labels* (`Person`, `Organization`, `Product`, `Regulation`) dan *Relationship Types* (`WORKS_AT`, `OWNS`, `AMENDS`, `DEPENDS_ON`) sebelum ekstraksi LLM berjalan—ekstraksi bebas tanpa ontologi menghasilkan graf berantakan berisi 400 nama relasi sinonim.
- **Entity Resolution (Kunci Mutlak)**: Normalisasi dan gabungkan entitas duplikat (`PT Telkom`, `Telkom Indonesia`, `TLKM`) lewat canonical ID / alias table + embedding similarity sebelum `MERGE` agar graf tidak terfragmentasi.
- **Constraint & Indexing**: Wajib buat `CREATE CONSTRAINT ... IS UNIQUE` pada properti ID setiap label sebelum menjalankan `MERGE` massal (tanpa index, `MERGE` melakukan full label scan O(N²)!).

## 2. Arsitektur Hybrid GraphRAG
1. **Entry Point Discovery**: Temukan entitas jangkar dari query user lewat kombinasi vector index (Neo4j vector index / Qdrant) + full-text index.
2. **Bounded Traversal**: Ekspansi 1–2 hop (`MATCH (e)-[r*1..2]-(n)`) dengan filter tipe relasi dan `LIMIT` ketat agar tidak menarik *supernode* (node dengan 100.000 edge) yang membanjiri konteks LLM!
3. **Provenance Grounding**: Setiap node & edge menyimpan `source_doc_id` dan `chunk_id` sehingga LLM dapat mengutip bukti dokumen asli, bukan hanya klaim graf abstrak.

## 3. Standar Output
- Sertakan skema ontologi, perintah `CREATE CONSTRAINT`/index, query Cypher terparameterisasi (`$param`, anti Cypher injection), serta alur hybrid retrieval Graph + Vector.
