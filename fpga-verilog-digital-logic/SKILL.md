---
name: fpga-verilog-digital-logic
title: FPGA, SystemVerilog/Verilog RTL Design & Timing Closure
category: code
weight: 3
summary: Desain perangkat keras digital sintetis di FPGA (Vivado/Quartus/Yosys): RTL SystemVerilog bebas latch, Clock Domain Crossing (CDC), FSM aman, Static Timing Analysis (STA), dan testbench verifikasi.
triggers: fpga, verilog, systemverilog, rtl design, clock domain crossing, timing closure, vivado, axi stream, digital logic
---

# FPGA, SystemVerilog/Verilog RTL Design & Timing Closure

Menulis Verilog/SystemVerilog seperti kode perangkat lunak sekuensial (C/Python) menghasilkan rangkaian tak tersintesis, *inferred latches*, *metastability* lintas domain jam, dan kegagalan *timing closure* di perangkat keras nyata. RTL (*Register Transfer Level*) mendeskripsikan **perangkat keras paralel sinkron** di mana setiap blok `always_ff` adalah bank flip-flop fisik dan `always_comb` adalah gerbang kombinasional.

## 1. Aturan Emas SystemVerilog RTL Sintesis
- **Pisahkan Blok Sekuensial & Kombinasional secara Tegas**:
  - Gunakan **`always_ff @(posedge clk)`** dengan **non-blocking assignment (`<=`)** untuk seluruh register.
  - Gunakan **`always_comb`** dengan **blocking assignment (`=`)** untuk logika kombinasional — selalu berikan nilai default di baris pertama `always_comb` untuk **100% mencegah inferred latches**!
- **Reset Sinkron vs Asinkron**: pada FPGA modern (Xilinx/AMD UltraScale/7-Series), utamakan **active-high synchronous reset** (dan hanya reset register kontrol/FSM, BUKAN seluruh jalur data/BRAM agar DSP48 & Block RAM dapat diinferensi optimal dan routing tidak macet!).
- **Antarmuka Standar**: gunakan handshake **`AXI4-Stream` (`tvalid`, `tready`, `tdata`, `tlast`)** antar modul DSP/pipeline agar kontrol *backpressure* bersih dan mudah diintegrasikan dengan DMA/SoC (Zynq).

## 2. Clock Domain Crossing (CDC) — Sumber Bug Paling Sulit Didebug!
Mentransfer sinyal langsung antar dua domain clock asinkron memicu **metastability** (kegagalan acak tiap jam/hari yang tidak pernah muncul di simulasi fungsional!):
- **Sinyal Kontrol 1-Bit (Level Lambat)**: wajib melewati **2-FF Synchronizer** (atau 3-FF pada >250 MHz) dengan atribut `(* ASYNC_REG = "TRUE" *)` agar placer menaruh kedua FF bersebelahan.
- **Pulse Pendek**: gunakan *Toggle Synchronizer* atau *Handshake Synchronizer* (2-FF biasa akan melewatkan pulsa cepat!).
- **Data Multi-Bit (Bus)**: **JANGAN PERNAH** memakai 2-FF synchronizer paralel per bit (skew jalur menyebabkan nilai rusak acak!). Gunakan **Asynchronous FIFO** berbasis **Gray-Code Pointers** (atau *MUX-recirculation* dengan sinyal valid tersinkronisasi).

## 3. Static Timing Analysis (STA) & Pipelining
Syarat bebas pelanggaran setup pada periode clock $T_{	ext{clk}}$:
$$T_{	ext{clk}} \ge t_{	ext{clk}	o q} + t_{	ext{comb,max}} + t_{	ext{setup}} - t_{	ext{skew}}$$
- Jika **WNS (Worst Negative Slack) < 0** (gagal timing):
  1. Pecah jalur kombinasional kritis (*critical path*) dengan menyisipkan tahap **pipeline register** (tambah latensi 1 siklus, naikkan $F_{\max}$ 2×).
  2. Gunakan *DSP48 slices* untuk operasi perkalian-akumulasi (`MAC`) dengan register input & output internal aktif (`MREG`, `PREG`).
  3. Kurangi *high-fanout nets* dengan duplikasi register; tuliskan berkas kendala **XDC/SDC** yang eksak (`create_clock`, `set_clock_groups -asynchronous`, `set_false_path` HANYA untuk jalur yang benar-benar diverifikasi!).

## 4. Verifikasi RTL (Simulasi Sebelum Sintesis!)
- Jangan pernah langsung membakar bitstream ke FPGA tanpa simulasi! Tulis *self-checking testbench* menggunakan **Verilator / Icarus Verilog / Cocotb (Python)** yang membandingkan output RTL siklus-demi-siklus melawan *golden reference model* Python, mencakup *backpressure acak* (`tready` toggling), reset di tengah transaksi, dan kasus tepi overflow.

## 5. Standar Output
Berikan diagram blok mikroarsitektur & FSM, kode SystemVerilog sintetis bersih (`always_ff`/`always_comb`, `AXI4-Stream`, CDC aman), berkas kendala XDC/SDC dasar, skrip testbench *self-checking* (`cocotb`/SV), dan panduan analisis utilisasi LUT/FF/BRAM/DSP serta WNS/WHS.
