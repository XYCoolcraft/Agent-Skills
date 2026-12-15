---
name: plc-scada-industrial-automation
title: PLC, SCADA & Industrial Automation Engineering (IEC 61131-3 / OT)
category: general
weight: 3
summary: Otomasi industri produksi yang aman & andal: pemrograman IEC 61131-3 (Structured Text/Ladder), protokol Modbus/OPC-UA/MQTT Sparkplug B, arsitektur SCADA/HMI, dan keamanan OT/ISA-95.
triggers: plc programming, scada, modbus, opc ua, iec 61131, structured text, ladder logic, industrial automation, hmi
---

# PLC, SCADA & Industrial Automation Engineering (IEC 61131-3 / OT)

Di lantai pabrik, kilang, atau instalasi pengolahan air, bug perangkat lunak bukan sekadar crash browser—ia dapat merusak mesin miliaran rupiah atau mengancam keselamatan nyawa. Rekayasa PLC & SCADA menuntut **determinisme siklus scan, desain fail-safe perangkat keras, arsitektur protokol industri yang bersih, dan pemisahan keamanan OT/IT (Purdue Model / IEC 62443)**.

## 1. Pemrograman PLC Standar IEC 61131-3
- **Memilih Bahasa**: gunakan **Ladder Diagram (LD)** untuk logika *interlock* & relai diskrit yang mudah dibaca teknisi listrik lapangan; gunakan **Structured Text (ST)** untuk matematika, state machine kompleks, parsing protokol, dan pemrosesan array/PID; gunakan **FBD/SFC** untuk alur proses berurutan (*batch/PackML*).
- **Memahami Scan Cycle Deterministik**: `Read Physical Inputs → Execute Program Logic → Write Physical Outputs → Housekeeping/Comms` (target scan time $5	ext{–}50	ext{ ms}$). **LARANGAN MUTLAK**: jangan pernah menulis `WHILE` loop tak terbatas atau blocking I/O di dalam PLC — akan memicu **Watchdog Timer Fault** dan menghentikan seluruh mesin seketika!
- **Pola State Machine Aman (ST)**:
```pascal
CASE nState OF
    0: // IDLE / SAFE
        bMotorCmd := FALSE; bValveCmd := FALSE;
        IF bStartPB AND bSafetyOK AND NOT bFaultActive THEN nState := 10; END_IF;
    10: // PRE-PURGE / STARTUP
        tonPurge(IN := TRUE, PT := T#5s);
        IF NOT bSafetyOK THEN nState := 99;
        ELSIF tonPurge.Q THEN tonPurge(IN := FALSE); nState := 20; END_IF;
    99: // FAULT / SAFE SHUTDOWN
        bMotorCmd := FALSE; bValveCmd := FALSE;
        IF bResetPB AND bSafetyOK THEN nState := 0; END_IF;
END_CASE;
```

## 2. Keselamatan (Safety vs Standard PLC) — ATURAN MUTLAK
- **JANGAN PERNAH** mengandalkan PLC standar atau tombol layar HMI untuk fungsi *Emergency Stop (E-Stop)* atau pelindung mesin berisiko cedera! Sirkuit E-Stop wajib **hardwired fail-safe** (kontak **Normally Closed / NC** — kabel putus = mesin berhenti!) melalui **Safety Relay** atau **Safety PLC (SIL 2/3 / PL d/e)** sesuai ISO 13849 / IEC 61508.
- **Sensor Analog 4–20 mA**: selalu pakai **4–20 mA** (bukan 0–10 V) untuk jarak jauh karena kebal derau EMI dan mendukung deteksi *wire-break* (**$< 3.6	ext{ mA}$ = kabel putus/sensor rusak → picu alarm & mode aman!**).

## 3. Protokol Industri & Integrasi SCADA/IIoT
- **Modbus RTU (RS-485) / TCP**: sederhana & universal, tetapi **tanpa enkripsi, tanpa autentikasi, dan polling-based**. Perhatikan *word/byte endianness* untuk `FLOAT32` (ABCD vs CDAB), terminasi resistor $120\,\Omega$ di kedua ujung bus RS-485, dan batasi frekuensi polling agar tidak menjenuhkan CPU PLC.
- **OPC UA**: standar modern dengan pemodelan objek kaya, *publish-subscribe*, dan enkripsi/sertifikat X.509 bawaan.
- **MQTT Sparkplug B (Unified Namespace / UNS)**: standar emas menghubungkan edge/SCADA ke cloud/historian melalui *report-by-exception* (hemat bandwidth 80%), *birth/death certificates* (deteksi otomatis perangkat offline), dan struktur topik standar `spBv1.0/Group/MessageType/EdgeNode/Device`.

## 4. Desain HMI (ISA-101) & Keamanan OT (IEC 62443)
- **High-Performance HMI (ISA-101)**: gunakan latar abu-abu netral (hindari animasi 3D mencolok & warna pelangi!); warna cerah (merah/kuning) **eksklusif untuk kondisi abnormal/alarm** agar operator mendeteksi masalah dalam <2 detik.
- **Segmentasi Jaringan**: JANGAN pernah menghubungkan PLC langsung ke internet! Terapkan firewall/DMZ (Level 3.5 Purdue Model), *read-only* unidirectional gateway atau broker terisolasi untuk analitik IT.

## 5. Standar Output
Berikan daftar I/O & tag mapping (DI/DO/AI/AO + skala 4–20 mA & fault threshold), diagram state machine / interlock matrix, kode IEC 61131-3 (ST/LD), peta register Modbus atau arsitektur OPC-UA/Sparkplug B, serta checklist keselamatan E-Stop & jaringan OT.
