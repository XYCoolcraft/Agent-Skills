---
name: graphql-federation-apollo-wundergraph
title: GraphQL Federation (Apollo Router & WunderGraph Cosmo)
category: code
weight: 3
summary: Arsitektur federated supergraph dengan Apollo Federation v2 dan WunderGraph Cosmo: entities (@key), query planning, DataLoader anti-N+1, persisted queries, dan schema checks.
triggers: graphql federation, apollo router, apollo federation, supergraph, subgraph, wundergraph, persisted queries, rover cli
---

# GraphQL Federation (Apollo Router & WunderGraph Cosmo)

**GraphQL Federation (v2)** menyatukan banyak microservices (*Subgraphs*) ke dalam satu endpoint API terpadu (*Supergraph*) melalui router berkecepatan tinggi berbasis Rust (**Apollo Router**) atau Go (**WunderGraph Cosmo**), sambil menjaga otonomi deploy masing-masing tim.

## 1. Desain Subgraph Entities & Directives v2
- **Separation of Concerns (Bukan Entity Bloat)**: Setiap subgraph memiliki tipe dan field domainnya sendiri. Hubungkan lintas-subgraph memakai **`@key`** tanpa membuat panggilan HTTP manual antar-subgraph!
- Gunakan **`@shareable`** secara sadar hanya untuk value objects kecil (`Money`, `Address`), **`@external` + `@requires`** untuk field komputasi yang butuh data dari subgraph pemilik, dan **`@override(from: "legacy-subgraph")`** untuk migrasi field zero-downtime dari monolith ke microservice baru.

```graphql
# Subgraph: products
extend schema @link(url: "https://specs.apollo.dev/federation/v2.6", import: ["@key", "@shareable"])

type Product @key(fields: "id") {
  id: ID!
  sku: String!
  price: Money!
}

# Subgraph: reviews (memperluas Product tanpa menyentuh repo products)
type Product @key(fields: "id", resolvable: true) {
  id: ID!
  ratingAvg: Float!
  reviews(first: Int = 10): [Review!]!
}
```

## 2. Performa: Anti-N+1 (`__resolveReference`) & Query Planning
- **Batching Wajib di `_entities` Resolver**: Ketika Router meminta 50 produk ke subgraph `reviews`, ia mengirim 1 panggilan `_entities(representations: [...50 items])`. Wajib gunakan **DataLoader** per-request untuk mengelompokkan 50 ID tersebut menjadi **1 SQL `WHERE product_id = ANY($1)`** — tanpa DataLoader, satu query GraphQL akan memicu 50+ query DB!
- **Inspeksi Query Plan**: Periksa Query Plan di Apollo Sandbox / Cosmo Studio untuk memastikan tidak ada *ping-pong* berulang antar-subgraph (`Fetch(A) -> Flatten -> Fetch(B) -> Flatten -> Fetch(A)`).

## 3. Keamanan & Governance Supergraph di Produksi
- **Persisted Queries / Safelisting**: Di produksi, nonaktifkan *arbitrary ad-hoc queries* dari publik (kecuali partner API) dengan **Automatic Persisted Queries (APQ)** atau **Persisted Operations Manifest** — mencegah serangan *deeply nested query DoS* (`user { friends { friends { ... } } }`) dan mengurangi payload request.
- **Query Depth & Cost Limiting**: Jika mengizinkan query dinamis, wajib batasi kedalaman (`maxDepth: 7`), jumlah alias (`maxAliases: 15`), dan matikan **Introspection** di produksi.
- **Schema Checks di CI (`rover subgraph check` / `wgc subgraph check`)**: Jalankan pengecekan otomatis pada setiap PR terhadap trafik produksi 7 hari terakhir untuk memblokir *breaking changes* (menghapus field yang masih dipakai klien mobile versi lama!).

## 4. Failure Modes & Mitigasi
- **Partial Failure Propagation**: Satu subgraph non-kritis (mis. `recommendations`) error dan meruntuhkan seluruh halaman produk karena field bertipe non-null (`[Product!]!`). Jadikan field lintas-subgraph opsional (`nullable`) agar error terisolasi di cabang tersebut.
- **Auth Context Terputus**: Validasi JWT sekali di Router (JWKS caching), lalu teruskan header internal bertanda tangan/mTLS (`X-User-Id`, `X-Tenant-Id`, `X-Scopes`) ke subgraph, dan tolak akses langsung ke subgraph dari luar VPC.

## 5. Standar Output
- Sajikan SDL subgraph Federation v2 (`@key`, `@override`, `@requires`), implementasi `_entities` resolver dengan DataLoader, konfigurasi router (`router.yaml`), dan perintah CI composition check.
