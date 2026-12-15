---
name: computer-vision-opencv-yolo
title: Computer Vision & Real-Time Detection (OpenCV & YOLO)
category: ai
weight: 3
summary: Pipeline Computer Vision produksi: preprocessing OpenCV, deteksi/segmentasi YOLO/RT-DETR, tracking, kalibrasi, dan akselerasi ONNX/TensorRT.
triggers: opencv, yolo, object detection, computer vision, image segmentation, onnx runtime, tensorrt, ocr pipeline
---

# Computer Vision & Real-Time Detection (OpenCV & YOLO)

Model CV yang tampak akurat di notebook sering gagal di kamera nyata karena perubahan pencahayaan, motion blur, sudut kamera berbeda, atau bottleneck preprocessing CPU.

## 1. Pipeline Data & Preprocessing Bersih
- Perhatikan **Color Space**: OpenCV membaca gambar dalam format **BGR**, sementara PyTorch/PIL/YOLO umumnya mengharapkan **RGB**. Lupa konversi `cv2.cvtColor(img, cv2.COLOR_BGR2RGB)` adalah sumber degradasi akurasi paling sering.
- Gunakan **Letterbox resize** (mempertahankan aspect ratio + padding) daripada stretch paksa agar objek tidak terdistorsi.
- Hindari data leakage: split train/val/test berdasarkan **video/kamera/sesi**, bukan frame acak dari video yang sama (frame berdekatan nyaris identik sehingga skor val menipu).

## 2. Deteksi, Tracking & Post-Processing
- **Confidence & NMS Tuning**: Kalibrasi `conf` threshold berdasarkan kurva Precision-Recall sesuai biaya False Positive vs False Negative domain (mis. keamanan pabrik butuh Recall tinggi).
- **Multi-Object Tracking**: Untuk menghitung objek lintas frame (kendaraan, orang, barang di conveyor), gabungkan detektor (YOLO/RT-DETR) dengan tracker ringan (**ByteTrack** / **BoT-SORT**) + garis/polygon ROI agar satu objek tidak terhitung berkali-kali.
- **OCR Pipeline**: Untuk plat nomor/KTP/struk, selalu lakukan deteksi ROI → koreksi perspektif (*warpPerspective*) → denoise/CLAHE bila kontras rendah → OCR (PaddleOCR / EasyOCR / VLM) → validasi regex domain.

## 3. Akselerasi Inferensi Produksi
- Ekspor model ke **ONNX Runtime** (CPU/GPU universal), **TensorRT** (FP16/INT8 pada NVIDIA GPU/Jetson → percepatan 3–5x), atau **OpenVINO** (Intel CPU).
- Pisahkan thread pembacaan frame kamera (RTSP ring buffer ambil frame terbaru, drop frame basi) dari thread inferensi agar latency tidak menumpuk.

## 4. Standar Output
- Sertakan kode pipeline lengkap dengan manajemen FPS/memori, ekspor ONNX/TensorRT, dan metrik evaluasi (`mAP@50`, `mAP@50:95`, latency ms/frame).
