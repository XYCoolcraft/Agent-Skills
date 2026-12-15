---
name: container-hardening-distroless-falco
title: Container Security Hardening (Distroless, Rootless & Falco)
category: security
weight: 4
summary: Pengamanan container end-to-end: multi-stage Distroless/Chainguard images, non-root & readOnlyRootFilesystem, seccomp/drop capabilities, image signing (Cosign), dan runtime Falco.
triggers: container hardening, distroless, falco, rootless docker, trivy, cosign, readonlyrootfilesystem, seccomp container
---

# Container Security Hardening (Distroless, Rootless & Falco)

Container bukanlah VM — seluruh container pada satu host berbagi **kernel Linux yang sama**. Menjalankan image `node:latest` sebagai `root` dengan `curl`, `bash`, dan seluruh Linux capabilities aktif mengubah satu bug RCE di aplikasi menjadi pengambilalihan penuh node cluster.

## 1. Build-Time Hardening: Minimal Image & Supply Chain
- **Multi-Stage + Distroless / Chainguard / Scratch**: Kompilasi/install dependensi pada stage builder, lalu salin hanya artefak runtime ke `gcr.io/distroless/static-debian12:nonroot` (Go/Rust) atau `gcr.io/distroless/nodejs22-debian12:nonroot`. Tanpa `/bin/sh`, `curl`, atau `apt`, penyerang kehilangan hampir seluruh alat *post-exploitation*!
- **Pin Image via SHA-256 Digest**: Gunakan `FROM gcr.io/distroless/nodejs22-debian12@sha256:...` bukan tag mutabel `:latest`.
- **Vulnerability Gate & SBOM + Signing di CI**:
```bash
# Scan CVE kritikal (fail CI jika ada fixable CRITICAL/HIGH)
trivy image --exit-code 1 --severity CRITICAL,HIGH --ignore-unfixed ghcr.io/org/api:v1.9.0
# Generate SBOM & tanda tangan image tanpa key statis (Keyless OIDC Cosign)
syft ghcr.io/org/api:v1.9.0 -o spdx-json > sbom.spdx.json
cosign sign --yes ghcr.io/org/api@sha256:<DIGEST>
```

## 2. Runtime Hardening (Kubernetes `securityContext` Wajib!)
Terapkan standar **Pod Security Standards (Restricted)** pada setiap workload produksi:
```yaml
securityContext:
  runAsNonRoot: true
  runAsUser: 65532
  runAsGroup: 65532
  readOnlyRootFilesystem: true
  allowPrivilegeEscalation: false
  seccompProfile:
    type: RuntimeDefault
  capabilities:
    drop: ["ALL"]
```
- Jika aplikasi butuh menulis file sementara (`/tmp`), mount **`emptyDir: { medium: Memory, sizeLimit: 64Mi }`** khusus di `/tmp` sambil mempertahankan `readOnlyRootFilesystem: true` pada seluruh filesystem lain!
- **Larang `hostNetwork`, `hostPID`, `privileged: true`, dan mount `/var/run/docker.sock`** di container aplikasi (mount Docker socket sama saja memberi akses root penuh ke host!).

## 3. Runtime Threat Detection dengan Falco (eBPF)
Keamanan build-time tidak bisa mendeteksi serangan *zero-day* saat container sudah berjalan. **Falco** memantau seluruh *syscall* kernel via eBPF secara real-time dan memicu alert instan bila terjadi anomali:
- Spawn shell interaktif (`sh`/`bash`) di dalam container produksi.
- Membaca file sensitif (`/etc/shadow`, `/var/run/secrets/kubernetes.io/serviceaccount/token`) oleh proses tak dikenal.
- Koneksi jaringan keluar ke IP/port tak terduga (mis. crypto-miner pool atau reverse shell) atau penulisan binary ke `/usr/bin`.
- Hubungkan Falco ke **Falcosidekick** -> Slack/PagerDuty/SIEM (Wazuh/Loki) dan (opsional) auto-quarantine pod via label NetworkPolicy.

## 4. Failure Modes & Mitigasi
- **Aplikasi Crash dengan `EROFS: read-only file system`**: Library cache/temp mencoba menulis ke `/app/.cache` atau `/tmp`. Arahkan `TMPDIR=/tmp`, `HOME=/tmp`, dan mount `emptyDir` kecil pada path tersebut.
- **Debugging Image Distroless**: Tanpa shell, jangan kembali ke `ubuntu`! Gunakan **`kubectl debug -it <pod> --image=nicolaka/netshoot --target=<container>`** (Ephemeral Debug Containers) hanya saat investigasi insiden.

## 5. Standar Output
- Sajikan multi-stage Dockerfile Distroless/non-root, manifest `securityContext` Restricted + `emptyDir`, pipeline CI `trivy`/`cosign`, serta contoh custom rule Falco untuk workload terkait.
