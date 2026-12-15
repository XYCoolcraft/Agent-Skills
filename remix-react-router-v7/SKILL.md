---
name: remix-react-router-v7
title: Remix & React Router v7 Full-Stack Web Standards
category: code
weight: 3
summary: Arsitektur full-stack React Router v7 / Remix: nested routes, loader/action, useFetcher, optimistic UI, streaming defer, dan HTTP caching.
triggers: remix run, react router v7, react-router v7, useFetcher, clientLoader, route loader action, remix form, ErrorBoundary route
---
# Remix & React Router v7 Full-Stack Web Standards

Bangun aplikasi React full-stack berbasis standar Web Fetch API (`Request`, `Response`, `FormData`, `Headers`) dengan mutasi tanpa boilerplate state management dan pemuatan data paralel tanpa waterfall.

## 1. Nested Routes, Paralel `loader` & Type-Safe Route Modules
- Manfaatkan **Nested Routing** agar layout, sidebar, dan tab memuat data secara paralel di server sekaligus mengisolasi error pada segmen rute terdekat melalui `ErrorBoundary` per rute.
- Gunakan auto-generated `Route.LoaderArgs` dan `Route.ComponentProps` dari `react-router typegen` (`./+types/<route>`) agar tipe `loaderData` dan `actionData` 100% sinkron tanpa casting manual:
```tsx
import type { Route } from "./+types/project";
import { data, redirect } from "react-router";

export async function loader({ params, request }: Route.LoaderArgs) {
  const user = await requireUser(request);
  const project = await db.project.findFirst({ where: { id: params.id, orgId: user.orgId } });
  if (!project) throw data("Proyek tidak ditemukan", { status: 404 });
  return { project };
}
```
- **Streaming Data Lambat**: kembalikan Promise yang belum di-await dari `loader` lalu render dengan `<Suspense>` + `<Await resolve={data.analytics}>` agar shell halaman tampil seketika tanpa menunggu kueri lambat.

## 2. Mutasi via `<Form>`, `useFetcher` & Optimistic UI
- **Navigasi Mutasi (`<Form method="post">`)**: gunakan untuk aksi yang mengubah URL (buat proyek baru, login, hapus halaman saat ini) lalu akhiri `action` dengan `redirect(...)` (pola PRG — Post/Redirect/Get).
- **Mutasi Non-Navigasi (`useFetcher`)**: gunakan untuk aksi inline (toggle favorit, centang todo, edit sel tabel, tambah komentar) agar tidak memicu navigasi atau menambah entri history.
- **Optimistic UI Berbasis `fetcher.formData`**:
```tsx
const fetcher = useFetcher();
const isStarred = fetcher.formData
  ? fetcher.formData.get("starred") === "true"
  : item.starred;
```
Setelah `action` selesai, React Router otomatis me-revalidate semua `loader` aktif sehingga UI selalu konsisten dengan database tanpa `invalidateQueries` manual.

## 3. `clientLoader`, HTTP Caching & Edge Cases
- **Kontrol Revalidasi**: gunakan `shouldRevalidate` hanya saat rute benar-benar statis agar mutasi di child route tidak memicu kueri mahal berulang; berhati-hatilah karena salah konfigurasi bisa membuat data stale.
- **Double Submit & Race Conditions**: bedakan beberapa form di satu rute menggunakan `<input type="hidden" name="intent" value="archive" />` dan nonaktifkan tombol saat `navigation.state !== "idle"` atau `fetcher.state !== "idle"`.
- **Session & Cookie Security**: simpan sesi dengan `createCookieSessionStorage` (`httpOnly: true`, `sameSite: "lax"`, `secure: process.env.NODE_ENV === "production"`, `secrets: [env.SESSION_SECRET]`).
- **Headers Merge**: ekspor `headers({ loaderHeaders, parentHeaders })` untuk menyetel `Cache-Control: private, max-age=30, stale-while-revalidate=60` pada rute yang aman di-cache.

## 4. Standar Output
- Sertakan modul rute lengkap (`loader`, `action` dengan validasi Zod + intent switch, `ErrorBoundary`, komponen UI dengan optimistic state) dan jelaskan strategi revalidasi serta keamanan sesi.
