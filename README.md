# Design, Optimization, and Evaluation of a 1-Bit CMOS Full Adder (SKY130 PDK)

This project presents the transistor-level schematic design, physical layout, channel sizing ($W/L$) optimization, SPICE verification, and PVT variation analysis of a **1-bit Full Adder** implemented in the **SkyWater SKY130 130nm PDK** using an open-source EDA toolchain.

---

## 1. Repository Structure

```text
├── static_cmos/                  # Static Complementary CMOS Full Adder implementation
│   ├── schematic/                # Transistor-level schematics and symbols (.sch, .sym)
│   ├── layout/                   # Physical layouts and parasitic extraction netlists (.mag, .gds, _pex.spice)
│   ├── testbench/                # Functional, delay, power, and PVT testbenches
│   └── logicaleffort/            # Logical Effort calculations and transistor sizing scripts
│
├── transmission_gate/            # Transmission-Gate Full Adder (TGFA) implementation
│   ├── schematic/                # Transistor-level schematics (XOR, MUX21, Full Adder)
│   ├── layout/                   # Physical layouts and DRC/LVS/PEX verification files
│   ├── testbench/                # Simulation testbenches and PVT corner sweeps
│   └── logicaleffort/            # W/L sizing optimization based on Logical Effort
│
└── README.md                     # Project overview and evaluation report
```

---

## 2. EDA Toolchain

* **PDK:** SkyWater SKY130 (`sky130A` / `open_pdks`)
* **Schematic Capture:** Xschem
* **SPICE Simulation:** ngspice
* **Waveform Viewer:** Gaw / Python Matplotlib
* **Physical Layout & DRC:** Magic VLSI / KLayout
* **LVS (Layout vs. Schematic):** Netgen
* **PEX (Parasitic Extraction):** Magic PEX (`ext2spice`)

---

## 3. Circuit Architectures & Transistor Sizing ($W/L$) Rationale

### 3.1. Architecture 1: Static Complementary CMOS Full Adder
* **Topology:** Fully complementary pull-up (PMOS) and pull-down (NMOS) networks implemented using **9 `NAND2` gates (36 transistors)** by sharing intermediate nodes $N_1 = (AB)'$ and $N_5 = ((A \oplus B)C_{in})'$. Layout uses **5 Euler diffusion strips** to minimize diffusion breaks and parasitic capacitance.
* **Transistor Sizing ($W/L$):**
  * Minimum channel length: $L = 0.15\,\mu\text{m}$ (`sky130_fd_pr__nfet_01v8`, `sky130_fd_pr__pfet_01v8`).
  * **Logical Effort** methodology is applied along the critical path ($B \rightarrow Sum$, $FO4$ load, branching effort $B = 18$, path effort $F \approx 124.93$, stage effort $\hat{f} \approx 2.236$, estimated delay $D \approx 325.2\,\text{ps}$), rounding widths to the $0.005\,\mu\text{m}$ grid.

### 3.2. Architecture 2: Transmission-Gate Full Adder (TGFA)
* **Topology:** Utilizes complementary CMOS transmission gates (parallel NMOS and PMOS pairs) combined with inverters (**20 transistors** total) to generate $P = A \oplus B$ and $P'$, driving 2:1 multiplexers for `Sum` and `Cout`. Layout is compacted into **2 continuous Euler diffusion strips**.
* **Transistor Sizing ($W/L$):**
  * Minimum channel length $L = 0.15\,\mu\text{m}$ is used across all devices.
  * Modeled as a 2-stage composite path along $B \rightarrow Sum$ ($FO4$ load, $B = 2$, $F \approx 11.456$, $\hat{f} \approx 3.385$, estimated delay $D \approx 168.8\,\text{ps}$) using **Logical Effort**.

