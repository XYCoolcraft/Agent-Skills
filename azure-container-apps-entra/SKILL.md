---
name: azure-container-apps-entra
title: Azure Container Apps, Managed Identity & Entra ID
category: ops
weight: 3
summary: Arsitektur Azure Container Apps (KEDA scaling, Dapr, revisions), Managed Identity tanpa secret, dan autentikasi/otorisasi Microsoft Entra ID.
triggers: azure container apps, entra id, azure ad, managed identity, keda azure, azure key vault, bicep azure
---

# Azure Container Apps, Managed Identity & Entra ID

**Azure Container Apps (ACA)** menyediakan eksekusi kontainer serverless di atas Kubernetes dengan **KEDA** autoscaling dan **Dapr** bawaan, sementara **Microsoft Entra ID** (d/h Azure AD) menjadi tulang punggung identitas workload (Managed Identity) dan SSO korporasi.

## 1. Azure Container Apps (ACA) Arsitektur Produksi
- **Workload Profiles vs Consumption**: Gunakan *Consumption* untuk layanan bursty/scale-to-zero, atau *Dedicated Workload Profiles* (mis. `D4`/`E4`) jika butuh isolasi compute, GPU, atau biaya stabil pada trafik tinggi.
- **Revisions & Traffic Splitting**: Aktifkan `revisionMode: Multiple` untuk deployment Blue-Green atau Canary. Beri label eksplisit (`blue`, `green`, `canary`) agar tim QA bisa mengetes URL revisi baru sebelum menggeser bobot trafik `10% -> 50% -> 100%`.
- **KEDA Event-Driven Scaling**: Skalakan worker otomatis berdasarkan panjang antrean Azure Service Bus, Storage Queue, Kafka, atau metrik HTTP/CPU/Memory tanpa mengelola cluster AKS.
- **VNet Integration**: Inject Container Apps Environment ke dedicated subnet (`/23` minimal untuk Workload Profiles) dengan `internal: true` dan ekspos melalui **Azure Front Door** atau **Application Gateway + WAF**.

```bash
# Deploy revisi baru dengan label canary dan split traffic 10%
az containerapp update   --name api-order-prod --resource-group rg-prod-sea   --image acrmyorg.azurecr.io/order-api:2.4.0   --revision-suffix v240
az containerapp ingress traffic set   --name api-order-prod --resource-group rg-prod-sea   --revision-weight api-order-prod--v239=90 api-order-prod--v240=10
```

## 2. Managed Identity & Zero-Secret Integration
- **User-Assigned Managed Identity (UAMI)** lebih disarankan dibanding System-Assigned untuk produksi agar izin RBAC (`AcrPull`, `Key Vault Secrets User`, `Azure Service Bus Data Receiver`) sudah siap sebelum container pertama kali hidup dan bisa dipakai ulang lintas revisi.
- **Key Vault References**: Rujuk secret di ACA melalui `keyVaultUrl` + `identity` (UAMI) alih-alih menyalin nilai rahasia ke environment variable secara manual.
- **Azure SQL / PostgreSQL Flexible Server**: Gunakan autentikasi Entra ID (`DefaultAzureCredential` di SDK) agar aplikasi login memakai token OAuth jangka pendek tanpa password database statis.

## 3. Microsoft Entra ID (AuthN/AuthZ Enterprise)
- **App Registration & Token Validation**: Validasi JWT token v2.0 (`https://login.microsoftonline.com/<tenantId>/v2.0`) dengan memverifikasi `iss`, `aud` (Client ID/Application ID URI), `tid` (wajib untuk mencegah akses lintas tenant pada app single-tenant), dan `scp`/`roles`.
- **App Roles vs Security Groups**: Gunakan **App Roles** di manifest Entra ID untuk RBAC aplikasi agar klaim token tetap kecil; jika memakai Groups, hati-hati **group overage** (>200 grup di JWT mengakibatkan klaim `groups` hilang dan diganti `_claim_names` yang harus di-query ke Microsoft Graph).
- **Conditional Access & PIM**: Wajibkan MFA + perangkat compliant untuk akses portal/prod dan aktifkan **Privileged Identity Management (PIM)** untuk elevasi role `Contributor`/`Owner` berbasis waktu (Just-In-Time).

## 4. Failure Modes & Mitigasi
- **Image Pull Failure saat Deploy Pertama**: System-Assigned Identity belum memiliki role `AcrPull` sebelum revision dibuat -> selesaikan dengan User-Assigned Managed Identity.
- **Scale-to-Zero Cold Latency pada Worker**: Set `minReplicas: 1` untuk API interaktif dan sisakan `minReplicas: 0` hanya untuk job asinkron non-latensi-kritis.
- **Subnet Exhaustion**: Subnet ACA terlalu kecil (`/26`) sehingga scale-out gagal; rencanakan minimal `/23`.

## 5. Standar Output
- Sajikan template **Bicep** atau perintah `az containerapp`, daftar role RBAC minimum untuk UAMI, konfigurasi KEDA scaler, dan langkah validasi token Entra ID.
