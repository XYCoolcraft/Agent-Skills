---
name: cad-3d-printing-dfm-engineering
title: CAD Engineering & 3D Printing DFM (FDM / SLA)
category: design
weight: 3
summary: Desain mekanik siap cetak 3D (FDM/SLA) di Fusion 360/FreeCAD/OpenSCAD: toleransi clearance, orientasi kekuatan lapisan, overhang 45°, heat-set inserts, dan pilihan filamen.
triggers: 3d printing, cetak 3d, fdm sla, openscad, freecad, fusion 360, toleransi 3d print, heat-set insert
---

# CAD Engineering & 3D Printing DFM (FDM / SLA)

Model CAD yang terlihat sempurna di layar sering gagal saat dicetak 3D: komponen tidak bisa masuk karena nol clearance, patah sejajar garis layer saat dibebani, atau butuh support masif yang merusak permukaan.

## 1. Toleransi, Clearance & Kekuatan Anisotropik
- **Clearance Wajib (FDM 0.4mm nozzle)**: Jangan gambar poros 10.00mm untuk lubang 10.00mm—hasil cetak pasti menyusut & tidak masuk!
  - *Press-fit / ketat*: `0.10 – 0.15 mm` per sisi.
  - *Slide-fit / bergerak mulus*: `0.20 – 0.30 mm` per sisi.
  - *Engsel print-in-place*: `0.30 – 0.40 mm`.
- **Orientasi Kekuatan (Anisotropy)**: Cetakan FDM paling lemah pada tarikan tegak lurus garis layer (*Z-axis delamination*). Orientasikan bagian penahan beban/klip/braket agar gaya tarik sejajar dengan garis ekstrusi XY!
- **Perimeters > Infill**: Menambah *wall/perimeter count* (dari 2 menjadi 4–5 dinding) meningkatkan kekuatan mekanik jauh lebih efektif dan lebih cepat daripada menaikkan infill dari 20% ke 80%!

## 2. Geometri Ramah Cetak Tanpa Support Berlebih
- Batasi sudut overhang maksimal **45°**; gunakan **chamfer 45°** pada tepi bawah yang menempel bed (fillet di tepi bawah selalu melengkung jelek pada FDM!).
- Untuk lubang horizontal yang menembus dinding vertikal, gunakan bentuk **teardrop** di puncak lubang agar tidak melorot.
- Untuk sambungan baut yang sering dibuka-tutup, gunakan **Brass Heat-Set Inserts** (M3/M4) atau kantong **Captive Hex Nut**—jauh lebih awet daripada ulir plastik cetak langsung.

## 3. Pemilihan Material Tepat
- **PLA / PLA+**: Mudah dicetak, kaku, presisi tinggi; **hindari** di dalam mobil/luar ruangan panas (meleleh/melengkung di ~55–60°C).
- **PETG**: Tahan panas sedang (~75°C), tahan kimia/air, sedikit lentur; ideal untuk komponen fungsional harian.
- **ASA / ABS**: Tahan panas (~95–100°C) & UV (ASA terbaik untuk outdoor); butuh enclosure + ventilasi.
- **TPU (95A)**: Fleksibel untuk bumper, gasket, dan peredam getaran.

## 4. Standar Output
- Sertakan dimensi/toleransi eksak, skrip parametrik (OpenSCAD/CadQuery bila diminta), rekomendasi orientasi cetak, setting slicer (layer height, walls, infill, material), dan titik uji fit sebelum cetak penuh.
