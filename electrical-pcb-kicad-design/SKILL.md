---
name: electrical-pcb-kicad-design
title: Hardware Electronics & KiCad PCB Design for Manufacturing
category: code
weight: 3
summary: Desain skematik dan layout PCB profesional di KiCad: decoupling kapasitor, ground plane utuh, lebar jalur arus IPC-2221, proteksi ESD, dan DRC/DFM pabrikasi.
triggers: kicad, desain pcb, pcb layout, schematic elektronik, jlcpcb, decoupling capacitor, ground plane pcb
---

# Hardware Electronics & KiCad PCB Design for Manufacturing

PCB yang lolos elektrikal di skematik masih bisa gagal total di lapangan karena noise ground loop, jalur daya terlalu tipis hingga terbakar, pin USB/power tanpa proteksi ESD, atau footprint yang tidak cocok dengan komponen fisik.

## 1. Disiplin Skematik & Proteksi Sirkuit
- **Decoupling Capacitors**: Pasang kapasitor keramik `100 nF` (0402/0603) **sedekat mungkin (< 2–3 mm)** ke setiap pasangan pin `VCC/GND` IC digital, ditambah bulk capacitor `10–47 µF` di sumber daya papan.
- **Proteksi Wajib Dunia Nyata**: Reverse-polarity protection (P-MOSFET ideal atau Schottky) di input daya, TVS diode untuk ESD pada port USB/eksternal, pull-up/pull-down eksplisit pada pin reset/boot/I2C, dan test points (`TP`) untuk tegangan utama (`5V`, `3V3`, `GND`, `TX/RX`, `SWD`).
- Verifikasi **ERC (Electrical Rules Check)** hingga zero error dan periksa pinout datasheet komponen 1-per-1 (jangan percaya 100% simbol/footprint komunitas tanpa cek ulang!).

## 2. Layout PCB & Signal Integrity (2-Layer / 4-Layer)
- **Solid Ground Plane (Kunci #1)**: Pada papan 2-layer, pertahankan layer bawah sebagai Ground Plane seutuh mungkin (minimalkan potongan jalur panjang yang membelah jalur balik arus). Untuk desain berkecepatan tinggi/Wi-Fi/USB/mixed-signal, gunakan **4-layer (`Signal / GND / PWR / Signal`)**—harganya kini sangat terjangkau dan drastis mengurangi EMI.
- **Trace Width & Via**: Hitung lebar jalur arus berdasarkan standar **IPC-2221** (mis. 1 oz copper: ~0.3mm untuk 1A, ~1.0–1.5mm untuk 3A kenaikan 10°C) dan gunakan multiple via saat memindahkan jalur daya antar layer.
- **Antena RF (ESP32/BLE/Wi-Fi)**: Wajib sediakan area *Keep-Out* bebas tembaga di semua layer di bawah/sekitar antena PCB sesuai datasheet modul!

## 3. DFM & Export Pabrikasi (JLCPCB / PCBWay)
- Sesuaikan aturan DRC (min trace/space, min drill, annular ring, solder mask bridge) dengan kapabilitas pabrikan, jalankan DRC sampai 0 error, lalu periksa hasil **Gerber + Drill + BOM + CPL (Pick-and-Place)** di Gerber Viewer sebelum memesan!
