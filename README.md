# HD VGA Controller Implementation & Verification Environment

A complete SystemVerilog implementation and verification environment for an HD-resolution (1280x720 @ 60 Hz) VGA Controller module, supporting dual clocking methodologies and frame buffer video signal generation.

## 📌 Single-Line Description

An HD VGA controller hardware implementation with a SystemVerilog verification testbench supporting dual clocking methods (74.25 MHz direct testbench reference clock or PLL IP core integration).

---

## 📌 Detailed Description

This project provides an HD VGA Controller IP capable of driving standard 720p display timing (1280x720 active resolution at a 60 Hz refresh rate). The architecture uses dual pixel and line counters (`h_counter`, `v_counter`) working in sync with timing configuration parameter constants encapsulated in `vga_timing_pkg`.

The controller dynamically fetches pixel color data from an integrated frame buffer (`frame_buffer.sv`) loaded with memory initialization data (`Test.mem`). The top-level module (`vga_top_fb.sv`) provides dual clocking support:
1. **Direct Testbench Driving:** Uses a 74.25 MHz clock generated directly within the testbench (`tb_vga_top_fb.sv`).
2. **On-Chip PLL Core:** Integrates an Altera/Intel `pll_74` IP core to synthesize the required 74.25 MHz pixel clock from a 50 MHz input system clock.

---

## 🏗️ Architecture & Dual-Clock Configuration

The active clock source is configured in `vga_top_fb.sv` by commenting/uncommenting the desired clock assignment block:

```systemverilog
// -------------------------------------------------------------
// CLOCK SELECTION METHOD
// -------------------------------------------------------------

// Method 1: Direct 74.25 MHz clock input from Testbench / External source
// (Uncomment this block and comment Method 2 when using direct TB clock)
/*
assign pix_clk = clk_74;
*/

// Method 2: On-chip PLL IP (pll_74.v / pll_74.qip) generating 74.25 MHz
// (Uncomment this block and comment Method 1 when using PLL core synthesis)
/*
pll_74 pll_inst (
    .inclk0 ( clk ),
    .c0     ( pix_clk )
);
*/
```

---

## 📁 Directory Structure

```text
.
├── rtl/
│   ├── vga_top_fb.sv        # Top-level VGA Wrapper (supports dual clocking modes)
│   ├── vga_sync_gen.sv      # HSYNC / VSYNC and video_on signal generator
│   ├── h_counter.sv         # Horizontal pixel counter
│   ├── v_counter.sv         # Vertical line counter
│   ├── vga_timing_pkg.sv    # VGA timing parameter package (1280x720 @ 60Hz)
│   ├── frame_buffer.sv      # Frame buffer memory module
│   ├── pll_74.v             # PLL IP block (50 MHz to 74.25 MHz clock output)
│   └── pll_74.qip           # Altera/Intel Quartus IP specification file
├── tb/
│   ├── tb_vga_top_fb.sv     # Top testbench module instantiating DUT & applying stimulus
│   └── Test.mem             # Memory initialization file for frame buffer
├── sim/                     # ModelSim/Questa project files (VGA.mpf)
└── README.md
```

---

## 🚀 Getting Started & Bash Commands

### Prerequisites
- Any IEEE 1800-compliant SystemVerilog simulator (e.g., ModelSim / QuestaSim, VCS, Xcelium).
- Altera/Intel Quartus Prime (optional, required only when compiling the `pll_74` IP core).

### Running Simulation via Bash

Navigate to the project directory and execute the following bash commands:

```bash
# 1. Create working library
vlib work

# 2. Compile SystemVerilog RTL files, Package, and Testbench
vlog -sv rtl/vga_timing_pkg.sv          rtl/h_counter.sv          rtl/v_counter.sv          rtl/vga_sync_gen.sv          rtl/frame_buffer.sv          rtl/vga_top_fb.sv          tb/tb_vga_top_fb.sv

# 3. (Optional) Compile PLL IP file if Method 2 is enabled
vlog -sv rtl/pll_74.v

# 4. Run simulation in Command-Line / Batch mode
vsim -c tb_vga_top_fb -do "run -all; exit"

# 5. Alternatively, launch simulation in GUI mode with wave visualization
vsim -gui tb_vga_top_fb -do "add wave -r /*; run -all"
```
