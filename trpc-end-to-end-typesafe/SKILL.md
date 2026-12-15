---
name: trpc-end-to-end-typesafe
title: tRPC End-to-End Type-Safe API Architecture
category: code
weight: 3
summary: Arsitektur API TypeScript end-to-end dengan tRPC v11: modular routers, middleware Auth/RBAC, Zod validation, SuperJSON, React Query hydration, dan optimasi batching.
triggers: trpc, createtrpcrouter, protectedprocedure, trpc middleware, end to end type safety, superjson, trpc batching
---

# tRPC End-to-End Type-Safe API Architecture

**tRPC** menghilangkan lapisan duplikasi skema/codegen pada monorepo TypeScript fullstack (Next.js, Expo/React Native, Electron, Vite) dengan berbagi tipe `AppRouter` secara langsung antara server dan client pada *compile-time* tanpa overhead runtime tambahan.

## 1. Struktur Router Modular & Context Terukur
- **Jangan Tumpuk di Satu File**: Pisahkan router per domain (`routers/orders.ts`, `routers/billing.ts`) lalu gabungkan di `root.ts` (`appRouter`). Ekspor **`export type AppRouter = typeof appRouter`** sebagai *type-only import* di frontend agar kode server (Prisma/DB/secrets) tidak pernah bocor ke bundle klien!
- **Context Ringan & Per-Request**: Isi `createTRPCContext` hanya dengan hal yang dibutuhkan setiap request (session/JWT terverifikasi, `db` client, `requestId`, `logger`). Hindari query DB berat di context jika tidak semua prosedur membutuhkannya.

## 2. Reusable Procedures & Middleware Chain (AuthZ / RBAC)
Bangun hierarki prosedur yang mempersempit tipe `ctx` secara otomatis (*context narrowing*):
```typescript
// src/server/trpc.ts
import { initTRPC, TRPCError } from "@trpc/server";
import superjson from "superjson";

const t = initTRPC.context<Context>().create({
  transformer: superjson,
  errorFormatter({ shape, error }) {
    return {
      ...shape,
      data: { ...shape.data, zodError: error.cause instanceof ZodError ? error.cause.flatten() : null },
    };
  },
});

export const publicProcedure = t.procedure;
export const protectedProcedure = t.procedure.use(({ ctx, next }) => {
  if (!ctx.session?.user) throw new TRPCError({ code: "UNAUTHORIZED" });
  return next({ ctx: { session: ctx.session, user: ctx.session.user } });
});
export const tenantAdminProcedure = protectedProcedure.use(({ ctx, next }) => {
  if (ctx.user.role !== "ADMIN") throw new TRPCError({ code: "FORBIDDEN" });
  return next();
});
```

## 3. Validasi Ketat, Output Filtering & Performa
- **Wajib Validasi Input & Output Sensitif**: Setiap mutasi wajib memakai `.input(z.object(...).strict())`. Gunakan `.output(...)` atau `select` eksplisit di Prisma/Drizzle agar field sensitif (`passwordHash`, `internalNotes`) tidak pernah tak sengaja terkirim ke klien!
- **HTTP Batching & Caching**: Gunakan `httpBatchStreamLink` (tRPC v11) untuk streaming respons cepat tanpa menunggu prosedur paling lambat selesai di dalam satu batch. Untuk query publik yang bisa di-cache CDN, pisahkan route `GET` dengan header `Cache-Control: s-maxage=60, stale-while-revalidate=300` (nonaktifkan batching pada query cacheable agar URL cache key bersih).
- **Kapan Tidak Memakai tRPC**: Untuk **Public API pihak ketiga**, webhook eksternal, atau klien non-TypeScript (Go/Python/Swift), gunakan REST/OpenAPI atau gRPC; atau tambahkan adapter `trpc-to-openapi` pada endpoint tertentu saja.

## 4. Failure Modes & Mitigasi
- **TypeScript Compiler (IDE) Melambat di Monorepo Besar**: Terjadi ketika `AppRouter` mengembalikan tipe ORM mentah super-kompleks pada 100+ prosedur. Solusi: definisikan tipe return eksplisit (DTO) pada prosedur berat dan aktifkan `composite: true` / Project References di `tsconfig.json`.
- **Server-Side Leakage**: Mengimpor `appRouter` (value) alih-alih `import type { AppRouter }` di komponen klien. Pasang ESLint rule `no-restricted-imports` pada folder client.

## 5. Standar Output
- Sajikan struktur `trpc.ts` (context, `protectedProcedure`, `errorFormatter`), contoh router domain dengan Zod + DTO aman, setup `httpBatchStreamLink` / SSR hydration, dan contoh unit test memakai `createCaller`.
