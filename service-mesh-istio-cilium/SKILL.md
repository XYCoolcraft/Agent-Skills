---
name: service-mesh-istio-cilium
title: Istio & Cilium eBPF Service Mesh Engineering
category: ops
weight: 3
summary: Implementasi service mesh produksi dengan Istio (Ambient/Sidecar mTLS, traffic routing, retries) dan Cilium (eBPF CNI, Hubble, kube-proxy replacement, L7 policy).
triggers: istio, cilium, service mesh, mtls kubernetes, hubble cilium, istio virtualservice, envoy sidecar, ambient mesh
---

# Istio & Cilium eBPF Service Mesh Engineering

Service mesh memecahkan tiga masalah utama microservices di Kubernetes: **zero-trust mTLS otomatis**, **traffic control L7** (canary, timeout, retry, circuit breaker), dan **observabilitas jaringan lintas-layanan**—tanpa menyisipkan library jaringan ke setiap bahasa pemrograman.

## 1. Memilih Arsitektur: Istio (Sidecar / Ambient) vs Cilium
- **Istio Sidecar**: Kaya fitur L7 (VirtualService, DestinationRule, WASM filter, fault injection), tetapi tiap Pod membawa proxy Envoy (~50–100MB RAM + beberapa ms latensi per hop).
- **Istio Ambient Mode**: Menghapus sidecar per-Pod; enkripsi mTLS L4 ditangani node-level **ztunnel**, dan fitur L7 hanya aktif melalui **Waypoint Proxy** di namespace yang benar-benar butuh.
- **Cilium (eBPF CNI + Service Mesh)**: Menggantikan `kube-proxy` berbasis iptables dengan eBPF map berkecepatan kernel, menawarkan enkripsi WireGuard/IPsec transparan, L3/L4/L7 `CiliumNetworkPolicy`, dan observabilitas real-time lewat **Hubble**.

## 2. Istio: mTLS Ketat & Traffic Resilience
- **Migrasi Bertahap ke `STRICT` mTLS**: Mulai dari `PERMISSIVE`, pantau trafik non-mTLS via Kiali/Prometheus, lalu kunci namespace produksi dengan `PeerAuthentication` mode `STRICT` + `AuthorizationPolicy` berbasis SPIFFE identity (`cluster.local/ns/prod/sa/checkout-sa`).
- **Lindungi dari Retry Storm**: Selalu set `timeout` dan `perTryTimeout` di `VirtualService`, serta batasi `maxRetries` (maks 2–3) hanya untuk error idempoten (`5xx,reset,connect-failure` pada `GET/PUT`). Pasang `outlierDetection` di `DestinationRule` sebagai circuit breaker agar pod sakit segera dikeluarkan dari pool.
- **Kurangi Beban Memori Envoy**: Wajib definisikan resource **`Sidecar`** di tiap namespace (`egress.hosts`) agar Envoy tidak menyimpan konfigurasi seluruh service di cluster (dapat memangkas RAM control/data plane > 60%).

```yaml
apiVersion: security.istio.io/v1
kind: PeerAuthentication
metadata:
  name: default-strict-mtls
  namespace: prod-payments
spec:
  mtls:
    mode: STRICT
---
apiVersion: networking.istio.io/v1
kind: DestinationRule
metadata:
  name: ledger-svc-cb
  namespace: prod-payments
spec:
  host: ledger-svc.prod-payments.svc.cluster.local
  trafficPolicy:
    connectionPool:
      tcp: { maxConnections: 200 }
      http: { http1MaxPendingRequests: 100, maxRequestsPerConnection: 10 }
    outlierDetection:
      consecutive5xxErrors: 5
      interval: 10s
      baseEjectionTime: 30s
      maxEjectionPercent: 50
```

## 4. Cilium eBPF & Hubble Diagnostics
- Aktifkan `kubeProxyReplacement: true` agar routing Service berjalan langsung di eBPF (menghilangkan penalti O(N) iptables pada ribuan Service).
- Gunakan `hubble observe --namespace prod-payments --verdict DROPPED -f` untuk melacak paket yang ditolak policy secara instan lengkap dengan identitas Pod dan HTTP status code.

## 5. Failure Modes & Mitigasi
- **503 UC / UF di Envoy**: Umumnya karena aplikasi menutup keep-alive connection lebih cepat dari idle timeout Envoy (*race condition*). Solusi: set `idleTimeout` server aplikasi lebih besar dari Envoy (mis. app 65s, Envoy 60s).
- **Pod Job Tidak Pernah Selesai**: Sidecar Istio tetap hidup setelah container utama exit. Pastikan `EXIT_ON_ZERO_ACTIVE_CONNECTIONS` aktif atau gunakan Kubernetes Native Sidecar (`restartPolicy: Always` pada `initContainers`, K8s 1.29+).

## 6. Standar Output
- Berikan manifest CRD Istio (`PeerAuthentication`, `AuthorizationPolicy`, `DestinationRule`, `Sidecar`) atau `CiliumNetworkPolicy`, plus perintah diagnostik `istioctl analyze`, `istioctl proxy-config`, atau `hubble observe`.
