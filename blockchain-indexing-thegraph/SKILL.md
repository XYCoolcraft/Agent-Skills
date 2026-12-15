---
name: blockchain-indexing-thegraph
title: Blockchain Data Indexing, The Graph Subgraphs & Reorg Handling
category: code
weight: 3
summary: Indexing data on-chain yang konsisten & cepat: pengembangan Subgraph The Graph (schema.graphql, AssemblyScript mapping), penanganan chain reorg, Substreams/Envio, dan optimasi query GraphQL.
triggers: the graph, subgraph, blockchain indexing, substreams, envio, ponders, onchain data, chain reorg, graphql blockchain
---

# Blockchain Data Indexing, The Graph Subgraphs & Reorg Handling

Menjalankan kueri langsung ke node RPC (`eth_getLogs` / `eth_call` berulang) untuk menampilkan riwayat transaksi, TVL protokol DeFi, atau kepemilikan NFT secara real-time adalah resep bencana: lambat, cepat terkena *rate-limit* RPC, dan tidak mendukung agregasi/sorting kompleks. **Blockchain Indexing** mengubah aliran event on-chain menjadi basis data analitik/GraphQL yang deterministik dan tahan **chain reorganization (reorg)**.

## 1. Memilih Arsitektur Indexing
- **The Graph Subgraph (Hosted/Decentralized Network)**: standar industri untuk API GraphQL terdesentralisasi; memakai `subgraph.yaml` + `schema.graphql` + mapping *AssemblyScript*.
- **Substreams (StreamingFast) / Envio HyperSync / Ponder**: pilih untuk rantai ber-throughput tinggi (Solana, Arbitrum, Base, Optimism) atau sinkronisasi historis jutaan blok yang butuh **10–100× lebih cepat** daripada subgraph standar (paralelisasi *map-reduce* atau Postgres lokal di TypeScript dengan Ponder).

## 2. Desain `schema.graphql` & Mapping Subgraph Berkinerja Tinggi
- **Immutable Entities (`@entity(immutable: true)`)**: WAJIB tambahkan pada semua entitas log/event yang tidak pernah diubah setelah tercipta (mis. `Swap`, `Transfer`, `Deposit`)! Ini memangkas ukuran database & mempercepat sinkronisasi 3–5× karena `graph-node` tidak perlu melacak rentang blok (*block range*) untuk pembaruan.
- **Gunakan `Bytes` sebagai ID, BUKAN `String`!** ID bertipe `Bytes` (`event.transaction.hash.concatI32(event.logIndex.toI32())`) menghemat ruang indeks hingga 50% dan mempercepat JOIN PostgreSQL drastis.
- **HINDARI `eth_call` di Dalam Mapping Handler**: setiap panggilan kontrak (`contract.balanceOf(...)`) memicu round-trip RPC sinkron yang memperlambat sinkronisasi dari menit menjadi berhari-hari! Lacak saldo/state secara inkremental dari event `Transfer`/`Sync`, atau gunakan **Declared `calls`** / **Block Handlers hanya bila benar-benar terpaksa**.
- **Gunakan `@derivedFrom` untuk Array Besar**: JANGAN simpan array `items: [Transfer!]!` langsung di entitas `Account` (array puluhan ribu elemen merusak performa baca/tulis!). Gunakan relasi balik virtual `transfers: [Transfer!]! @derivedFrom(field: "from")`.

## 3. Menangani Reorg, Presisi Angka & Dynamic Data Sources
```graphql
type Swap @entity(immutable: true) {
  id: Bytes!                  # txHash + logIndex (unik & deterministik)
  pool: Pool!
  sender: Bytes!
  amount0In: BigInt!          # WAJIB BigInt/BigDecimal — JANGAN pernah Float/Int32!
  amount1Out: BigInt!
  blockNumber: BigInt!
  timestamp: BigInt!
}
```
- **Chain Reorganization (Reorg)**: di blockchain (Polygon, Ethereum sebelum finality, L2 sequencer reorg), 1–64 blok terakhir dapat berubah. `graph-node` dan Ponder menangani rollback reorg secara otomatis **asalkan handler bersifat 100% deterministik** (tidak memanggil API eksternal, tidak memakai waktu sistem lokal `Date.now()`). Untuk indexer kustom (Node/Go/Rust), simpan `block_hash` & `parent_hash`, deteksi mismatch saat blok baru masuk, lalu lakukan *atomic rollback* dari blok *fork* terakhir!
- **Dynamic Data Sources (`templates`)**: untuk pola *Factory* (mis. Uniswap Factory melahirkan ribuan *Pool* baru), daftarkan `Pool` di blok `templates:` dan panggil `PoolTemplate.create(event.params.pool)` saat event `PoolCreated` terpicu.

## 4. Testing & Produksi
- Tulis unit test mapping menggunakan **Matchstick** (`graph test`) dengan mock event sebelum deploy.
- Optimalkan query klien: gunakan **cursor pagination (`where: { id_gt: $lastId }`)** daripada `skip: 5000` (yang dibatasi keras oleh Graph Node!).

## 5. Standar Output
Berikan `subgraph.yaml` (dengan `startBlock` tepat saat kontrak di-deploy!), `schema.graphql` ber-`immutable: true` + `Bytes` ID + `@derivedFrom`, kode mapping AssemblyScript/Ponder TypeScript tanpa `eth_call` boros, serta contoh query GraphQL ber-pagination cursor.
