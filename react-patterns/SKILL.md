---
name: react-patterns
title: React & komponen UI modern
category: code
weight: 3
summary: Komponen, state, efek, performa, formulir, data fetching, struktur proyek.
triggers: react, reactjs, next.js, nextjs, jsx, hooks, usestate, useeffect, komponen react, vite react, state management, zustand, redux, tailwind, shadcn
---
# Pola Pengembangan React Modern yang Bersih & Skalabel

Tulis kode React (18/19) yang deklaratif, mudah dipelihara, bebas bug sinkronisasi state, dan cepat di-render.

## 1. Manajemen State Tanpa Over-Engineering
- **Turunkan state, jangan menduplikasi**: jika nilai bisa dihitung dari props/state yang ada (mis. `filteredItems`, `totalPrice`), hitung langsung saat render (atau bungkus `useMemo` bila komputasi berat) — JANGAN simpan di `useState` lalu menyinkronkannya lewat `useEffect`.
- **Pilih tempat state yang tepat**:
  - State lokal UI (buka/tutup, input) → `useState` / `useReducer`.
  - State URL (filter, halaman, tab, query pencarian) → URL search params agar bisa di-bookmark & di-share.
  - Server state (data API, caching, mutasi) → TanStack Query / SWR (hindari `useEffect` fetch manual tanpa pembatalan).
  - Global client state ringan (tema, keranjang, sesi) → React Context terpisah (state & dispatch) atau Zustand.

## 2. Disiplin `useEffect` & Data Fetching Aman
- Gunakan `useEffect` HANYA untuk sinkronisasi dengan sistem eksternal (DOM, WebSocket, timer, subscription, fetch).
- Wajib sediakan fungsi *cleanup* (`AbortController` untuk fetch, `clearInterval`, `removeEventListener`) agar bebas *race condition* dan kebocoran memori (termasuk di React StrictMode).
- Gunakan `key` yang stabil dan unik (ID data, BUKAN index array untuk daftar yang bisa diubah/diurutkan).

## 3. Komposisi Komponen, Formulir & Performa
- Lebih pilih **komposisi (`children`, slot props)** ketimbang komponen raksasa dengan 20 boolean props.
- Formulir kompleks: validasi skema (Zod + React Hook Form atau controlled state bersih), tangani state `submitting`, disabled button ganda, dan pesan error per field.
- Pasang **Error Boundary** di level halaman/fitur agar satu widget rusak tidak merobohkan seluruh aplikasi.
- Optimasi performa hanya setelah mengukur: pisahkan komponen yang sering berubah agar tidak me-render ulang seluruh pohon, gunakan `React.lazy` + `Suspense` untuk halaman/komponen berat.
