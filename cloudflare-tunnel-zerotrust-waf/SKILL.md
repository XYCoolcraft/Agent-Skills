---
name: cloudflare-tunnel-zerotrust-waf
title: Cloudflare Tunnel, Zero Trust Access & WAF Rules
category: security
weight: 4
summary: Pengamanan origin dan akses internal dengan Cloudflare Tunnel (cloudflared), Zero Trust Access (IdP/mTLS/WARP), WAF custom rules, dan rate limiting.
triggers: cloudflare tunnel, cloudflared, cloudflare zero trust, cloudflare access, cloudflare waf, origin certificate, argo tunnel
---

# Cloudflare Tunnel, Zero Trust Access & WAF Rules

Dengan **Cloudflare Tunnel (`cloudflared`)** dan **Cloudflare Zero Trust Access**, server produksi maupun panel admin internal dapat diakses secara aman tanpa membuka satu pun port inbound (`80/443/22`) di firewall publik.

## 1. Cloudflare Tunnel (`cloudflared`) Produksi HA
- **Zero Inbound Ports**: Tutup seluruh inbound publik di Security Group/UFW; `cloudflared` hanya membuka koneksi outbound QUIC/HTTP2 (port 7844) ke 2+ edge Cloudflare terdekat.
- **High Availability**: Jalankan minimal **2 replica `cloudflared`** pada host/AZ berbeda dengan token tunnel yang sama; Cloudflare otomatis load-balance antar-connector dan failover dalam hitungan detik saat 1 node reboot.
- **Remotely Managed vs Locally Managed**: Gunakan *Remotely Managed Tunnel* (via Terraform `cloudflare_zero_trust_tunnel_cloudflared_config`) agar manajemen routing terkontrol versi tanpa SSH ke server untuk mengubah `config.yml`.

```yaml
# Contoh config.yml locally-managed untuk origin internal + proteksi fallback
tunnel: 8f3b2c1a-4d5e-6f7a-8b9c-0d1e2f3a4b5c
credentials-file: /etc/cloudflared/8f3b2c1a.json
protocol: quic
ingress:
  - hostname: api.example.com
    service: https://127.0.0.1:8443
    originRequest:
      originServerName: api.example.com
      connectTimeout: 10s
      noTLSVerify: false
  - hostname: admin.example.com
    service: http://127.0.0.1:3000
    originRequest:
      access:
        required: true
        teamName: myorg
        audTag: ["<ACCESS_APP_AUD_TAG>"]
  - service: http_status:404
```

## 2. Cloudflare Zero Trust Access (Pengganti VPN Tradisional)
- **Lindungi Panel Admin, Grafana, Staging & SSH**: Pasang Access Application dengan Identity Provider (Google Workspace, Entra ID, Okta, GitHub) + syarat **MFA** dan **Device Posture** (WARP client aktif).
- **Wajib Validasi JWT di Origin (`Cf-Access-Jwt-Assertion`)**: Jangan hanya mengandalkan proxy! Verifikasi tanda tangan JWT memakai public key dari `https://<team>.cloudflareaccess.com/cdn-cgi/access/certs` dan cek klaim `aud` di aplikasi atau lewat `originRequest.access` pada `cloudflared`.
- **Service Tokens untuk CI/CD**: Untuk webhook/script otomatis ke staging terproteksi, gunakan `CF-Access-Client-Id` + `CF-Access-Client-Secret` dengan kebijakan `Non-Identity` (Service Auth).

## 3. WAF Custom Rules, Rate Limiting & Origin Lock
- **Cegah Bypass Origin IP**: Jika tidak memakai Tunnel, gunakan **Authenticated Origin Pulls (mTLS)** + firewall hanya mengizinkan CIDR IP resmi Cloudflare, dan set SSL/TLS mode ke **Full (Strict)** memakai Cloudflare Origin Certificate (15 tahun). Jangan pernah pakai mode `Flexible`!
- **WAF Expressions**: Blokir akses langsung ke `.env`, `/.git`, `wp-login.php`, dan terapkan Rate Limiting pada `/api/login` dan `/api/otp` memakai karakterisasi `ip.src` + header/cookie.
- **Real Client IP**: Restore IP pengguna asli di Nginx/Traefik dari header `CF-Connecting-IP` (hanya dari koneksi tepercaya Cloudflare) agar rate-limiter aplikasi tidak memblokir IP proxy Cloudflare.

## 4. Failure Modes & Mitigasi
- **Error 502 / 1033 (Argo Tunnel Error)**: Semua connector `cloudflared` mati atau tidak bisa mencapai origin lokal. Pantau metrik Prometheus `cloudflared_tunnel_ha_connections` (wajib >= 4 per replica).
- **Large Upload Timeout (100s / 100MB limit)**: Free/Pro membatasi body request 100MB dan timeout proxy 100s -> pindahkan upload berkas besar ke S3/R2 Presigned URL.

## 5. Standar Output
- Sajikan konfigurasi `cloudflared` / Terraform Cloudflare, aturan WAF expression syntax yang valid, kode verifikasi JWT `Cf-Access-Jwt-Assertion`, dan checklist keamanan SSL Full (Strict).
