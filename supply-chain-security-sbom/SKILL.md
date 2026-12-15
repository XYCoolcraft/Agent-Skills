---
name: supply-chain-security-sbom
title: Software Supply Chain Security, SBOM & SLSA
category: security
weight: 4
summary: Pengamanan rantai pasok perangkat lunak: SBOM (CycloneDX/SPDX), SLSA provenance, Sigstore Cosign, lockfile pinning, dan triase CVE realistis.
triggers: sbom, slsa, supply chain security, cosign, sigstore, cyclonedx, dependabot, cve triage, dependency confusion
---

# Software Supply Chain Security, SBOM & SLSA

Serangan modern tidak lagi hanya menyerang kode yang kamu tulis—melainkan menyusup lewat paket npm/PyPI, GitHub Actions yang tidak di-pin, atau container base image yang terkompromi.

## 1. Higiene Dependensi & Pencegahan Dependency Confusion
- **Wajib Lockfile & Deterministic Install**: Gunakan `npm ci`, `pnpm install --frozen-lockfile`, `uv sync --frozen`, atau `go mod verify` di CI/CD.
- **Pin GitHub Actions ke Full Commit SHA**: Jangan gunakan `@v4` atau `@main` pada third-party Action yang bisa di-hijack tag-nya; gunakan `uses: actions/checkout@<40-char-sha> # v4.2.2`.
- **Matikan Lifecycle Script Tak Perlu**: Pada environment sensitif, jalankan `npm ci --ignore-scripts` atau audit `postinstall` script sebelum eksekusi.
- **Cegah Dependency Confusion**: Daftarkan namespace/scope privat (`@perusahaan/*`) atau konfigurasi registry scoping ketat agar paket internal tidak pernah ditarik dari public npm/PyPI.

## 2. Container Signing, Provenance & SBOM
- Hasilkan **SBOM** otomatis pada setiap rilis memakai `syft` (format CycloneDX atau SPDX JSON) agar saat zero-day seperti Log4Shell/XZ muncul, tim tahu dalam 10 detik layanan mana saja yang terdampak.
- Tandatangani container image dengan **Sigstore Cosign** (keyless OIDC dari GitHub Actions) + hasilkan **SLSA Build Provenance**, lalu verifikasi tanda tangan di Kubernetes Admission Controller (Kyverno / OPA Gatekeeper) sebelum pod boleh berjalan.
- Pin base image Docker menggunakan **SHA256 digest** (`FROM node:22-alpine@sha256:...`), bukan tag bergerak `:latest`.

## 3. Triase CVE Berbasis Risiko Nyata (Anti Alert-Fatigue)
- Jangan panik oleh 400 alert CVSS merah pada devDependencies yang tidak pernah ikut ke runtime produksi. Prioritaskan berdasarkan: **(1) Reachability di runtime produksi → (2) Ada eksploit aktif (CISA KEV / EPSS tinggi) → (3) Paparan publik**.

## 4. Standar Output
- Berikan workflow GitHub Actions siap pakai untuk SBOM + Trivy/Grype scan + Cosign signing, serta kebijakan triase CVE untuk tim engineering.
