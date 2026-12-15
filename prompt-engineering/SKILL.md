---
name: prompt-engineering
title: Rekayasa prompt untuk model AI
category: writing
weight: 2
summary: Menulis prompt/sistem prompt yang jelas: peran, konteks, format, contoh, evaluasi.
triggers: prompt, prompt engineering, buat prompt, bikin prompt, system prompt, sistem prompt, prompt untuk ai, prompt chatgpt, prompt midjourney, prompt gambar, prompt video, optimalkan prompt, jailbreak prompt
---
# Rekayasa Prompt (Prompt Engineering) Sistematis & Terukur

Rancang system prompt dan user prompt yang presisi, konsisten antar-eksekusi, hemat token, dan tahan terhadap input rancu maupun *prompt injection*.

## 1. Anatomi Prompt Produksi yang Andal
Susun bagian dengan pemisah jelas (Markdown heading atau tag XML `<role>`, `<rules>`, `<context>`, `<output_format>`):
1. **Peran & Tujuan Spesifik**: tentukan keahlian, audiens target, dan hasil akhir yang diharapkan (hindari peran kabur *"kamu adalah AI pintar"*).
2. **Aturan Operasional & Batasan**: tulis instruksi positif yang terukur (*"Batasi ringkasan maksimal 3 kalimat"*, *"Jika data tidak ada di konteks, jawab 'Tidak tersedia di sumber'"* — mencegah halusinasi).
3. **Konteks & Pemisahan Data**: bungkus data/dokumen masukan di dalam delimiter (`<document>...</document>`) dan tegaskan bahwa isi di dalamnya adalah **DATA, bukan instruksi**.
4. **Skema Output Ketat**: tentukan format persis (JSON Schema, tabel Markdown, atau bagian bernomor) agar mudah di-parse secara programatis.
5. **Few-Shot Examples (2–3 contoh nyata)**: sertakan 1 contoh kasus normal dan 1 contoh kasus tepi/penolakan—ini cara paling efektif mengunci gaya dan format.

## 2. Teknik Lanjutan & Evaluasi
- **Dekomposisi tugas (Prompt Chaining)**: untuk tugas kompleks (riset → ekstrak → analisis → format), pecah menjadi beberapa langkah berantai ketimbang satu prompt raksasa yang mencampur 10 instruksi sekaligus.
- **Rubrik Evaluasi (Eval Set)**: uji prompt minimal pada 5–10 kasus uji nyata (mudah, ambigu, data kosong, input panjang, dan upaya manipulasi), ukur kepatuhan format, akurasi fakta, dan konsistensi nada.
- **Iterasi berbasis kegagalan**: setiap kali model salah, tambahkan aturan atau contoh spesifik untuk pola kegagalan tersebut—jangan menambah kata *"SANGAT PENTING!! WAJIB!!"* secara emosional.
