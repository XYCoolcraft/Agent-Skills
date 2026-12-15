---
name: ocr-handwriting-trocr-paddleocr
title: Dedicated OCR, Handwriting Recognition (HTR) & Layout Engines
category: ai
weight: 3
summary: Pipeline OCR & pengenalan tulisan tangan berpresisi tinggi: PaddleOCR/Surya/TrOCR, dekoding CTC vs Seq2Seq, deskew/dewarping OpenCV, parsing tabel, dan evaluasi CER/WER/NED.
triggers: paddleocr, trocr, handwriting recognition, htr, ocr pipeline, ctc decoding, deskew ocr, surya ocr
---

# Dedicated OCR, Handwriting Recognition (HTR) & Layout Engines

Meskipun VLM besar mampu membaca dokumen, untuk pemrosesan jutaan struk, KTP, formulir tulisan tangan, atau arsip sejarah dengan biaya sepersepuluh dan latensi <100 ms per halaman (serta bounding box eksak per kata tanpa halusinasi!), **pipeline OCR/HTR khusus** tetap menjadi standar industri.

## 1. Arsitektur Modular 4-Tahap (Jangan Lewatkan Pra-Pemrosesan!)
1. **Image Restoration & Geometric Normalization**:
   - **Orientation & Deskew**: koreksi rotasi 0/90/180/270° (classifier sudut) + kemiringan halus ($\pm 15^\circ$) dengan *Hough Transform / Projection Profile*.
   - **Illumination & Dewarping**: atasi bayangan dan kertas melengkung menggunakan *CLAHE* / *adaptive Sauvola thresholding* (HANYA untuk engine klasik seperti Tesseract; **JANGAN lakukan binarisasi keras sebelum deep OCR seperti PaddleOCR/TrOCR** karena menghilangkan informasi gradasi anti-aliasing!).
2. **Layout Analysis & Reading Order**: deteksi blok `Title`, `Paragraph`, `Table`, `Figure`, `Header/Footer` (**DocLayout-YOLO** / **Surya Layout** / **PP-Structure**) untuk menjaga urutan baca multi-kolom (XY-Cut algorithm).
3. **Text Detection (Line/Word Localization)**: **DBNet++ (PaddleOCR)** atau **CRAFT** untuk menemukan poligon teks miring/melengkung (*rotated/curved text*).
4. **Text Recognition (Printed vs Handwriting)**:
   - **Teks Cetak & Struk (Cepat)**: **SVTR / CRNN + CTC Loss** (PaddleOCR PP-OCRv4) — sangat cepat di CPU/edge, zero hallucination urutan karakter.
   - **Tulisan Tangan (HTR) & Teks Historis/Rusak**: **TrOCR** (Vision Transformer encoder + RoBERTa/BART autoregressive decoder) atau **PARSeq** — memanfaatkan konteks bahasa untuk membedakan huruf sambung ambigu.

## 2. Fine-Tuning OCR/HTR untuk Font & Tulisan Tangan Lokal
- **Synthetic Pretraining**: hasilkan 50.000+ crop baris teks sintetis (`TRDG` / Pillow + `albumentations`: *motion blur, ink bleed, JPEG artifacts, background paper texture, cursive fonts*) sebelum fine-tuning pada 1.000–5.000 baris tulisan tangan nyata berlabel.
- **CTC vs Attention Decoder Trade-off**: CTC jauh lebih tahan terhadap angka acak (NIK, nomor rekening, kode SKU) karena tidak "mengarang" angka berdasarkan bias bahasa, sedangkan TrOCR/Seq2Seq unggul pada kalimat bahasa alami yang rusak. **Tips Produksi**: gunakan **model/beam tanpa bias bahasa** khusus untuk field numerik/ID, dan validasi dengan *checksum/regex* (mis. NIK 16 digit, format tanggal).

## 3. Parsing Tabel & Post-Processing Terstruktur
- Untuk tabel rumit (*merged cells, borderless*), gunakan **Table Transformer (TATR)** atau **PP-Structure SLANet** untuk merekonstruksi struktur HTML `<table><tr><td rowspan/colspan>`, lalu isi teks tiap sel dari hasil deteksi kata berdasarkan IoU spasial.
- **Confidence-Based Routing**: setiap kata/field wajib membawa skor kepercayaan OCR (`conf`). Field kritis dengan `conf < 0.85` atau gagal validasi aturan bisnis (mis. `subtotal + ppn != total`) otomatis dikirim ke antrean verifikasi manusia atau eskalasi ke VLM.

## 4. Evaluasi & Failure Modes
- **Metrik Wajib**: **CER (Character Error Rate)**, **WER**, **1 - NED (Normalized Edit Distance)**, serta **Exact Field Match** (untuk KTP/invoice/formulir).
- **Crop Terlalu Ketat**: memotong bounding box tepat di piksel huruf memutus ekor huruf (`g, y, p, j`) dan menjatuhkan akurasi HTR; selalu tambahkan padding 8–15% di sekitar box baris teks sebelum masuk TrOCR/SVTR.

## 5. Standar Output
Berikan desain pipeline 4-tahap sesuai jenis dokumen, skrip Python (`PaddleOCR`/`Surya`/`TrOCR` + OpenCV deskew), strategi *confidence routing* + validasi checksum, serta skrip evaluasi CER/Field Exact Match.
