---
name: elixir-phoenix-liveview-otp
title: Elixir, OTP Fault-Tolerance & Phoenix LiveView
category: code
weight: 3
summary: Membangun sistem real-time jutaan koneksi dan tahan gagal di BEAM: OTP Supervision Trees, GenServer, ETS, Ecto, dan Phoenix LiveView.
triggers: elixir, phoenix liveview, genserver, otp supervision, beam vm, ecto elixir
---

# Elixir, OTP Fault-Tolerance & Phoenix LiveView

BEAM VM (Erlang/Elixir) dirancang untuk sistem soft-realtime dengan jutaan proses ringan dan ketersediaan tinggi. Jangan menulis Elixir seperti OOP—rancang sistem berbasis proses terisolasi, *Let It Crash*, dan Supervision Trees.

## 1. Desain OTP yang Sehat (Anti-Bottleneck)
- **Jangan Jadikan Satu `GenServer` Bottleneck Global**: Setiap proses memproses mailbox secara sekuensial! Jika ribuan request membaca state bersama, gunakan **ETS (`read_concurrency: true`)** atau `:persistent_term` untuk bacaan paralel, dan gunakan `GenServer` hanya untuk koordinasi penulisan atau kepemilikan state per-entitas (melalui `DynamicSupervisor` + `Registry`).
- **Supervision Tree**: Kelompokkan proses berdasarkan strategi restart (`:one_for_one`, `:rest_for_one`, `:one_for_all`) sehingga kegagalan satu koneksi atau worker pulih bersih tanpa menjatuhkan seluruh node.
- Gunakan `Task.Supervisor.async_stream_nolink` dengan `max_concurrency` dan `timeout` untuk pekerjaan paralel aman.

## 2. Phoenix LiveView & Ecto Produksi
- **LiveView Memory Hygiene**: Jangan simpan daftar besar (ribuan baris) di `socket.assigns` permanen—gunakan **`stream/3`** (`phx-update="stream"`) agar server tidak menahan seluruh list di RAM setiap koneksi user!
- Lakukan query berat secara asinkron dengan `assign_async/3` agar halaman langsung tampil cepat tanpa memblokir `mount/3`.
- Di **Ecto**, jaga perubahan data melalui **Changesets** terpisah per konteks bisnis (registrasi vs update profil vs admin) dan **Ecto.Multi** untuk transaksi multi-langkah atomik.

## 3. Standar Output
- Berikan arsitektur supervision tree, kode GenServer/LiveView dengan `stream` & `assign_async`, serta ExUnit test yang bersih.
