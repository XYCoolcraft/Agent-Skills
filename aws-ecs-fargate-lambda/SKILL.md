---
name: aws-ecs-fargate-lambda
title: AWS ECS/Fargate & Lambda Serverless Production Ops
category: ops
weight: 3
summary: Arsitektur dan operasional produksi AWS ECS Fargate dan Lambda: task definition, cold start mitigation, concurrency, ALB health check, dan optimasi biaya.
triggers: aws ecs, fargate, aws lambda, task definition, serverless aws, cold start lambda, provisioned concurrency, ecs service
---

# AWS ECS/Fargate & Lambda Serverless Production Ops

Saat membangun atau mengelola workload produksi di AWS, pemilihan antara **ECS Fargate** (kontainer long-running tanpa manajemen EC2) dan **AWS Lambda** (event-driven berdurasi pendek) menentukan latensi, kestabilan koneksi database, serta tagihan bulanan.

## 1. Pemilihan Runtime & Arsitektur Workload
- **Gunakan ECS Fargate** untuk API bertrafik stabil, WebSocket, background worker > 15 menit, atau layanan yang butuh connection pool persisten ke RDS/Redis. Gunakan `FARGATE_SPOT` hanya untuk batch/worker idempoten; pertahankan `FARGATE` on-demand untuk layanan kritis dengan `capacityProviderStrategy` campuran (mis. `base=2, weight=1` on-demand + `weight=3` Spot).
- **Gunakan AWS Lambda** untuk event processor (SQS, EventBridge, S3 trigger), webhook bursty, dan cron ringan. Hindari Lambda untuk layanan synchronous dengan p99 ketat di bawah 50ms kecuali memakai **Provisioned Concurrency** atau runtime ringan (Rust/Go/Node.js ARM64 `provided.al2023`).
- **Arsitektur Graviton (ARM64)**: Set `runtimePlatform.cpuArchitecture: ARM64` di ECS dan `Architectures: [arm64]` di Lambda untuk penghematan biaya ~20% dan performa per watt lebih baik.

## 2. Konfigurasi Produksi ECS Fargate
- **Task Definition & Health Check**: Selalu bedakan `healthCheck` container dengan `TargetGroup` ALB health check. Set `deregistration_delay.timeout_seconds` (30–60s) dan tangkap `SIGTERM` di aplikasi agar koneksi in-flight selesai sebelum `stopTimeout` (default 30s, bisa dinaikkan ke 120s).
- **Deployment Circuit Breaker**: Aktifkan `deploymentCircuitBreaker: { enable: true, rollback: true }` agar deploy gagal otomatis rollback tanpa memutus trafik produksi.
- **IAM Separation**: Pisahkan `executionRoleArn` (pull image ECR, baca Secrets Manager, kirim log ke CloudWatch) dengan `taskRoleArn` (izin aplikasi seperti `s3:PutObject` atau `sqs:SendMessage` dengan prinsip least privilege).
- **Autoscaling**: Gunakan Target Tracking pada `ECSServiceAverageCPUUtilization` (target 60%) atau `ALBRequestCountPerTarget`, bukan hanya memory scaling yang lambat turun saat GC.

```bash
# Cek alasan task mati/stopped terakhir di ECS
aws ecs list-tasks --cluster prod-cluster --service-name api-svc --desired-status STOPPED --max-items 5
aws ecs describe-tasks --cluster prod-cluster --tasks <TASK_ARN> --query 'tasks[0].{stoppedReason:stoppedReason,containers:containers[*].{name:name,exitCode:exitCode,reason:reason}}'
```

## 3. Optimasi & Keandalan AWS Lambda
- **Cold Start & Bundle**: Pakai esbuild/tree-shaking (Node.js) atau layer minimal; inisialisasi SDK client (`DynamoDBClient`, `Pool`) di luar handler agar dipakai ulang antar-invokasi warm. Di VPC, pastikan **RDS Proxy** dipakai agar ribuan concurrent Lambda tidak menghabiskan `max_connections` PostgreSQL/MySQL.
- **Concurrency & Throttling**: Set `ReservedConcurrentExecutions` untuk melindungi downstream DB dari lonjakan trafik (dan mencegah satu fungsi menghabiskan kuota akun 1.000 concurrent). Pasang **Dead-Letter Queue (SQS DLQ)** atau `OnFailure` destination untuk invokasi asinkron.
- **SQS + Lambda Partial Batch Failure**: Wajib kembalikan `{"batchItemFailures": [{"itemIdentifier": msgId}]}` dengan `ReportBatchItemFailures` agar satu pesan rusak tidak memicu retry seluruh batch 10 pesan.

## 4. Failure Modes & Mitigasi
- **Exit Code 137 (OOMKilled) di Fargate**: Memory limit container terlalu mepet; sisakan headroom 20–25% di atas peak RSS dan aktifkan Container Insights.
- **Lambda Timeout + Retry Ganda**: Event asinkron otomatis di-retry 2x oleh AWS; wajib terapkan idempotency key (DynamoDB conditional write atau Redis `SET NX EX`).
- **NAT Gateway Cost Explosion**: Image pull ECR atau panggilan S3/DynamoDB dari private subnet melewati NAT Gateway ($0.045/GB). Pasang **VPC Gateway Endpoint** (S3/DynamoDB gratis) dan **Interface Endpoint** (ECR/Secrets Manager/CloudWatch Logs).

## 5. Standar Output
- Sertakan JSON/YAML Task Definition atau SAM/Terraform snippet yang langsung valid, pemisahan IAM role, strategi graceful shutdown, perintah AWS CLI diagnostik, serta perhitungan estimasi biaya vCPU/GB-second.
