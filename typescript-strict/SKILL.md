---
name: typescript-strict
title: TypeScript yang ketat dan ekspresif
category: code
weight: 1
summary: tsconfig strict, tipe sempit, generics, discriminated union, zod, tipe API.
triggers: typescript, tsconfig, tipe data ts, generics, interface vs type, zod, type error ts, ts error, strict mode
---
# TypeScript Ketat, Aman & Ekspresif (Zero-`any`)

Manfaatkan sistem tipe TypeScript untuk menangkap bug di waktu kompilasi, membuat kontrak data eksplisit, dan menjaga autocomplete IDE tetap tajam tanpa boilerplate berlebihan.

## 1. Konfigurasi `tsconfig.json` Ketat
Aktifkan fondasi keamanan tipe sejak awal proyek:
```json
{
  "compilerOptions": {
    "strict": true,
    "noUncheckedIndexedAccess": true,
    "exactOptionalPropertyTypes": true,
    "noImplicitOverride": true,
    "verbatimModuleSyntax": true
  }
}
```
- **Ganti `any` dengan `unknown`** pada batas sistem (JSON, respons API, `catch (err)`), lalu persempit menggunakan *type guard* atau validasi runtime (`zod`).
- Hindari type assertion paksa (`as Foo`, `as any`, `!`) kecuali ada invarian yang benar-benar terbukti; jelaskan alasannya dalam komentar singkat bila terpaksa.

## 2. Pola Pemodelan Tipe Berdaya Tinggi
- **Discriminated Unions** untuk state mesin dan hasil operasi (mustahil masuk ke state tak valid):
  ```ts
  type FetchState<T> =
    | { status: 'idle' }
    | { status: 'loading' }
    | { status: 'success'; data: T }
    | { status: 'error'; message: string };
  ```
- **Exhaustiveness check**: pastikan semua cabang union tertangani lewat `const _never: never = state;`.
- **`as const` + `satisfies`**: pertahankan tipe literal sekaligus memvalidasi bentuk objek konfigurasi tanpa melebarkan tipenya.
- **Satu sumber kebenaran validasi + tipe**: definisikan skema `const UserSchema = z.object(...)` lalu turunkan `type User = z.infer<typeof UserSchema>`.
- Verifikasi akhir: jalankan `tsc --noEmit` hingga nol error dan nol `@ts-ignore` baru.
