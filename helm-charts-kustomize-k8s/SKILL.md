---
name: helm-charts-kustomize-k8s
title: Helm Charts & Kustomize Kubernetes Packaging
category: ops
weight: 3
summary: Packaging dan templating manifest Kubernetes skala produksi dengan Helm v3 (helpers, schema, hooks, OCI) dan Kustomize (base/overlays, patches, generators).
triggers: helm chart, helm upgrade, kustomize, values.yaml, kustomization.yaml, helm template, kubernetes manifest
---

# Helm Charts & Kustomize Kubernetes Packaging

Dalam produksi Kubernetes, menyalin-tempel YAML mentah per environment cepat menjadi mimpi buruk. **Helm** unggul untuk distribusi aplikasi berversi (package manager + templating), sementara **Kustomize** unggul untuk komposisi deklaratif dan patching overlay tanpa logika template rumit.

## 1. Kapan Helm, Kapan Kustomize, Kapan Keduanya?
- **Helm v3**: Ideal untuk memaketkan layanan internal reusable (library/app chart) atau mengonsumsi third-party chart (ingress-nginx, cert-manager, prometheus) dari **OCI Registry** (`oci://ghcr.io/...`).
- **Kustomize**: Ideal untuk mengelola variasi environment (`base/` + `overlays/staging`, `overlays/prod`) secara murni deklaratif menggunakan `strategicMergePatch` dan `patchesJson6902`.
- **Pola Hybrid (Post-Renderer / GitOps)**: Render Helm chart third-party dengan `values.yaml` bersih, lalu tambahkan patch organisasi (label compliance, sidecar, toleration) via Kustomize `helmCharts` generator atau ArgoCD.

## 2. Best Practices Helm Chart Produksi
- **Validasi Input (`values.schema.json`)**: Wajib sertakan JSON Schema agar typo seperti `replikas: 3` langsung ditolak sebelum render.
- **Checksum ConfigMap/Secret untuk Auto-Rollout**: Tambahkan anotasi `checksum/config: {{ include (print $.Template.BasePath "/configmap.yaml") . | sha256sum }}` di `spec.template.metadata.annotations` agar Pod otomatis restart ketika ConfigMap berubah.
- **Pin Versi & Digest**: Selalu pin versi dependency di `Chart.yaml` + commit `Chart.lock`, dan hindari tag `:latest` pada image.
- **Atomic Upgrade & Hooks**: Jalankan `helm upgrade --install --atomic --timeout 5m` agar kegagalan otomatis rollback. Untuk migrasi DB, pakai hook `pre-upgrade,pre-install` dengan `helm.sh/hook-delete-policy: before-hook-creation`.

```bash
# Validasi lokal ketat sebelum push ke repo/registry
helm lint ./charts/order-api -f values-prod.yaml
helm template order-api ./charts/order-api -f values-prod.yaml | kubeconform -strict -summary
helm diff upgrade order-api ./charts/order-api -f values-prod.yaml -n prod
```

## 3. Best Practices Kustomize Produksi
- **ConfigMapGenerator & SecretGenerator**: Gunakan generator bawaan Kustomize yang otomatis menambahkan *content hash suffix* pada nama ConfigMap (mis. `app-cfg-8b4d7c2f9k`), memicu rolling update otomatis tanpa anotasi manual.
- **Jangan Gunakan `..` Keluar dari Boundary Repo**: Jaga struktur `base/` dan `overlays/<env>/kustomization.yaml` tetap self-contained; untuk remote base, pin ke commit SHA/tag (`?ref=v1.4.2`), bukan `main`.
- **Transformasi Aman**: Gunakan `images:` untuk override tag/digest image di CI (`kustomize edit set image app=ghcr.io/org/app@sha256:...`) tanpa menyentuh Deployment YAML.

```yaml
# overlays/prod/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: prod-payments
resources:
  - ../../base
images:
  - name: ghcr.io/org/payment-api
    newTag: v2.11.0
patches:
  - path: patch-hpa-pdb.yaml
```

## 4. Failure Modes & Mitigasi
- **Helm Stuck di `pending-upgrade`**: Proses upgrade terputus (CI killed). Cek `helm history <rel> -n <ns>` dan lakukan `helm rollback <rel> <rev>` sebelum deploy ulang.
- **Secret Terbuka di Git**: Jangan simpan plaintext secret di `values.yaml` atau `kustomization.yaml` — gunakan **External Secrets Operator (ESO)**, **Sealed Secrets**, atau **SOPS (age/KMS)**.

## 5. Standar Output
- Sajikan struktur direktori chart/overlay, potongan `values.schema.json` atau `kustomization.yaml` siap pakai, pipeline validasi (`helm lint`, `kubeconform`, `kustomize build`), dan strategi manajemen secret aman.
