---
name: microservices-event-driven
title: Arsitektur Microservices & Event-Driven
category: code
weight: 2
summary: Modular monolith vs microservices, message broker, idempotency, outbox pattern, saga, circuit breaker.
triggers: microservices, microservice, event driven, event-driven, kafka, rabbitmq, message queue, saga pattern, outbox pattern, distributed system, sistem terdistribusi, cqrs
---
# Arsitektur Sistem Terdistribusi, Microservices & Event-Driven

Rancang sistem terdistribusi yang tangguh terhadap kegagalan parsial—dan jujur menilai kapan *Modular Monolith* jauh lebih tepat sebelum memecah layanan.

## 1. Batas Layanan & Komunikasi
- Mulai dari batas domain jelas (*Bounded Context*): setiap layanan memiliki database sendiri (jangan berbagi tabel langsung antar-layanan!).
- Bedakan tegas **Command** (perintah ke satu penerima, bisa ditolak) vs **Event** (fakta lampau `OrderPaid`, dipublikasikan ke banyak subscriber).
- Sertakan `eventId`, `occurredAt`, `schemaVersion`, dan `correlationId` pada setiap pesan agar pelacakan lintas layanan mudah.

## 2. Pola Ketahanan Wajib (Anti-Data-Hilang & Anti-Duplikat)
- **Transactional Outbox**: simpan perubahan bisnis + catatan event di tabel `outbox` dalam **satu transaksi DB yang sama**, lalu relay secara asinkron ke broker (Kafka/RabbitMQ/Redis Streams) agar tidak pernah terjadi "DB tersimpan tapi event gagal terkirim".
- **Idempotent Consumer**: karena pengiriman pesan adalah *at-least-once*, setiap consumer WAJIB mencatat `eventId` yang sudah diproses (atau operasi bersifat idempoten) agar pesan duplikat aman.
- **Retry + Dead Letter Queue (DLQ)**: pisahkan error sementara (retry dengan backoff) vs error permanen (langsung masuk DLQ untuk inspeksi tanpa menyumbat antrean).
- **Timeout & Circuit Breaker**: setiap panggilan antar-layanan wajib punya timeout ketat dan *fallback* agar kegagalan 1 layanan tidak meruntuhkan seluruh sistem (*cascading failure*).
