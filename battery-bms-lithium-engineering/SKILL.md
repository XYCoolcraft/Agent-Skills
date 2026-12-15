---
name: battery-bms-lithium-engineering
title: Battery Pack Design & BMS Engineering (Li-ion / LiFePO4)
category: general
weight: 3
summary: Rekayasa paket baterai litium & Battery Management System: konfigurasi seri-paralel (nSmP), estimasi SoC (Coulomb Counting + EKF ECM) & SoH, cell balancing, thermal runaway safety, dan proteksi BMS.
triggers: bms engineering, battery management system, lifepo4, lithium ion pack, soc estimation, cell balancing, thermal runaway, battery pack design
---

# Battery Pack Design & BMS Engineering (Li-ion / LiFePO4)

Baterai litium (NMC/NCA/LFP) menyimpan energi kimia berdensitas tinggi dengan jendela operasi tegangan dan suhu yang sempit. Satu sel yang mengalami *overcharge*, *over-discharge*, pengisian di bawah $0^\circ	ext{C}$ (*lithium plating*), atau *hotspot* termal tanpa proteksi BMS berjenjang dapat memicu **thermal runaway** yang fatal.

## 1. Karakteristik Kimia & Konfigurasi Pack (`nSmP`)
- **NMC / NCA**: $3.6	ext{–}3.7	ext{ V}$ nominal ($2.8	ext{–}4.2	ext{ V}$), densitas energi tinggi ($220	ext{–}280	ext{ Wh/kg}$), kurva OCV-SoC cukup curam (mudah estimasi SoC dari tegangan), namun suhu *thermal runaway* lebih rendah ($\sim 180	ext{–}210^\circ	ext{C}$).
- **LFP ($	ext{LiFePO}_4$)**: $3.2	ext{ V}$ nominal ($2.5	ext{–}3.65	ext{ V}$), umur siklus panjang (3.000–6.000+ siklus), jauh lebih aman secara termal ($\sim 270^\circ	ext{C}$), **TETAPI kurva OCV-SoC sangat datar antara 20%–85% SoC** (selisih hanya ~30 mV!) sehingga estimasi SoC berbasis tegangan saja pasti meleset jauh!
- **Sizing `nSmP`**: $N_s = 	ext{round}(V_{	ext{pack}} / V_{	ext{nom}})$, $N_p = \lceil C_{	ext{pack}} / C_{	ext{cell}} ceil$. Selalu cek **C-rate** kontinu & puncak ($I_{\max} / C_{	ext{pack}}$) serta rugi daya internal $P_{	ext{loss}} = I^2 R_{	ext{int}}$ untuk perhitungan beban pendinginan.

## 2. Estimasi SoC, SoH & Equivalent Circuit Model (ECM)
- **Coulomb Counting Murni**: $	ext{SoC}(t) = 	ext{SoC}(0) - rac{1}{3600 Q_n} \int_0^t \eta I(	au)\,d	au$ mengalami **drift kumulatif** akibat offset sensor arus dan ketidakpastian $	ext{SoC}(0)$.
- **Standar Produksi — EKF + 2-RC Thevenin ECM**:
  $$V_t(k) = 	ext{OCV}(	ext{SoC}_k) - I_k R_0 - V_{RC1,k} - V_{RC2,k}$$
  Kalman Filter memadukan integrasi arus presisi tinggi dengan koreksi tegangan terminal (ber-kompensasi suhu & histeresis untuk LFP!). Pada LFP, jadwalkan kalibrasi ulang *top-balancing* ke 100% SoC secara berkala (saat mencapai *knee voltage* $3.45	ext{–}3.55	ext{ V}$).
- **State of Health (SoH)**: lacak dua indikator — penurunan kapasitas ($	ext{SoH}_Q = Q_{	ext{actual}} / Q_{	ext{BOL}}$) dan kenaikan resistansi dalam ($	ext{SoH}_R = R_{	ext{actual}} / R_{	ext{BOL}}$; EOL EV umumnya di 80% kapasitas atau 200% $R_0$).

## 3. Cell Balancing & Manajemen Termal
- **Passive Balancing (Bleed Resistors)**: membakar kelebihan energi sel tertinggi menjadi panas (arus kecil 50–200 mA); murah dan cukup untuk sel baru ber-matching ketat, aktifkan hanya di dekat puncak pengisian (*top balancing*, mis. $V_{	ext{cell}} > 3.40	ext{ V}$ untuk LFP agar tidak merusak keseimbangan di daerah kurva datar!).
- **Active Balancing (Induktif/Kapasitif/Flyback)**: memindahkan muatan dari sel tinggi ke sel rendah (1–5 A); berguna untuk paket besar *second-life* atau sel berkapasitas >100 Ah.
- **Thermal Design**: jaga perbedaan suhu antar sel dalam satu pack **$\Delta T_{\max} \le 5^\circ	ext{C}$** (perbedaan suhu memicu laju penuaan tak merata — hukum Arrhenius!). **LARANGAN MUTLAK**: blokir pengisian (*charge cutoff*) pada suhu sel **$< 0^\circ	ext{C}$** (untuk LFP/NMC standar) untuk mencegah *lithium plating* dan korsleting dendrit internal!

## 4. Arsitektur Proteksi BMS Berlapis (Safety First)
1. **Primary Hardware/AFE Protection** (TI BQ769x2 / ADI LTC681x): pemutusan cepat (<10 ms) untuk *Short-Circuit (SCD)*, *Over-Current (OCD)*, *Over-Voltage (OV)*, *Under-Voltage (UV)*, dan *Over-Temperature (OT)*.
2. **Pre-Charge Circuit**: WAJIB pada paket tegangan tinggi (>48 V) untuk membatasi *inrush current* ke kapasitor inverter agar kontaktor utama tidak terlas (*welded*).
3. **Secondary Pyrofuse / Fuse Fisik + Thermal Barrier**: proteksi independen jika MOSFET/kontaktor gagal membuka.

## 5. Standar Output
Berikan kalkulasi `nSmP` (energi, tegangan min/nom/max, arus C-rate, $I^2 R$ heat loss), arsitektur BMS & ambang batas proteksi (Warning vs Fault vs Cutoff), model EKF-ECM untuk SoC, serta checklist keselamatan mekanis/termal (UL 2580 / UN 38.3 / IEC 62619).
