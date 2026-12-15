---
name: search-engine-elasticsearch-meili
title: Search Engineering (Elasticsearch, OpenSearch & Meilisearch)
category: code
weight: 3
summary: Perancangan sistem pencarian full-text & hybrid: mapping/analyzer, typo tolerance, faceting, ranking relevance, dan zero-downtime reindex.
triggers: elasticsearch, opensearch, meilisearch, typesense, full-text search, bm25, hybrid search, algolia
---

# Search Engineering (Elasticsearch, OpenSearch & Meilisearch)

Query `LIKE '%keyword%'` di SQL tidak punya relevansi, gagal menangani typo, dan melumpuhkan database pada tabel besar. Bangun search index terpisah yang dioptimalkan untuk relevansi dan latensi sub-50ms.

## 1. Memilih Engine yang Tepat
- **Postgres `tsvector` + `pg_trgm`**: Cukup untuk < 1–5 juta dokumen dengan kebutuhan filter sederhana tanpa infrastruktur tambahan.
- **Meilisearch / Typesense**: Ideal untuk search-as-you-type e-commerce/SaaS dengan typo-tolerance otomatis, setup cepat, dan filter/facet responsif.
- **Elasticsearch / OpenSearch**: Wajib untuk skala puluhan/ratusan juta dokumen, analitik log, custom analyzer bahasa kompleks, atau hybrid BM25 + dense vector (`kNN`).

## 2. Desain Index, Analyzer & Relevansi
- **Mapping Eksplisit**: Matikan dynamic mapping liar di produksi. Pisahkan field `text` (dianalisis untuk full-text) dan `keyword` (exact match untuk filter, sort, dan facet).
- **Bahasa Indonesia & Sinonim**: Terapkan lowercase, asciifolding, stopword yang hati-hati (jangan hapus kata penting produk), dan kamus sinonim domain (`hp` ↔ `smartphone`, `laptop` ↔ `notebook`).
- **Ranking Signals**: Gabungkan skor teks (BM25 dengan field boosting: `title^3`, `brand^2`, `description^1`) dengan sinyal bisnis (popularitas, ketersediaan stok, rating, recency decay) agar produk kosong tidak muncul di peringkat 1.
- **Hybrid Search**: Gabungkan lexical BM25 + semantic vector menggunakan **Reciprocal Rank Fusion (RRF)** agar query kode SKU tepat (BM25) maupun query deskriptif natural (vector) sama-sama akurat.

## 3. Sinkronisasi & Zero-Downtime Reindexing
- Jangan menulis ke search engine secara sinkron di tengah transaksi database utama; gunakan Transactional Outbox / CDC (Debezium) / worker queue agar kegagalan search engine tidak menggagalkan checkout.
- **Alias Swap Pattern**: Aplikasi selalu membaca/menulis lewat alias (`products_live`). Saat mengubah mapping, buat `products_v2`, backfill, sinkronkan delta, lalu swap alias secara atomik.

## 4. Standar Output
- Sertakan konfigurasi mapping/settings konkret, query pencarian ber-facet, serta strategi evaluasi relevansi (MRR/NDCG@10 pada 20–50 query uji).
