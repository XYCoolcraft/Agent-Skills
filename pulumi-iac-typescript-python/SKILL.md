---
name: pulumi-iac-typescript-python
title: Pulumi Infrastructure as Code (TypeScript & Python)
category: ops
weight: 3
summary: Manajemen infrastruktur cloud dengan Pulumi: ComponentResource, stack isolation, state backend S3/GCS, CrossGuard policy, dan unit/integration testing.
triggers: pulumi, pulumi up, componentresource, pulumi stack, iac typescript, iac python, crossguard, pulumi state
---

# Pulumi Infrastructure as Code (TypeScript & Python)

**Pulumi** memungkinkan tim mendefinisikan infrastruktur cloud dengan bahasa pemrograman penuh (TypeScript, Python, Go, C#)—memberikan type safety, loop/abstraksi bersih, unit test standar, dan kebijakan keamanan otomatis (**CrossGuard**).

## 1. Struktur Proyek, Stack & State Backend
- **Micro-Stacks (Bukan Monolith)**: Pisahkan proyek Pulumi berdasarkan *blast radius* dan siklus hidup: `01-network-vpc`, `02-data-rds-redis`, `03-compute-apps`. Hubungkan antar-stack dengan **`StackReference`** secara read-only agar deploy aplikasi tidak pernah tak sengaja menyentuh VPC atau database produksi.
- **Self-Managed State Backend & Encryption**: Selain Pulumi Cloud, Anda bisa memakai S3/GCS (`pulumi login s3://my-pulumi-state`) dengan KMS encryption (`--secrets-provider="awskms://alias/pulumi-prod"`) agar secret dalam state selalu terenkripsi.
- **Strict TypeScript / Python Typing**: Hindari `any`; bungkus pola infrastruktur berulang (mis. `SecureS3Bucket`, `FargateService`) menjadi **`pulumi.ComponentResource`** dengan interface argumen yang ketat dan default aman.

## 2. Menangani `Output<T>` & Dependency Graph
Kesalahan paling umum di Pulumi adalah mencoba memanipulasi `Output<string>` seperti string biasa (mis. `` `https://${bucket.bucketDomainName}` `` akan menghasilkan `Calling [toString] on an [Output<T>] is not supported`).
- Gunakan **`pulumi.interpolate`** atau **`pulumi.all([a, b]).apply(([va, vb]) => ...)`**.
- Jangan pernah memicu efek samping (membuat resource baru) di dalam `.apply()` karena preview tidak bisa memprediksi resource tersebut.

```typescript
import * as pulumi from "@pulumi/pulumi";
import * as aws from "@pulumi/aws";

export class PrivateBucket extends pulumi.ComponentResource {
  public readonly bucketArn: pulumi.Output<string>;
  constructor(name: string, args: { retentionDays: number }, opts?: pulumi.ComponentResourceOptions) {
    super("custom:storage:PrivateBucket", name, {}, opts);
    const bucket = new aws.s3.BucketV2(`${name}-bkt`, {}, { parent: this, protect: true });
    new aws.s3.BucketPublicAccessBlock(`${name}-pab`, {
      bucket: bucket.id,
      blockPublicAcls: true, blockPublicPolicy: true,
      ignorePublicAcls: true, restrictPublicBuckets: true,
    }, { parent: bucket });
    this.bucketArn = bucket.arn;
    this.registerOutputs({ bucketArn: this.bucketArn });
  }
}
```

## 3. Proteksi Produksi, Policy as Code & Testing
- **Resource Protection**: Pasang `{ protect: true }` pada database, S3 bucket berisi data pengguna, dan KMS key agar `pulumi destroy` atau refactor nama resource tidak menghapus data secara tidak sengaja. Gunakan `aliases: [{ name: "old-name" }]` saat me-rename resource tanpa recreate!
- **CrossGuard Policy Pack**: Tulis aturan validasi (mis. tolak Security Group `0.0.0.0/0` pada port 22/5432, wajibkan tag `CostCenter` dan `Env`) yang dijalankan pada setiap PR via `pulumi preview --policy-pack ./policies`.
- **Unit Testing (Mocks)**: Uji logika ComponentResource menggunakan `pulumi.runtime.setMocks(...)` bersama Jest/Pytest dalam hitungan detik tanpa menyentuh cloud.

```bash
# Alur CI/CD aman: preview pada PR, refresh drift & up pada merge
pulumi preview --stack prod --diff --show-replacement-steps
pulumi refresh --stack prod --expect-no-changes
pulumi up --stack prod --yes --skip-preview
```

## 4. Failure Modes & Mitigasi
- **Unexpected Replacement saat Rename**: Mengubah logical name resource di kode memicu `delete-and-replace`. Selalu periksa output `--diff` untuk simbol `+-` dan gunakan `aliases` jika hanya merapikan kode.
- **State Lock Stuck**: Bila CI mati mendadak saat `pulumi up`, verifikasi tidak ada proses berjalan lalu lepaskan lock dengan `pulumi cancel --stack <stack>`.

## 5. Standar Output
- Berikan kode `ComponentResource` bertipe ketat (TS/Python), opsi proteksi (`protect`, `aliases`), konfigurasi `Pulumi.<stack>.yaml`, dan perintah verifikasi `pulumi preview --diff`.
