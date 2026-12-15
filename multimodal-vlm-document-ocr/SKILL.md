---
name: multimodal-vlm-document-ocr
title: Multimodal VLM Document Intelligence & Structured OCR
category: ai
weight: 3
summary: Ekstraksi dokumen kompleks (invoice, faktur pajak, tabel, scan PDF, grafik) dengan VLM + OCR: DPI optimal, schema grounding, dan verifikasi silang.
triggers: vlm ocr, document intelligence, ekstraksi invoice, scan pdf ke json, faktur pajak ocr, table extraction pdf, multimodal document
---

# Multimodal VLM Document Intelligence & Structured OCR

Dokumen bisnis nyata (faktur pajak, kwitansi foto HP miring, laporan keuangan multi-tabel, formulir tulisan tangan) sering gagal pada parser PDF teks biasa. Kombinasikan rasterisasi presisi, VLM terstruktur, dan verifikasi deterministik.

## 1. Pra-Pemrosesan Gambar & PDF (Penentu Akurasi #1)
- Render halaman PDF ke PNG pada **150–250 DPI** (terlalu rendah → angka `3/8` & `5/6` tertukar; terlalu tinggi → token gambar boros tanpa kenaikan akurasi).
- Untuk foto kamera (struk/KTP/resi): lakukan auto-orientasi EXIF, koreksi kemiringan (*deskew*), dan crop margin kosong sebelum dikirim ke VLM.
- Untuk dokumen panjang (20–100 halaman): jalankan klasifikasi halaman cepat terlebih dahulu (model kecil/murah) untuk menandai halaman mana yang berisi tabel/lampiran target sebelum menjalankan ekstraksi detail.

## 2. Ekstraksi Terstruktur & Anti-Halusinasi
- Wajib gunakan **Structured Output (JSON Schema)** dengan field eksplisit `null` bila nilai tidak tertulis di dokumen (instruksikan keras: *"JANGAN pernah menebak atau melengkapi angka yang buram/tidak terlihat — isi null dan tandai needs_review: true"*).
- Minta model menyertakan `raw_text` verbatim berdampingan dengan nilai ternormalisasi (`date_iso`, `amount_numeric`, `currency`) agar mudah diaudit.

## 3. Verifikasi Matematis & Human-in-the-Loop
- **Cross-Check Deterministik (Wajib untuk Keuangan)**: Verifikasi `sum(line_items.total) == subtotal`, `subtotal + ppn - diskon == grand_total`, format NPWP/tanggal valid, dan duplikasi nomor invoice.
- Setiap dokumen yang gagal uji aritmetika atau punya confidence rendah otomatis masuk antrean review manusia dengan sorotan field yang bermasalah.

## 4. Standar Output
- Berikan pipeline Python/Node lengkap (PDF → gambar → VLM JSON Schema → validator aritmetika), serta pola penanganan dokumen multi-halaman yang tabelnya terpotong lintas halaman.
