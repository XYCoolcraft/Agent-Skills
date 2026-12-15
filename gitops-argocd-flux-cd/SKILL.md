---
name: gitops-argocd-flux-cd
title: ArgoCD & Flux GitOps Continuous Delivery
category: ops
weight: 3
summary: Implementasi GitOps produksi dengan ArgoCD dan Flux v2: App-of-Apps, ApplicationSet, sync waves, drift detection, multi-cluster, dan promosi environment.
triggers: argocd, fluxcd, flux gitops, gitops, applicationset, sync wave, drift detection, argo rollouts
---

# ArgoCD & Flux GitOps Continuous Delivery

**GitOps** membalik model push CI/CD tradisional menjadi model *pull-based reconciliation*: Git adalah satu-satunya *source of truth*, dan controller di dalam cluster (**ArgoCD** atau **Flux v2**) secara kontinu menyelaraskan state aktual cluster dengan Git serta mendeteksi *configuration drift*.

## 1. Arsitektur Repositori GitOps
- **Pisahkan App Repo dan Config/GitOps Repo**: Mencegah infinite CI loop dan memisahkan izin tulis kode aplikasi dari izin perubahan infrastruktur produksi.
- **Folder-Based Promotion (Bukan Long-Lived Branches)**: Gunakan struktur folder (`clusters/staging/`, `clusters/prod/`) pada satu branch `main`, bukan branch `staging` vs `prod` yang rawan merge conflict. Promosi versi cukup berupa PR yang mengubah 1 baris image tag/digest di folder environment target.

## 2. ArgoCD Pola Produksi
- **ApplicationSet & Progressive Syncs**: Gantikan pola manual per-app dengan `ApplicationSet` (Git directory generator atau cluster generator) untuk mengelola puluhan layanan dan multi-cluster secara deklaratif.
- **Sync Waves & Hooks**: Atur urutan eksekusi dengan anotasi `argocd.argoproj.io/sync-wave: "-1"` (CRD/Namespace/ExternalSecret), `"0"` (Deployment/Service), `"1"` (PostSync smoke test Job).
- **Automated Sync + Self-Heal**: Aktifkan `automated: { prune: true, selfHeal: true }` agar perubahan manual `kubectl edit` langsung dikembalikan ke state Git. Gunakan `ignoreDifferences` untuk field yang dikelola HPA (`spec.replicas`) agar tidak terjadi *sync thrashing*.
- **RBAC & AppProject**: Batasi setiap tim dalam `AppProject` terpisah (`sourceRepos`, `destinations`, `clusterResourceBlacklist`) sehingga tim aplikasi tidak bisa membuat `ClusterRoleBinding` atau mengubah namespace lain.

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: checkout-prod
  namespace: argocd
spec:
  project: commerce-prod
  source:
    repoURL: https://github.com/org/gitops-prod.git
    targetRevision: main
    path: apps/checkout/overlays/prod
  destination:
    server: https://kubernetes.default.svc
    namespace: commerce
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
    syncOptions:
      - CreateNamespace=false
      - ServerSideApply=true
      - RespectIgnoreDifferences=true
```

## 3. Flux v2 Pola Produksi
- **Komposisi Modular**: Pisahkan `GitRepository`/`OCIRepository` (source-controller), `Kustomization` (kustomize-controller), dan `HelmRelease` (helm-controller) dengan `dependsOn:` eksplisit dan `healthChecks:`.
- **SOPS Native Decryption**: Flux mendukung dekripsi file SOPS (`age` atau AWS/GCP KMS) langsung saat rekonsiliasi melalui `spec.decryption.provider: sops`.
- **Image Automation**: Gunakan `ImageRepository` + `ImagePolicy` (SemVer range) + `ImageUpdateAutomation` jika ingin auto-bump patch versi ke Git (untuk prod, arahkan ke PR, bukan langsung commit ke main).

## 4. Failure Modes & Mitigasi
- **OutOfSync Loop Tanpa Henti**: Terjadi karena HPA mengubah `replicas` atau MutatingWebhook menyuntikkan sidecar/defaults. Aktifkan `ServerSideApply=true` dan konfigurasi `ignoreDifferences`.
- **Accidental Mass Deletion (`prune: true`)**: Kesalahan hapus folder di Git bisa menghapus seluruh workload prod! Mitigasi: wajibkan PR review + CODEOWNERS pada folder `prod/`, gunakan `argocd.argoproj.io/sync-options: Prune=false` pada PVC/Database CRD, dan aktifkan `allowEmpty: false`.

## 5. Standar Output
- Sajikan manifest `Application`/`ApplicationSet` (ArgoCD) atau `Kustomization`/`HelmRelease` (Flux), aturan `sync-wave` dan `ignoreDifferences`, serta perintah CLI troubleshooting (`argocd app diff`, `flux reconcile kustomization`).
