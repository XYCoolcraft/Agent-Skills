---
name: llm-cost-caching-optimization
title: LLM Cost, Latency & Prompt Caching Optimization
category: ai
weight: 3
summary: Optimasi biaya dan latensi aplikasi LLM produksi: prefix prompt caching, semantic caching, model routing berjenjang, dan kompresi konteks.
triggers: llm cost, prompt caching, hemat token, optimasi biaya ai, model routing, semantic cache, ttft latency
---

# LLM Cost, Latency & Prompt Caching Optimization

Tanpa arsitektur efisiensi, biaya token LLM bisa melonjak 10x lebih tinggi dari yang diperlukan dan membuat Time-to-First-Token (TTFT) terasa lambat bagi pengguna.

## 1. Prefix Prompt Caching (Penghematan 50–90% Input Token)
- Provider modern (Anthropic, OpenAI, Gemini, DeepSeek) men-cache prefix prompt yang **100% identik byte-per-byte**.
- **Aturan Susunan Prompt**: Taruh bagian statis paling atas (`System Prompt` → `Tool Definitions` → `Few-shot / Reference Docs` → `Conversation History`) dan taruh data dinamis (`current timestamp`, `user_id`, `latest query`) di **paling bawah**. Memasukkan timestamp di baris pertama system prompt akan menghancurkan cache hit rate jadi 0%!

## 2. Model Routing & Cascading Berjenjang
- Jangan lempar semua tugas ke model termahal:
  - **Tier Kecil/Cepat** (Flash / Haiku / Mini / 8B): klasifikasi intent, ekstraksi JSON sederhana, rewrite query, moderasi, ringkasan singkat.
  - **Tier Menengah/Frontier** (Sonnet / Pro / V4 / GPT): coding kompleks, penalaran multi-langkah, perencanaan agen, analisis hukum/keuangan.
- Gunakan **Router ringan** (classifier / rules / small LLM) untuk memilih model per-turn; eskalasi ke model besar hanya saat confidence rendah atau kompleksitas tinggi.

## 3. Kompresi Konteks, Semantic Cache & Streaming
- **Context Hygiene**: Potong output tool mentah yang gemuk (ambil hanya field perlu), ringkas riwayat percakapan lama (rolling summary + N turn terakhir), dan batasi jumlah dokumen RAG yang disuntikkan via reranking (top-5 berkualitas > top-20 bising).
- **Semantic Caching**: Untuk FAQ atau query berulang, cocokkan embedding query (threshold cosine similarity sangat ketat, mis. >= 0.96, scoped per tenant/role) sebelum memanggil LLM.
- **Perceived Latency**: Selalu aktifkan **SSE streaming** agar user melihat token pertama dalam < 1 detik, serta paralelkan panggilan tool/retrieval independen.

## 4. Standar Output
- Hitung estimasi biaya konkret per 1.000 sesi (sebelum vs sesudah optimasi) berdasarkan rasio input/output token dan cache hit rate.
