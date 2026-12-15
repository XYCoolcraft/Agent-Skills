---
name: ddd-clean-architecture
title: DDD & Clean / Hexagonal Architecture
category: code
weight: 3
summary: Penerapan Domain-Driven Design, Bounded Context, Aggregate, Ports & Adapters, dan Clean Architecture tanpa over-engineering.
triggers: domain driven design, ddd, clean architecture, hexagonal architecture, ports and adapters, bounded context, aggregate root
---

# DDD & Clean / Hexagonal Architecture

Gunakan Domain-Driven Design dan Hexagonal/Clean Architecture untuk menjinakkan kompleksitas bisnis nyata—bukan untuk menambah 6 layer boilerplate pada CRUD sederhana.

## 1. Strategic Design (Jangan Langsung Coding)
- **Ubiquitous Language**: Nama class, method, event, dan tabel wajib memakai istilah domain bisnis (mis. `Order.confirmShipment()` bukan `Order.setStatus(2)`).
- **Bounded Context**: Pisahkan model yang maknanya berbeda antar domain (mis. `Product` di Catalog berbeda dengan `LineItem` di Billing dan `ParcelItem` di Fulfillment). Komunikasi lintas context menggunakan Domain Events atau Anti-Corruption Layer (ACL), bukan join tabel langsung.
- **Subdomain Classification**: Terapkan Tactical DDD penuh hanya pada **Core Domain**. Untuk Supporting/Generic Subdomain (auth, notifikasi, master CRUD), gunakan transaction script atau library matang.

## 2. Tactical Building Blocks
- **Entity vs Value Object**:
  - *Entity* punya identitas stabil (`OrderId`, `UserId`).
  - *Value Object* tidak punya ID, immutable, equality berbasis nilai, dan memvalidasi dirinya sendiri saat konstruksi (`Money`, `EmailAddress`, `DateRange`, `NIK`). Prioritaskan Value Object untuk menghilangkan Primitive Obsession.
- **Aggregate & Invariant**:
  - Aggregate adalah batas konsistensi transaksional. Satu transaksi DB idealnya hanya memodifikasi **satu** Aggregate.
  - Referensi antar Aggregate dilakukan lewat ID, bukan object graph langsung.
  - Semua mutasi masuk lewat Aggregate Root agar invariant bisnis tidak pernah dilanggar.
- **Domain Events**: Emit fakta masa lalu (`InvoicePaid`, `SeatReserved`) di dalam Aggregate, lalu dispatch secara aman memakai Transactional Outbox Pattern setelah commit DB.

## 3. Dependency Rule (Hexagonal / Ports & Adapters)
- **Direction of Dependency**: Framework, HTTP controller, ORM, dan SDK pihak ketiga berada di lapisan luar (*Adapters*) dan bergantung ke *Application/Domain Core* melalui *Ports* (interface).
- **Domain Core Purity**: Zero import framework web, ORM, atau SDK cloud di dalam folder `domain/`. Unit test domain harus berjalan dalam milidetik tanpa database atau HTTP server.
- **Anti-Overengineering Guardrail**: Jangan membuat interface untuk setiap service jika hanya ada satu implementasi dan bukan batas I/O. Jangan duplikasi DTO 4 kali jika satu mapper di boundary sudah cukup jelas.

## 4. Standar Output
- Tunjukkan struktur direktori per fitur/context (vertical slice + hexagonal) yang langsung dapat dipakai.
- Sertakan contoh kode konkret: Value Object tervalidasi, Aggregate Root yang menjaga invariant, Port repository, dan Adapter implementasi.
