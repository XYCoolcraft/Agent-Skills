---
name: linux-sysadmin-vps
title: Administrasi Server Linux & Hardening VPS Ubuntu/Debian
category: code
weight: 2
summary: Hardening SSH, UFW firewall, systemd service, swap, logrotate, pemantauan disk/RAM/CPU, backup otomatis.
triggers: ubuntu server, debian server, linux admin, sysadmin, ssh hardening, ufw firewall, fail2ban, journalctl, logrotate, crontab, swap linux, kelola vps
---
# Administrasi Server Linux & Hardening VPS Produksi

Kelola VPS Ubuntu/Debian secara aman, stabil, hemat resource, dan mudah dipulihkan bila terjadi insiden.

## 1. Hardening Awal VPS (10 Menit Pertama)
1. Buat pengguna non-root dengan `sudo`, salin SSH public key (`~/.ssh/authorized_keys`), uji login di terminal terpisah SEBELUM menutup sesi root!
2. Di `/etc/ssh/sshd_config`: set `PermitRootLogin no`, `PasswordAuthentication no`, `PubkeyAuthentication yes`, lalu validasi `sshd -t` sebelum reload.
3. Aktifkan firewall **UFW** (`default deny incoming`, `allow OpenSSH`, `allow 80/tcp`, `allow 443/tcp`, `ufw enable`) + pasang `fail2ban` dan `unattended-upgrades`.
4. Tambahkan **Swap file** (1–2 GB untuk VPS RAM kecil) dan atur `vm.swappiness=10` agar proses tidak langsung mati oleh OOM killer saat lonjakan singkat.

## 2. Manajemen Layanan & Pemantauan Harian
- Jalankan aplikasi lewat **systemd unit** dengan `Restart=on-failure`, `RestartSec=5`, `User=app`, `EnvironmentFile=/etc/app.env` (izin `600`), serta batas memori (`MemoryMax`).
- Diagnosis cepat: `journalctl -u <svc> -n 100 --no-pager`, `ss -tulpn` (port aktif), `df -h` (disk), `free -h` (RAM), `htop` / `vmstat 1`.
- Pastikan `logrotate` aktif dan backup database terjadwal berjalan ke penyimpanan luar VPS.
