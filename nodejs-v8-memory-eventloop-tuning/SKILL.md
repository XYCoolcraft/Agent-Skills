---
name: nodejs-v8-memory-eventloop-tuning
title: Node.js V8 Memory, Garbage Collection & Event Loop Tuning
category: code
weight: 3
summary: Optimasi produksi Node.js: diagnosis event loop lag, heap snapshot & memory leak hunting, tuning --max-old-space-size di container, worker_threads, dan libuv threadpool.
triggers: node.js memory leak, v8 heap, event loop lag, max-old-space-size, heap snapshot, clinic.js, uv_threadpool_size, node profiling
---

# Node.js V8 Memory, Garbage Collection & Event Loop Tuning

Satu proses Node.js dapat melayani puluhan ribu koneksi I/O konkuren dengan efisien, tetapi sangat sensitif terhadap dua musuh utama di produksi: **Event Loop Blocking** (membuat seluruh pengguna lain ikut hang) dan **V8 Heap Memory Leak** (berujung OOMKilled exit code 137).

## 1. Memori V8 di Dalam Container (Cegah OOM Exit 137)
- **Set `--max-old-space-size` Eksplisit**: Jangan biarkan V8 menebak batas memori host fisik! Di container ber-limit RAM `1024MB`, set `NODE_OPTIONS="--max-old-space-size=768"` (sekitar 70–75% container limit) untuk menyisakan ruang bagi C++ Buffers, `ArrayBuffer`/WASM (di luar V8 heap!), stack, dan overhead OS.
- **Pahami Tiga Angka `process.memoryUsage()`**:
  - `heapUsed` naik terus tanpa turun setelah GC -> kebocoran objek JS (Map/Set global tanpa eviction, event listener tidak di-`removeListener`, closure menahan request besar).
  - `rss` & `external`/`arrayBuffers` naik sementara `heapUsed` datar -> kebocoran di native addon C++ atau `Buffer` streaming yang tidak dibuang (backpressure stream hilang!).

## 2. Mendeteksi & Memburu Memory Leak Produksi
- Gunakan **Three-Snapshot Method**: ambil heap snapshot pada menit ke-5, ke-15, dan ke-30 memakai `v8.writeHeapSnapshot()` (via endpoint admin internal atau sinyal `SIGUSR2`) lalu bandingkan dengan Chrome DevTools Memory tab (*Objects allocated between Snapshot 1 and 2* yang masih hidup di Snapshot 3).
- Aktifkan **`--heapsnapshot-near-heap-limit=2`** di staging/canary untuk otomatis menangkap snapshot tepat sebelum crash OOM.

```bash
# Profiling CPU & Event Loop aman tanpa mengubah kode aplikasi
node --cpu-prof --heap-prof dist/server.js
# Atau pakai Clinic.js (Doctor / Flame / Bubbleprof) di staging
npx clinic flame -- node dist/server.js
```

## 3. Event Loop Lag & Libuv Threadpool Tuning
- **Ukur Event Loop Delay Secara Kontinu**: Gunakan `perf_hooks.monitorEventLoopDelay({ resolution: 20 })` dan ekspor p99 ke Prometheus (`nodejs_eventloop_lag_p99_seconds`). Jika p99 > `50–100ms`, ada operasi sinkron yang memblokir main thread!
- **Sumber Blocking Tersembunyi**:
  - `JSON.parse()` / `JSON.stringify()` pada payload > 5MB, kompresi `zlib.gzipSync`, `fs.readFileSync`, `bcrypt.hashSync`, atau **ReDoS** (regex catastrophic backtracking).
  - Pindahkan tugas CPU-heavy (image processing, PDF, enkripsi berat) ke **`worker_threads`** (via pool seperti **Piscina**) atau microservice terpisah.
- **Libuv Threadpool (`UV_THREADPOOL_SIZE`)**: Default hanya **4 thread** untuk DNS `dns.lookup`, `fs.*`, `crypto.scrypt/pbkdf2`, dan `zlib`. Pada server 4–8 vCPU yang banyak melakukan operasi crypto/fs/DNS, naikkan `UV_THREADPOOL_SIZE=8` atau `16` (maks sesuai kebutuhan, jangan terlalu besar karena overhead context switch), dan gunakan `undici` dengan HTTP Keep-Alive pooling.

## 4. Failure Modes & Mitigasi
- **Stream Backpressure Diabaikan**: Menulis ke response/file stream lebih cepat dari kemampuan konsumen (`writable.write()` mengembalikan `false` tanpa menunggu event `drain`) mengakibatkan RAM meledak. Wajib pakai **`stream/promises` `pipeline(readable, transform, writable)`**!
- **GC Stop-The-World Pause Spike**: Alokasi ribuan objek jangka pendek/menengah per detik membuat Old Space penuh. Gunakan object pooling / streaming parser (`stream-json`) untuk data besar.

## 5. Standar Output
- Sajikan diagnosis metrik (`rss` vs `heapUsed` vs `eventloop_lag`), flag `NODE_OPTIONS` & `UV_THREADPOOL_SIZE` sesuai RAM/vCPU container, skrip instrumentasi `monitorEventLoopDelay`, dan perbaikan kode anti-blocking/anti-leak.
