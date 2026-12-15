---
name: penetration-testing-owasp-asvs
title: Defensive Web Security Audit & OWASP ASVS Verification
category: security
weight: 4
summary: Audit keamanan aplikasi web defensif berbasis OWASP ASVS L2/L3: deteksi & remediasi BOLA/IDOR, SSRF, XSS, CSRF, SSTI, dan deserialization.
triggers: owasp asvs, security audit, ssrf, idor, bola, xss remediation, csrf protection, ssti, audit keamanan web
---

# Defensive Web Security Audit & OWASP ASVS Verification

Audit keamanan yang serius tidak berhenti pada output scanner otomatis—ia memverifikasi celah logika bisnis dan arsitektur yang paling sering dieksploitasi di aplikasi web & API modern.

## 1. Daftar Periksa Kerentanan Kritis (OWASP Top 10 / API Top 10)
- **Broken Object Level Authorization (BOLA/IDOR)**: Verifikasi bahwa setiap endpoint `/items/:id`, `/orders/:id`, `/files/:id` memeriksa kepemilikan di sisi server (`WHERE id = $1 AND owner_id = $2`). Menggunakan UUID tidak menggantikan pengecekan otorisasi!
- **SSRF (Server-Side Request Forgery)**: Setiap fitur yang mengambil URL dari user (webhook, link preview, PDF generator, avatar import) wajib: (1) hanya izinkan skema `http`/`https`, (2) resolve DNS lalu blokir seluruh rentang IP privat/loopback/link-local/cloud metadata (`127.0.0.0/8`, `10.0.0.0/8`, `169.254.169.254`, `::1`, `fc00::/7`), (3) validasi ulang setiap HTTP redirect!
- **Injection & XSS**: Gunakan parameterized queries 100% untuk SQL, hindari `dangerouslySetInnerHTML`/`v-html`/`innerHTML` (atau sanitasi ketat dengan DOMPurify), dan pasang **Content-Security-Policy (CSP)** berbasis nonce/strict-dynamic.
- **CSRF & Session Security**: Cookie sesi wajib `HttpOnly; Secure; SameSite=Lax` (atau `Strict`), rotasi session ID saat login/privilege escalation, dan verifikasi Origin/CSRF token untuk mutasi berbasis cookie.
- **File Upload Abuse**: Validasi magic bytes (bukan hanya ekstensi/MIME header), simpan dengan nama acak di luar webroot / di object storage terpisah (domain berbeda), dan sajikan dengan `Content-Disposition: attachment` + `X-Content-Type-Options: nosniff`.

## 2. Race Condition & Business Logic Abuse
- Uji operasi finansial/kuota (klaim kupon, transfer saldo, tarik dana, vote) dengan 20 request konkuren sekaligus; pastikan transaksi atomik dan constraint unik di DB mencegah *double-spend*.

## 3. Standar Output
- Format setiap temuan audit secara profesional: **Severity (CVSS/Impact)**, **Lokasi Kode/Endpoint**, **Akar Penyebab**, **Patch Kode Remediasi Konkret**, dan **Regression Test Otomatis** agar celah tidak pernah kembali.
