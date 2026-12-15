---
name: deno-bun-production-runtimes
title: Deno 2 & Bun Production Server Runtimes
category: code
weight: 3
summary: Operasional produksi runtime TypeScript modern Deno 2 dan Bun: permission sandbox, JSR/npm compatibility, single-binary compile, HTTP server native (Bun.serve/Deno.serve), dan caveats.
triggers: deno 2, deno.serve, bun runtime, bun.serve, bun build, deno compile, deno permissions, jsr deno
---

# Deno 2 & Bun Production Server Runtimes

**Deno 2** (berbasis V8 + Rust) dan **Bun** (berbasis JavaScriptCore + Zig) menawarkan TypeScript native tanpa transpilasi rumit, startup milidetik, HTTP server jauh lebih cepat dari Express, serta ekosistem kompatibel penuh dengan `package.json`/npm. Namun, keduanya memiliki karakteristik operasional produksi yang berbeda dari Node.js.

## 1. Memilih Deno 2 vs Bun untuk Produksi
- **Deno 2**: Unggul pada **keamanan default (Permission Sandbox)**, kepatuhan ketat terhadap Web Standards API (`Request`/`Response`, `WebCrypto`, `WebSocket`), OpenTelemetry native bawaan (`OTEL_DENO=true`), dan stabilitas jangka panjang dengan dukungan `npm:` + `jsr:`.
- **Bun**: Unggul pada **kecepatan startup, bundler, test runner, dan throughput mentah** (`Bun.serve`, `Bun.sql`, `Bun.sqlite`, `Bun.password` Argon2id native) berkat JavaScriptCore + Zig — sangat cepat untuk API bertrafik tinggi, serverless/edge container, dan tooling monorepo.

## 2. Konfigurasi Produksi Deno 2 (Zero-Trust Permissions)
Jangan pernah menjalankan produksi dengan `-A` (`--allow-all`)! Kunci izin secara eksplisit agar satu dependensi npm yang terkompromi tidak bisa membaca `/etc/passwd` atau mengirim data ke server penyerang:
```bash
# Jalankan server produksi dengan permission minimal & lockfile frozen
deno run   --frozen   --allow-net=0.0.0.0:8080,db.internal:5432,api.stripe.com   --allow-env=PORT,DATABASE_URL,STRIPE_KEY   --allow-read=/app/config   --no-prompt   src/main.ts

# Atau kompilasi menjadi single static binary untuk image Distroless/Scratch
deno compile --frozen --allow-net --allow-env --output /app/server src/main.ts
```
- Gunakan **`Deno.serve({ port, signal: ac.signal }, handler)`** dengan `AbortController` pada `SIGTERM` untuk graceful shutdown bersih.

## 3. Konfigurasi Produksi Bun (`Bun.serve` & Docker)
- **Pin Lockfile (`bun.lock`)**: Jalankan `bun install --frozen-lockfile --production` di Dockerfile dan gunakan base image resmi `oven/bun:1-slim` atau compile executable (`bun build --compile --minify src/index.ts --outfile server`).
- **Native APIs Lebih Cepat**: Pakai `Bun.serve` (dengan Hono/Elysia), `Bun.file()` (zero-copy `sendfile` syscall), dan `Bun.password.hash()` alih-alih library C++ Node-GYP lama.
- **Memori JavaScriptCore (JSC)**: JSC memiliki perilaku GC berbeda dari V8 (tidak mengenal `--max-old-space-size`). Uji dengan *soak test* 4+ jam di container ber-limit RAM; jika perlu menekan agresivitas memori di container kecil (< 512MB), gunakan flag `bun --smol`.

```typescript
// Bun.serve produksi dengan Hono/router, idleTimeout & graceful shutdown
const server = Bun.serve({
  port: Number(process.env.PORT ?? 8080),
  idleTimeout: 30,
  fetch(req) {
    const url = new URL(req.url);
    if (url.pathname === "/healthz") return new Response("ok");
    return new Response("Not Found", { status: 404 });
  },
});
process.on("SIGTERM", async () => { await server.stop(false); process.exit(0); });
```

## 4. Failure Modes & Mitigasi
- **Inkompatibilitas Native Addon C++ (`node-gyp`)**: Beberapa library Node lama (seperti driver Oracle/native C++ tertentu) belum 100% stabil di Bun/Deno -> verifikasi di CI dengan integration test sebelum migrasi produksi.
- **Perbedaan Resolusi ESM/CJS**: Selalu gunakan ESM bersih (`"type": "module"`), pin versi runtime eksak (`oven/bun:1.2.x` / `denoland/deno:2.1.x`), dan hindari bergantung pada perilaku internal Node undocumented.

## 5. Standar Output
- Sajikan Dockerfile multi-stage (slim atau single-binary compile), flag izin/runtime produksi, kode server (`Deno.serve`/`Bun.serve`) dengan graceful shutdown, dan checklist kompatibilitas dependensi.
