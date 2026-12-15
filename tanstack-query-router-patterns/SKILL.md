---
name: tanstack-query-router-patterns
title: TanStack Query v5 & TanStack Router Type-Safe Patterns
category: code
weight: 3
summary: Arsitektur data server dan routing 100% type-safe: queryOptions factory, optimistic updates, infinite queries, search params validation, dan route loaders.
triggers: tanstack query, react query v5, tanstack router, queryOptions, useSuspenseQuery, useInfiniteQuery, useMutation optimistic, validateSearch
---
# TanStack Query v5 & TanStack Router Type-Safe Patterns

Pisahkan secara tegas *server state* dari *client state*, hilangkan race condition caching, dan kunci seluruh rute serta query string URL dengan inferensi TypeScript end-to-end.

## 1. Query Key & `queryOptions` Factory (Single Source of Truth)
- Jangan pernah menulis string `queryKey` secara ad-hoc di banyak komponen. Pusatkan di factory menggunakan helper `queryOptions()` (v5) sehingga `useQuery`, `useSuspenseQuery`, `prefetchQuery`, dan `getQueryData` otomatis berbagi tipe return yang identik:
```ts
import { queryOptions } from '@tanstack/react-query';

export const invoiceQueries = {
  all: () => ['invoices'] as const,
  list: (filters: InvoiceFilter) =>
    queryOptions({
      queryKey: [...invoiceQueries.all(), 'list', filters] as const,
      queryFn: ({ signal }) => fetchInvoices(filters, { signal }),
      staleTime: 60_000,
    }),
  detail: (id: string) =>
    queryOptions({
      queryKey: [...invoiceQueries.all(), 'detail', id] as const,
      queryFn: ({ signal }) => fetchInvoiceById(id, { signal }),
      staleTime: 5 * 60_000,
    }),
};
```
- Selalu teruskan `signal` dari `queryFn` ke `fetch()` agar pembatalan request otomatis bekerja saat pengguna berpindah halaman atau filter berubah cepat.

## 2. Optimistic Updates Aman & Invalidasi Presisi
- Pola wajib mutasi optimistik dengan rollback aman:
  1. `onMutate`: `await queryClient.cancelQueries({ queryKey })` -> simpan `previous = queryClient.getQueryData(key)` -> update cache dengan `setQueryData` secara immutable -> return `{ previous }`.
  2. `onError`: kembalikan `queryClient.setQueryData(key, context?.previous)`.
  3. `onSettled`: panggil `queryClient.invalidateQueries({ queryKey })` agar data akhirnya tersinkron dengan server.
- Gunakan `placeholderData: keepPreviousData` untuk paginasi agar tabel tidak berkedip kosong saat berpindah halaman.

## 3. TanStack Router: Type-Safe Search Params & Preload Loader
- Perlakukan URL search params sebagai **state manager utama** untuk filter, sort, dan paginasi, divalidasi dengan Zod/Valibot di `validateSearch`:
```tsx
export const Route = createFileRoute('/invoices/')({
  validateSearch: z.object({
    page: z.number().int().min(1).catch(1),
    status: z.enum(['all', 'paid', 'overdue']).catch('all'),
  }),
  loaderDeps: ({ search }) => ({ page: search.page, status: search.status }),
  loader: ({ context: { queryClient }, deps }) =>
    queryClient.ensureQueryData(invoiceQueries.list(deps)),
});
```
- Aktifkan `defaultPreload: 'intent'` pada router agar saat kursor hover di atas `<Link>`, `loader` otomatis mem-prefetch data ke cache TanStack Query sebelum klik selesai.

## 4. Edge Cases & Failure Modes
- **`staleTime` vs `gcTime`**: default `staleTime: 0` membuat setiap mount memicu refetch; atur `staleTime` sesuai volatilitas data dan jangan kebalik dengan `gcTime` (waktu pembersihan cache tidak aktif).
- **Waterfall dengan `useSuspenseQuery`**: memanggil dua `useSuspenseQuery` berurutan di satu komponen menyebabkan waterfall; gunakan `useSuspenseQueries` atau preload paralel di route `loader`.

## 5. Standar Output
- Sajikan `queryOptions` factory, route definition dengan `validateSearch` + `ensureQueryData`, serta mutasi dengan rollback optimistik yang lengkap.
