---
name: openapi-swagger-contract-testing
title: OpenAPI 3.1 Specification, Codegen & Contract Testing
category: code
weight: 3
summary: Engineering API kontrak-pertama dengan OpenAPI 3.1: linting Spectral, type-safe SDK/server codegen, breaking-change detection (oasdiff), dan contract testing (Pact/Schemathesis).
triggers: openapi, swagger, contract testing, pact testing, oasdiff, spectral openapi, openapi codegen, schemathesis
---

# OpenAPI 3.1 Specification, Codegen & Contract Testing

Dokumentasi API yang ditulis manual di wiki selalu basi dalam 2 minggu. Pendekatan **Spec-First / Contract-Driven** dengan **OpenAPI 3.1** menjadikan spesifikasi sebagai kontrak mesin yang divalidasi otomatis di CI, menghasilkan SDK client/server bertipe ketat, dan mencegah *breaking change* ke konsumen.

## 1. Spesifikasi OpenAPI 3.1 yang Bersih & Reusable
- **Komponen Terpusat (`components/schemas`, `responses`, `parameters`)**: Hindari skema inline berulang. Gunakan `operationId` unik & idiomatis (`listInvoices`, `createRefund`) karena codegen menggunakannya sebagai nama fungsi SDK!
- **Standar Error RFC 9457 (`application/problem+json`)**: Definisikan skema `ProblemDetails` (`type`, `title`, `status`, `detail`, `instance`, `errors[]`) dan rujuk pada setiap respons `400`, `401`, `403`, `404`, `409`, `422`, `429`.
- **Discriminated Unions (`oneOf` + `discriminator`)**: Untuk payload polimorfik (mis. metode pembayaran `bank_transfer` vs `qris` vs `card`), selalu sertakan `discriminator.propertyName` agar generator TypeScript/Go/Kotlin menghasilkan *tagged union* yang rapi.

## 2. Automated Linting & Breaking-Change Gate di CI
```bash
# 1. Lint gaya & keamanan spesifikasi (Spectral / Redocly)
npx @stoplight/spectral-cli lint openapi/api.yaml --fail-severity=error

# 2. Deteksi breaking change dibanding branch main (oasdiff)
oasdiff breaking origin/main:openapi/api.yaml openapi/api.yaml --fail-on ERR

# 3. Generate TypeScript client & types tanpa runtime bloat
npx openapi-typescript openapi/api.yaml -o packages/sdk/src/schema.d.ts
```
- **Codegen Pilihan Produksi**: `openapi-typescript` + `openapi-fetch` (TS), `oapi-codegen` (Go), `orval` (React Query), `openapi-python-client` (Python). **Jangan pernah** mengedit file hasil generate secara manual — regenerasi selalu dari CI/script dan cek `git diff --exit-code`!

## 3. Contract Testing: Schemathesis & Pact
Memiliki file OpenAPI tidak menjamin implementasi server benar-benar mematuhinya!
- **Property-Based Fuzzing dengan Schemathesis**: Otomatis menghasilkan ratusan kombinasi edge-case berdasarkan OpenAPI spec dan memverifikasi server tidak melempar `500 Internal Server Error` serta respons cocok dengan skema:
```bash
schemathesis run openapi/api.yaml --base-url=http://localhost:8080 --checks=all --header="Authorization: Bearer $TEST_TOKEN"
```
- **Consumer-Driven Contract Testing (Pact)**: Di arsitektur microservices, setiap consumer menerbitkan *Pact file* berisi ekspektasi minimalnya; provider memverifikasi seluruh Pact di CI sehingga provider bebas refactor tanpa memutus consumer tersembunyi, tanpa harus menjalankan E2E environment penuh yang rapuh.

## 4. Failure Modes & Mitigasi
- **Spec Drift (Kode Berubah, YAML Lupa Diupdate)**: Pasang middleware validasi respons di environment staging/test (`express-openapi-validator` atau FastAPI native OpenAPI export + `oasdiff` gate).
- **Backward Compatibility Patah Diam-Diam**: Menambah field `required` baru pada request, mengubah tipe `integer` ke `string`, atau menambah enum baru pada response tanpa antisipasi klien lama. Gunakan `oasdiff breaking` sebagai required status check di GitHub.

## 5. Standar Output
- Sajikan potongan spesifikasi OpenAPI 3.1 valid (dengan `operationId`, `discriminator`, RFC 9457 `ProblemDetails`), pipeline CI (`spectral` + `oasdiff` + `schemathesis`), dan strategi codegen SDK.