| Cell / Circuit Stage | Static CMOS ($W_n / W_p$) | Transmission-Gate ($W_n / W_p$) | Notes |
| :--- | :---: | :---: | :--- |
| **Input / Reference Gates** | $0.840\,\mu\text{m}$ / $1.295\,\mu\text{m}$ (Gate 1) | $0.610\,\mu\text{m}$ / $1.885\,\mu\text{m}$ (Inv $A', B'$) | $L = 0.15\,\mu\text{m}$ |
| **Intermediate / XOR Stage** | $0.570 - 1.190\,\mu\text{m}$ / $0.880 - 1.830\,\mu\text{m}$ (Gates 2–5) | $0.610\,\mu\text{m}$ / $1.885\,\mu\text{m}$ (TG Stage 1) | Inv $P'$: $0.840\,\mu\text{m}$ / $2.590\,\mu\text{m}$ |
| **`Sum` Output Stage** | $1.645\,\mu\text{m}$ / $2.540\,\mu\text{m}$ (Gate 8) | $0.420\,\mu\text{m}$ / $1.295\,\mu\text{m}$ (TG Stage 2) | Inv $C_{in}'$: $0.420\,\mu\text{m}$ / $1.295\,\mu\text{m}$ |
| **`Cout` Output Stage** | $0.810\,\mu\text{m}$ / $1.245\,\mu\text{m}$ (Gate 9) | $0.420\,\mu\text{m}$ / $1.295\,\mu\text{m}$ (TG Stage 2) | Optimized carry path |

---

## 4. PVT (Process - Voltage - Temperature) Variation Analysis

Post-layout parasitic-extracted (PEX) netlists are verified across **45 operating conditions** (5 process corners $\times$ 3 supply voltages $\times$ 3 temperatures) with a $10\,\text{fF}$ output load:
* **Process Corners:** `tt` (Typical-Typical), `ff` (Fast-Fast), `ss` (Slow-Slow), `sf` (Slow-Fast), `fs` (Fast-Slow).
* **Supply Voltage ($V_{DD}$):** Nominal $1.8\,\text{V}$ with $\pm 10\%$ variation ($1.62\,\text{V}$ to $1.98\,\text{V}$).
* **Temperature ($T$):** Swept across $-40^\circ\text{C}$, $27^\circ\text{C}$ (nominal), and $125^\circ\text{C}$.

| PVT Corner | $V_{DD}$ (V) | Temp ($^\circ\text{C}$) | Static CMOS Delay (ps) | TGFA Delay (ps) | Static CMOS Power ($\mu\text{W}$) | TGFA Power ($\mu\text{W}$) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Nominal (`tt`)** | `1.80` | `27` | `383.10` | `256.24` | `54.47` | `17.79` |
| **Fastest Delay (`ff`)** | `1.98` | `-40` | `239.20` | `156.02` | `63.59` | `20.36` |
| **Slow Corner (`ss`, High T)** | `1.62` | `125` | `688.48` | `466.26` | `46.28` | `15.51` |
| **Worst-Case Delay (`ss`, Temp Inv.)** | `1.62` | `-40` | `719.70` | `580.98` | `43.52` | `14.59` |
| **Skewed (`sf`)** | `1.80` | `27` | `431.36` | `313.53` | `55.31` | `18.31` |
| **Skewed (`fs`)** | `1.80` | `27` | `382.63` | `270.49` | `53.35` | `17.47` |
| **45-Corner Average** | — | — | **`422.10`** | **`296.48`** | **`55.73`** | **`18.44`** |

> **Key PVT Insights:** Across all 45 corners, TGFA reduces average delay by **29.76%**, average power by **66.91%**, and average PDP by **76.83%** ($5.33\,\text{fJ}$ vs. $23.02\,\text{fJ}$). However, TGFA shows higher relative delay spread ($3.72\times$ vs. $3.01\times$), and both architectures exhibit **temperature inversion** at `ss` / $1.62\,\text{V}$ where $-40^\circ\text{C}$ yields higher delay than $125^\circ\text{C}$.

---

## 5. Architecture Comparison Summary (Pre-Layout vs. Post-Layout)

Performance metrics evaluated at nominal operating conditions (`tt`, $V_{DD} = 1.8\,\text{V}$, $T = 27^\circ\text{C}$, $C_L = 10\,\text{fF}$):

