---
name: synthetic-data-distillation
title: Synthetic Data Generation & Knowledge Distillation
category: ai
weight: 3
summary: Pipeline pembuatan data sintetis berkualitas tinggi & distilasi model frontier ke model kecil (3B–14B): Evol-Instruct, rejection sampling, deduplikasi semantik, dan pencegahan model collapse.
triggers: synthetic data, knowledge distillation, data sintetis, evol instruct, rejection sampling, model collapse, teacher student llm
---

# Synthetic Data Generation & Knowledge Distillation

Melatih atau melakukan fine-tuning model kecil (Llama-3-8B, Qwen2.5-7B/14B) menggunakan data sintetis hasil distilasi model frontier memungkinkan penurunan biaya inferensi 10–30× dengan mempertahankan 90–98% akurasi tugas spesifik—asalkan data sintetisnya **terverifikasi, beragam, dan bebas kontaminasi**.

## 1. Paradigma Pembuatan Data Sintetis
- **Seed-Driven Self-Instruct & Persona Hub**: mulai dari 200–1.000 *seed examples* nyata dari produksi (atau taksonomi persona + skenario domain) agar distribusi tidak kolaps menjadi frasa klise LLM.
- **Evol-Instruct (Depth & Breadth Evolution)**: tingkatkan kompleksitas prompt secara bertahap (tambah kendala, penalaran multi-langkah, *edge case*, format sulit) sambil menjaga validitas domain.
- **Rejection Sampling / Best-of-N dengan Verifier Deterministik**: untuk kode, SQL, matematika, atau ekstraksi JSON, hasilkan $N=4	ext{–}16$ kandidat dari *teacher model* pada temperatur $0.7	ext{–}0.9$, lalu **hanya simpan** kandidat yang lolos eksekusi nyata (unit test lulus, query SQL benar, hasil matematika cocok).
- **Distilasi Penalaran (CoT / Reasoning Traces)**: rekam *thought trace* + jawaban akhir dari model reasoning besar; pastikan trace dipangkas dari *loop* berulang dan selaras dengan jawaban akhir.

## 2. Pipeline Kurasi & Filtrasi (Kualitas > Kuantitas)
1.000 sampel terkurasi ketat hampir selalu mengalahkan 50.000 sampel sintetis mentah. Terapkan 4 gerbang filtrasi:
1. **Validasi Format & Verifikasi Eksekusi**: cek skema JSON, sintaks kode, panjang minimum/maksimum, dan bahasa target.
2. **Deduplikasi Eksak & Semantik**: MinHash LSH (n-gram Jaccard > 0.8) + *embedding clustering* (cosine similarity > 0.92 dalam klaster yang sama) untuk membuang pengulangan template.
3. **Decontamination (Wajib)**: pastikan tidak ada kebocoran n-gram (13-gram overlap) atau kemiripan semantik tinggi terhadap *hold-out test set* / benchmark evaluasi.
4. **LLM-as-Judge / Reward Model Scoring**: nilai tiap pasangan `(prompt, response)` pada rubrik 1–5 (akurasi faktual, kepatuhan instruksi, naturalness); buang skor <4 dan audit manual 50–100 sampel acak.

## 3. Mencegah Model Collapse & Bias Teacher
- **Model Collapse**: melatih berulang kali pada output sintetis murni tanpa data nyata memangkas *tail distribution* dan membuat gaya bahasa menjadi homogen/robotik. **Aturan**: campurkan minimal 20–40% data nyata terkurasi + data *replay* instruksi umum agar model tidak mengalami *catastrophic forgetting*.
- **Kepatuhan Lisensi**: verifikasi *Terms of Service* model teacher sebelum distilasi komersial (gunakan model berlisensi permisif seperti Qwen2.5-72B, Llama-3.3-70B, DeepSeek-V3/R1, atau Mistral Large bila lisensi API tertutup melarang distilasi kompetitif).
- **Batch API & Biaya**: gunakan Batch API (diskon 50%) atau self-hosted vLLM untuk generasi skala besar dengan *checkpointing* per-chunk JSONL agar resumable.

## 4. Arsitektur Pipeline (Distilabel / Curator)
```python
# Pola verifikasi rejection sampling deterministik
def filter_sql_candidate(question: str, sql: str, db_conn, expected_res) -> bool:
    try:
        actual = db_conn.execute(sql).fetchall()
        return sorted(actual) == sorted(expected_res)
    except Exception:
        return False
```

## 5. Standar Output
Berikan desain taksonomi seed & diversitas, skrip pipeline generasi + verifier deterministik (JSONL resumable), konfigurasi deduplikasi & decontamination, estimasi biaya token teacher, dan rencana evaluasi student vs teacher.
