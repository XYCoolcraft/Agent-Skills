---
name: graphql-api-design
title: Desain & Implementasi GraphQL API
category: code
weight: 2
summary: Schema-first design, Relay pagination, DataLoader anti-N+1, error union, keamanan depth/complexity.
triggers: graphql, apollo server, apollo client, schema graphql, resolver, dataloader, relay pagination, graphql mutation, hasura
---
# Desain & Implementasi GraphQL API Berstandar Produksi

Rancang skema GraphQL yang ekspresif, berevolusi tanpa breaking change, cepat (bebas N+1 query), dan aman dari kueri berbahaya yang terlalu dalam.

## 1. Desain Skema yang Tahan Lama
- Desain berorientasi domain klien (bukan salinan mentah tabel database); gunakan nullability secara sadar (field yang bisa gagal parsial sebaiknya nullable agar satu error tidak menjatuhkan seluruh respons).
- **Mutasi terstruktur**: terima satu objek `input: CreateOrderInput!` dan kembalikan tipe payload khusus (`CreateOrderPayload`) yang memuat resource hasil + `userErrors` (atau union error) untuk error bisnis terprediksi.
- **Paginasi Relay**: gunakan pola `Connection { edges { node cursor } pageInfo { hasNextPage endCursor } }` untuk daftar yang bisa tumbuh besar.

## 2. Performa & Keamanan Resolver
- **Wajib DataLoader (per-request instance)** untuk batching & caching relasi agar resolver bersarang tidak memicu ratusan kueri N+1 ke database.
- Lakukan autentikasi di lapisan context dan otorisasi di lapisan service/domain (bukan hanya di satu resolver teratas).
- **Proteksi DoS GraphQL**: batasi *query depth* (mis. maks. 7–10), *query complexity/cost*, matikan introspeksi di produksi publik jika tidak diperlukan, dan terapkan *persisted queries* bila melayani klien sendiri.
