---
name: gcp-cloud-run-gke-autopilot
title: GCP Cloud Run & GKE Autopilot Production Operations
category: ops
weight: 3
summary: Operasional produksi GCP Cloud Run dan GKE Autopilot: Workload Identity, concurrency, VPC Direct Egress, Cloud SQL Auth Proxy, dan optimasi resource.
triggers: cloud run, gke autopilot, gcp kubernetes, workload identity, cloud sql proxy, artifact registry, gcp cloudbuild
---

# GCP Cloud Run & GKE Autopilot Production Operations

Google Cloud menawarkan dua jalur kontainer terkelola yang sangat matang: **Cloud Run** (serverless container berbasis Knative) dan **GKE Autopilot** (Kubernetes terkelola penuh dengan billing per-Pod dan node hardening otomatis).

## 1. Cloud Run: Konfigurasi Produksi Berperforma Tinggi
- **Concurrency & CPU Allocation**: Berbeda dengan Lambda (1 request/instance), Cloud Run menangani hingga `80–1000` concurrent request per instance. Set `--concurrency` sesuai kapasitas memori/CPU aplikasi (mis. `80` untuk Node.js/Go I/O-bound, `4–10` untuk Python sync/CPU-bound).
- **Cold Start & Min Instances**: Set `--min-instances=1` (atau `2` untuk HA) pada API utama dan gunakan `--cpu-boost` (Startup CPU Boost) agar proses boot container jauh lebih cepat. Pilih `--no-cpu-throttling` (CPU always allocated) bila aplikasi menjalankan background flush metrics/traces setelah HTTP response selesai.
- **Direct VPC Egress**: Gunakan `--network=prod-vpc --subnet=run-subnet --vpc-egress=private-ranges-only` (menggantikan Serverless VPC Access Connector lama yang mahal dan terbatas throughput-nya).
- **Cloud SQL & Secret Manager**: Hubungkan ke Cloud SQL via Unix socket bawaan (`--add-cloudsql-instances=proj:region:db`) dan mount rahasia melalui `--set-secrets=DB_PASS=db-pass:latest` (atau pin versi eksplisit `db-pass:3` agar rotasi terkontrol).

```bash
gcloud run deploy api-prod   --image=asia-southeast2-docker.pkg.dev/my-proj/apps/api:v1.8.4   --region=asia-southeast2   --service-account=api-runtime@my-proj.iam.gserviceaccount.com   --min-instances=2 --max-instances=40 --concurrency=80   --cpu=2 --memory=1Gi --cpu-boost --timeout=60   --network=prod-vpc --subnet=app-subnet --vpc-egress=private-ranges-only   --ingress=internal-and-cloud-load-balancing
```

## 2. GKE Autopilot: Pola Produksi & Batasan Kritis
- **Workload Identity Federation**: Jangan pernah menyimpan JSON Service Account key di Kubernetes Secret! Ikat Kubernetes ServiceAccount (KSA) ke Google Service Account (GSA) memakai anotasi `iam.gke.io/gcp-service-account` dan role `roles/iam.workloadIdentityUser`.
- **Resource Requests = Limits**: Di GKE Autopilot, pod ditagih berdasarkan `requests` (dan Autopilot otomatis menyamakan `limits` dengan `requests` pada Guaranteed QoS). Selalu ukur pemakaian nyata via Cloud Monitoring sebelum menaikkan request agar tidak membayar resource idle.
- **Compute Classes & Spot Pods**: Gunakan `nodeSelector: cloud.google.com/gke-spot: "true"` untuk batch/queue worker (hemat 60–91%) dengan `terminationGracePeriodSeconds: 25` karena preemption Spot memberi peringatan singkat.
- **Gateway API (GKE Gateway Controller)**: Lebih disarankan dibanding Ingress klasik untuk routing multi-service, canary traffic splitting (`weight`), dan integrasi Cloud Armor WAF.

## 3. Keamanan Supply Chain & Jaringan GCP
- **Artifact Registry + Binary Authorization**: Simpan image di regional Artifact Registry (`asia-southeast2` untuk Jakarta), aktifkan vulnerability scanning otomatis, dan terapkan Binary Authorization agar hanya image bertanda tangan CI yang boleh jalan di GKE/Cloud Run.
- **Cloud Armor**: Pasang di Global External Application Load Balancer di depan Cloud Run/GKE untuk proteksi DDoS L7, geo-fencing, dan OWASP CRS.

## 4. Failure Modes & Mitigasi
- **Cloud Run 429 / Cold Start Cascade**: `max-instances` terlalu rendah atau `concurrency` terlalu tinggi sehingga satu instance OOM dan memicu restart berantai. Pantau metrik `container/instance_count` dan `request_latencies`.
- **GKE Autopilot Pod Unschedulable**: Request CPU/RAM melanggar rasio min/max Autopilot (mis. 1:1 hingga 1:6.5 untuk general-purpose) atau memakai hostPath/privileged container yang diblokir kebijakan keamanan Autopilot.

## 5. Standar Output
- Sediakan perintah `gcloud` atau manifest Terraform/Kubernetes yang lengkap (region `asia-southeast2` bila relevan), binding Workload Identity tanpa JSON key, serta checklist verifikasi health check dan Cloud Logging query.
