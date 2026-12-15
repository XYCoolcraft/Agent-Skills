---
name: recommendation-systems-two-tower
title: Recommendation Systems: Two-Tower, ALS, Ranking & Cold-Start
category: ai
weight: 3
summary: Arsitektur sistem rekomendasi skala produksi: funnel retrieval-ranking-reranking, Two-Tower neural retrieval, Implicit ALS/BPR, LightGBM/DCN-v2 ranker, dan mitigasi cold-start & popularity bias.
triggers: recommendation system, two tower, collaborative filtering, als implicit, recsys, cold start, ranking model, ndcg recsys
---

# Recommendation Systems: Two-Tower, ALS, Ranking & Cold-Start

Sistem rekomendasi produksi (e-commerce, feed konten, marketplace) tidak pernah mengandalkan satu model tunggal untuk menilai jutaan item per request. Arsitektur standar industri menggunakan **Multi-Stage Funnel** untuk menyeimbangkan latensi (<100 ms), relevansi personal, dan tujuan bisnis.

## 1. Arsitektur 4-Tahap (Multi-Stage Funnel)
1. **Candidate Generation / Retrieval** (jutaan → ~500 kandidat, <20 ms): gabungkan beberapa sumber kandidat (*multi-channel retrieval*) — Two-Tower ANN, Item-to-Item Co-visitation/ALS, Trending/Popularity per kategori, dan Konten serupa.
2. **Pre-Ranking / Filtering** (~500 → ~100): buang item *out-of-stock*, sudah dibeli/ditonton, atau terblokir kebijakan.
3. **Heavy Ranking** (~100 → ~30, <40 ms): model kaya fitur lintas interaksi (*cross-features* user×item×konteks) seperti **LightGBM / CatBoost**, **DCN-v2**, atau **DeepFM** memprediksi probabilitas multi-tugas: $P(	ext{click})$, $P(	ext{add\_to\_cart})$, $P(	ext{purchase})$.
   $$	ext{Score}(u, i) = w_1 \hat{p}_{	ext{click}} + w_2 \hat{p}_{	ext{cart}} + w_3 (\hat{p}_{	ext{buy}} 	imes 	ext{margin}_i)$$
4. **Re-Ranking & Business Rules** (~30 → 10–20 final): terapkan **MMR (Maximal Marginal Relevance)** atau *Determinantal Point Processes (DPP)* untuk diversitas kategori/seller, *exploration* ($\epsilon$-greedy / Thompson Sampling), serta *slot boosting* item baru.

## 2. Two-Tower Model & Sampling Bias Correction
Arsitektur Two-Tower memisahkan *User Tower* $u = f_	heta(x_u)$ dan *Item Tower* $v = g_\phi(x_i)$ sehingga skor dihitung cepat via dot product $\langle u, v angle$ di Vector DB.
- **In-Batch Negative LogQ Correction (Kritis!)**: saat melatih dengan *in-batch negatives*, item populer muncul jauh lebih sering sebagai negatif sehingga model menghukum item populer secara berlebihan. Terapkan koreksi probabilitas sampling $Q(i)$ pada logit:
  $$s'(u, i) = \langle u, v_i angle - \log Q(i)$$
- **Implicit Feedback (ALS / BPR)**: untuk data tanpa rating eksplisit (klik, view, durasi tonton), gunakan kepercayaan berbobot $c_{ui} = 1 + lpha r_{ui}$ pada **Implicit ALS** (`implicit` library) sebagai baseline cepat sebelum membangun neural Two-Tower.

## 3. Menangani Cold-Start & Data Leakage
- **Item Cold-Start**: masukkan fitur konten (embedding teks judul/deskripsi + gambar + kategori + harga) ke *Item Tower* sehingga item baru langsung punya vektor tanpa butuh riwayat interaksi; alokasikan 5–10% *exploration slot* untuk mengumpulkan sinyal awal.
- **User Cold-Start**: pakai sinyal kontekstual (lokasi, perangkat, jam, sumber referral) + *session-based sequence* (item yang baru diklik 3 menit terakhir via GRU4Rec/SASRec).
- **Time-Based Split (Wajib)**: JANGAN pernah memakai random split! Latih pada hari $[1..T-7]$, validasi pada $[T-6..T-3]$, uji pada $[T-2..T]$ agar tidak terjadi *future leakage*.

## 4. Evaluasi Offline vs Online
- **Offline**: `Recall@50` (untuk Retrieval), `NDCG@10`, `MAP@10`, `AUC/GAUC` (Group AUC per user, jauh lebih berkorelasi dengan CTR online daripada global AUC!), serta metrik **Catalog Coverage** & **Novelty** untuk mendeteksi *filter bubble*.
- **Online (A/B Test)**: pantau CTR, Conversion Rate, GMV/user, *Long-term Retention*, dan guardrail latensi P99.

## 5. Standar Output
Berikan desain funnel 4-tahap sesuai skala item/user, skema fitur user/item/konteks, kode training Two-Tower (dengan LogQ correction) atau Implicit ALS + LightGBM ranker, serta skrip evaluasi time-split GAUC & NDCG@K.
