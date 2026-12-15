---
name: mesh-vpn-tailscale-wireguard
title: Tailscale & WireGuard Mesh VPN Networking
category: ops
weight: 3
summary: Desain jaringan privat terenkripsi dengan WireGuard dan Tailscale: ACL/Grants, Subnet Router, Exit Node, MagicDNS, DERP, dan konfigurasi MTU/NAT traversal.
triggers: tailscale, wireguard, mesh vpn, tailscale acl, subnet router, wg-quick, magicdns, exit node
---

# Tailscale & WireGuard Mesh VPN Networking

**WireGuard** menyediakan tunnel VPN L3 modern berbasis kriptografi cepat (ChaCha20-Poly1305, Noise protocol) di kernel Linux, sedangkan **Tailscale** menambahkan control plane otomatis di atas WireGuard (NAT traversal, rotasi kunci, MagicDNS, dan Zero-Trust ACL).

## 1. Tailscale Arsitektur Produksi (Tags, ACL & Subnet Router)
- **Jangan Login Server dengan Akun Pribadi**: Gunakan **OAuth Clients** atau **Pre-Auth Keys (ephemeral/reusable)** yang terikat ke **`tag:prod-db`**, **`tag:k8s-router`**, dll. Perangkat bertag otomatis menonaktifkan key expiry dan tidak mewarisi hak akses pengguna manusia.
- **Least-Privilege ACL (`grants`)**: Hapus aturan default `allow *:*`! Definisikan akses granular berbasis tag dan port:
```json
{
  "tagOwners": {
    "tag:prod-app": ["autogroup:admin"],
    "tag:prod-db": ["autogroup:admin"]
  },
  "grants": [
    { "src": ["tag:prod-app"], "dst": ["tag:prod-db"], "ip": ["tcp:5432", "tcp:6379"] },
    { "src": ["group:sre"], "dst": ["tag:prod-app"], "ip": ["tcp:22"] }
  ],
  "ssh": [
    { "action": "check", "src": ["group:sre"], "dst": ["tag:prod-app"], "users": ["ubuntu"] }
  ]
}
```
- **HA Subnet Routers**: Untuk mengakses VPC privat (`10.20.0.0/16`) tanpa memasang Tailscale di setiap RDS/printer, jalankan **2 Subnet Router** yang mengiklankan CIDR sama (`--advertise-routes=10.20.0.0/16 --snat-subnet-routes=false` bila route table VPC mendukung). Failover terjadi otomatis dalam beberapa detik.
- **Tailscale SSH (`action: "check"`)**: Memaksa re-autentikasi IdP untuk sesi SSH ke server produksi dan mencatat rekaman sesi tanpa mengelola `~/.ssh/authorized_keys`.

## 2. Raw WireGuard Produksi (Bare-Metal / Site-to-Site)
- **Kunci & PresharedKey**: Buat keypair per peer (`wg genkey | tee priv | wg pubkey > pub`) dan tambahkan `PresharedKey` untuk ketahanan pasca-kuantum simetris.
- **MTU & MSS Clamping**: Overhead header WireGuard 60–80 byte. Set `MTU = 1420` (atau `1280` di jalur PPPoE/seluler bermasalah) agar paket TCP besar tidak mengalami *PMTUD blackhole* (koneksi SSH/HTTPS hang setelah handshake).
- **NAT Traversal**: Set `PersistentKeepalive = 25` pada peer di belakang NAT dinamis agar mapping UDP router tidak kadaluarsa.

```bash
# Diagnostik konektivitas direct vs DERP relay di Tailscale
tailscale status
tailscale ping --c 5 100.64.12.34
tailscale netcheck

# Verifikasi handshake & transfer di raw WireGuard
sudo wg show
```

## 3. Failure Modes & Mitigasi
- **Trafik Lambat Karena Lewat DERP Relay**: Kedua sisi berada di belakang Symmetric NAT (CGNAT/firewall ketat). Buka UDP port `41641` pada salah satu sisi (server cloud) agar koneksi menjadi *direct P2P*, atau deploy **self-hosted DERP** di region terdekat (Jakarta/Singapura).
- **IP Forwarding Mati di Subnet Router**: Paket sampai ke router lalu drop. Wajib aktifkan `net.ipv4.ip_forward = 1` dan `net.ipv6.conf.all.forwarding = 1` di `/etc/sysctl.d/99-tailscale.conf`, serta optimalkan `ethtool -K eth0 rx-udp-gro-forwarding on`.

## 4. Standar Output
- Sajikan policy ACL/Grants JSON Tailscale atau `wg0.conf` lengkap (MTU, AllowedIPs, PersistentKeepalive), perintah sysctl forwarding, dan langkah verifikasi direct connection vs relay.
