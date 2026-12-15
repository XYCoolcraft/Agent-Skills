---
name: virtualized-tables-infinite-lists
title: Virtualized Data Tables & Infinite Lists (TanStack Virtual/Table)
category: code
weight: 3
summary: Rendering tabel & daftar 100.000+ baris pada 60 FPS: TanStack Table v8, TanStack Virtual dynamic row heights, sticky pinned columns, dan cursor pagination.
triggers: virtualized table, tanstack table, tanstack virtual, useVirtualizer, infinite list virtualization, 100k rows table, sticky columns table, react-virtuoso
---
# Virtualized Data Tables & Infinite Lists (TanStack Virtual/Table)

Render tabel finansial, log audit, dan katalog berisi puluhan hingga ratusan ribu baris pada **60 FPS konstan** dengan menjaga jumlah node DOM aktif di bawah ~50–100 baris saja.

## 1. Menggabungkan TanStack Table v8 + TanStack Virtual v3
- Pisahkan *headless data engine* (`useReactTable` untuk sorting, filtering, column pinning, row selection, resizing) dari *windowing engine* (`useVirtualizer` untuk merender hanya baris terlihat + `overscan: 10`).
- **Wajib `translateY` Positioning (Bukan Margin/Top)**: posisikan setiap baris virtual dengan `transform: translateY(${virtualRow.start}px)` di dalam kontainer setinggi `rowVirtualizer.getTotalSize()` agar berjalan murni di compositor GPU:
```tsx
const rowVirtualizer = useVirtualizer({
  count: rows.length,
  getScrollElement: () => parentRef.current,
  estimateSize: () => 44,
  overscan: 8,
  getItemKey: (index) => rows[index].id,
});
```
- **Tinggi Baris Dinamis**: bila baris memiliki tinggi bervariasi (teks multiline/expandable), pasang `ref={rowVirtualizer.measureElement}` dan `data-index={virtualRow.index}` pada elemen baris — pastikan `estimateSize` mendekati rata-rata aktual agar scrollbar tidak melompat liar.

## 2. Infinite Scroll Berbasis Cursor & Server-Side Operations
- Untuk dataset > 10.000 baris, pindahkan sorting, filtering, dan paginasi ke server (`manualSorting: true`, `manualFiltering: true`) dan padukan dengan `useInfiniteQuery` (cursor-based pagination, bukan `OFFSET` lambat).
- Picu `fetchNextPage()` ketika `lastVirtualItem.index >= allRows.length - 5 && hasNextPage && !isFetchingNextPage` di dalam `useEffect`.
- **Hindari `display: table` untuk Virtualization Kompleks**: `<table>` HTML standar sering bermasalah dengan tinggi absolut + sticky pinned columns; gunakan CSS Grid/Flex dengan `role="grid"`, `role="row"`, `role="gridcell"`, dan `aria-rowcount` / `aria-rowindex` agar aksesibilitas screen reader tetap akurat!

## 3. Sticky Header, Column Pinning & Column Resizing 60 FPS
- **Column Resizing Tanpa Re-Render Sel**: hitung lebar semua kolom sekali di root tabel lalu injeksikan sebagai CSS Variables (`--col-email-size: 220px`) pada wrapper tabel; setiap sel cukup membaca `width: calc(var(--col-email-size) * 1px)` sehingga saat kolom di-drag, 0 sel React perlu re-render.
- **Sticky Left/Right Pinned Columns**: gunakan `column.getStart('left')` untuk `position: sticky; left: ...` dengan `background-color` solid (bukan transparan) dan bayangan halus saat tabel sedang di-scroll horizontal.

## 4. Edge Cases & Failure Modes
- **Browser Max Scroll Height Limit**: beberapa browser membatasi tinggi elemen CSS (~16–33 juta piksel). Bila ada 1.000.000 baris x 44px = 44 juta piksel, gunakan *virtual scroll scaling* atau paginasi hybrid agar baris bawah tidak terpotong.
- **Selection & Keyboard Nav**: simpan seleksi baris sebagai `Record<RowId, boolean>` (bukan indeks array!) agar seleksi tidak salah sasaran saat data di-sort/filter. Dukung `Shift+Click` range selection dan navigasi panah sel.

## 5. Standar Output
- Sertakan integrasi TanStack Table + TanStack Virtual lengkap dengan `getItemKey`, CSS Variable column resizing, ARIA grid attributes (`aria-rowcount`/`aria-rowindex`), dan pemicu infinite cursor fetch.
