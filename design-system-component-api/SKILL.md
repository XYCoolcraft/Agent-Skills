---
name: design-system-component-api
title: Design System Architecture & Component API Design
category: design
weight: 3
summary: Merancang Design System yang tahan lama: API komponen polimorfik/compound, aksesibilitas keyboard, token semantik, dan tata kelola versi.
triggers: design system, component api, compound component, storybook, radix ui, headless ui, component library
---

# Design System Architecture & Component API Design

Design System yang sukses terasa natural dipakai oleh developer; Design System yang gagal penuh dengan 40 prop boolean (`isLarge`, `hasLeftIcon`, `noBorder`, `isDangerOutline`) yang saling bertabrakan dan akhirnya di-bypass dengan inline CSS.

## 1. Prinsip Desain API Komponen
- **Composition Over Configuration**: Untuk komponen kompleks (`Modal`, `Dropdown`, `Tabs`, `Card`, `Accordion`), gunakan **Compound Components / Slots** (`<Dialog.Root><Dialog.Trigger /><Dialog.Content>...</Dialog.Content></Dialog.Root>`) daripada satu objek config raksasa atau 25 prop boolean.
- **Enum Variants, Bukan Boolean Saling Eksklusif**: Gunakan `variant="primary" | "secondary" | "danger"` dan `size="sm" | "md" | "lg"` daripada `isPrimary`, `isDanger`, `isSmall`.
- **Controlled & Uncontrolled Support**: Komponen interaktif (`Input`, `Select`, `Tabs`, `Dialog`) idealnya mendukung mode uncontrolled (`defaultValue`) maupun controlled (`value` + `onValueChange`) secara mulus.
- **Forward Props & Refs**: Selalu teruskan native HTML attributes (`...rest`), `ref`, `aria-*`, dan `data-*` ke elemen DOM utama agar integrasi form library dan testing tidak terhambat.

## 2. Aksesibilitas & Headless Primitives
- Jangan menulis ulang fokus trap, roving tabindex, collision-aware popover, atau screen-reader announcements dari nol—bangun di atas primitive teruji (**Radix UI**, **React Aria**, **Ark UI**, **Headless UI**) lalu terapkan visual token sendiri.
- Semua komponen interaktif wajib punya state lengkap: `default`, `hover`, `active`, `focus-visible`, `disabled`, `loading`, dan `error`.

## 3. Token 3-Lapis & Governance
- Pisahkan **Primitive Tokens** (`blue-600`) → **Semantic Tokens** (`surface-primary`, `text-muted`, `border-focus`) → **Component Tokens** (`btn-bg-hover`) agar dark mode dan multi-brand theming bekerja otomatis tanpa mengubah komponen.
- Dokumentasikan aturan *Do / Don't*, anatomi, keyboard shortcuts, dan kontrak breaking-change di Storybook.

## 4. Standar Output
- Berikan desain TypeScript API komponen yang ergonomis, implementasi bersih berbasis semantic tokens, serta contoh pemakaian dan checklist aksesibilitasnya.
