---
name: aws-iam-vpc-privatelink
title: AWS IAM Least Privilege, VPC Design & PrivateLink
category: ops
weight: 3
summary: Desain jaringan AWS VPC multi-AZ, isolasi subnet, IAM policy berbasis condition/SCP, VPC Endpoint, dan konektivitas privat AWS PrivateLink.
triggers: aws iam, aws vpc, privatelink, vpc endpoint, security group, nacl, iam policy, transit gateway, nat gateway
---

# AWS IAM Least Privilege, VPC Design & PrivateLink

Kesalahan konfigurasi IAM (`"Action": "*", "Resource": "*"`) dan jaringan VPC (database di public subnet atau NAT Gateway single-AZ) adalah akar dari mayoritas insiden keamanan dan outage cloud di AWS.

## 1. Arsitektur VPC Multi-AZ yang Tahan Banting
- **CIDR Planning**: Alokasikan `/16` per VPC (mis. `10.20.0.0/16` untuk prod, `10.30.0.0/16` untuk staging — jangan tumpang tindih agar siap VPC Peering / Transit Gateway).
- **Tiga Tier Subnet di Minimal 3 AZ**:
  1. `Public Subnet` (`/24`): Khusus ALB, NLB, dan NAT Gateway. **Jangan pernah** menaruh EC2 app atau RDS di sini.
  2. `Private App Subnet` (`/22`): Untuk ECS/EKS/EC2/Lambda. Default route `0.0.0.0/0` ke NAT Gateway di AZ masing-masing (menghindari biaya cross-AZ data transfer $0.01/GB dan menjaga isolasi zona).
  3. `Isolated Data Subnet` (`/24`): Untuk RDS, ElastiCache, OpenSearch. **Tidak ada route ke Internet/NAT** sama sekali.
- **Security Group vs NACL**: Security Group bersifat *stateful* (gunakan referensi antar-SG, mis. DB SG hanya menerima TCP 5432 dari App SG, bukan CIDR lebar). NACL bersifat *stateless* (butuh aturan ephemeral port `1024-65535` jika dimodifikasi; gunakan terutama untuk blokir IP abuser eksplisit).

## 2. IAM Least Privilege, OIDC & Permission Boundaries
- **Zero Static Access Keys**: Larang `IAM User` dengan Access Key permanen untuk CI/CD maupun workload. Gunakan **IAM Role** + **GitHub Actions OIDC** (`sts:AssumeRoleWithWebIdentity`) atau **IAM Roles Anywhere**.
- **Condition Keys Wajib**: Batasi akses sensitif memakai `aws:PrincipalOrgID`, `aws:SourceVpce`, `aws:RequestedRegion`, dan `aws:ResourceTag/Env`.
- **Service Control Policies (SCP)** di AWS Organizations: Blokir penghapusan CloudTrail, blokir region tak terpakai, dan wajibkan IMDSv2 (`ec2:MetadataHttpTokens: required`) di seluruh akun.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "DenyNonVPCEndpointS3Access",
      "Effect": "Deny",
      "Principal": "*",
      "Action": "s3:*",
      "Resource": ["arn:aws:s3:::prod-ledger-data", "arn:aws:s3:::prod-ledger-data/*"],
      "Condition": {
        "StringNotEquals": { "aws:SourceVpce": "vpce-0a1b2c3d4e5f67890" },
        "Bool": { "aws:ViaAWSService": "false" }
      }
    }
  ]
}
```

## 3. VPC Endpoints & AWS PrivateLink
- **Gateway Endpoints (Gratis)**: Wajib buat untuk `com.amazonaws.<region>.s3` dan `dynamodb` agar trafik data besar tidak melewati NAT Gateway.
- **Interface Endpoints (PrivateLink)**: Gunakan untuk `ecr.api`, `ecr.dkr`, `secretsmanager`, `kms`, `sts`, dan `logs`. Aktifkan `PrivateDnsEnabled: true` agar SDK otomatis mengarah ke IP privat ENI tanpa ubah kode.
- **Cross-Account / SaaS PrivateLink**: Expose layanan internal melalui NLB -> VPC Endpoint Service (`acceptanceRequired: true`, whitelist principal ARN) sehingga consumer VPC dapat mengakses layanan tanpa membuka internet dan bahkan saat CIDR kedua VPC bentrok.

```bash
# Audit izin efektif & simulasi IAM policy sebelum deploy
aws iam simulate-principal-policy   --policy-source-arn arn:aws:iam::123456789012:role/app-worker-role   --action-names s3:GetObject kms:Decrypt   --resource-arns arn:aws:s3:::prod-ledger-data/file.parquet

# Cek VPC Reachability Analyzer saat paket terblokir
aws ec2 create-network-insights-path --source eni-aaa --destination eni-bbb --protocol tcp --destination-port 5432
```

## 4. Failure Modes & Mitigasi
- **Asymmetric Routing / Blackhole**: Route table subnet mengarah ke NAT Gateway yang sudah dihapus (`State: blackhole`). Audit berkala dengan `aws ec2 describe-route-tables`.
- **IAM PassRole Escalation**: Jangan pernah beri `iam:PassRole` dengan `Resource: "*"` — selalu batasi ARN role spesifik dan kondisi `iam:PassedToService`.

## 5. Standar Output
- Berikan diagram CIDR/subnet per AZ, JSON IAM Policy dengan `Condition` ketat, daftar VPC Endpoint beserta dampak biaya NAT, dan perintah verifikasi `aws iam` / `Reachability Analyzer`.
