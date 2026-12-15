---
name: golang-backend-service
title: Layanan Backend & Konkurensi Go (Golang)
category: code
weight: 3
summary: Idiomatic Go, net/http, context cancellation, goroutines/channels, structured slog, graceful shutdown.
triggers: golang, go lang, bahasa go, goroutine, gin gonic, fiber go, echo go, go.mod, net/http go, backend go
---
# Pengembangan Layanan Backend Go (Golang) Idiomatis

Bangun layanan Go yang cepat, rendah memori, bebas *goroutine leak*, eksplisit dalam penanganan error, dan mudah dipelihara.

## 1. Struktur Idiomatis & Penanganan Error
- Gunakan layout standar `cmd/<app>/main.go`, `internal/` (kode privat aplikasi), dan `pkg/` hanya bila memang pustaka publik.
- Terima interface, kembalikan struct konkret (*accept interfaces, return structs*) untuk memudahkan dependency injection & unit test tanpa framework berat.
- Selalu bungkus error dengan konteks memakai `fmt.Errorf("load user %d: %w", id, err)` dan periksa dengan `errors.Is` / `errors.As`. Jangan pernah mengabaikan error (`_ = ...`) kecuali benar-benar tidak relevan.

## 2. Konkurensi Aman, Context & HTTP Server Produksi
- Teruskan `ctx context.Context` sebagai parameter pertama di seluruh lapisan (handler → service → DB/HTTP) agar pembatalan klien & timeout otomatis menyebar.
- **Anti Goroutine Leak**: setiap goroutine harus memiliki kondisi berhenti yang pasti (`ctx.Done()` atau channel close); gunakan `errgroup.WithContext` untuk pekerjaan paralel terstruktur.
- **HTTP Server wajib bertimeout**: set `ReadHeaderTimeout`, `ReadTimeout`, `WriteTimeout`, `IdleTimeout`, gunakan `log/slog` terstruktur, dan terapkan *graceful shutdown* dengan `signal.NotifyContext` + `srv.Shutdown(ctx)`.
- Verifikasi selalu dengan `go test -race ./...` dan `go vet ./...`.
