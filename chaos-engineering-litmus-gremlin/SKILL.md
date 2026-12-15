---
name: chaos-engineering-litmus-gremlin
title: Chaos Engineering & Resilience Testing (LitmusChaos & Gremlin)
category: ops
weight: 3
summary: Eksperimen chaos terukur dengan LitmusChaos, Chaos Mesh, dan Gremlin: steady-state hypothesis, blast radius control, fault injection, dan GameDays.
triggers: chaos engineering, litmuschaos, gremlin, chaos mesh, fault injection, gameday, steady state hypothesis, blast radius
---

# Chaos Engineering & Resilience Testing (LitmusChaos & Gremlin)

**Chaos Engineering** bukan merusak server secara acak di produksi — melainkan disiplin eksperimen ilmiah untuk membuktikan bahwa mekanisme failover, circuit breaker, dan timeout benar-benar bekerja sebelum insiden nyata terjadi.

## 1. Empat Langkah Eksperimen Chaos yang Aman
1. **Definisikan Steady-State Hypothesis**: Ukur metrik bisnis & SLO konkret sebelum eksperimen (mis. `checkout success rate >= 99.8%` dan `p99 < 400ms` selama 10 menit).
2. **Batasi Blast Radius**: Mulai di staging berbeban sintetis -> lalu 1 pod / 1 AZ / 5% canary di produksi pada jam kerja saat tim SRE hadir di war-room.
3. **Siapkan Abort Condition Otomatis (Probes)**: Jika error rate > 1% atau steady-state probe gagal 2x berturut-turut, hentikan eksperimen dan pulihkan jaringan/pod otomatis dalam < 5 detik.
4. **Suntikkan Fault Realistis & Analisis**: Catat temuan, buat tiket perbaikan (mis. timeout DB yang terlalu panjang atau retry storm), dan jalankan ulang sebagai regression test.

## 2. Skenario Fault Injection Bernilai Tinggi
- **Network Latency & Packet Loss (Paling Sering Menemukan Bug!)**: Suntikkan latensi `+800ms` atau `5% packet loss` ke downstream payment/Redis. Kegagalan total (connection refused) cepat terdeteksi, tetapi *slow dependency* sering menghabiskan seluruh thread pool dan menjatuhkan API utama!
- **Pod Kill & Zone Evacuation**: Matikan 1 AZ atau 30% pod untuk memverifikasi `PodDisruptionBudget`, HPA, dan koneksi client reconnect tanpa 502.
- **DNS Failure & Disk Fill**: Simulasikan kegagalan CoreDNS sementara atau disk 95% penuh untuk menguji caching DNS lokal (`NodeLocal DNSCache`) dan perilaku logging.

```yaml
# LitmusChaos ChaosEngine dengan HTTP Probe sebagai guardrail otomatis
apiVersion: litmuschaos.io/v1alpha1
kind: ChaosEngine
metadata:
  name: payment-network-latency
  namespace: prod-payments
spec:
  engineState: active
  appinfo:
    appns: prod-payments
    applabel: app=payment-api
    appkind: deployment
  chaosServiceAccount: litmus-admin
  experiments:
    - name: pod-network-latency
      spec:
        probe:
          - name: checkout-slo-probe
            type: httpProbe
            mode: Continuous
            httpProbe/inputs:
              url: http://payment-api.prod-payments.svc:8080/healthz
              method: { get: { criteria: "==", responseCode: "200" } }
            runProperties: { probeTimeout: 2s, interval: 5s, retry: 1 }
        components:
          env:
            - name: NETWORK_LATENCY
              value: "500"
            - name: PODS_AFFECTED_PERC
              value: "25"
            - name: TOTAL_CHAOS_DURATION
              value: "120"
```

## 3. GameDays & Continuous Verification
- Jadwalkan **GameDay** kuartalan lintas tim (Backend + SRE + Product) dengan peran *Incident Commander*, *Chaos Operator*, dan *Observer*.
- Setelah eksperimen lolos manual, otomatisasi eksperimen ringan (mis. `pod-delete` acak 1 pod/hari) di CI/CD atau jadwal mingguan agar regresi resilience langsung tertangkap.

## 4. Failure Modes & Mitigasi
- **Eksperimen Tidak Pernah Berhenti (Orphaned tc/iptables rule)**: Jika agent chaos crash saat menyuntikkan `tc netem`, rule latensi tertinggal di container. Gunakan Litmus/Chaos Mesh versi terbaru dengan cleanup sidecar/timeout kernel dan siapkan perintah darurat `tc qdisc del dev eth0 root`.
- **Chaos Tanpa Observabilitas**: Menjalankan chaos sebelum dashboard metrik, tracing, dan alert siap hanya menghasilkan kebingungan tanpa pembelajaran.

## 5. Standar Output
- Sajikan dokumen desain eksperimen (Steady-State Hypothesis, Blast Radius, Abort Criteria), manifest LitmusChaos/Chaos Mesh atau rencana Gremlin, serta template laporan temuan GameDay.
