---
name: oncall-pagerduty-alertmanager
title: PagerDuty, Alertmanager & On-Call Routing Engineering
category: ops
weight: 3
summary: Desain sistem on-call berkelanjutan: Prometheus Alertmanager routing/inhibition/silences, PagerDuty escalation policy, SLO burn-rate alerts, dan runbook.
triggers: pagerduty, alertmanager, on-call, escalation policy, burn rate alert, alert fatigue, opsgenie, inhibition rule
---

# PagerDuty, Alertmanager & On-Call Routing Engineering

Sistem alerting yang buruk membangunkan engineer pukul 03.00 pagi untuk masalah non-kritis (*alert fatigue*) sehingga saat outage sesungguhnya terjadi, respons melambat. Prinsip emas SRE: **hanya page manusia untuk gejala yang berdampak pada pengguna dan membutuhkan tindakan segera**.

## 1. Filosofi Alerting: Symptom vs Cause
- **Page (`severity: critical`)**: Error rate 5xx membakar error budget, checkout gagal, replikasi DB tertinggal kritis, atau sertifikat TLS kadaluarsa < 3 hari.
- **Ticket / Slack (`severity: warning`)**: Disk 80% (tapi masih cukup 14 hari), CPU tinggi tanpa dampak latensi, atau 1 replica pod restart. Jangan pernah kirim warning ke PagerDuty!
- **Multi-Window, Multi-Burn-Rate (MWMBR)**: Untuk SLO 99.9% (error budget 43 menit/bulan), kirim **Page** jika burn rate `14.4x` bertahan selama 1 jam DAN 5 menit terakhir (menghabiskan 2% budget dalam 1 jam), atau `6x` selama 6 jam DAN 30 menit.

## 2. Konfigurasi Prometheus Alertmanager Produksi
- **Grouping**: Kelompokkan alert berdasarkan `[alertname, cluster, service]` (`group_wait: 30s`, `group_interval: 5m`, `repeat_interval: 4h`) agar 50 pod crash mengirim 1 insiden, bukan 50 panggilan telepon.
- **Inhibition Rules**: Tekan alert turunan saat akar masalah aktif (mis. jika `NodeDown` aktif pada suatu node, tekan semua alert `PodNotReady` di node tersebut).
- **Dead Man's Switch (`Watchdog`)**: Kirim alert dummy selalu-aktif ke Heartbeat PagerDuty/Healthchecks.io setiap 5 menit; jika detak jantung berhenti, berarti pipeline monitoring/Alertmanager sendiri yang mati!

```yaml
route:
  receiver: slack-warnings
  group_by: [alertname, cluster, service]
  group_wait: 30s
  group_interval: 5m
  repeat_interval: 4h
  routes:
    - matchers: [alertname="Watchdog"]
      receiver: deadmans-switch
      repeat_interval: 5m
    - matchers: [severity="critical"]
      receiver: pagerduty-primary
      continue: true

inhibit_rules:
  - source_matchers: [severity="critical", alertname="ClusterDown"]
    target_matchers: [severity=~"warning|critical"]
    equal: [cluster]
```

## 3. PagerDuty & Eskalasi yang Sehat
- **Escalation Policy 3 Lapis**: Primary On-Call (ack dalam 5–10 menit) -> Secondary On-Call (setelah 10 menit) -> Engineering Manager / Incident Commander (setelah 20 menit).
- **Event Orchestration & Deduplication**: Gunakan `dedup_key` deterministik (`alertname + cluster + service`) agar alert yang pulih otomatis mengirim sinyal `resolve` ke PagerDuty.
- **Wajib `runbook_url` di Setiap Alert**: Alert tanpa tautan runbook yang jelas (perintah triase 3 langkah + cara mitigasi) harus ditolak di code review PR.

## 4. Failure Modes & Mitigasi
- **Flapping Alerts**: Metrik naik-turun di sekitar threshold memicu page berulang. Solusi: tambahkan klausa `for: 5m` pada Prometheus rule dan gunakan hysteresis (`resolve` threshold lebih rendah dari `fire` threshold).
- **Alertmanager Single Point of Failure**: Jalankan minimal 3 replica Alertmanager dalam HA mesh (`--cluster.peer`) agar notifikasi tetap terkirim saat 1 node down.

## 5. Standar Output
- Sajikan konfigurasi `alertmanager.yml` lengkap dengan grouping/inhibition/Watchdog, contoh rule SLO burn-rate PromQL ber-`runbook_url`, dan desain jadwal/eskalasi on-call.
