---
name: nlp-text-extraction-ner
title: NLP, Named Entity Recognition & Structured Extraction
category: ai
weight: 3
summary: Ekstraksi informasi teks & NLP multibahasa (ID/EN): NER, klasifikasi teks, normalisasi bahasa informal Indonesia, dan ekstraksi terstruktur.
triggers: ner, named entity, text classification, klasifikasi teks, sentiment analysis, indobert, ekstraksi teks, nlp
---

# NLP, Named Entity Recognition & Structured Extraction

Pilih pendekatan NLP yang paling proporsional: jangan melatih model deep learning jika regex/lookup deterministik cukup, dan jangan bayar LLM mahal per baris jika fine-tuned encoder kecil (IndoBERT/DeBERTa/SetFit) menyelesaikan jutaan dokumen dalam hitungan detik.

## 1. Memilih Arsitektur Sesuai Skala
- **Rules + Lexicon / Fuzzy Match**: Kode produk, nominal rupiah, nomor dokumen baku, NIK/NPWP.
- **Small Encoder / Classical ML (TF-IDF + Linear/LightGBM, IndoBERT, XLM-RoBERTa, GLiNER, SetFit)**: Klasifikasi sentimen/tiket/spam dan NER bervolume tinggi (> 100k teks/hari) dengan latensi < 20ms dan biaya nyaris nol.
- **LLM Structured Outputs (JSON Schema)**: Dokumen panjang tidak terstruktur, variasi format ekstrem, atau tugas yang membutuhkan penalaran konteks lintas paragraf.

## 2. Tantangan Khusus Teks Bahasa Indonesia
- Teks media sosial/chat Indonesia penuh singkatan & slang (`yg`, `gak`/`ga`/`tdk`, `bgt`, `otw`, `dgn`, reduplikasi `barang2`, campur kode ID-EN-daerah).
- **Hati-hati Stemming/Stopword**: Jangan hapus kata negasi (`tidak`, `bukan`, `belum`, `jangan`) pada analisis sentimen/intent—menghapus `tidak` mengubah *"tidak puas"* menjadi *"puas"*!
- Evaluasi **Class Imbalance**: Gunakan **Macro-F1** dan **PR-AUC** (bukan Accuracy) serta Confusion Matrix per kelas. Untuk NER, wajib gunakan **Entity-level F1 (`seqeval`)** (BIO/BILOU tagging), bukan token-level accuracy.

## 3. Validasi & Normalisasi Pasca-Ekstraksi
- Setiap entitas yang diekstrak wajib dinormalisasi (tanggal → ISO 8601, mata uang → integer IDR, nomor telepon → E.164 `+62...`) dan diberi `confidence` + `evidence_span` agar mudah diaudit manusia (*human-in-the-loop* untuk skor di bawah ambang).

## 4. Standar Output
- Berikan pipeline preprocessing yang aman terhadap negasi, kode training/inference atau skema ekstraksi terstruktur, serta metrik evaluasi entity/class-level yang benar.
