---
name: technical-diagram-c4-erd
title: Technical Architecture Diagrams (C4, ERD, Sequence & ADR)
category: code
weight: 3
summary: Menyusun diagram arsitektur perangkat lunak presisi (C4 Model, Crow's Foot ERD, Sequence/State diagram) dan Architecture Decision Records (ADR).
triggers: c4 model, c4 diagram, erd, entity relationship, sequence diagram, adr, architecture decision record, state diagram
---

# Technical Architecture Diagrams (C4, ERD, Sequence & ADR)

Diagram arsitektur yang buruk mencampur kotak abstrak dengan detail implementasi sehingga tidak dipahami siapa pun. Gunakan notasi standar agar setiap level audiens langsung menangkap struktur sistem.

## 1. C4 Model (Zoom-In Bertingkat)
- **Level 1 — System Context**: Sistem kita sebagai 1 kotak di tengah, dikelilingi aktor (User/Admin) dan sistem eksternal (Payment Gateway, Email Provider, Identity Provider).
- **Level 2 — Container**: Unit yang dapat di-deploy secara terpisah (Web SPA, Mobile App, API Server, Worker, Postgres DB, Redis, Message Queue) lengkap dengan protokol (HTTPS/JSON, gRPC, AMQP, SQL).
- **Level 3 — Component**: Modul internal di dalam satu Container dan tanggung jawabnya.
- Setiap kotak wajib mencantumkan **Nama**, **Jenis/Teknologi**, dan **1 kalimat tanggung jawab**. Setiap panah wajib punya **kata kerja aktif + protokol** (jangan hanya panah kosong!).

## 2. ERD, Sequence & State Diagram
- **ERD (Crow's Foot)**: Tunjukkan PK, FK, kardinalitas eksak (`1:1`, `1:N`, `M:N` via junction table), tipe data kunci, dan unique constraint.
- **Sequence Diagram**: Tampilkan jalur sukses (*happy path*) sekaligus jalur kegagalan kritis (`alt` timeout / retry / rollback / idempotency hit).
- **State Machine Diagram**: Wajib untuk entitas bersiklus hidup ketat (Order, Payment, KYC, Ticket)—daftarkan seluruh state sah, event transisi, guard condition, dan terminal state agar tidak ada transisi ilegal.

## 3. Architecture Decision Record (ADR)
Untuk keputusan teknis berdampak besar, tulis ADR ringkas 1 halaman:
- **Context** (masalah & batasan saat ini)
- **Decision** (pilihan yang diambil secara tegas)
- **Alternatives Considered** (minimal 2 alternatif beserta alasan penolakan)
- **Consequences** (dampak positif, trade-off negatif, dan risiko mitigasi).

## 4. Standar Output
- Sajikan sintaks Mermaid valid (label dengan tanda kurung/titik dua wajib di-quote) yang langsung bisa dirender, disertai penjelasan singkat batas sistem dan ADR bila relevan.
