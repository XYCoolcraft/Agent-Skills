---
name: release-engineering-semver
title: Release Engineering, SemVer & Safe Deployment
category: ops
weight: 3
summary: Manajemen rilis perangkat lunak disiplin: Semantic Versioning, Conventional Commits, Changesets, canary/blue-green deploy, dan rollback cepat.
triggers: semver, semantic versioning, changesets, release engineering, canary deployment, blue green deployment, changelog otomatis
---

# Release Engineering, SemVer & Safe Deployment

Rilis yang baik bersifat membosankan, kecil, otomatis, dan dapat dikembalikan dalam hitungan detik tanpa panik.

## 1. Versioning & Changelog Otomatis
- **Semantic Versioning (`MAJOR.MINOR.PATCH`)**:
  - `PATCH`: perbaikan bug backward-compatible.
  - `MINOR`: fitur baru backward-compatible (termasuk deprecation notice).
  - `MAJOR`: perubahan breaking pada API/kontrak/perilaku.
- Gunakan **Conventional Commits** (`feat:`, `fix:`, `perf:`, `refactor:`, `feat!:`) atau **Changesets** (wajib untuk monorepo multi-paket) agar bump versi, `CHANGELOG.md`, dan GitHub Release terotomasi penuh dari PR.
- Terapkan kebijakan **Deprecation Window**: jangan langsung menghapus endpoint/prop; tandai deprecated, log pemakaiannya, beri jalur migrasi, baru hapus di rilis Major berikutnya.

## 2. Strategi Deployment Aman
- **Decouple Deploy from Release**: Pisahkan proses menaruh kode ke produksi (deploy) dari mengaktifkan fitur untuk user (release via **Feature Flags**).
- **Progressive Delivery**:
  - *Rolling Update*: cocok untuk stateless service dengan health check readiness yang ketat.
  - *Blue-Green*: dua lingkungan identik, switch traffic instan, rollback instan (biaya infra 2x sementara).
  - *Canary*: alihkan 1% → 5% → 25% → 100% trafik sambil memantau Golden Signals (error rate, p99 latency, saturation) dengan auto-rollback jika ambang terlewati.

## 3. Pre-Release & Rollback Checklist
- Artifact bersifat **immutable** (build sekali, promosikan image digest SHA256 yang sama dari staging → prod, jangan rebuild ulang di prod).
- Pastikan migrasi DB bersifat backward-compatible terhadap rilis sebelumnya (Expand-and-Contract) agar rollback kode aplikasi tidak pernah crash karena skema DB.

## 4. Standar Output
- Berikan pipeline rilis konkret (Changesets/semantic-release + GitHub Actions), kriteria auto-rollback, dan checklist Go/No-Go rilis.
