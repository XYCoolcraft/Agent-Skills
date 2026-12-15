---
name: dotnet-csharp-aspnet-core
title: Production .NET 8/9, C# & ASP.NET Core Engineering
category: code
weight: 3
summary: Arsitektur layanan produksi C# & ASP.NET Core: Minimal APIs, EF Core AsNoTracking/compiled queries, async CancellationToken, Channels, dan DI lifecycle.
triggers: asp.net core, dotnet, c# backend, ef core, entity framework, minimal api, ihttpclientfactory
---

# Production .NET 8/9, C# & ASP.NET Core Engineering

.NET modern sangat cepat secara native, tetapi salah kelola lifetime Dependency Injection, lupa meneruskan `CancellationToken`, atau membuat `new HttpClient()` di setiap request dapat memicu *socket exhaustion* dan kebocoran memori.

## 1. Async, Networking & DI Lifetime Discipline
- **Hindari `async void` & `.Result`/`.Wait()`**: Selalu `async Task` hingga batas controller/endpoint; memblokir secara sinkron memicu thread-pool starvation dan deadlock. Teruskan `CancellationToken ct` dari endpoint sampai ke EF Core dan `HttpClient`.
- **`IHttpClientFactory` / Typed Clients**: Jangan pernah `using var client = new HttpClient()` di dalam loop/handler (meninggalkan ribuan socket `TIME_WAIT`). Gunakan `builder.Services.AddHttpClient<T>()` + `Microsoft.Extensions.Http.Resilience` (Polly v8).
- **Captive Dependency Bug**: Jangan pernah meng-inject service `Scoped` (seperti `DbContext`) ke dalam service `Singleton`. Aktifkan `ValidateScopes` & `ValidateOnBuild`.

## 2. EF Core Performa Tinggi
- **`.AsNoTracking()`** pada semua query baca-saja (memangkas alokasi RAM & overhead change tracker 30–50%).
- **Proyeksi `.Select(...)` ke DTO/Record**: Hanya ambil kolom yang dibutuhkan di SQL, dan gunakan `.AsSplitQuery()` saat men-`Include` beberapa koleksi sekaligus untuk mencegah *Cartesian Explosion*.
- Gunakan `ExecuteUpdateAsync` / `ExecuteDeleteAsync` untuk mutasi massal tanpa memuat ribuan entitas ke memori terlebih dahulu.
- Untuk pekerjaan latar belakang bervolume tinggi, gunakan `System.Threading.Channels` + `BackgroundService` dengan graceful shutdown.

## 3. Standar Output
- Tunjukkan endpoint Minimal API / Controller bersih dengan `TypedResults`, validasi FluentValidation/DataAnnotations, `ProblemDetails`, dan query EF Core yang menghasilkan SQL efisien.
