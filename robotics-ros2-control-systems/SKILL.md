---
name: robotics-ros2-control-systems
title: Robotics Engineering, ROS 2, TF2 & Control Loops
category: code
weight: 3
summary: Pengembangan sistem robotika dengan ROS 2: arsitektur node/topic/action, QoS profile, TF2 coordinate frames, kontrol PID/MPC, Nav2/SLAM, dan keselamatan.
triggers: ros2, ros 2, robotics, pid control, nav2 slam, gazebo robot, tf2 transform, kinematics robot
---

# Robotics Engineering, ROS 2, TF2 & Control Loops

Robot fisik berinteraksi dengan dunia nyata yang penuh noise sensor, latensi aktuator, dan risiko keselamatan. Kode robotika wajib deterministik pada control loop-nya, konsisten pada sistem koordinat, dan punya mekanisme *fail-safe* keras.

## 1. Arsitektur ROS 2 & QoS Discipline
- **Pilih Primitif Komunikasi Tepat**:
  - **Topics (Pub/Sub)**: aliran data kontinu (sensor LiDAR/IMU/kamera, perintah kecepatan `/cmd_vel`).
  - **Services (Req/Resp)**: aksi cepat non-blocking (toggle mode, kalibrasi singkat).
  - **Actions (Goal + Feedback + Cancel)**: tugas berdurasi panjang yang bisa dibatalkan (navigasi ke titik X, gerak lengan robot).
- **Perhatikan QoS Mismatch**: Sensor berfrekuensi tinggi memakai `Best Effort + Volatile` (`SensorDataQoS`); peta/konfigurasi statis memakai `Reliable + Transient Local`. Publisher `Best Effort` tidak akan pernah terhubung ke Subscriber `Reliable`!
- **TF2 & Konvensi Koordinat (REP-103 / REP-105)**: Wajib konsisten memakai *Right-Handed System* (`+X` depan, `+Y` kiri, `+Z` atas, satuan SI meter & radian) dan hierarki frame standar: `map → odom → base_link → sensor_frames`.

## 2. Control Loop (PID / MPC) & Hardware Safety
- **PID Produksi**: Selalu sertakan **(1) Integral Anti-Windup (clamping)** agar aktuator tidak tersaturasi parah saat terhalang, **(2) Low-pass filter pada term Derivative** (noise sensor meledakkan `de/dt`), dan **(3) Fixed `dt`** (atau baca `dt` aktual dengan batas aman).
- **Watchdog & E-Stop**: Jika node pengontrol tidak menerima `/cmd_vel` selama > 200–500ms (*dead-man switch*), driver motor wajib otomatis mengirim kecepatan `0`!

## 3. Standar Output
- Sertakan kode node ROS 2 (C++/Python `rclpy`) dengan QoS jelas, timer deterministik, manajemen lifecycle/shutdown aman, serta konfigurasi launch file dan uji simulasi Gazebo sebelum ke hardware fisik.
