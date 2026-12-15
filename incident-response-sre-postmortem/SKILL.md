---
name: incident-response-sre-postmortem
title: SRE Incident Response, SLOs & Blameless Postmortems
category: ops
weight: 3
summary: Manajemen insiden produksi profesional: klasifikasi SEV, protokol Incident Commander, error budget/SLO, runbook, dan blameless postmortem.
triggers: postmortem, incident response, sre, error budget, slo, runbook, downtime outage, root cause analysis
---

# SRE Incident Response, SLOs & Blameless Postmortems

Saat produksi jatuh, kepanikan memperpanjang downtime. Prosedur respons insiden yang terstruktur memulihkan layanan lebih cepat dan memastikan kegagalan yang sama tidak berulang.

## 1. Protokol Respons Insiden (Mitigate First, Debug Later)
1. **Triage & Severity**:
   - **SEV-1 (Critical)**: Layanan inti mati total / kebocoran data / kehilangan transaksi aktif.
   - **SEV-2 (Major)**: Degradasi parah atau fitur penting gagal tanpa workaround.
   - **SEV-3 (Minor)**: Masalah terbatas pada sebagian kecil user atau fitur non-kritis.
2. **Peran Jelas**: Pisahkan **Incident Commander (IC)** (koordinasi, keputusan, tidak ikut mengetik perintah), **Tech Lead** (eksekusi mitigasi), dan **Comms Lead** (update status page & stakeholder tiap 15–30 menit).
3. **Prioritas Mitigasi**: Selalu utamakan pemulihan dampak user (rollback rilis terbaru, matikan feature flag, failover, scale up, aktifkan rate limit) daripada mencari akar penyebab mendalam saat sistem masih merah.

## 2. Blameless Postmortem (Standar Industri)
Menyalahkan individu ("engineer lupa cek config") menutupi kelemahan sistem. Fokus pada pertanyaan: *"Mengapa sistem kita mengizinkan satu kesalahan manusia menjatuhkan produksi?"*
Struktur wajib dokumen postmortem:
- **Executive Summary & Impact**: Durasi pasti (UTC/WIB), jumlah user/transaksi terdampak, dampak finansial/SLA.
- **Timeline Akurat**: Kronologi menit-demi-menit dari trigger, deteksi (TTD), mitigasi (TTM), hingga pemulihan penuh (TTR).
- **Root Cause & Contributing Factors**: Analisis 5 Whys yang menyoroti celah desain, monitoring, atau proses.
- **What Went Well / What Went Wrong / Where We Got Lucky**.
- **Action Items Terikat**: Setiap tindakan perbaikan (Prevent, Detect, Mitigate) wajib punya **Owner tunggal**, **Priority**, dan **Target Date** (bukan daftar harapan abstrak).

## 3. SLO, SLI & Alert Hygiene
- Definisikan **SLI** berbasis pengalaman user (rasio request sukses & latency p99), bukan hanya CPU server.
- Alert yang membangunkan on-call (*paging alert*) hanya boleh berdasar **gejala berdampak ke user / burn rate Error Budget**, bukan metrik bising.
