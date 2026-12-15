---
name: go-profiling-pprof-escape-analysis
title: Go Performance Profiling (pprof, Execution Trace & Escape Analysis)
category: code
weight: 3
summary: Optimasi performa layanan Go produksi: pprof (CPU, heap, goroutine, mutex), go tool trace, escape analysis (-gcflags=-m), sync.Pool, GOMEMLIMIT, dan deteksi goroutine leak.
triggers: go pprof, golang profiling, escape analysis go, goroutine leak, gomemlimit, go tool trace, sync.pool, golang performance
---

# Go Performance Profiling (pprof, Execution Trace & Escape Analysis)

Jangan pernah menebak bottleneck performa Go! Ekosistem Go menyediakan instrumen profiling ber-overhead sangat rendah (**< 1–2%**) yang aman dijalankan langsung di produksi untuk melihat alokasi memori, lock contention, hingga kebocoran goroutine secara presisi.

## 1. Mengaktifkan `net/http/pprof` Secara Aman di Produksi
**WAJIB** jalankan endpoint pprof di **listener internal terpisah** (`127.0.0.1:6060`), jangan pernah di mux publik yang terekspos ke internet!
```bash
# 1. CPU Profile 30 detik & buka flamegraph interaktif
go tool pprof -http=:8081 "http://127.0.0.1:6060/debug/pprof/profile?seconds=30"
# 2. Heap Allocation (alloc_space untuk tekanan GC vs inuse_space untuk memory leak)
go tool pprof -top -alloc_space http://127.0.0.1:6060/debug/pprof/heap
# 3. Deteksi Goroutine Leak (bandingkan jumlah goroutine pada t0 dan t0+10m)
go tool pprof -top http://127.0.0.1:6060/debug/pprof/goroutine
# 4. Mutex & Block Contention (aktifkan runtime.SetMutexProfileFraction(1) sementara)
go tool pprof -top http://127.0.0.1:6060/debug/pprof/mutex
# 5. Execution Trace (scheduler latency, GC pause, syscall stall)
curl -o trace.out "http://127.0.0.1:6060/debug/pprof/trace?seconds=5" && go tool trace trace.out
```

## 2. Escape Analysis & Mengurangi Tekanan Garbage Collector
Setiap variabel yang *escape to heap* menambah beban GC. Cek keputusan kompiler secara langsung:
```bash
go build -gcflags="-m -m" ./internal/parser/...
```
- **Penyebab Umum Heap Escape**: Mengembalikan pointer ke variabel lokal (`return &obj`), memasukkan nilai ke `interface{}`/`any` (termasuk `fmt.Sprintf` di hot path -> ganti dengan `strconv.AppendInt` atau structured logger zero-alloc seperti `zerolog`/`slog`), serta slice tanpa pre-alokasi kapasitas (`make([]Item, 0, len(src))`).
- **`sync.Pool` untuk Buffer Panas**: Gunakan `sync.Pool` untuk `bytes.Buffer` atau struct encoder yang sering dialokasikan berulang per request; pastikan selalu memanggil `buf.Reset()` sebelum `Put` dan jangan kembalikan buffer raksasa (> 64KB) ke pool (mencegah RAM tertahan permanen!).

## 3. Tuning Runtime Go di Container (K8s / Docker)
- **`GOMAXPROCS` Wajib Sesuai CPU Quota Container**: Tanpa ini, Go melihat 64 core host fisik walau container hanya diberi `2 vCPU`, menyebabkan *CFS CPU throttling* parah! Import `_ "go.uber.org/automaxprocs"` (atau set `GOMAXPROCS` eksplisit sesuai CPU limit).
- **`GOMEMLIMIT` (Go 1.19+)**: Set `GOMEMLIMIT=850MiB` pada container ber-limit `1GiB` agar Go GC bekerja proaktif sebelum kernel Linux melakukan OOMKill (exit 137).

## 4. Memburu & Mencegah Goroutine Leak
- **Aturan Emas**: Setiap goroutine yang Anda luncurkan HARUS memiliki jalur terminasi pasti melalui `context.Context` atau penutupan channel.
- **Sumber Leak Klasik**:
  1. Mengirim ke unbuffered channel saat receiver sudah return karena timeout -> gunakan `select { case ch <- val: case <-ctx.Done(): }` atau buffered channel ukuran 1.
  2. Lupa `defer resp.Body.Close()` + `io.Copy(io.Discard, resp.Body)` pada `http.Client` (menyebabkan koneksi keep-alive dan 2 goroutine baca/tulis bocor!).
  3. Pakai **`go.uber.org/goleak`** di unit test untuk gagal otomatis jika ada goroutine tertinggal.

## 5. Standar Output
- Sajikan perintah `go tool pprof` / `benchstat` (`go test -bench=. -benchmem -count=10`), hasil analisis escape & alokasi, perbaikan kode Go zero/low-alloc, serta konfigurasi `GOMEMLIMIT` + `automaxprocs`.
