---
name: linux-kernel-ebpf-diagnostics
title: Deep Linux Systems Troubleshooting & eBPF Diagnostics
category: ops
weight: 4
summary: Diagnosa performa dan insiden server Linux tingkat mendalam: USE Method, perf, strace, bpftrace, OOM killer, cgroups v2, dan I/O bottleneck.
triggers: ebpf, bpftrace, strace, perf linux, oom killer, load average tinggi, iowait, cgroups, linux troubleshooting
---

# Deep Linux Systems Troubleshooting & eBPF Diagnostics

Ketika server produksi melambat, CPU 100%, atau proses mati mendadak, hindari langsung reboot (yang menghapus seluruh bukti!). Gunakan **USE Method (Utilization, Saturation, Errors)** secara sistematis.

## 1. Triase 60 Detik Pertama (Brendan Gregg Checklist)
Jalankan berurutan untuk memetakan sumber masalah:
1. `uptime` — cek load average 1m/5m/15m vs jumlah core CPU (`nproc`).
2. `dmesg -T | tail -n 30` — cek OOM killer (`Out of memory: Killed process`), disk I/O error, atau NIC reset.
3. `vmstat 1 5` — cek `r` (run queue saturation), `us`/`sy`/`wa` (user/kernel/I/O wait), dan `si`/`so` (swap thrashing).
4. `mpstat -P ALL 1 3` — deteksi single-core bottleneck (1 core 100%, sisanya idle).
5. `pidstat 1 3` & `iostat -xz 1 3` — identifikasi proses pemakan CPU/memori dan antrean disk (`await`, `%util`, `aqu-sz`).
6. `free -m` & `sar -n DEV 1 3` — cek `available` memory (bukan `free`!) dan saturasi/drop paket jaringan.

## 2. Profiling Mendalam Tanpa Menjatuhkan Produksi
- **CPU Flamegraph (`perf`)**: `perf record -F 99 -p <PID> -g -- sleep 30` lalu `perf report` untuk melihat fungsi pasti yang membakar CPU (overhead rendah ~1–2%).
- **Hati-hati `strace` di Produksi**: `strace` memakai `ptrace` yang bisa memperlambat proses sibuk 10–50x! Di produksi berbeban tinggi, gunakan **`bpftrace`** atau alat BCC (`execsnoop`, `opensnoop`, `biolatency`, `tcplife`, `runqlat`) yang berjalan aman di kernel eBPF dengan overhead minimal.
- **File Descriptor & Socket Exhaustion**: Cek `ss -s`, `ulimit -n`, `/proc/<PID>/fd | wc -l`, serta status `TIME_WAIT` / `CLOSE_WAIT` (banyak `CLOSE_WAIT` menandakan kebocoran koneksi di kode aplikasi yang lupa menutup socket!).

## 3. Memori, cgroups v2 & OOM Killer di Container
- Di Docker/Kubernetes, periksa `/sys/fs/cgroup/memory.current`, `memory.max`, dan `memory.events` (`oom_kill`). Selalu set `NODE_OPTIONS=--max-old-space-size` atau `GOMEMLIMIT` sedikit di bawah limit container agar runtime melakukan GC sebelum kernel membunuh proses dengan SIGKILL (exit code 137).

## 4. Standar Output
- Sajikan hipotesis diagnostik terurut, perintah baca-saja yang aman dijalankan di produksi, interpretasi angka outputnya, dan perbaikan konfigurasi permanen.
