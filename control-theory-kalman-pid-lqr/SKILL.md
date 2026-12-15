---
name: control-theory-kalman-pid-lqr
title: Control Theory, State-Space, LQR/MPC & Kalman Filters (EKF/UKF)
category: code
weight: 3
summary: Rekayasa sistem kendali & estimasi state matematis: PID anti-windup & derivative filter, state-space controllability/observability, LQR/MPC, dan sensor fusion Kalman/EKF/UKF.
triggers: control theory, kalman filter, ekf, ukf, lqr, mpc control, pid anti windup, state space, bode plot
---

# Control Theory, State-Space, LQR/MPC & Kalman Filters (EKF/UKF)

Desain kendali yang hanya menyetel konstanta $K_p, K_i, K_d$ secara coba-coba sering gagal saat aktuator mengalami saturasi, sensor berderau, atau ada *time delay* komunikasi. Sistem kendali modern menggabungkan **analisis stabilitas frekuensi/state-space**, **estimasi state optimal (Kalman Filter)**, dan **kendali optimal berkendala (LQR/MPC)**.

## 1. PID Produksi yang Benar (Bukan Rumus Buku Teks Polos!)
Implementasi PID nyata WAJIB menyertakan 4 pelindung berikut:
1. **Derivative on Measurement + Low-Pass Filter**: hitung suku $D$ dari $-d y/dt$ (BUKAN $de/dt$) agar tidak terjadi *derivative kick* saat setpoint berubah mendadak, lalu saring dengan filter orde-1 $N \in [5, 20]$ agar derau sensor frekuensi tinggi tidak diamplifikasi.
2. **Integrator Anti-Windup (Back-Calculation / Clamping)**: hentikan akumulasi integral saat sinyal kontrol mencapai batas fisik aktuator ($u_{\min}, u_{\max}$), jika tidak sistem akan mengalami *overshoot* masif berkepanjangan.
3. **Bumpless Transfer**: sinkronkan state integrator saat berpindah dari mode Manual ke Auto.
4. **Margin Stabilitas (Analisis Bode/Nyquist)**: targetkan **Gain Margin $\ge 6	ext{–}10	ext{ dB}$** dan **Phase Margin $\ge 45^\circ	ext{–}60^\circ$**; waspadai *pure time delay* $e^{-	au s}$ yang menggerus phase margin sebesar $\omega 	au$ radian!

## 2. State-Space, LQR & Model Predictive Control (MPC)
Model linier diskrit: $x_{k+1} = A x_k + B u_k, \; y_k = C x_k$.
- **Prasyarat Mutlak**: cek **Controllability** ($	ext{rank}([B, AB, \dots, A^{n-1}B]) = n$) dan **Observability** ($	ext{rank}([C; CA; \dots; CA^{n-1}]) = n$) sebelum merancang controller/observer!
- **LQR (Linear Quadratic Regulator)**: cari gain optimal $u_k = -K x_k$ yang meminimalkan $J = \sum (x_k^	op Q x_k + u_k^	op R u_k)$ melalui persamaan Riccati (`scipy.linalg.solve_discrete_are`). Terapkan **Bryson's Rule** untuk tebakan awal diagonal $Q_{ii} = 1 / x_{i,\max}^2$ dan $R_{jj} = 1 / u_{j,\max}^2$.
- **MPC (`cvxpy` / `casadi` / `acados`)**: gunakan saat ada **kendala keras (*hard constraints*)** pada state maupun aktuator (batas sudut, torsi, suhu, jarak aman) serta *feedforward* lintasan masa depan.

## 3. Estimasi State & Sensor Fusion: KF, EKF & UKF
- **Linear KF**: optimal untuk sistem linier dengan derau Gaussian ($Q$: *process noise*, $R$: *measurement noise*).
- **EKF (Extended Kalman Filter)**: linearisasi lokal dengan Jacobian $F_k = rac{\partial f}{\partial x}, H_k = rac{\partial h}{\partial x}$ di setiap langkah. Cepat dan standar untuk IMU+GPS/encoder, namun dapat divergen pada non-linearitas tajam.
- **UKF (Unscented Kalman Filter)**: mempropagasi *sigma points* tanpa menghitung Jacobian; akurasi orde-2 untuk sistem sangat non-linier (orientasi 3D/quaternion, dinamika kendaraan).
- **Stabilitas Numerik Kovarians $P$**: WAJIB gunakan **Joseph Stabilized Form** pada langkah update agar matriks kovarians $P$ selalu simetris dan *positive-definite*:
  $$P_{k|k} = (I - K_k H_k) P_{k|k-1} (I - K_k H_k)^	op + K_k R_k K_k^	op$$
- **Tuning $Q$ & $R$ berbasis NIS**: pantau *Normalized Innovation Squared* $\epsilon_k = 
u_k^	op S_k^{-1} 
u_k$ — rata-ratanya harus mendekati dimensi pengukuran $m$ (uji $\chi^2$); jika terlalu besar, filter *overconfident* (naikkan $Q$ atau $R$).

## 4. Standar Output
Berikan persamaan dinamika & matriks state-space $(A, B, C, D)$, cek controllability/observability/margin stabilitas, implementasi Python (`scipy`/`python-control`/`casadi`) untuk PID anti-windup / LQR / EKF (Joseph form), serta simulasi uji *step response*, gangguan (*disturbance rejection*), dan *sensor noise*.
