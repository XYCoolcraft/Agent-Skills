---
name: react-hook-form-zod-validation
title: React Hook Form & Zod Schema-Driven Form Engineering
category: code
weight: 3
summary: Arsitektur form React performa tinggi: uncontrolled inputs, zodResolver, useFieldArray dinamis, validasi lintas-field, server error mapping, dan a11y.
triggers: react hook form, zodResolver, useForm, useFieldArray, react-hook-form, zod schema form, form validation react, superRefine
---
# React Hook Form & Zod Schema-Driven Form Engineering

Bangun form kompleks (checkout, onboarding, invoice multi-item) dengan zero re-render per ketikan tombol, validasi skema tunggal yang bisa dipakai ulang di frontend & backend, dan aksesibilitas penuh.

## 1. Schema-First dengan Zod & Type Inference
- Jadikan skema Zod sebagai sumber kebenaran tunggal untuk tipe TypeScript (`z.infer<typeof schema>`) sekaligus validasi klien & server:
```ts
import { z } from 'zod';

export const invoiceSchema = z.object({
  customerEmail: z.string().trim().email('Format email tidak valid'),
  dueDate: z.coerce.date(),
  taxRate: z.coerce.number().min(0).max(100),
  items: z.array(z.object({
    description: z.string().min(2, 'Deskripsi wajib diisi'),
    qty: z.coerce.number().int().positive('Qty minimal 1'),
    unitPrice: z.coerce.number().nonnegative(),
  })).min(1, 'Minimal 1 baris item'),
}).superRefine((val, ctx) => {
  if (val.dueDate < new Date(new Date().setHours(0, 0, 0, 0))) {
    ctx.addIssue({ code: 'custom', path: ['dueDate'], message: 'Jatuh tempo tidak boleh di masa lalu' });
  }
});
export type InvoiceFormValues = z.infer<typeof invoiceSchema>;
```
- Gunakan `z.coerce.number()` dengan hati-hati: string kosong `""` akan di-coerce menjadi `0`! Untuk field angka opsional atau wajib yang tidak boleh otomatis jadi `0`, pakai `z.preprocess((v) => (v === '' ? undefined : v), z.coerce.number())`.

## 2. Performa Uncontrolled, `useWatch` & `useFieldArray`
- **Hindari `watch()` di Root Form**: `watch()` memicu re-render seluruh form pada setiap keystroke. Isolasi bagian yang perlu reaktif (mis. kalkulasi subtotal invoice) ke komponen anak yang memakai `useWatch({ control, name: 'items' })`.
- **`useFieldArray` yang Benar**:
  - Selalu gunakan `field.id` (bukan `index` array!) sebagai React `key` agar state/error tidak bergeser saat baris tengah dihapus.
  - Berikan objek default lengkap saat memanggil `append({ description: '', qty: 1, unitPrice: 0 })`.
- **Komponen Pihak Ketiga (`<Controller>`)**: bungkus Radix Select, DatePicker, atau Rich Text Editor dengan `<Controller control={control} name="..." render={({ field, fieldState }) => ...} />` dan teruskan `field.ref` agar auto-focus ke field error pertama tetap bekerja.

## 3. Server Error Mapping, Mode Validasi & Edge Cases
- **Mode Validasi Ramah Pengguna**: gunakan `mode: 'onTouched'` atau `mode: 'onSubmit'` dengan `reValidateMode: 'onChange'` agar pengguna tidak langsung diteriaki pesan error merah sebelum selesai mengetik field pertama kali.
- **Pemetaan Error Backend**: petakan error 422 dari server ke field spesifik via `setError(fieldName, { type: 'server', message })` dan error umum via `setError('root.serverError', { message })`.
- **Dirty Guard & Reset**: gunakan `formState.isDirty` untuk peringatan `beforeunload` sebelum meninggalkan halaman, dan panggil `reset(freshData)` (bukan hanya `setValue`) saat memuat data edit async agar `isDirty` kembali `false`.

## 4. Standar Output
- Sertakan skema Zod lengkap (termasuk transform/preprocess aman untuk input kosong), setup `useForm` + `zodResolver`, komponen `useWatch` terisolasi, atribut `aria-invalid` & `aria-describedby`, dan mapping error server.
