---
name: feature-flags-unleash-openfeature
title: Feature Flags & Progressive Delivery (OpenFeature, Unleash, LaunchDarkly)
category: ops
weight: 3
summary: Manajemen feature flags produksi: OpenFeature vendor-neutral SDK, Unleash/LaunchDarkly gradual rollout, consistent hashing, kill switches, dan mitigasi flag debt.
triggers: feature flag, feature toggle, openfeature, unleash, launchdarkly, gradual rollout, kill switch, flag debt
---

# Feature Flags & Progressive Delivery (OpenFeature, Unleash, LaunchDarkly)

**Feature Flags** memisahkan *deployment* (mendorong kode ke produksi) dari *release* (membuka fitur ke pengguna)—memungkinkan *dark launch*, *ring rollout* (`internal -> beta 5% -> 25% -> 100%`), dan **kill switch** instan dalam < 1 detik tanpa redeploy saat fitur bermasalah.

## 1. Hindari Vendor Lock-In dengan OpenFeature (CNCF)
Bungkus evaluasi flag menggunakan **OpenFeature SDK** standar dengan *Provider* yang bisa ditukar (Unleash, LaunchDarkly, Flagd, atau JSON lokal untuk test):
```typescript
import { OpenFeature } from "@openfeature/server-sdk";

const client = OpenFeature.getClient("checkout-svc");
const useNewPricing = await client.getBooleanValue("checkout-v2-pricing", false, {
  targetingKey: user.tenantId, // Wajib deterministik untuk sticky bucketing!
  plan: user.planTier,
  region: "ID",
});
```
- **Evaluasi Lokal Berbasis Streaming/Polling (Zero Network Hop per Request!)**: SDK server (Unleash Edge / LaunchDarkly Relay Proxy / Flagd) menyinkronkan ruleset di memori melalui SSE/polling, sehingga evaluasi flag berjalan di RAM dalam **< 0.05ms** dan tetap berfungsi (memakai *safe default fallback*) meskipun control plane flag sedang down!

## 2. Kategori Flag & Siklus Hidup
Pisahkan flag berdasarkan umur dan tujuannya:
1. **Release Flags (Short-Lived, maks 14–30 hari)**: Membungkus fitur baru yang sedang di-rollout bertahap. **Wajib punya tanggal kadaluarsa dan tiket cleanup** begitu mencapai 100%!
2. **Experiment / A/B Flags (Medium-Lived)**: Menggunakan **Consistent Hashing** (`murmur3(flagKey + targetingKey) % 100`) agar pengguna yang sama selalu mendapat varian yang sama lintas sesi, dan mencatat *exposure event* ke analytics.
3. **Ops / Kill-Switch Flags (Long-Lived)**: Mematikan fitur mahal atau integrasi pihak ketiga (mis. `disable-ai-recommendations`) saat beban puncak atau gangguan downstream.

## 3. Aturan Emas Keamanan & Arsitektur Flag
- **Jangan Pernah Bocorkan Flag Rahasia ke Frontend**: Endpoint bootstrap klien hanya boleh mengirim hasil evaluasi boolean/varian untuk user tersebut—bukan seluruh daftar email VIP atau targeting rule internal!
- **Flag pada Perubahan Database**: Jangan jadikan feature flag sebagai pengganti migrasi skema *Expand-and-Contract*; flag hanya mengontrol jalur kode baca/tulis selama fase transisi.
- **Hindari Nested Flag Hell**: Jangan menumpuk `if (flagA) { if (flagB) { if (!flagC) ... } }` — kombinatorial 2^N mustahil diuji! Taruh percabangan flag setinggi mungkin di *composition root* / router / factory (Strategy Pattern), bukan tersebar di 20 file.

## 4. Mengendalikan Technical Debt (Stale Flags)
- Wajib definisikan `owner`, `created_at`, dan `review_after` pada setiap flag baru.
- Buat otomatisasi (Unleash stale flag alert / GitHub Action) yang menandai flag 100% aktif > 30 hari agar kode cabang lama segera dihapus.

## 5. Standar Output
- Sajikan integrasi OpenFeature/Unleash SDK lengkap dengan `EvaluationContext` dan fallback aman, strategi arsitektur Relay/Edge Proxy untuk high-RPS, serta SOP pembersihan stale flags.
