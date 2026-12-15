---
name: edge-ai-tflite-coreml-onnx
title: Edge AI Deployment: TFLite, CoreML, ONNX Runtime & TensorRT
category: ai
weight: 3
summary: Optimasi & deployment model ML/DL di perangkat mobile, embedded, dan NPU: ekspor ONNX/LiteRT/CoreML, PTQ/QAT INT8, pruning, benchmarking latensi/memori, dan delegasi akselerator.
triggers: edge ai, tflite, litert, coreml, onnx runtime, tensorrt, int8 quantization, mobile ml, npu inference
---

# Edge AI Deployment: TFLite, CoreML, ONNX Runtime & TensorRT

Model PyTorch FP32 berukuran 250 MB yang berjalan 5 ms di A100 bisa memakan 1,2 detik per frame, menguras baterai, dan memicu *thermal throttling* dalam 30 detik di ponsel Android/iOS atau Jetson Orin. Rekayasa Edge AI berfokus pada **anggaran latensi, puncak RAM (peak arena memory), ukuran biner, dan kesesuaian operator akselerator (NPU/DSP/GPU)**.

## 1. Memilih Runtime & Target Hardware
- **Android / Cross-Platform Mobile**: **LiteRT (TFLite)** dengan GPU/NNAPI/Qualcomm QNN delegate, atau **ONNX Runtime Mobile (ORT)** dengan XNNPACK (CPU ARM NEON) / QNN / NNAPI.
- **iOS / macOS**: **CoreML (`coremltools`)** dengan target `MLProgram` (iOS 15+) agar mengeksekusi maksimal di **Apple Neural Engine (ANE)** — jauh lebih hemat daya dibanding GPU Metal.
- **NVIDIA Jetson / Edge GPU**: **TensorRT** (`trtexec` / `torch-tensorrt`) dengan FP16 & INT8 Tensor Cores + *DLA (Deep Learning Accelerator)*.
- **MCU (ESP32-S3 / STM32 / Cortex-M)**: **TFLite Micro (TFLM)** atau **CMSIS-NN** (target ukuran model <500 KB INT8 penuh, tanpa alokasi heap dinamis).

## 2. Kuantisasi: PTQ vs QAT (Kunci Kecepatan 3–4×)
- **FP16**: kompresi 2×, nyaris zero-loss akurasi, ideal untuk GPU/ANE/TensorRT.
- **Dynamic Range Quantization**: bobot INT8, aktivasi dikuantisasi on-the-fly → cocok untuk RNN/Transformer di CPU, tetapi sering tidak didukung NPU.
- **Full Integer Post-Training Quantization (Static INT8 PTQ)**: bobot + aktivasi INT8 menggunakan **100–500 sampel representatif kalibrasi** (WAJIB mencerminkan distribusi lapangan termasuk pencahayaan gelap/noise!). Rumus kuantisasi afine:
  $$q = 	ext{clip}\left(	ext{round}\left(rac{r}{S}ight) + Z, q_{\min}, q_{\max}ight)$$
- **Quantization-Aware Training (QAT)**: sisipkan node *fake-quantize* selama fine-tuning 5–10 epoch apabila PTQ menjatuhkan mAP/akurasi >1,5% (sering terjadi pada model ringkas seperti MobileNetV3/YOLO-nano dengan *depthwise separable conv* + `HardSwish`/`SiLU`).

## 3. Verifikasi & Pola Ekspor Bersih
```python
import torch, onnx, onnxruntime as ort
import numpy as np

model.eval()
dummy = torch.randn(1, 3, 224, 224)
torch.onnx.export(model, dummy, "model.onnx", opset_version=17,
                  input_names=["input"], output_names=["logits"],
                  dynamic_axes={"input": {0: "batch"}})
# Cek numerik PyTorch vs ONNX Runtime (wajib lulus sebelum lanjut ke TensorRT/CoreML!)
sess = ort.InferenceSession("model.onnx", providers=["CPUExecutionProvider"])
ort_out = sess.run(None, {"input": dummy.numpy()})[0]
max_diff = np.max(np.abs(model(dummy).detach().numpy() - ort_out))
assert max_diff < 1e-4, f"Export numerical drift: {max_diff}"
```

## 4. Failure Modes di Perangkat Nyata
1. **CPU Fallback Diam-Diam (Graph Partitioning Overhead)**: satu operator tak didukung NPU (mis. `GridSample`, `Einsum`, atau `TopK` dinamis) memecah graf menjadi 2 sub-graf NPU–CPU–NPU; biaya salin memori bolak-balik membuat inferensi lebih lambat daripada CPU murni! Selalu profil penempatan operator (`benchmark_model --enable_op_profiling` / Xcode CoreML Instrument).
2. **Preprocessing Bottleneck**: mengonversi YUV420 kamera ke RGB + resize + normalize di Java/Python bisa memakan 25 ms — lebih lama dari inferensi model 12 ms! Pindahkan preprocessing ke shader GPU/Accelerate/OpenCV C++ atau tanamkan normalisasi langsung sebagai layer pertama model.
3. **Thermal Throttling**: benchmark selama 10 iterasi pertama tidak valid; ukur latensi P50/P95 setelah **3–5 menit beban kontinu** (*sustained throughput*).

## 5. Standar Output
Berikan rekomendasi runtime + presisi (FP16/INT8), skrip konversi & verifikasi selisih numerik (`max_abs_diff` + akurasi dataset uji pasca-kuantisasi), tabel profil latensi/RAM/ukuran file, dan checklist optimasi delegate NPU.
