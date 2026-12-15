---
name: java-spring-boot-enterprise
title: Enterprise Java 21+ & Spring Boot 3 Production Engineering
category: code
weight: 3
summary: Pengembangan layanan produksi Java 21 & Spring Boot 3: Virtual Threads, JPA/Hibernate N+1 & HikariCP tuning, transaksi aman, dan observability.
triggers: spring boot, java 21, virtual threads, hibernate jpa, hikaricp, spring security, spring data
---

# Enterprise Java 21+ & Spring Boot 3 Production Engineering

Aplikasi Spring Boot enterprise sering bermasalah bukan karena JVM lambat, melainkan karena koneksi database bocor (OSIV aktif + N+1 Hibernate), salah memahami proxy `@Transactional`, atau thread pool tersumbat I/O.

## 1. JPA/Hibernate & Database Hygiene (Anti-N+1)
- **Matikan `spring.jpa.open-in-view=false`**: Default `true` menahan koneksi DB selama seluruh render JSON/HTTP berlangsung dan menyembunyikan lazy-loading N+1!
- **Fetch Eksplisit**: Gunakan `@EntityGraph`, `JOIN FETCH`, atau **DTO Projections / Records** (`SELECT new com.app.OrderDto(...)`) untuk query baca daripada memuat seluruh entity graph lalu memanggil getter di dalam loop.
- **Jangan Gunakan `@Data` Lombok pada `@Entity`**: `equals`/`hashCode` dan `toString` otomatis Lombok memicu lazy loading tak terduga dan merusak kontrak `Set` ketika ID masih `null`.
- **HikariCP Sizing**: Pool terlalu besar (mis. 200 koneksi) justru memperlambat DB akibat context switching; mulai dari formula `(core_count * 2) + effective_spindle_count` (umumnya 10–30 per instance) dan ukur dengan Micrometer.

## 2. Transaksi, Virtual Threads & Arsitektur Bersih
- **Jebakan `@Transactional`**:
  - Self-invocation (`this.methodB()`) melewati Spring AOP proxy sehingga `@Transactional` diabaikan!
  - Default hanya rollback pada `RuntimeException` (unchecked), bukan checked `Exception`—pakai `rollbackFor = Exception.class` bila perlu.
  - Jangan pernah memanggil HTTP client/third-party API di dalam metode `@Transactional` (menahan koneksi DB dan row lock!).
- **Java 21 Virtual Threads**: Aktifkan `spring.threads.virtual.enabled=true` untuk workload I/O-bound tinggi, tetapi hindari `synchronized` panjang yang memicu *carrier thread pinning* (gunakan `ReentrantLock` pada Java 21, atau upgrade ke Java 24+).
- Gunakan **Constructor Injection** (`private final`), Java `record` untuk DTO, dan `ProblemDetail` (RFC 9457) di `@RestControllerAdvice` untuk error API konsisten.

## 3. Standar Output
- Sertakan kode Spring Boot 3 modern, `application.yml` produksi (termasuk Actuator health/readiness/liveness probes & Micrometer), dan uji integrasi dengan Testcontainers.
