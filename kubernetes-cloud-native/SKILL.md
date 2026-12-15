---
name: kubernetes-cloud-native
title: Kubernetes & Orkestrasi Container Cloud-Native
category: code
weight: 2
summary: Deployment, Service, Ingress, ConfigMap/Secret, probes, Resource Requests/Limits, HPA, Helm.
triggers: kubernetes, k8s, kubectl, helm chart, pod kubernetes, deployment yaml, ingress k8s, statefulset, hpa kubernetes
---
# Arsitektur & Manifest Kubernetes Siap Produksi

Tulis manifest Kubernetes / Helm chart yang tangguh, dapat di-autoscale dengan aman, dan mengikuti standar keamanan pod modern.

## 1. Fondasi Manifest Produksi (Wajib Ada di Setiap Deployment)
- **Probes lengkap**: `startupProbe` (aplikasi lambat start), `readinessProbe` (kapan siap terima trafik—jangan arahkan trafik sebelum siap!), dan `livenessProbe` (restart otomatis jika deadlock).
- **Resources eksplisit**: selalu tentukan `requests` (CPU/RAM untuk penjadwalan akurat) dan `limits` (mencegah satu pod menghabiskan RAM node).
- **Rolling Update aman**: `maxUnavailable: 0`, `maxSurge: 1`, `PodDisruptionBudget` (`minAvailable: 1`), serta `preStop` sleep 5s + graceful shutdown agar zero-downtime saat deploy.
- **SecurityContext**: `runAsNonRoot: true`, `allowPrivilegeEscalation: false`, `readOnlyRootFilesystem: true`, `capabilities: { drop: ["ALL"] }`.

## 2. Konfigurasi, Skalabilitas & Troubleshooting
- Pisahkan konfigurasi non-rahasia (`ConfigMap`) dari rahasia (`Secret` / External Secrets Operator). Gunakan `StatefulSet` + PVC untuk workload berstate.
- Perintah diagnosis inti: `kubectl describe pod`, `kubectl logs -p` (log container sebelumnya yang crash), `kubectl get events --sort-by=.lastTimestamp`.