| Evaluation Metric | Static Complementary CMOS | Transmission-Gate (TGFA) | Remarks / Improvement (PEX) |
| :--- | :---: | :---: | :--- |
| **Transistor Count** | `36` T (`18` PMOS / `18` NMOS) | `20` T (`10` PMOS / `10` NMOS) | TGFA uses **44.4% fewer** devices |
| **Layout Area** | `143.64` $\mu\text{m}^2$ | `78.48` $\mu\text{m}^2$ | TGFA reduces area by **45.4%** (`2` vs. `5` diff strips) |
| **Worst-Case Delay (`Sum`)** | `306.79` ps (SCH) / `383.10` ps (PEX) | `205.97` ps (SCH) / `256.24` ps (PEX) | TGFA is **33.11% faster** post-layout |
| **Worst-Case Delay (`Cout`)** | `222.93` ps (SCH) / `275.10` ps (PEX) | `176.90` ps (SCH) / `238.38` ps (PEX) | TGFA is **13.35% faster** post-layout |
| **Carry Delay ($C_{in} \rightarrow C_{out}$)** | `122.41` ps (SCH) / `145.25` ps (PEX) | `47.06` ps (SCH) / `68.59` ps (PEX) | TGFA is **52.78% faster** at 1-bit level |
| **Average Power ($P_{avg}$)** | `49.04` $\mu\text{W}$ (SCH) / `54.47` $\mu\text{W}$ (PEX) | `14.60` $\mu\text{W}$ (SCH) / `17.79` $\mu\text{W}$ (PEX) | TGFA saves **67.34%** power post-layout |
| **Energy Consumption** | `5.58` pJ (SCH) / `6.20` pJ (PEX) | `1.65` pJ (SCH) / `2.01` pJ (PEX) | TGFA saves **67.58%** energy post-layout |
| **Power-Delay Product (PDP)** | `15.04` fJ (SCH) / `20.87` fJ (PEX) | `3.01` fJ (SCH) / `4.56` fJ (PEX) | TGFA reduces PDP by **78.16%** post-layout |
| **PVT Robustness** | High (Full-swing restoration, strong drive) | Moderate (Sensitive to RC parasitics & low $V_{DD}$) | Static CMOS exhibits tighter delay spread |

---

## 6. Extension: 4-Bit Ripple Carry Adder (RCA)

Using the optimized 1-bit Full Adder macro cell, a **4-bit Ripple Carry Adder** is constructed by cascading four stages in series to evaluate multi-bit carry propagation across 32 input switching combinations (`tt`, $V_{DD} = 1.8\,\text{V}$, $T = 27^\circ\text{C}$, $C_L = 10\,\text{fF}$):

* **Critical Carry Path:** $C_{in} \rightarrow C_{out,0} \rightarrow C_{out,1} \rightarrow C_{out,2} \rightarrow C_{out,3}$

| 4-Bit RCA Metric ($C_{in} \rightarrow C_{out}$) | Design Stage | Static Complementary CMOS | Transmission-Gate (TGFA) | Observation |
| :--- | :---: | :---: | :---: | :--- |
| **Worst-Case Carry Delay (Max)** | Pre-layout (SCH) | `469.55` ps | `346.60` ps | TGFA is **26.18% faster** pre-layout |
| **Average Carry Delay (Avg)** | Pre-layout (SCH) | `455.38` ps | `344.48` ps | TGFA maintains pre-layout advantage |
| **Worst-Case Carry Delay (Max)** | Post-layout (PEX) | **`601.81` ps** | **`606.87` ps** | Static CMOS becomes **0.83% faster** |
| **Average Carry Delay (Avg)** | Post-layout (PEX) | **`587.74` ps** | **`594.13` ps** | Unbuffered RC accumulation degrades TGFA |

> **Architectural Takeaway:** While TGFA dominates at the 1-bit level, cascading 4 unbuffered transmission-gate stages causes quadratic RC delay growth ($+75.09\%$ from pre- to post-layout, reaching $2.21\times$ the linear $4 \times t_{pd,1\text{-bit}}$ scaling). Inserting level-restoring inverters/buffers every 2 TG stages is recommended for multi-bit adders.

---

## 7. How to Run Simulations

1. Ensure `open_pdks` (SKY130) is installed and the `PDK_ROOT` environment variable is properly configured.
2. Open the schematic in Xschem:
   ```bash
   cd static_cmos/schematic   # or transmission_gate/schematic
   xschem fulladder.sch
   ```
3. Generate the SPICE netlist and run `ngspice` from the `testbench/` directory:
   ```bash
   cd ../testbench
   ngspice fa_tb_delay.spice
   ```