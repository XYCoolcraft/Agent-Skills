---
name: structural-civil-engineering-calc
title: Structural & Civil Engineering Calculations (SNI / Eurocode / ACI)
category: general
weight: 3
summary: Perhitungan mekanika struktur & teknik sipil terverifikasi: kombinasi beban LRFD (SNI 1727/1726), analisis balok/kolom beton bertulang (SNI 2847/ACI 318), baja (SNI 1729/AISC), dan daya dukung fondasi.
triggers: structural engineering, civil engineering, sni 2847, aci 318, beton bertulang, balok kolom, daya dukung fondasi, analisis struktur
---

# Structural & Civil Engineering Calculations (SNI / Eurocode / ACI)

Perhitungan teknik struktur menuntut **konsistensi satuan absolut**, kepatuhan kode standar yang berlaku (**SNI 2847:2019 / ACI 318** untuk beton, **SNI 1729:2020 / AISC 360** untuk baja, **SNI 1727:2020 / ASCE 7** untuk beban, **SNI 1726:2019** untuk gempa), serta pemisahan tegas antara **perhitungan estimasi/pra-desain** dan **desain final yang wajib ditandatangani Insinyur Profesional bersertifikat (SKA/IPU)**.

## 1. Alur Perhitungan LRFD (Load and Resistance Factor Design)
Syarat dasar kekuatan: $\phi R_n \ge R_u$ (kapasitas tereduksi $\ge$ beban terfaktor).
- **Kombinasi Beban Dasar (SNI 1727 / ASCE 7)**:
  1. $1.4 D$
  2. $1.2 D + 1.6 L + 0.5 (L_r 	ext{ atau } R)$
  3. $1.2 D + 1.0 E + 1.0 L$ (dengan faktor redundansi $ho$ & beban gempa vertikal $0.2 S_{DS} D$)
  4. $0.9 D + 1.0 E$ (kritis untuk cek guling/*overturning* dan tarik kolom!)
- **Serviceability (SLS — Beban Tanpa Faktor $D + L$)**: cek lendutan izin balok (umumnya $L/360$ untuk beban hidup, $L/240$ untuk total jangka panjang dengan faktor rangkak $\lambda_\Delta$) dan simpangan antar lantai (*story drift* gempa $\Delta \le \Delta_a$).

## 2. Desain Elemen Beton Bertulang (SNI 2847:2019 / ACI 318)
- **Balok Lentur Persegi (Tulangan Tunggal, Blok Tegangan Whitney)**:
  $$a = rac{A_s f_y}{0.85 f'_c b}, \quad M_n = A_s f_y \left(d - rac{a}{2}ight), \quad \phi M_n \ge M_u$$
  - Cek **Rasio Tulangan Minimum** $A_{s,\min} = \max\left(rac{0.25\sqrt{f'_c}}{f_y} b_w d,\; rac{1.4}{f_y} b_w dight)$ (satuan MPa, mm) untuk mencegah keruntuhan getas mendadak!
  - Cek **Regangan Tarik Baja $arepsilon_t$**: pastikan $arepsilon_t \ge 0.005$ (*tension-controlled*, $\phi = 0.90$) agar balok bersifat daktail (leleh baja sebelum beton hancur!).
- **Geser Balok**: $V_c = 0.17 \lambda \sqrt{f'_c} b_w d$ (MPa, mm), $V_s = rac{A_v f_{yt} d}{s}$, syarat $\phi(V_c + V_s) \ge V_u$ ($\phi = 0.75$) dan spasi sengkang maksimum $s_{\max} = \min(d/2, 600	ext{ mm})$ (atau lebih rapat di zona sendi plastis SRPMK).
- **Kolom (Aksial + Lentur)**: evaluasi dengan **Diagram Interaksi $P	ext{-}M$** + cek kelangsingan (*slenderness* $k L_u / r$ dan amplifikasi momen $P	ext{-}\Delta$) serta prinsip **Strong Column – Weak Beam** ($\sum M_{nc} \ge 1.2 \sum M_{nb}$) untuk zona gempa menengah/tinggi.

## 3. Desain Baja (SNI 1729 / AISC 360) & Geoteknik Fondasi
- **Baja Lentur & Tekan**: cek klasifikasi penampang (*Compact / Noncompact / Slender* untuk *local buckling*), **Lateral-Torsional Buckling (LTB)** berdasarkan panjang tak terkekang $L_b$ vs $L_p, L_r$, serta tekuk Euler/inelastik kolom ($F_{cr}$).
- **Fondasi Dangkal (Terzaghi / Meyerhof)**:
  $$q_u = c N_c s_c d_c + q N_q s_q d_q + 0.5 \gamma B N_\gamma s_\gamma d_\gamma, \quad q_{	ext{all}} = rac{q_u}{	ext{SF}} \; (	ext{SF} \ge 2.5	ext{–}3.0)$$
  WAJIB cek **geser pons (two-way punching shear)** di keliling $b_0$ berjarak $d/2$ dari muka kolom dan penurunan (*consolidation/elastic settlement*).

## 4. Disiplin Verifikasi & Failure Modes
1. **Kesalahan Satuan (kN vs N, MPa vs kPa, m vs mm)**: tuliskan satuan eksplisit di SETIAP baris kalkulasi; konversi standar ke **N dan mm** (1 MPa = 1 N/mm², 1 kN·m = $10^6$ N·mm).
2. **Mengabaikan Beban Sendiri (Self-Weight)**: selalu hitung berat sendiri elemen ($\gamma_{	ext{beton}} = 24	ext{ kN/m}^3$, $\gamma_{	ext{baja}} = 78.5	ext{ kN/m}^3$) ke dalam beban mati $D$.
3. **Catatan Keselamatan Wajib**: sertakan pernyataan bahwa perhitungan ini adalah analisis teknis/pra-desain dan implementasi konstruksi nyata wajib melalui verifikasi perencana struktur berlisensi & penyelidikan tanah aktual.

## 5. Standar Output
Berikan ringkasan data material & geometri, kombinasi beban & diagram gaya dalam ($M_u, V_u, P_u$), langkah kalkulasi transparan baris-per-baris dengan rumus & rujukan pasal SNI/ACI/AISC, rasio utilisasi (**DCR = Demand/Capacity $\le 1.0$**), dan skrip Python verifikasi numerik.
