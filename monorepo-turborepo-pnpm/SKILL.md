---
name: monorepo-turborepo-pnpm
title: Monorepo Architecture (Turborepo, pnpm & Nx)
category: code
weight: 3
summary: Setup dan optimasi monorepo JavaScript/TypeScript profesional: pnpm workspaces, Turborepo caching, shared packages, dan CI affected builds.
triggers: monorepo, turborepo, pnpm workspace, nx monorepo, shared packages, workspace protocol
---

# Monorepo Architecture (Turborepo, pnpm & Nx)

Monorepo yang sehat mempercepat kolaborasi lintas aplikasi (web, mobile, API, packages); monorepo yang berantakan berubah menjadi "monolith lambat" dengan dependency melingkar.

## 1. Struktur Standar & Batas Dependensi
- Pisahkan `apps/*` (deployable artifacts: `web`, `api`, `docs`, `worker`) dan `packages/*` (library internal: `ui`, `db`, `config-eslint`, `config-ts`, `shared-types`, `utils`).
- **Aturan Arah**: `apps/*` boleh bergantung pada `packages/*`; `packages/*` boleh bergantung pada `packages/*` lain tanpa siklus; `packages/*` **tidak pernah** mengimpor dari `apps/*`.
- Gunakan `pnpm` (`pnpm-workspace.yaml`) dengan `workspace:*` untuk paket internal dan `catalog:` (pnpm v9+) untuk menyeragamkan versi dependency eksternal (React, TypeScript, Zod) agar tidak terjadi versi ganda.

## 2. Konfigurasi Turborepo (`turbo.json`)
- Definisikan dependency graph tugas secara akurat:
  - `build`: `"dependsOn": ["^build"]`, tentukan `outputs` eksak (`.next/**`, `!.next/cache/**`, `dist/**`).
  - `lint`, `typecheck`, `test`: pisahkan agar berjalan paralel dan dapat di-cache secara independen.
  - `dev`: `"cache": false`, `"persistent": true`.
- **Environment Variable Hygiene**: Daftarkan setiap env var yang memengaruhi hasil build di `env` / `globalEnv` (Strict Mode di Turbo v2) agar cache tidak salah saji antar staging dan produksi.

## 3. Optimasi Internal Packages & CI
- Untuk paket TypeScript internal yang dikonsumsi Next.js/Vite/tsx, pilih antara **Just-in-Time packages** (`exports` langsung ke `./src/index.ts`) atau **Compiled packages** (`tsup`/`tsc --build` dengan `composite: true`) sesuai kebutuhan konsumen eksternal.
- Di CI, gunakan filter `--filter=...[origin/main]` (affected only) + Remote Caching (Vercel Remote Cache atau self-hosted Ducktape/Turborepo cache) agar PR kecil hanya mengetes paket yang terdampak.

## 4. Standar Output
- Sertakan file konfigurasi konkret (`pnpm-workspace.yaml`, `turbo.json`, `package.json` root & internal package, `tsconfig.base.json`) yang saling konsisten tanpa path alias rapuh.
