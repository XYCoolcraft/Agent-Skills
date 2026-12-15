---
name: mlops-kubeflow-mlflow-registry
title: MLOps, Model Registry, Feature Store & Drift Monitoring
category: ai
weight: 3
summary: Siklus hidup ML produksi yang reproducible: experiment tracking (MLflow/W&B), model registry, training-serving skew prevention, shadow deploy, dan drift alert.
triggers: mlops, mlflow, kubeflow, model registry, data drift, concept drift, feature store, shadow deployment ml
---

# MLOps, Model Registry, Feature Store & Drift Monitoring

Model terbaik di Jupyter Notebook tidak bernilai apa-apa jika tidak bisa dilatih ulang secara deterministik, mengalami *training-serving skew*, atau diam-diam menurun akurasinya 3 bulan setelah rilis.

## 1. Reproducibility Penuh (Kode + Data + Env + Seed)
- Setiap run pelatihan di **MLflow / Weights & Biases** wajib mencatat 4 hal: **(1) Git commit SHA**, **(2) Versi/hash dataset (DVC / LakeFS / Iceberg snapshot)**, **(3) Hyperparameters & random seed**, dan **(4) Artifact model + `requirements.lock` + signature input/output schema**.
- Promosi model mengikuti gerbang terotomasi: `Staging` → lulus evaluasi hold-out + cek latensi/ukuran + cek fairness per segmen → `Champion / Production` (dengan 1 klik rollback ke `Previous Champion`).

## 2. Mencegah Training-Serving Skew
- Sumber kegagalan paling umum: fitur dihitung dengan SQL/Pandas saat training, lalu ditulis ulang secara berbeda di Node.js/Go saat inference!
- Solusi: bungkus preprocessing di dalam **pipeline artifact yang sama** (scikit-learn `Pipeline` / ONNX / TorchScript) atau gunakan **Feature Store** (Feast / Tecton) dengan definisi fitur tunggal yang di-materialize ke offline store (Parquet/Warehouse) dan online store (Redis/DynamoDB) secara sinkron.

## 3. Deployment Aman & Pemantauan Drift
- Rollout model baru melalui **Shadow Mode** (log prediksi tanpa mempengaruhi user) → **Canary / A/B Test** (5–10% trafik dengan guardrail bisnis).
- Pantau secara otomatis:
  - **Data / Covariate Drift**: PSI (Population Stability Index > 0.2), KS-Test, missing-value spike, perubahan distribusi fitur input.
  - **Prediction & Concept Drift**: pergeseran distribusi skor output dan degradasi metrik aktual begitu *ground-truth label* tertunda masuk (delayed feedback loop).

## 4. Standar Output
- Sajikan arsitektur MLOps proporsional (mulai dari stack ringan MLflow + GitHub Actions + FastAPI/Triton hingga Kubernetes bila skala besar), skrip logging + promotion gate, dan konfigurasi alert drift.
