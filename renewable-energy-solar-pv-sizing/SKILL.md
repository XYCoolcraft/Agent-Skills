---
name: renewable-energy-solar-pv-sizing
title: Renewable Energy Engineering & Solar PV System Sizing
category: general
weight: 3
summary: Perancangan sistem PLTS (On-Grid, Hybrid, Off-Grid) berstandar IEC/PUIL: perhitungan PSH & Performance Ratio, sizing array & string MPPT tegangan suhu ekstrem, kapasitas baterai, dan LCOE/ROI.
triggers: solar pv sizing, plts, photovoltaic, inverter mppt, off grid solar, performance ratio pv, solar battery sizing, pvsyst
---

# Renewable Energy Engineering & Solar PV System Sizing

Merancang sistem PLTS hanya dengan membagi tagihan listrik dengan "5 jam matahari" sering menghasilkan inverter rusak akibat *overvoltage* di pagi dingin, *clipping* parah, kabel jatuh tegangan >5%, atau baterai off-grid habis dalam 2 hari mendung. Perancangan rekayasa PLTS wajib memperhitungkan **radiasi aktual (GHI/POA), derating temperatur sel, jendela tegangan MPPT, dan standar proteksi IEC 62548 / PUIL**.

## 1. Perhitungan Energi & Sizing Array PV
- **Peak Sun Hours (PSH)**: untuk Indonesia rata-rata $4.2	ext{–}5.4	ext{ kWh/m}^2/	ext{hari}$ (cek data NASA POWER / Solargis / PVGIS lokal; jangan pukul rata 5,0!).
- **Performance Ratio (PR)**: faktor kehilangan nyata (suhu sel tropis, debu/*soiling*, kabel DC/AC, efisiensi inverter, *mismatch*, bayangan): umumnya **PR = 0,75–0,82** untuk On-Grid tropis, **0,60–0,70** untuk Off-Grid ber-baterai.
- **Kapasitas Array Minimum**:
  $$P_{	ext{PV (kWp)}} = rac{E_{	ext{beban harian (kWh)}}}{	ext{PSH} 	imes 	ext{PR}}$$
- **DC/AC Ratio (Inverter Loading Ratio)**: di iklim tropis, rasio $1.10	ext{–}1.25$ optimal (memanfaatkan kapasitas inverter di pagi/sore dengan *clipping* siang <1–2%).

## 2. Desain String & Verifikasi Jendela MPPT (Wajib Cek Suhu!)
Tegangan modul PV **NAIK saat suhu dingin** ($eta_{V_{oc}} pprox -0.25\% 	ext{ s.d. } -0.35\%/^\circ	ext{C}$) dan **TURUN saat suhu sel panas** ($T_{	ext{cell}} pprox T_{	ext{amb}} + rac{	ext{NOCT}-20}{800} G pprox 60	ext{–}68^\circ	ext{C}$ di atap Indonesia!):
- **Jumlah Modul Maksimum per String (Cek $V_{\max}$ Inverter saat suhu terdingin $T_{\min}$)**:
  $$V_{oc,\max} = V_{oc,	ext{STC}} \cdot \left[1 + eta_{V_{oc}} (T_{\min} - 25)ight], \quad N_{\max} = \left\lfloor rac{V_{	ext{inv,max}}}{V_{oc,\max}} ightfloor$$
- **Jumlah Modul Minimum per String (Cek $V_{	ext{MPPT,min}}$ saat suhu sel terpanas $T_{	ext{cell,max}}$)**:
  $$V_{mp,\min} = V_{mp,	ext{STC}} \cdot \left[1 + eta_{V_{mp}} (T_{	ext{cell,max}} - 25)ight], \quad N_{\min} = \left\lceil rac{V_{	ext{MPPT,min}}}{V_{mp,\min}} ightceil$$
- **Cek Arus**: pastikan $I_{sc,	ext{string}} 	imes N_{	ext{parallel}} \le I_{	ext{max,MPPT}}$ dan perhatikan arus *surge* beban induktif (pompa/AC) untuk inverter Off-Grid/Hybrid.

## 3. Sizing Baterai Off-Grid/Hybrid & Kabel/Proteksi
- **Kapasitas Baterai (kWh nominal)**:
  $$C_{	ext{batt (kWh)}} = rac{E_{	ext{harian}} 	imes D_{	ext{autonomy}}}{	ext{DoD} 	imes \eta_{	ext{batt}} 	imes \eta_{	ext{inv}}}$$
  (LiFePO4: $	ext{DoD} = 0.80	ext{–}0.90$, $\eta_{	ext{batt}} pprox 0.95$; Lead-Acid/VRLA: $	ext{DoD} = 0.50$, $\eta pprox 0.80$).
- **Voltage Drop Kabel**: target **$\Delta V_{	ext{DC}} \le 1.5	ext{–}2\%$** dan **$\Delta V_{	ext{AC}} \le 2	ext{–}3\%$** ($\Delta V = rac{2 \cdot L \cdot I \cdot ho}{A}$ untuk DC 2-kawat).
- **Proteksi Wajib (IEC 62548 / NEC 690)**: DC Isolator, Fuse String (jika $\ge 3$ string paralel per MPPT), **SPD DC & AC Tipe II** (kritis di daerah petir tinggi Indonesia!), grounding rangka modul terpisah/equipotential bonding, dan *anti-islanding* untuk On-Grid (perhatikan pula regulasi kuota/ekspor PLN setempat bila di Indonesia!).

## 4. Analisis Ekonomi (LCOE, Payback, IRR)
Hitung **LCOE** selama umur proyek 20–25 tahun (dengan degradasi modul $0.5\%/	ext{tahun}$, penggantian inverter di tahun ke-10–12, dan baterai LiFePO4 di tahun ke-10–15):
$$	ext{LCOE} = rac{	ext{CAPEX} + \sum_{t=1}^{N} rac{	ext{OPEX}_t}{(1+r)^t}}{\sum_{t=1}^{N} rac{E_t}{(1+r)^t}}$$

## 5. Standar Output
Berikan tabel profil beban & radiasi lokal, kalkulasi array + verifikasi string MPPT ($N_{\min}, N_{\max}$, arus), sizing baterai & kabel ($	ext{mm}^2$, $\Delta V\%$), daftar proteksi (BOQ), serta model finansial 20 tahun (LCOE, NPV, Simple/Discounted Payback).
