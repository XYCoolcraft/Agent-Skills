---
name: drag-and-drop-dndkit-pragmatic
title: Accessible Drag-and-Drop: dnd-kit & Pragmatic Drag and Drop
category: code
weight: 3
summary: Implementasi drag-and-drop kanban, tree, dan file reorder yang mulus & aksesibel: dnd-kit sensors/DragOverlay, Pragmatic DnD, keyboard reordering, dan fractional indexing.
triggers: dnd-kit, pragmatic drag and drop, drag and drop kanban, SortableContext, DragOverlay, PointerSensor, KeyboardSensor, fractional indexing
---
# Accessible Drag-and-Drop: dnd-kit & Pragmatic Drag and Drop

Implementasikan interaksi drag-and-drop (papan Kanban multi-kolom, reorder daftar/tree bersarang, jadwal kalender) yang responsif di mouse, touch mobile, dan **100% dapat dioperasikan dengan keyboard + screen reader**.

## 1. Memilih Pustaka: `dnd-kit` vs Pragmatic Drag and Drop (Atlassian)
- **Pragmatic Drag and Drop (`@atlaskit/pragmatic-drag-and-drop`)**: dibangun di atas native HTML5 Drag and Drop API, ukuran core super kecil (~4.7 KB), *framework-agnostic*, sangat cepat pada halaman raksasa (seperti Jira/Trello), dan mendukung drag lintas tab/window maupun file OS.
- **`dnd-kit`**: berbasis Pointer/Keyboard/Touch sensors kustom, sangat kuat untuk animasi transform halus selama drag, kustomisasi collision detection (`closestCorners`, `pointerWithin`), dan integrasi React yang deklaratif.

## 2. Pola Produksi `dnd-kit` (Kanban Multi-Kontainer)
- **Wajib `DragOverlay` + Portal**: jangan menggeser elemen asli di dalam kontainer `overflow: auto/hidden` (elemen akan terpotong batas scrollbar!). Render pratinjau di `<DragOverlay>` sambil menyetel `opacity: 0.35` pada item sumber asli.
- **Activation Constraint**: selalu pasang `activationConstraint: { distance: 6 }` pada `PointerSensor` (dan `{ delay: 200, tolerance: 6 }` pada `TouchSensor`) agar klik tombol/link di dalam kartu dan scroll vertikal di mobile tidak salah terpicu sebagai drag!
```tsx
const sensors = useSensors(
  useSensor(PointerSensor, { activationConstraint: { distance: 6 } }),
  useSensor(KeyboardSensor, { coordinateGetter: sortableKeyboardCoordinates })
);
```
- **Collision Detection Multi-Kolom**: `closestCenter` sering gagal saat menyeret kartu ke kolom Kanban yang kosong! Gunakan strategi komposit: prioritaskan `pointerWithin` -> fallback ke `rectIntersection` -> lalu `closestCorners` pada item di dalam kontainer target.

## 3. Persistensi Urutan di Backend: Fractional Indexing
- **JANGAN Kirim `UPDATE order = 0..N` untuk Seluruh Baris** setiap kali 1 kartu dipindah! Itu menciptakan lock database dan konflik saat 2 user memindah kartu bersamaan.
- Gunakan **Fractional Indexing** (mis. pustaka `fractional-indexing` berbasis string leksikografis seperti `"a0"`, `"a0V"`, `"a1"`): saat memindah kartu ke antara item A dan B, klien hanya menghitung 1 `rank` baru (`generateKeyBetween(prevRank, nextRank)`) dan mengirim **1 request PATCH** untuk 1 baris saja!

## 4. Aksesibilitas & Edge Cases Wajib
- **Screen Reader Announcements (`aria-live`)**: selalu sediakan `accessibility.announcements` (di dnd-kit) atau `@atlaskit/pragmatic-drag-and-drop-live-region` agar pengguna pembaca layar mendengar: *"Mengambil kartu 'Desain Login', posisi 2 dari 5 di kolom To Do. Dipindahkan ke kolom In Progress, posisi 1 dari 3."*
- **Touch Action CSS**: tambahkan `touch-action: none` HANYA pada *drag handle* (ikon grip), BUKAN pada seluruh kartu, agar pengguna mobile tetap bisa menggulir halaman dengan menyentuh badan kartu.
- **Auto-Scroll**: aktifkan auto-scroll halus saat kursor mendekati tepi kontainer scrollable, dan nonaktifkan sementara saat menguji performa daftar virtual.

## 5. Standar Output
- Sertakan setup sensors dengan activation constraint, `DragOverlay`, collision detection untuk kolom kosong, pengumuman `aria-live`, dan kalkulasi `fractional-indexing` untuk simpan urutan.
