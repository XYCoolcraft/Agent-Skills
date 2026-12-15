---
name: deep-learning-pytorch
description: "Deep Learning & Fine-Tuning dengan PyTorch"
---

# Deep Learning & Fine-Tuning dengan PyTorch

# Pelatihan & Fine-Tuning Model Deep Learning dengan PyTorch

Tulis kode PyTorch yang modular, deterministik, hemat VRAM GPU, bebas bug klasik (`eval()`/`no_grad()`/`zero_grad()`), dan mudah dilacak eksperimennya.

## 1. Disiplin Training & Evaluation Loop
- Selalu panggil `model.train()` saat pelatihan dan `model.eval()` + `with torch.inference_mode():` saat validasi/inferensi (penting untuk `Dropout` dan `BatchNorm`!).
- Urutan langkah tepat: `optimizer.zero_grad(set_to_none=True)` → forward (opsional `torch.amp.autocast`) → hitung loss → `scaler.scale(loss).backward()` → *gradient clipping* (`clip_grad_norm_`) → `scaler.step(optimizer)` → `scheduler.step()`.
- Pastikan **overfit 1 mini-batch kecil terlebih dahulu** sebagai *sanity check* bahwa arsitektur, loss, dan gradien mengalir benar sebelum melatih berjam-jam.

## 2. Efisiensi, Fine-Tuning & Reproduksibilitas
- Kunci seed (`torch.manual_seed`, `np.random.seed`), optimalkan `DataLoader` (`pin_memory=True`, `num_workers`), dan gunakan **gradient accumulation** bila VRAM terbatas.
- Untuk fine-tuning LLM/Vision modern: prioritaskan **PEFT / LoRA / QLoRA** dengan learning rate kosinus + warmup, simpan checkpoint terbaik berdasarkan metrik validasi (beserta state optimizer & config), dan terapkan *early stopping*.
