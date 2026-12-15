---
name: grpc-protobuf-services
title: gRPC & Protocol Buffers Engineering
category: code
weight: 3
summary: Desain layanan gRPC dan skema Protobuf yang tahan evolusi: backward compatibility, streaming RPC, deadlines, interceptors, dan error codes.
triggers: grpc, protobuf, protocol buffers, .proto, buf.yaml, connectrpc, bidirectional streaming
---

# gRPC & Protocol Buffers Engineering

gRPC unggul untuk komunikasi antar-service berlatensi rendah dan kontrak ketat, namun kesalahan kecil pada penomoran field Protobuf dapat merusak kompatibilitas seluruh klien.

## 1. Aturan Evolusi Skema Protobuf (Wajib)
- **Jangan pernah mengubah atau menggunakan ulang field number** yang pernah dirilis. Jika menghapus field, wajib tandai `reserved <number>;` dan `reserved "<name>";`.
- **Versioning Package**: Selalu beri versi di package (`package acme.billing.v1;`) dan gunakan lint/breaking-change detector (`buf lint` & `buf breaking`).
- **Wrapper Request/Response**: Setiap RPC wajib memakai dedicated message (`GetUserRequest` → `GetUserResponse`), jangan pernah memakai tipe primitif atau entitas mentah langsung, agar mudah menambah field pagination/metadata di masa depan.
- Gunakan `google.protobuf.Timestamp`, `google.protobuf.Duration`, dan `google.protobuf.FieldMask` (untuk partial update) alih-alih string tanggal atau integer ambigu.

## 2. Pola RPC, Deadlines & Error Handling
- **Pilih Tipe RPC Tepat**: Unary untuk mayoritas operasi; Server Streaming untuk feed/export besar; Bidirectional Streaming hanya untuk sesi interaktif nyata (chat/sync).
- **Mandatory Deadlines**: Klien selalu mengirim deadline/timeout; server selalu memeriksa `ctx.Err()` sebelum kerja berat.
- **Canonical Status Codes**: Gunakan kode status gRPC secara tepat (`INVALID_ARGUMENT`, `NOT_FOUND`, `ALREADY_EXISTS`, `PERMISSION_DENIED`, `UNAUTHENTICATED`, `FAILED_PRECONDITION`, `RESOURCE_EXHAUSTED`, `DEADLINE_EXCEEDED`, `UNAVAILABLE`) dan lampirkan structured error details (`google.rpc.ErrorInfo`, `BadRequest`).

## 3. Produksi: Load Balancing, Interceptors & Web
- Ingat bahwa gRPC memakai HTTP/2 persistent connection; L4 TCP load balancer standar tidak menyeimbangkan request per-RPC—gunakan L7 load balancer (Envoy/Nginx/ALB gRPC) atau client-side load balancing.
- Pasang interceptors terpusat untuk: request ID / OpenTelemetry tracing, panic recovery, auth token validation, dan metric latency per method.
- Untuk akses browser, rekomendasikan **ConnectRPC** atau **gRPC-Web** melalui Envoy.

## 4. Standar Output
- Berikan definisi `.proto` lengkap yang lolos `buf lint` beserta contoh implementasi server/client dengan deadline dan structured error handling.
