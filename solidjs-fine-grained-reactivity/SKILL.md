---
name: solidjs-fine-grained-reactivity
title: SolidJS Fine-Grained Signals & Reactive Architecture
category: code
weight: 3
summary: Reaktivitas fine-grained SolidJS tanpa Virtual DOM: createSignal, createMemo, createStore, createResource, control flow (<For>/<Show>), dan SolidStart.
triggers: solidjs, solid-js, createSignal, createEffect, createMemo, createStore, createResource, solidstart
---
# SolidJS Fine-Grained Signals & Reactive Architecture

Rancang komponen SolidJS dengan performa mendekati vanilla JS melalui grafik reaktivitas *fine-grained*: fungsi komponen hanya dieksekusi **sekali** saat mount, dan hanya node DOM spesifik yang diperbarui saat signal berubah.

## 1. Aturan Emas Pelacakan Reaktivitas (Tracking Scope)
- **JANGAN Destructure Props**: `function Card({ title })` memutus pelacakan reaktivitas karena membaca getter `props.title` di luar tracking scope. Selalu akses `props.title`, atau gunakan `splitProps(props, ['title'])` dan `mergeProps({ size: 'md' }, props)`.
- **Signal vs Memo vs Store**:
  - `createSignal(init)`: untuk nilai primitif atau referensi sederhana.
  - `createMemo(() => ...)`: untuk nilai turunan mahal yang di-cache dan hanya memicu downstream bila hasil akhirnya berubah (mencegah komputasi ulang berantai).
  - `createStore(obj)` + `produce()` / path setter: untuk state objek/array bersarang dalam agar mutasi satu field (`setStore('items', i, 'done', true)`) tidak memicu ulang render item lain.
```tsx
const [state, setState] = createStore({ filter: '', todos: [] as Todo[] });
const visibleTodos = createMemo(() =>
  state.todos.filter((t) => t.title.toLowerCase().includes(state.filter.toLowerCase()))
);
```

## 2. Control Flow Primitives & Async Resources
- **Wajib Pakai `<For>` dan `<Index>` (Bukan `.map()`)**:
  - `<For each={items()}>`: memetakan berdasarkan **referensi objek**; ideal untuk daftar item yang bisa diurutkan/ditambah/dihapus tanpa menghancurkan DOM node yang ada.
  - `<Index each={primitives()}>`: memetakan berdasarkan **indeks array**; ideal untuk daftar string/angka atau input form yang nilainya sering berubah agar input tidak kehilangan fokus.
- **`<Show>` & `<Switch>/<Match>`**: gunakan `<Show when={user()} keyed>` bila seluruh subtree perlu di-remount saat referensi objek `user` berganti; gunakan callback `(u) => <div>{u().name}</div>` untuk tipe non-null yang tetap reaktif.
- **Async Data dengan `createResource`**: hubungkan signal sumber ke fetcher (`const [data, { refetch, mutate }] = createResource(selectedId, fetchDetail)`), lalu kombinasikan dengan `<Suspense>` dan `<ErrorBoundary>` agar mendukung SSR streaming otomatis.

## 3. Edge Cases, Ownership & Cleanup
- **Orphan Computations**: setiap `createEffect` atau `createMemo` wajib dibuat di dalam reactive owner (komponen atau `createRoot`). Jika membuat effect di dalam callback async/timer, bungkus dengan `runWithOwner(owner, ...)` dan selalu daftarkan pembersihan lewat `onCleanup(() => ...)`.
- **Hindari `createEffect` untuk Sinkronisasi State**: jangan tulis `createEffect(() => setFullName(first() + ' ' + last()))`; gunakan `createMemo` atau fungsi getter biasa `const fullName = () => ...`.
- **Batching & Untrack**: gunakan `batch(() => { setA(1); setB(2); })` di luar event handler sinkron (mis. callback WebSocket) dan `untrack(() => count())` saat membaca signal tanpa mendaftarkan dependensi.

## 4. Standar Output
- Pastikan 0 destructuring props, penggunaan `<For>`/`<Index>`/`<Show>` yang tepat, `onCleanup` pada setiap subscription/listener, dan `createMemo` untuk derivasi berat.
