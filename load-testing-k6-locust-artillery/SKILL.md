---
name: load-testing-k6-locust-artillery
title: Load Testing & Capacity Engineering (k6, Locust, Artillery)
category: ops
weight: 3
summary: Pengujian beban dan kapasitas produksi dengan k6, Locust, dan Artillery: model arrival-rate, identifikasi bottleneck, menghindari coordinated omission, dan CI gates.
triggers: load testing, k6, locust, artillery, stress test, soak test, spike test, coordinated omission, throughput rps
---

# Load Testing & Capacity Engineering (k6, Locust, Artillery)

Load test yang hanya menembak 1 endpoint `/healthz` dari laptop lokal memberikan rasa aman palsu. Capacity engineering yang serius memodelkan perilaku pengguna nyata, menghindari bias alat uji, dan menemukan *breaking point* sebelum hari peluncuran (flash sale / harbolnas).

## 1. Memilih Jenis Uji & Menghindari Coordinated Omission
- **Smoke Test**: 1–5 VU selama 1 menit untuk memverifikasi skrip dan data uji benar.
- **Load Test**: Beban normal + puncak harian (mis. 2x peak traffic) selama 15–30 menit.
- **Stress / Breakpoint Test**: Naikkan RPS bertahap hingga p99 melanggar SLO atau error > 1% untuk mengetahui kapasitas maksimum.
- **Spike Test**: Lonjakan mendadak 10x dalam 10 detik (uji autoscaling, connection pool, rate limiter).
- **Soak / Endurance Test**: Beban moderat selama 4–12 jam untuk mendeteksi **memory leak**, FD leak, dan disk log penuh.
- **Wajib Open-Model (`constant-arrival-rate`)**: Pada *closed-model* (jumlah VU tetap), saat server melambat, VU ikut melambat mengirim request sehingga menyembunyikan antrean nyata (**Coordinated Omission**). Gunakan `ramping-arrival-rate` di k6 agar laju request per detik tetap terjaga sesuai dunia nyata!

## 2. Skrip Produksi k6 dengan Thresholds (CI Gate)
```javascript
import http from 'k6/http';
import { check, sleep } from 'k6';
import { SharedArray } from 'k6/data';

const users = new SharedArray('users', () => JSON.parse(open('./test-users.json')));

export const options = {
  scenarios: {
    checkout_peak: {
      executor: 'ramping-arrival-rate',
      startRate: 20, timeUnit: '1s',
      preAllocatedVUs: 100, maxVUs: 600,
      stages: [
        { target: 150, duration: '3m' },
        { target: 150, duration: '10m' },
        { target: 0, duration: '2m' },
      ],
    },
  },
  thresholds: {
    http_req_failed: ['rate<0.005'],            // error < 0.5%
    http_req_duration: ['p(95)<250', 'p(99)<600'],
  },
};

export default function () {
  const u = users[Math.floor(Math.random() * users.length)];
  const res = http.post(`${__ENV.BASE_URL}/api/v1/orders`, JSON.stringify({ sku: u.sku, qty: 1 }), {
    headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${u.token}` },
    tags: { name: 'POST /api/v1/orders' },
  });
  check(res, { 'status 201': (r) => r.status === 201 });
}
```

## 3. Locust & Artillery (Kapan Memilihnya)
- **k6 (Go + JS)**: Paling hemat CPU/RAM untuk single-node high RPS (ribuan RPS per mesin), native output Prometheus Remote Write / Grafana.
- **Locust (Python + gevent/FastHttpUser)**: Ideal bila alur bisnis kompleks butuh library Python (Protobuf, gRPC, parsing rumit) dan distributed master-worker cepat.
- **Artillery**: Cocok untuk skenario deklaratif YAML + Playwright hybrid (mengukur Web Vitals browser bersamaan dengan beban API).

## 4. Failure Modes & Mitigasi
- **Load Generator Jadi Bottleneck**: Mesin penguji kehabisan ephemeral ports (`TIME_WAIT`), file descriptors (`ulimit -n`), atau CPU > 80%. Pantau metrik mesin generator bersamaan dengan server target; set `ulimit -n 65535` dan gunakan distributed workers jika > 10k RPS.
- **Cache Hit Palsu**: Menembak `GET /products/1` terus-menerus hanya menguji Redis/CDN, bukan DB. Gunakan distribusi Zipfian/dataset beragam (`SharedArray` / CSV feeder).
- **Menguji di Staging Mini Tanpa Rasio**: Jika staging 1/4 ukuran prod, jangan ekstrapolasi linear secara naif—DB lock contention dan network fan-out berskala non-linear!

## 5. Standar Output
- Sajikan skrip k6/Locust open-model lengkap dengan `thresholds`, rencana data uji realistis, daftar metrik sistem yang wajib dipantau saat run (CPU, DB pool, GC pause, p99), dan interpretasi kapasitas (RPS maksimal + headroom).
