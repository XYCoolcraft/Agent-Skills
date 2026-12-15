---
name: k8s-rbac-networkpolicy-hardening
title: Kubernetes RBAC, Pod Security & NetworkPolicy Hardening
category: security
weight: 4
summary: Pengamanan cluster Kubernetes produksi: least-privilege RBAC, menonaktifkan automountServiceAccountToken, default-deny NetworkPolicies, dan Kyverno/OPA admission control.
triggers: kubernetes rbac, networkpolicy, pod security admission, kyverno, opa gatekeeper, clusterrole, serviceaccount token, k8s hardening
---

# Kubernetes RBAC, Pod Security & NetworkPolicy Hardening

Secara default, Kubernetes bersifat **terbuka secara datar**: setiap Pod di namespace mana pun dapat menghubungi setiap Pod lain di seluruh cluster, dan setiap Pod otomatis mendapatkan token ServiceAccount. Hardening RBAC, NetworkPolicy, dan Admission Control menutup jalur *lateral movement* di dalam cluster.

## 1. Least-Privilege RBAC & ServiceAccount Hygiene
- **Dedicated ServiceAccount per Workload**: Jangan pernah memakai `default` ServiceAccount! Buat SA khusus per aplikasi dan set **`automountServiceAccountToken: false`** pada seluruh Pod yang tidak perlu memanggil Kubernetes API (mayoritas microservice tidak butuh akses K8s API!).
- **Hindari `ClusterRole` & Wildcard (`*`)**: Gunakan `Role` + `RoleBinding` terbatas di dalam satu namespace. Audit keras izin berbahaya yang setara *cluster-admin escalation*:
  - `get/list/watch` pada `secrets` di seluruh cluster.
  - `create` pada `pods/exec`, `pods/attach`, `serviceaccounts/token`, atau `impersonate`.
  - `escalate` atau `bind` pada `roles`/`clusterroles`.

```bash
# Audit hak akses efektif sebuah ServiceAccount sebelum deploy
kubectl auth can-i --list --as=system:serviceaccount:prod-payments:payment-api -n prod-payments
```

## 2. Default-Deny NetworkPolicies (Zero-Trust East-West)
Pastikan CNI cluster Anda mendukung NetworkPolicy (**Cilium**, **Calico**, atau AWS VPC CNI Network Policy; *Flannel saja TIDAK menegakkan NetworkPolicy!*).
1. Pasang kebijakan **Default Deny All Ingress & Egress** di setiap namespace produksi.
2. Buka secara eksplisit hanya jalur yang dibutuhkan (DNS UDP/TCP 53 ke `kube-system`, Ingress Controller -> API, API -> DB/Redis):

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-all
  namespace: prod-payments
spec:
  podSelector: {}
  policyTypes: [Ingress, Egress]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-api-egress-dns-and-db
  namespace: prod-payments
spec:
  podSelector:
    matchLabels: { app: payment-api }
  policyTypes: [Egress]
  egress:
    - to:
        - namespaceSelector: { matchLabels: { kubernetes.io/metadata.name: kube-system } }
          podSelector: { matchLabels: { k8s-app: kube-dns } }
      ports: [{ protocol: UDP, port: 53 }, { protocol: TCP, port: 53 }]
    - to:
        - ipBlock: { cidr: 10.20.40.0/24 } # Isolated RDS subnet
      ports: [{ protocol: TCP, port: 5432 }]
```

## 3. Admission Control: Pod Security Admission & Kyverno
- **Pod Security Admission (PSA)**: Labeli setiap namespace produksi dengan `pod-security.kubernetes.io/enforce: restricted` dan `audit: restricted`.
- **Policy-as-Code (Kyverno / OPA Gatekeeper)**: Tegakkan kebijakan organisasi secara otomatis saat `kubectl apply`: tolak image dengan tag `:latest`, wajibkan `requests/limits`, tolak registry di luar `ghcr.io/myorg/*`, dan wajibkan verifikasi tanda tangan Cosign. Mulai aturan baru dengan `validationFailureAction: Audit` sebelum beralih ke `Enforce`.

## 4. Failure Modes & Mitigasi
- **Lupa Membuka Egress DNS (Port 53) Setelah Default-Deny**: Seluruh resolusi layanan gagal total! Selalu sertakan aturan allow DNS ke `kube-dns`/`coredns` (atau `NodeLocal DNSCache` IP) sebelum menerapkan default-deny egress.
- **Metadata Service Cloud Terbuka (`169.254.169.254`)**: Blokir akses `169.254.169.254/32` pada Egress NetworkPolicy (kecuali bila Workload Identity membutuhkannya melalui proxy lokal) dan wajibkan IMDSv2 hop-limit=1 di EC2.

## 5. Standar Output
- Sajikan manifest `Role`/`RoleBinding` least-privilege, set `NetworkPolicy` default-deny + allowlist DNS/upstream/downstream, label PSA namespace, serta satu contoh `ClusterPolicy` Kyverno.
