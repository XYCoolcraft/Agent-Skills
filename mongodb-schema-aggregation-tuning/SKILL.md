---
name: mongodb-schema-aggregation-tuning
title: MongoDB Schema Design, Indexing & Aggregation Tuning
category: data
weight: 3
summary: Desain dokumen MongoDB produksi (embedding vs referencing, bucket pattern), aturan ESR compound index, optimasi Aggregation Pipeline, dan WiredTiger tuning.
triggers: mongodb, mongoose, aggregation pipeline, esr rule, wiredtiger, mongodb index, explain executionstats, sharding mongodb
---

# MongoDB Schema Design, Indexing & Aggregation Tuning

Performa MongoDB di produksi tidak ditentukan oleh hardware semata, melainkan oleh **pola akses data dalam desain dokumen** dan kepatuhan pada **ESR Rule** saat membangun indeks.

## 1. Pola Desain Skema Dokumen Produksi
- **Prinsip Utama**: *Data yang diakses bersamaan disimpan bersamaan (Embed)*; pisahkan ke koleksi lain (*Reference*) jika array tumbuh tanpa batas (**Unbounded Array Anti-Pattern**) yang mendekati batas dokumen 16MB atau memperburuk *write amplification*.
- **Subset Pattern**: Untuk entitas dengan ribuan item terkait (mis. produk dengan 10.000 ulasan), simpan 10 ulasan terbaru di dokumen utama dan sisanya di koleksi `reviews` terpisah.
- **Bucket Pattern**: Untuk data IoT/sensor/chat atau log transaksi, kelompokkan 100–500 event per dokumen bucket berdasarkan rentang waktu guna memangkas ukuran indeks hingga 10x dan mempercepat range query.
- **Schema Validation**: Pasang `$jsonSchema` validator (`validationLevel: "moderate"`, `validationAction: "error"`) di level koleksi agar aplikasi tidak memasukkan dokumen rusak.

## 2. Indexing & ESR Rule (Equality, Sort, Range)
Urutan field pada Compound Index WAJIB mengikuti **E -> S -> R**:
1. **Equality (`=`, `$in` kecil)** ditaruh paling kiri.
2. **Sort (`.sort({ createdAt: -1 })`)** di tengah agar MongoDB tidak melakukan *in-memory blocking sort* (`SORT` stage > 100MB memicu error!).
3. **Range (`$gt`, `$lt`, `$gte`, `$ne`)** paling kanan.
- **Covered Query**: Jika seluruh field yang difilter dan diproyeksikan (`{ _id: 0, status: 1, createdAt: 1 }`) ada di dalam indeks, MongoDB menjawab langsung dari RAM indeks (`totalDocsExamined: 0`) tanpa menyentuh disk!
- **Partial & TTL Indexes**: Gunakan `partialFilterExpression` (mis. hanya indeks dokumen `{ status: "PENDING" }`) untuk memangkas ukuran indeks 90%, dan `expireAfterSeconds` untuk auto-cleanup session/OTP.

```javascript
// Verifikasi rencana eksekusi WAJIB sebelum merilis query baru
db.orders.find({ tenantId: "t_42", status: "PAID", amount: { $gte: 100000 } })
  .sort({ createdAt: -1 }).limit(20)
  .explain("executionStats");
// Target sehat: winningPlan memakai IXSCAN (bukan COLLSCAN),
// tanpa in-memory SORT, dan rasio totalKeysExamined / nReturned mendekati 1.
```

## 3. Optimasi Aggregation Pipeline
- Taruh **`$match`** dan **`$project`** seawal mungkin agar memanfaatkan indeks sebelum data masuk ke `$group` atau `$lookup`.
- Untuk pagination mendalam, hindari `.skip(50000)` (harus memindai 50.000 key); gunakan **Keyset/Cursor Pagination** berdasarkan `{ createdAt, _id }`.
- Batasi `$lookup` bertingkat pada koleksi jutaan baris; jika sering join, denormalisasi field baca-sering (Extended Reference Pattern) atau gunakan `$merge` ke materialized view berkala.

## 4. WiredTiger, Replica Set & Transaksi
- **Working Set di RAM**: Pastikan ukuran indeks + dokumen aktif muat di cache WiredTiger (default 50% RAM - 1GB). Jika `pages read into cache` tinggi terus-menerus, performa jatuh drastis.
- **Write Concern & Read Preference**: Gunakan `w: "majority"` + `j: true` untuk data finansial agar tidak hilang saat primary failover. Gunakan multi-document transactions hanya bila benar-benar butuh (jaga durasi < 1 detik dan < 1.000 dokumen).

## 5. Standar Output
- Berikan struktur JSON dokumen + `$jsonSchema`, definisi `createIndex` mengikuti ESR Rule, pipeline agregasi teroptimasi, dan target metrik `explain("executionStats")` yang harus tercapai.
