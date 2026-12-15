---
name: drone-uav-px4-ardupilot
title: Drone / UAV Flight Controller Engineering (PX4, ArduPilot, MAVLink)
category: general
weight: 3
summary: Rekayasa sistem UAV otonom dengan PX4 & ArduPilot: arsitektur EKF2/EKF3 sensor fusion, tuning PID & notch filter getaran, protokol MAVLink/MAVSDK offboard control, SITL Gazebo, dan failsafe keselamatan.
triggers: px4, ardupilot, mavlink, mavsdk, drone flight controller, uav autonomy, sitl gazebo, ekf2 drone
---

# Drone / UAV Flight Controller Engineering (PX4, ArduPilot, MAVLink)

Kesalahan konfigurasi parameter EKF, orientasi kompas, getaran baling-baling, atau *failsafe* pada UAV multirotor/fixed-wing langsung berujung pada *flyaway* atau *crash* berbahaya dalam hitungan detik. Rekayasa UAV profesional selalu mengikuti alur **SITL Simulation → Bench Test (Baling-Baling Dilepas!) → Hover Tuning & Log Analysis → Autonomous Mission**.

## 1. Memilih Stack: PX4 vs ArduPilot
- **PX4**: berlisensi BSD (ramah produk komersial tertutup), arsitektur modular micro-ORB (`uORB`), integrasi paling mulus dengan **ROS 2 (uXRCE-DDS)** dan **MAVSDK** untuk riset otonomi & *companion computer* (Jetson/RPi).
- **ArduPilot (ArduCopter / ArduPlane / ArduRover)**: berlisensi GPLv3, sangat matang untuk berbagai rangka non-standar (VTOL, helikopter, *boat/rover*), memiliki **AutoTune** paling andal, *Lua scripting* onboard, dan dukungan ekosistem misi pertanian/pemetaan sangat luas.

## 2. Sensor Fusion (EKF2/EKF3), Getaran & Tuning Kendali
- **Isolasi Getaran (Fondasi #1)**: getaran tinggi di atas $30	ext{ m/s}^2$ (atau *accel clipping* > 0 di log!) meracuni estimasi ketinggian/posisi EKF dan memanaskan motor akibat amplifikasi suku $D$. Pasang peredam getaran tepat di *flight controller*, seimbangkan baling-baling, dan aktifkan **Dynamic Harmonic Notch Filter** (berbasis RPM ESC DShot bi-directional atau FFT onboard).
- **Kalibrasi & Interferensi Magnetometer**: arus tinggi kabel baterai menciptakan medan magnet yang memutar kompas (*toilet-bowling* saat loiter!). Jauhkan GPS+Kompas pada tiang (*mast*) dari kabel daya, lakukan *CompassMot*, atau gunakan **Dual-GPS Moving Baseline Yaw** pada drone industri berat/inspeksi menara baja.
- **Arsitektur Kendali Berjenjang (Cascaded Loops)**:
  `Position (P) → Velocity (PID) → Attitude/Angle (P) → Angular Rate (PID + Feedforward)`
  Selalu tune **dari loop terdalam (Rate PID)** terlebih dahulu sebelum menyentuh Attitude dan Position!

## 3. Otonomi Offboard dengan MAVSDK / ROS 2 & SITL
```python
import asyncio
from mavsdk import System
from mavsdk.offboard import OffboardError, VelocityNedYaw

async def run_offboard():
    drone = System()
    await drone.connect(system_address="udp://:14540")  # PX4 SITL dulu, BUKAN drone fisik!
    # WAJIB: cek global position & home position OK sebelum arming
    async for health in drone.telemetry.health():
        if health.is_global_position_ok and health.is_home_position_ok:
            break
    # Kirim setpoint awal sebelum masuk Offboard mode (syarat wajib PX4!)
    await drone.offboard.set_velocity_ned(VelocityNedYaw(0.0, 0.0, 0.0, 0.0))
    await drone.offboard.start()
```
- **Frame Koordinat (Perangkap Fatal!)**: PX4/MAVLink memakai **NED (North-East-Down)** ($Z$ positif = **KE BAWAH**!) dan **FRD** untuk bodi, sedangkan ROS 2 memakai **ENU (East-North-Up)** dan **FLU**. Kesalahan tanda sumbu $Z$ membuat drone langsung menabrak tanah saat diperintah naik!

## 4. Failsafe Wajib & Analisis Flight Log (`.ulg` / `.bin`)
- **Checklist Failsafe Pra-Terbang**: (1) *RC Loss* → RTL/Land, (2) *GCS/Offboard Heartbeat Loss* (>1–2 s) → Hold/RTL, (3) *Battery Low* (berbasis tegangan ber-filter + estimasi arus mAh) → Warning lalu RTL paksa, (4) *Geofence* silinder/poligon keras + batas ketinggian regulasi (CASR/DGCA Indonesia maks 120 m AGL di ruang udara tak terkendali).
- **Post-Flight Forensics**: analisis log di **Flight Review (PX4)** / **Mission Planner LogBrowser (ArduPilot)** — periksa *Vibration Metrics*, *EKF Innovation Ratios* (<0.5 sehat), *Actuator Outputs* (motor jenuh/tidak seimbang), dan *Desired vs Actual Rate/Attitude*.

## 5. Standar Output
Berikan arsitektur hardware/software (FC + Companion Computer + link MAVLink/uXRCE-DDS), skrip simulasi SITL & kontrol MAVSDK/ROS 2 (sadar NED vs ENU), matriks konfigurasi failsafe, serta panduan diagnostik log terbang.
