---
name: supabase-firebase-baas
title: Supabase & Firebase BaaS Security & Architecture
category: code
weight: 3
summary: Arsitektur aman Supabase (Postgres RLS, Auth, Edge Functions) dan Firebase (Firestore Rules, Cloud Functions) termasuk kontrol biaya.
triggers: supabase, firebase, firestore, row level security, rls, firestore rules, supabase auth
---

# Supabase & Firebase BaaS Security & Architecture

Kesalahan nomor satu aplikasi Supabase/Firebase adalah menganggap validasi di frontend sudah cukup. Karena anon key / Firebase config bersifat publik di browser, **keamanan sepenuhnya bertumpu pada RLS / Security Rules dan backend functions**.

## 1. Supabase Security & Performance (Postgres RLS)
- **Default Deny**: Aktifkan `ALTER TABLE ... ENABLE ROW LEVEL SECURITY;` di **semua** tabel dalam schema `public`. Tanpa policy, akses default adalah ditolak.
- **Policy Cepat & Terindeks**:
  - Bungkus fungsi auth dengan subquery `(select auth.uid()) = user_id` agar Postgres mengevaluasi sekali per statement, bukan per baris!
  - Wajib buat B-Tree index pada kolom yang dipakai di policy (`user_id`, `org_id`).
  - Pisahkan policy `SELECT`, `INSERT` (`WITH CHECK`), `UPDATE` (`USING` + `WITH CHECK`), dan `DELETE` secara eksplisit.
- **Service Role Key**: Jangan pernah bocor ke client/NEXT_PUBLIC/Vite env. Gunakan hanya di server/Edge Function setelah memverifikasi JWT user.

## 2. Firebase / Firestore Rules & Cost Control
- **Firestore Security Rules**: Validasi tidak hanya kepemilikan (`request.auth.uid == resource.data.ownerId`), tetapi juga skema field, tipe data, ukuran string, dan daftar field yang boleh diubah (`request.resource.data.diff(resource.data).affectedKeys().hasOnly([...])`) agar user tidak bisa menaikkan `role: "admin"` atau `credits: 999999`.
- **Kontrol Biaya Read/Write**:
  - Hindari listener `onSnapshot` tanpa `limit()` pada koleksi besar.
  - Gunakan aggregation queries (`count()`, `sum()`) atau distributed counter daripada membaca seluruh dokumen hanya untuk menghitung total.
  - Denormalisasi secukupnya untuk akses baca cepat, dan sinkronkan via Cloud Function yang idempotent.

## 3. Auth, Storage & Realtime
- Verifikasi akses file di Storage Bucket memakai path berbasis `user_id`/`org_id` + policy bucket, dan gunakan Signed URL ber-TTL pendek untuk aset privat.

## 4. Standar Output
- Sertakan SQL migrasi + RLS policies lengkap (atau `firestore.rules` lengkap) beserta skenario uji akses positif (pemilik sah) dan negatif (user lain / anonim).
