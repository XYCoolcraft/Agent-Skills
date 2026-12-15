---
name: biome-eslint-flat-config-tooling
title: Biome, ESLint Flat Config & Monorepo Lint Governance
category: code
weight: 3
summary: Konfigurasi linting & formatting modern: Biome biome.json cepat berbasis Rust, ESLint v9 Flat Config (eslint.config.mjs), type-aware rules, dan pre-commit.
triggers: biome.json, biomejs, eslint flat config, eslint.config.mjs, typescript-eslint, oxlint, lint-staged, formatter linter
---
# Biome, ESLint Flat Config & Monorepo Lint Governance

Bangun sistem linting dan formatting ultra-cepat yang konsisten di seluruh monorepo tanpa konflik antar-aturan formatter vs linter dan tanpa memperlambat alur kerja developer.

## 1. Biome (`biome.json`) untuk Kecepatan Maksimal
- Biome menggantikan Prettier + sebagian besar ESLint dalam satu biner Rust (10–30x lebih cepat). Gunakan `biome.json` dengan skema versi eksplisit, `vcs.useIgnoreFile: true`, dan `organizeImports`:
```json
{
  "$schema": "https://biomejs.dev/schemas/1.9.4/schema.json",
  "vcs": { "enabled": true, "clientKind": "git", "useIgnoreFile": true },
  "formatter": { "enabled": true, "indentStyle": "space", "lineWidth": 100 },
  "linter": {
    "enabled": true,
    "rules": {
      "recommended": true,
      "correctness": { "noUnusedImports": "error", "useExhaustiveDependencies": "error" },
      "suspicious": { "noExplicitAny": "warn" }
    }
  },
  "javascript": { "formatter": { "quoteStyle": "single", "trailingCommas": "all" } }
}
```
- **Strategi Hybrid (Biome + Type-Aware ESLint)**: karena Biome belum mencakup semua aturan *type-checked* lintas-file kompleks (seperti `@typescript-eslint/no-floating-promises` penuh atau plugin kustom framework tertentu), Anda bisa memakai **Biome** untuk formatting + lint harian di pre-commit, dan menjalankan **ESLint type-aware** khusus di CI/PR.

## 2. ESLint v9 Flat Config (`eslint.config.mjs`)
- Tinggalkan `.eslintrc.*` dan `.eslintignore` yang sudah deprecated. Gunakan `tseslint.config(...)` dengan pemisahan blok `ignores`, `files`, dan `languageOptions.parserOptions.projectService: true` (jauh lebih cepat dan akurat daripada daftar `project: [...]` manual):
```js
import js from '@eslint/js';
import tseslint from 'typescript-eslint';
import reactHooks from 'eslint-plugin-react-hooks';

export default tseslint.config(
  { ignores: ['**/dist/**', '**/.next/**', '**/coverage/**'] },
  js.configs.recommended,
  ...tseslint.configs.recommendedTypeChecked,
  {
    files: ['**/*.{ts,tsx}'],
    languageOptions: { parserOptions: { projectService: true, tsconfigRootDir: import.meta.dirname } },
    plugins: { 'react-hooks': reactHooks },
    rules: {
      ...reactHooks.configs.recommended.rules,
      '@typescript-eslint/no-floating-promises': 'error',
      '@typescript-eslint/consistent-type-imports': ['error', { prefer: 'type-imports' }],
    },
  },
  { files: ['**/*.js', '**/*.mjs'], ...tseslint.configs.disableTypeChecked }
);
```

## 3. Governance Monorepo, Pre-Commit & Migrasi Bertahap
- **Pre-Commit Cepat**: gunakan `lefthook` atau `husky` + `lint-staged` yang menjalankan `biome check --write --no-errors-on-unmatched` hanya pada file staged (< 300ms).
- **Zero Formatting Noise**: selalu matikan aturan stylistic ESLint (pakai `eslint-config-prettier` atau serahkan 100% ke Biome) agar tidak terjadi ping-pong formatting antara editor dan CI.
- **Aturan Baru Tanpa Memblokir Repo Legacy**: aktifkan aturan ketat pada direktori baru via `overrides` / `files`, atau jalankan pemeriksaan khusus pada `git diff` PR sambil menyelesaikan utang lint lama bertahap.

## 4. Standar Output
- Sajikan file konfigurasi lengkap (`biome.json` dan/atau `eslint.config.mjs`), script `package.json` (`lint`, `lint:ci`, `format`), dan integrasi pre-commit + GitHub Actions.
