---
name: ansible-infra-automation
title: Ansible Infrastructure Automation & Idempotent Playbooks
category: ops
weight: 3
summary: Otomasi konfigurasi server Linux dengan Ansible: struktur role, idempotency, Ansible Vault, dynamic inventory, handlers, dan pengujian Molecule.
triggers: ansible, ansible playbook, ansible vault, ansible role, inventory ansible, configuration management, idempotent server
---

# Ansible Infrastructure Automation & Idempotent Playbooks

**Ansible** adalah standar *agentless configuration management* berbasis SSH untuk hardening VPS, provisioning cluster bare-metal, orkestrasi patch keamanan, dan deployment deterministik tanpa drift konfigurasi.

## 1. Struktur Repositori & Inventory yang Rapi
Pisahkan environment (`inventories/prod/`, `inventories/staging/`), `group_vars/`, `host_vars/`, dan `roles/` modular. Jangan pernah menaruh semua task dalam satu file `playbook.yml` raksasa.
- **ansible.cfg Produksi**: Aktifkan `pipelining = True`, `ControlMaster=auto`, `forks = 20`, dan `host_key_checking = True` (gunakan `ssh-keyscan` terverifikasi, bukan mematikan verifikasi host key di produksi).
- **Dynamic Inventory**: Untuk cloud (AWS EC2, GCP, Proxmox, Tailscale), pakai plugin inventory dinamis (`amazon.aws.aws_ec2`) berbasis tag agar tidak ada daftar IP manual yang basi.

## 2. Prinsip Idempotency (Wajib!)
Menjalankan playbook 1 kali atau 10 kali harus menghasilkan state server yang persis sama dengan `changed=0` pada run kedua.
- **Hindari `shell`/`command` jika ada modul native**: Gunakan `ansible.builtin.apt`, `systemd`, `template`, `lineinfile`, `blockinfile`, `user`, `ufw`, `sysctl`.
- Jika terpaksa memakai `command`/`shell`, **wajib** tambahkan `creates:`, `removes:`, atau `changed_when:` agar status change akurat.
- **Handlers untuk Restart Aman**: Restart layanan (`nginx`, `sshd`, `postgresql`) hanya lewat `notify:` + `handlers`, dan selalu jalankan `validate:` pada modul `template` sebelum menimpa konfigurasi kritis!

```yaml
- name: Deploy konfigurasi sshd hardened dengan validasi sintaks
  ansible.builtin.template:
    src: sshd_config.j2
    dest: /etc/ssh/sshd_config
    owner: root
    group: root
    mode: '0600'
    validate: '/usr/sbin/sshd -t -f %s'
  notify: Reload sshd
```

## 3. Rahasia & Keamanan (Ansible Vault + `no_log`)
- Enkripsi seluruh password, API key, dan private key dengan **Ansible Vault** (`ansible-vault encrypt_string` atau `group_vars/prod/vault.yml` dengan file `vars.yml` yang merujuk `{{ vault_db_password }}`).
- **Wajib `no_log: true`** pada setiap task yang menyentuh variabel sensitif agar rahasia tidak tercetak di stdout CI/CD saat flag `-vvv` aktif.
- Gunakan **FQCN (Fully Qualified Collection Names)** seperti `ansible.builtin.copy` atau `community.general.ufw` untuk menghindari ambiguitas koleksi.

## 4. Eksekusi Aman, Rolling Update & Verifikasi
- **Dry-Run Wajib**: Selalu jalankan `--check --diff` sebelum apply ke produksi:
```bash
ansible-playbook -i inventories/prod/hosts.ini site.yml --check --diff --limit webservers
```
- **Rolling Batch (`serial`)**: Untuk update layanan live tanpa downtime, gunakan `serial: "25%"` dan `max_fail_percentage: 0` sehingga playbook otomatis berhenti jika node pertama gagal health check.
- **Lint & Testing**: Jalankan `ansible-lint` di CI dan uji role kritis menggunakan **Molecule** (driver Docker/Vagrant) untuk memverifikasi idempotency otomatis.

## 5. Failure Modes & Mitigasi
- **Lockout SSH saat Hardening**: Mengubah port/auth SSH atau menyalakan UFW tanpa aturan `allow 22/tcp` terlebih dahulu. Selalu pastikan aturan allow SSH terpasang sebelum enable firewall dan pakai `validate:` pada `sshd_config`.
- **Privilege Escalation Gagal**: Pastikan `become: true` dipasang per-task/play yang butuh root saja, bukan membiarkan seluruh koneksi login sebagai `root`.

## 6. Standar Output
- Sajikan struktur direktori role, snippet playbook YAML ber-FQCN lengkap dengan `validate:`/`handlers`/`no_log`, serta perintah dry-run `--check --diff` dan rolling execution.
