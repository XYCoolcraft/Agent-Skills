---
name: python-workers-celery-dramatiq
title: Celery & Dramatiq Distributed Python Workers
category: code
weight: 3
summary: Operasional produksi worker Python dengan Celery dan Dramatiq: acks_late, prefetch_multiplier, broker visibility_timeout, routing queues, memory leak recycling, dan Flower.
triggers: celery, dramatiq, celery worker, celery beat, acks_late, prefetch_multiplier, python task queue, kombu
---

# Celery & Dramatiq Distributed Python Workers

Menjalankan background worker Python di produksi sering memicu insiden senyap: task hilang saat container restart, satu task lambat memblokir 50 task cepat, atau worker memakan RAM tanpa batas hingga di-OOMKilled.

## 1. Memilih Celery vs Dramatiq
- **Celery**: Ekosistem paling luas (Canvas `chain`/`group`/`chord`, `celery-beat` scheduler, integrasi Django/FastAPI, monitoring Flower), namun default-nya perlu tuning ketat agar aman di produksi.
- **Dramatiq**: Lebih ringan, API lebih bersih, aman secara default (auto-ack setelah selesai, exponential backoff bawaan, middleware Prometheus & rate-limit lebih rapi), cocok untuk sistem baru berbasis RabbitMQ atau Redis.

## 2. Konfigurasi Produksi Wajib Celery (Anti-Hilang & Anti-Starvation)
Default Celery (`acks_late=False`, `prefetch_multiplier=4`) menyebabkan task hilang jika worker crash di tengah jalan dan membuat task cepat antre di belakang task lambat.
```python
# celery_config.py — baseline produksi aman
broker_url = "amqp://user:pass@rabbitmq:5672//" # atau redis://
result_backend = "redis://redis:6379/1"        # set None jika hasil tidak dibutuhkan!
task_serializer = "json"
accept_content = ["json"]                      # JANGAN pernah izinkan pickle (RCE risk!)
task_acks_late = True                          # Ack hanya setelah task selesai
task_reject_on_worker_lost = True              # Requeue jika worker di-SIGKILL/OOM
worker_prefetch_multiplier = 1                 # Fair dispatch: 1 task per slot worker
worker_max_tasks_per_child = 1000              # Recycle proses untuk cegah memory leak Python
worker_max_memory_per_child = 512_000          # Recycle jika RSS > 512MB (KB)
task_soft_time_limit = 240                     # Lempar SoftTimeLimitExceeded untuk cleanup
task_time_limit = 300                          # Hard kill setelah 5 menit
broker_transport_options = {"visibility_timeout": 3600} # Redis: wajib > task terlama!
```

## 3. Queue Isolation, Idempotency & Concurrency Pool
- **Pisahkan Queue Berdasarkan SLA**: Jangan campur `send_otp_email` (SLA < 3 detik) dengan `export_monthly_csv` (5 menit) di queue `default`! Buat queue terpisah (`-Q high_priority`, `-Q default`, `-Q heavy_batch`) dengan pool worker independen.
- **Pilih Pool yang Tepat**:
  - `prefork` (default): Aman untuk CPU-bound & library C (NumPy/Pandas/Pillow); jumlah concurrency = jumlah vCPU.
  - `gevent` / `eventlet`: Untuk I/O-bound murni (ribuan HTTP webhook/scraping), concurrency bisa 100–500 (hati-hati monkey-patching dengan beberapa driver DB!).
- **Idempotency Wajib dengan `acks_late=True`**: Karena task dapat dijalankan ulang bila worker crash sebelum ack, setiap task wajib idempoten (cek status di DB dengan `SELECT ... FOR UPDATE` atau Redis lock).
- **Kirim Primary Key, Bukan Objek ORM**: Selalu kirim `order_id: int`, bukan objek model/dict besar, dan jalankan `transaction.on_commit(lambda: process_order.delay(order.id))` di Django/SQLAlchemy agar worker tidak membaca data yang belum ter-commit!

## 4. Failure Modes & Mitigasi
- **Duplicate Execution di Redis Broker**: `visibility_timeout` (default 1 jam) lebih pendek dari durasi ETA/countdown atau task panjang -> Redis menganggap task hilang dan mengirimnya ulang ke worker lain! Gunakan RabbitMQ untuk reliability tinggi atau naikkan `visibility_timeout`.
- **Single-Instance Celery Beat**: Jangan jalankan > 1 replica `celery beat` sekaligus (jadwal akan terpicu ganda!) — gunakan **RedBeat** / **django-celery-beat** dengan distributed lock.

## 5. Standar Output
- Sajikan konfigurasi Celery/Dramatiq lengkap, definisi task dengan `autoretry_for` + `retry_backoff` + `retry_jitter` + `soft_time_limit`, pembagian multi-queue, dan perintah CLI monitoring/healthcheck worker.
