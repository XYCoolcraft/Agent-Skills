---
name: networking-tcp-dns-http
title: Computer Networking, DNS, TLS & HTTP Diagnostics
category: ops
weight: 3
summary: Analisis dan troubleshooting jaringan produksi: TCP/TLS handshake, DNS (SPF/DKIM/DMARC/CAA), HTTP/2-3, reverse proxy, dan alat diagnostik CLI.
triggers: dns, tcp handshake, tls certificate, spf dkim dmarc, nginx reverse proxy, caddy, cors error, 502 bad gateway, 504 gateway timeout
---

# Computer Networking, DNS, TLS & HTTP Diagnostics

Troubleshooting jaringan yang efektif mengikuti pendekatan sistematis dari bawah ke atas (DNS → Routing/TCP → TLS → HTTP/Proxy → Aplikasi), bukan menebak konfigurasi secara acak.

## 1. Alur Diagnostik Berlapis (Command Playbook)
1. **DNS Resolution**: `dig +trace domain.com A`, `dig @1.1.1.1 domain.com TXT` — periksa CNAME flattening, TTL propagasi, dan record yang salah arah.
2. **L3/L4 Connectivity**: `nc -vz host 443`, `ss -tulpn`, `mtr -rw host` — pisahkan antara *connection refused* (service tidak listen/port salah) vs *connection timed out* (firewall/security group/routing drop).
3. **TLS / Certificate**: `openssl s_client -connect host:443 -servername host` — cek SNI, masa berlaku sertifikat, dan kelengkapan intermediate chain.
4. **HTTP & Timing Breakdown**: `curl -w "@format" -o /dev/null -sSL https://host` (ukur `time_namelookup`, `time_connect`, `time_appconnect`, `time_starttransfer`, `time_total`).

## 2. Reverse Proxy & Error Klasik Produksi
- **502 Bad Gateway**: Upstream crash, port salah, atau ukuran buffer header proxy terlalu kecil (`proxy_buffer_size`).
- **504 Gateway Timeout**: Upstream melampaui `proxy_read_timeout`; periksa slow query/deadlock upstream sebelum sekadar menaikkan timeout.
- **Header Forward Wajib**: Pastikan `Host`, `X-Real-IP`, `X-Forwarded-For`, `X-Forwarded-Proto` diteruskan benar dan aplikasi hanya mempercayai proxy terpercaya (`trust proxy` spesifik, bukan `true` buta agar IP tidak bisa dipalsukan).
- **WebSocket / SSE di Proxy**: Untuk WebSocket wajib `Upgrade` & `Connection: upgrade`; untuk SSE wajib matikan `proxy_buffering off;` dan kompresi per-chunk yang menahan flush.

## 3. Email & Domain DNS Hygiene
- **SPF**: Satu record `v=spf1` per domain (maks 10 DNS lookup), akhiri `~all` atau `-all`.
- **DKIM**: Kunci minimal 2048-bit, rotasi berkala.
- **DMARC**: Mulai dari `p=none; rua=mailto:...` untuk audit laporan, lalu naikkan ke `p=quarantine` dan `p=reject`.
- **CAA**: Batasi CA yang boleh menerbitkan sertifikat domain (mis. `letsencrypt.org`).

## 4. Standar Output
- Berikan perintah diagnostik eksak untuk mengisolasi akar masalah dalam < 2 menit, konfigurasi proxy/DNS yang sudah diperbaiki, dan cara memverifikasinya.
