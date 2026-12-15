---
name: automotive-can-bus-diagnostics
title: Automotive CAN Bus, OBD-II, UDS Diagnostics & J1939 Engineering
category: general
weight: 3
summary: Rekayasa jaringan kendaraan & diagnostik CAN/CAN-FD: lapisan fisik & arbitrase bus, decoding DBC, protokol OBD-II/UDS (ISO 14229) & J1939, telemetri Python-CAN, dan keamanan otomotif.
triggers: can bus, obd2, uds iso 14229, dbc file, j1939, python-can, automotive diagnostics, can-fd
---

# Automotive CAN Bus, OBD-II, UDS Diagnostics & J1939 Engineering

Controller Area Network (CAN / CAN-FD) adalah sistem saraf kendaraan modern (mobil, truk, EV, alat berat) yang menghubungkan puluhan ECU secara deterministik. Membaca atau menyuntikkan pesan CAN tanpa memahami **lapisan fisik, arbitrase prioritas, urutan bit DBC, dan batas keamanan kendaraan** dapat memicu *Bus-Off Fault*, mematikan sistem rem/kemudi, atau menghasilkan pembacaan sensor yang keliru.

## 1. Fisika Bus, Arbitrase & Diagnostik Lapisan Fisik
- **Sinyal Diferensial (CAN_H & CAN_L)**: tahan interferensi EMI tinggi. Keadaan *Recessive* (bit `1`): $V_H pprox V_L pprox 2.5	ext{ V}$; *Dominant* (bit `0`): $V_H pprox 3.5	ext{ V}, V_L pprox 1.5	ext{ V}$ ($\Delta V pprox 2	ext{ V}$).
- **Terminasi Wajib**: tepat **dua resistor $120\,\Omega$** di kedua ujung kabel *backbone* → resistansi terukur antara `CAN_H` dan `CAN_L` saat daya mati harus **$pprox 60\,\Omega$**! (Jika $120\,\Omega$ = salah satu terminator hilang; jika $40\,\Omega$ = terlalu banyak terminator; jika $0\,\Omega$ = korsleting).
- **Arbitrase Non-Destruktif**: ID CAN lebih rendah (banyak bit `0` dominan di awal) selalu memenangkan bus tanpa kehilangan frame — jaga utilisasi beban bus (*bus load*) **$\le 50	ext{–}60\%$** untuk CAN klasik (500 kbps) agar pesan prioritas rendah tidak kelaparan (*starvation*), atau beralih ke **CAN-FD** (payload hingga 64 byte, bitrate data hingga 2–5 Mbps).

## 2. Decoding Sinyal DBC (Motorola vs Intel Endianness)
Setiap frame CAN klasik membawa 0–8 byte mentah yang diterjemahkan lewat file **DBC** (menggunakan `cantools` + `python-can`):
$$	ext{Physical Value} = (	ext{Raw Integer} 	imes 	ext{Scale}) + 	ext{Offset}$$
- **Perangkap Terbesar**: membedakan **Intel (Little-Endian, `@1`)** vs **Motorola (Big-Endian, `@0`)** serta *signed vs unsigned* dan *multiplexed signals*. Salah endianness membuat grafik RPM atau suhu baterai melompat acak tak masuk akal!
```python
import can, cantools

db = cantools.database.load_file("vehicle_ev.dbc")
bus = can.interface.Bus(channel="can0", interface="socketcan")
for msg in bus:
    if msg.arbitration_id in db._frame_id_to_message:
        decoded = db.decode_message(msg.arbitration_id, msg.data)
        # Contoh: {'BMS_PackVoltage': 382.4, 'BMS_SoC': 76.5, 'BMS_Current': -42.1}
```

## 3. Protokol Tingkat Tinggi: OBD-II, UDS (ISO 14229) & SAE J1939
- **OBD-II (ISO 15031)**: standar emisi wajib mobil penumpang (request ID `0x7DF` broadcast atau `0x7E0` ke ECU mesin; response `0x7E8`). Mode `0x01` (live PID), `0x03` (baca DTC), `0x04` (hapus DTC).
- **UDS (ISO 14229 di atas ISO-TP / ISO 15765-2 untuk pesan >8 byte)**: protokol diagnostik pabrik mendalam — `0x10` (DiagnosticSessionControl), `0x22` (ReadDataByIdentifier), `0x19` (ReadDTCInformation), `0x27` (SecurityAccess Seed-Key), `0x3E` (TesterPresent keep-alive).
- **SAE J1939 (Truk, Bus, Genset, Alat Berat)**: memakai **29-bit Extended ID** yang menyandikan *Priority*, **PGN (Parameter Group Number)**, dan *Source Address* (mis. PGN `61444` / `0xF004` = Electronic Engine Controller 1 / RPM).

## 4. Keselamatan & Keamanan (Safety-Critical Rule!)
- **ATURAN MUTLAK**: saat melakukan logging/reverse-engineering pada kendaraan nyata, selalu gunakan mode **Listen-Only / Silent Mode** (`ip link set can0 type can bitrate 500000 listen-only on`) terlebih dahulu agar adaptor tidak mengirim ACK palsu atau memicu error frame! **DILARANG KERAS** melakukan *fuzzing* atau injeksi frame pada kendaraan yang sedang melaju di jalan umum!
- Kendaraan modern memakai **Central Gateway (CGW)** + **SecOC (Secure Onboard Communication / CMAC)** untuk memblokir injeksi tak sah di port OBD-II.

## 5. Standar Output
Berikan langkah verifikasi fisik bus ($60\,\Omega$, bitrate, mode listen-only), skrip Python (`python-can` + `cantools` + `udsoncan`/`isotp`), contoh definisi sinyal DBC lengkap (bit start, length, endianness, scale, offset), serta cara logging BLF/ASC & analisis *bus load*.
