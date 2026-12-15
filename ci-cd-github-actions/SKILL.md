---
name: ci-cd-github-actions
title: CI/CD Pipeline & GitHub Actions Otomatis
category: code
weight: 2
summary: Workflow lint/test/build, dependency caching, matrix, Docker buildx, OIDC deploy aman, concurrency cancel.
triggers: github actions, ci/cd, pipeline ci, workflow yaml, .github/workflows, automated deploy, continuous integration, continuous delivery, gitlab ci
---
# Perancangan Pipeline CI/CD & GitHub Actions yang Cepat dan Aman

Bangun pipeline otomatis yang menangkap regresi sebelum merge, cepat berkat caching, dan men-deploy dengan aman tanpa membocorkan rahasia.

## 1. Struktur Pipeline Cepat & Andal
- **Pisahkan job cepat di depan**: `lint + typecheck` → `unit & integration test` → `build & package` → `deploy` (hanya di branch `main` atau tag rilis `v*`).
- Aktifkan `concurrency: { group: ${{ github.workflow }}-${{ github.ref }}, cancel-in-progress: true }` pada PR agar push baru membatalkan run lama secara otomatis.
- Manfaatkan **caching dependensi** (`actions/setup-node` `cache: 'npm'`, `actions/setup-python` `cache: 'pip'`, dan Docker Buildx GHA cache).

## 2. Keamanan Supply Chain Wajib
- Terapkan **minimal `permissions:`** di level workflow (`contents: read`), tambahkan `id-token: write` atau `packages: write` hanya pada job yang butuh.
- Pin action pihak ketiga ke versi mayor/SHA terverifikasi, gunakan **GitHub Environments** dengan *required reviewers* untuk deploy produksi, dan jangan pernah menyisipkan `${{ github.event.issue.title }}` atau input PR eksternal langsung ke dalam perintah `run:` shell (cegah *script injection*—lewatkan lewat `env:`!).
