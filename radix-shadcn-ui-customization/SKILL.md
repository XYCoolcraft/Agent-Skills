---
name: radix-shadcn-ui-customization
title: Radix UI Primitives & Shadcn UI Customization
category: code
weight: 3
summary: Kustomisasi produksi Radix UI & Shadcn UI: pola asChild/Slot, CVA variants, data-state styling, portal/focus management, dan tema semantic tokens.
triggers: radix ui, shadcn ui, shadcn components, cva class-variance-authority, asChild, radix dialog, radix popover, cn tailwind-merge
---
# Radix UI Primitives & Shadcn UI Customization

Bangun design system internal di atas primitif headless **Radix UI** dan komponen *copy-paste owned* **Shadcn UI** tanpa kehilangan aksesibilitas WAI-ARIA, keyboard navigation, maupun fleksibilitas komposisi.

## 1. Pola Komposisi `asChild`, `Slot` & `cva` Variants
- **Pola `asChild`**: hindari pembungkus DOM berlapis (mis. `<button>` di dalam `<a>` yang ilegal di HTML). Gunakan `asChild` agar Radix menggabungkan props, event handler, dan `ref` langsung ke elemen anak (seperti Next.js `<Link>`):
  - Syarat wajib elemen anak kustom di dalam `asChild`: harus menerima `...props` dan meneruskan `ref` (di React 19 cukup prop `ref`, di React 18 wajib `React.forwardRef`).
- **Variant API Bersih dengan `cva` + `cn()`**:
```tsx
import { cva, type VariantProps } from 'class-variance-authority';
import { clsx, type ClassValue } from 'clsx';
import { twMerge } from 'tailwind-merge';

export const cn = (...inputs: ClassValue[]) => twMerge(clsx(inputs));

const badgeVariants = cva(
  'inline-flex items-center rounded-md border px-2.5 py-0.5 text-xs font-semibold transition-colors',
  {
    variants: {
      intent: {
        neutral: 'border-border bg-secondary text-secondary-foreground',
        success: 'border-emerald-500/30 bg-emerald-500/10 text-emerald-700 dark:text-emerald-300',
        danger: 'border-destructive/40 bg-destructive/10 text-destructive',
      },
    },
    defaultVariants: { intent: 'neutral' },
  }
);
```

## 2. Styling Berbasis `data-*` Attributes & Semantic Tokens
- Jangan tambahkan state React manual untuk melacak `open`/`checked`/`side`. Manfaatkan atribut bawaan Radix langsung di CSS/Tailwind: `data-[state=open]:animate-in`, `data-[state=closed]:fade-out-0`, `data-[side=bottom]:slide-in-from-top-2`, dan `data-[disabled]:pointer-events-none`.
- **Semantic CSS Variables**: pisahkan token primitif dari token semantik (`--background`, `--surface-elevated`, `--foreground`, `--muted-foreground`, `--ring`, `--destructive`) agar pergantian tema Light/Dark/High-Contrast cukup mengubah definisi variabel tanpa menyentuh komponen.

## 3. Edge Cases & Jebakan Umum Produksi
- **Dialog di Dalam DropdownMenu (Pointer-Events Lock Bug)**: membuka `<Dialog>` dari dalam `<DropdownMenuItem>` sering menyebabkan `body` terkunci dengan `pointer-events: none` setelah dialog ditutup karena menu unmount saat fokus berpindah. Solusi: kontrol `open` Dialog secara eksternal (`useState`) dan letakkan `<Dialog>` sebagai sibling di luar `<DropdownMenu>`, atau gunakan `onSelect={(e) => e.preventDefault()}` hanya bila sengaja membungkusnya.
- **Modal Scroll Lock & Layout Shift**: Radix menggunakan `react-remove-scroll` yang menambah padding kompensasi scrollbar; pastikan elemen `position: fixed` header tidak melompat dengan memanfaatkan class `data-scroll-locked` atau `scrollbar-gutter: stable`.
- **Z-Index & Stacking di Portal**: standarkan skala z-index terpusat (mis. `z-dropdown: 40`, `z-modal: 50`, `z-popover: 60`, `z-toast: 70`) dan gunakan prop `container` pada `Portal` bila aplikasi berjalan di dalam Shadow DOM atau iframe.
- **Aksesibilitas Dialog**: setiap `<DialogContent>` wajib memiliki `<DialogTitle>` (bungkus `<VisuallyHidden>` bila desain tidak menampilkan judul visual) dan `<DialogDescription>` agar tidak memicu warning a11y.

## 4. Standar Output
- Sajikan komponen Shadcn/Radix yang sudah mendukung `className` override via `cn()`, `cva` variants, keyboard/ARIA lengkap, dan solusi aman untuk interaksi overlay bersarang.
