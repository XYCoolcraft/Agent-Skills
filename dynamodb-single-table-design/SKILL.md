---
name: dynamodb-single-table-design
title: AWS DynamoDB Single-Table Design & Access Patterns
category: data
weight: 3
summary: Arsitektur DynamoDB produksi: Single-Table Design (PK/SK overloading), GSI/LSI projection, avoiding hot partitions, Transactions, TTL, dan DynamoDB Streams.
triggers: dynamodb, single table design, gsi dynamodb, dynamodb streams, pk sk dynamodb, rcu wcu, conditional expression
---

# AWS DynamoDB Single-Table Design & Access Patterns

**Amazon DynamoDB** menjanjikan latensi single-digit millisecond pada skala tak terbatas (10GB hingga 100TB+), tetapi hanya jika skema dirancang dari **daftar Access Patterns** — bukan dengan melakukan `Scan` atau mencoba meniru join SQL.

## 1. Metodologi Single-Table Design (PK / SK Overloading)
Sebelum menulis satu baris kode pun, daftar seluruh pola akses aplikasi. Gunakan atribut kunci generik `PK` (Partition Key) dan `SK` (Sort Key) dengan prefix entitas agar data terkait berada dalam **Item Collection** yang sama dan bisa diambil dalam **1 panggilan `Query`**:

| Entitas | PK | SK | GSI1PK | GSI1SK |
|---|---|---|---|---|
| Tenant Profile | `TENANT#t1` | `META` | `DOMAIN#acme.id` | `TENANT#t1` |
| Order | `TENANT#t1` | `ORDER#2026-12-15#o99` | `STATUS#PENDING` | `2026-12-15#o99` |
| Order Item | `ORDER#o99` | `ITEM#sku_12` | — | — |

- **Kapan Single-Table vs Multi-Table**: Gunakan Single-Table untuk layanan inti berlatensi super rendah yang perlu mengambil entitas heterogen sekaligus (mis. User + 10 Order terbaru dalam 1 `Query`). Gunakan tabel terpisah jika entitas memiliki pola backup/TTL/billing/IAM yang benar-benar berbeda.
- **Sparse Index di GSI**: Hanya isi atribut `GSI1PK`/`GSI1SK` pada item yang relevan (mis. hanya order `PENDING`). Begitu order selesai, hapus atribut `GSI1PK` agar otomatis keluar dari GSI — menghemat biaya storage & WCU secara drastis!

## 2. Optimasi Performa, Biaya & Anti-Pattern
- **Larang `Scan` di Request Path Produksi**: `Scan` membaca seluruh tabel, membakar RCU, dan melambat linear seiring ukuran data. Selalu gunakan `GetItem`, `BatchGetItem`, atau `Query`.
- **Cegah Hot Partition (Throttling)**: Batas keras per partisi adalah **3.000 RCU / 1.000 WCU per detik**. Jika satu key sangat panas (mis. `STATUS#OPEN`), tambahkan **Write Sharding** (`STATUS#OPEN#0` sampai `#9`) dan lakukan *scatter-gather* 10 paralel `Query` saat membaca.
- **Projection GSI Minimal**: Pilih `KEYS_ONLY` atau `INCLUDE` (hanya atribut tampilan) daripada `ALL` agar tidak menggandakan biaya WCU dan storage.
- **Capacity Mode**: Mulai dengan **On-Demand** untuk trafik tidak terduga/baru; pindah ke **Provisioned + Auto Scaling** (+ Reserved Capacity) ketika trafik stabil untuk penghematan 40–60%.

```typescript
// Idempotent conditional write untuk mencegah double-deduct saldo
await ddb.send(new UpdateItemCommand({
  TableName: "LedgerTable",
  Key: { PK: { S: "WALLET#u123" }, SK: { S: "BALANCE" } },
  UpdateExpression: "SET balance = balance - :amt, lastTxId = :tx",
  ConditionExpression: "balance >= :amt AND lastTxId <> :tx",
  ExpressionAttributeValues: {
    ":amt": { N: "50000" },
    ":tx": { S: "tx_01JFK99" },
  },
}));
```

## 3. DynamoDB Streams, TTL & PITR
- **Transactional Outbox via Streams**: Aktifkan `DynamoDB Streams` (`NEW_AND_OLD_IMAGES`) dihubungkan ke EventBridge Pipes / Lambda untuk memublikasikan domain event atau sinkronisasi ke OpenSearch tanpa dual-write race condition.
- **TTL Gratis**: Gunakan atribut epoch detik `expiresAt` untuk menghapus data kadaluarsa (session/idempotency key) tanpa membakar WCU (catatan: penghapusan fisik bisa tertunda hingga 48 jam, jadi tetap filter `expiresAt > now` di aplikasi).
- **PITR (Point-in-Time Recovery)**: Wajib aktifkan di produksi untuk pemulihan per-detik hingga 35 hari ke belakang.

## 4. Standar Output
- Sajikan tabel pemetaan Access Pattern -> PK/SK/GSI lengkap, contoh perintah AWS SDK v3 dengan `ConditionExpression` idempoten, estimasi RCU/WCU, dan mitigasi hot partition.
