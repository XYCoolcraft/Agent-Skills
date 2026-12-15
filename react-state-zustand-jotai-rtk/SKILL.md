---
name: react-state-zustand-jotai-rtk
title: Client State Architecture: Zustand, Jotai & Redux Toolkit
category: code
weight: 3
summary: Pemilihan dan arsitektur client state React produksi: Zustand slices & selectors, Jotai atomic derived state, dan Redux Toolkit (RTK) normalized entities.
triggers: zustand, jotai, redux toolkit, rtk query, createSlice, createEntityAdapter, useShallow, atomic state
---
# Client State Architecture: Zustand, Jotai & Redux Toolkit

Pilih pustaka state management berdasarkan karakteristik masalah — bukan tren — dan hindari menyimpan *server cache* di global client store jika sudah ditangani TanStack Query atau RTK Query.

## 1. Matriks Pemilihan Arsitektur
- **Zustand**: paling cocok untuk UI/domain state berukuran kecil hingga menengah (cart, modal manager, canvas viewport, editor preferences) dengan boilerplate minimal dan akses mudah di luar React (`store.getState()`).
- **Jotai**: unggul untuk state *fine-grained* saling bergantung dengan frekuensi update tinggi (spreadsheet sel, node graph editor, form builder) karena hanya komponen yang berlangganan atom spesifik yang re-render.
- **Redux Toolkit (RTK)**: standar terbaik untuk aplikasi enterprise besar dengan banyak tim, alur aksi kompleks yang butuh audit trail/Redux DevTools time-travel, middleware `createListenerMiddleware`, atau pemakaian terpadu dengan **RTK Query**.

## 2. Pola Produksi Zustand (Anti Re-Render & Slices)
- **Wajib Selector Atomik / `useShallow`**: JANGAN pernah tulis `const { a, b } = useStore()` karena setiap perubahan field apa pun di store akan memicu re-render komponen tersebut.
```ts
import { create } from 'zustand';
import { useShallow } from 'zustand/react/shallow';
import { immer } from 'zustand/middleware/immer';

interface WorkspaceState {
  selectedIds: string[];
  zoom: number;
  toggleSelect: (id: string) => void;
}
export const useWorkspaceStore = create<WorkspaceState>()(
  immer((set) => ({
    selectedIds: [],
    zoom: 1,
    toggleSelect: (id) =>
      set((draft) => {
        const idx = draft.selectedIds.indexOf(id);
        idx >= 0 ? draft.selectedIds.splice(idx, 1) : draft.selectedIds.push(id);
      }),
  }))
);
// Konsumsi aman:
const [zoom, toggleSelect] = useWorkspaceStore(useShallow((s) => [s.zoom, s.toggleSelect]));
```
- **SSR Safety (Next.js/Remix)**: JANGAN gunakan module-level singleton store untuk data spesifik user di SSR (risiko kebocoran data lintas-request!). Buat store per-request via `createStore` + React Context Provider.

## 3. Pola Produksi Jotai & Redux Toolkit
- **Jotai Derived & Split Atoms**: gunakan `atom((get) => ...)` untuk derivasi murni, `atomWithStorage` untuk persistensi, dan `splitAtom(listAtom)` agar mutasi satu item array tidak me-render ulang item lain. Bungkus tree dengan `<Provider>` terisolasi untuk SSR dan unit test.
- **RTK Normalized State**: gunakan `createEntityAdapter<Order>()` untuk koleksi besar (lookup O(1) lewat `entities[id]`), `createSelector` (Reselect) untuk memoized selector, dan `createListenerMiddleware` alih-alih Redux Saga untuk efek samping asinkron yang type-safe.

## 4. Edge Cases & Failure Modes
- **Persist Hydration Mismatch**: `persist` middleware Zustand/Jotai membaca `localStorage` di klien; sediakan flag `_hasHydrated` atau gunakan `skipHydration: true` + `rehydrate()` di `useEffect` agar tidak memicu React hydration error.
- **Circular Dependency di Slices**: pisahkan tipe `StateCreator<FullStore, [], [], Slice>` ke file `types.ts` terpisah.

## 5. Standar Output
- Jelaskan alasan pemilihan (Zustand vs Jotai vs RTK), sertakan struktur store/slice/atom bertipe TypeScript penuh, contoh selector anti re-render, dan panduan SSR isolation.
