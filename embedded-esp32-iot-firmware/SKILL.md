---
name: embedded-esp32-iot-firmware
title: Embedded Systems, ESP32 & IoT Firmware
category: code
weight: 3
summary: Pengembangan firmware ESP32/Arduino/STM32 andal: FreeRTOS, MQTT/BLE, manajemen daya deep sleep, OTA update, dan watchdog.
triggers: esp32, arduino, stm32, firmware, iot, mqtt, freertos, mikrokontroler, sensor
---

# Embedded Systems, ESP32 & IoT Firmware

Perangkat IoT berjalan berbulan-bulan di lapangan tanpa tombol reset manusia. Firmware yang andal wajib tahan putus Wi-Fi, kebocoran memori heap, brownout daya, dan kegagalan update OTA.

## 1. Arsitektur Non-Blocking & Memori Aman
- **Larang `delay()` Panjang di Loop Utama**: Gunakan state machine non-blocking (`millis()` dengan pengurangan aman rollover: `if ((uint32_t)(now - last) >= interval)`) atau task terpisah di **FreeRTOS** dengan stack size terukur (`uxTaskGetStackHighWaterMark`).
- **Hindari Fragmentasi Heap**: Di MCU RAM terbatas, hindari penggunaan `String` dinamis berulang di dalam loop. Gunakan `char buf[N]` statis + `snprintf()` atau `StaticJsonDocument` / buffer terukur.
- **Interrupt (ISR) Singkat**: Tandai ISR dengan `IRAM_ATTR` (ESP32), gunakan variabel `volatile` atau `xQueueSendFromISR`, dan jangan pernah memanggil `Serial.print`, `malloc`, atau Wi-Fi di dalam ISR.

## 2. Konektivitas, Keamanan & Ketahanan Lapangan
- **Auto-Reconnect & Watchdog**: Aktifkan Hardware Watchdog Timer (TWDT) untuk memulihkan hang tak terduga. Terapkan backoff reconnect untuk Wi-Fi dan MQTT (TLS + autentikasi, bukan broker terbuka tanpa password).
- **Buffering Offline**: Simpan pembacaan sensor di ring buffer RAM atau LittleFS/NVS saat jaringan putus, lalu kirim dengan timestamp saat koneksi pulih.
- **OTA Update Aman**: Gunakan skema dual-partition (`ota_0`/`ota_1`) dengan verifikasi checksum/signature dan rollback otomatis jika firmware baru gagal boot atau gagal terhubung ke server.

## 3. Manajemen Daya & Hardware Hygiene
- Hitung **Power Budget** (arus aktif Wi-Fi TX ~200–300mA vs Deep Sleep ~10–150µA) untuk estimasi umur baterai nyata.
- Perhatikan level logika (3.3V vs 5V), resistor pull-up I2C (4.7kΩ), debounce tombol (hardware RC atau software 20–50ms), dan isolasi beban induktif (flyback diode/optocoupler pada relay/motor).

## 4. Standar Output
- Sertakan pinout yang jelas (hindari pin strapping boot ESP32 seperti GPIO 0/2/12/15 untuk sensor sembarangan), kode firmware bersih non-blocking, dan daftar cek keamanan hardware.
