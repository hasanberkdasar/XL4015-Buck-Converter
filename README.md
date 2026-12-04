# XL4015E1 USB-A Buck Converter — Rev 2.0 (Altium Designer)

[![CAD](https://img.shields.io/badge/CAD-Altium%20Designer%2026-A5915F?style=flat-square&logo=altiumdesigner)](hardware/v2-altium/)
[![Revision](https://img.shields.io/badge/Hardware-Rev%202.0-2EA44F?style=flat-square)](manufacturing/jlcpcb/)
[![PCB](https://img.shields.io/badge/PCB-2--Layer%20%7C%202%20oz%20Cu%20%7C%2075%C3%9735%20mm-007EC6?style=flat-square)](manufacturing/jlcpcb/XL4015_Buck_Rev2.0_Gerber_JLCPCB.zip)
[![Verification](https://img.shields.io/badge/ERC%20%2F%20DRC-0%20Errors%20%7C%200%20Warnings-brightgreen?style=flat-square)](manufacturing/jlcpcb/Design_Rule_Check_PCB1.html)
[![Simulation](https://img.shields.io/badge/Simulation-MATLAB%20%2F%20Simulink-0076A8?style=flat-square)](simulation/simulink/)
[![LTspice](https://img.shields.io/badge/LTspice-Worst--Case%20%26%20Monte%20Carlo-6E40C9?style=flat-square)](simulation/ltspice/)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue?style=flat-square)](LICENSE)

A compact, production-oriented **8–30 V DC to 5.00 V / 3 A continuous USB-A step-down (buck) converter** built around the **XL4015E1** (180 kHz asynchronous buck regulator), redesigned from the ground up in **Altium Designer 26** for **JLCPCB 2 oz copper SMT fabrication and assembly**.

Compared to the early KiCad prototype (Rev 1.0), Rev 2.0 introduces a **6-layer input/output/ESD protection architecture**, **solid 2 oz (70 µm) copper power pours**, an **uninterrupted bottom ground plane with 28× tented stitching vias**, **USB BC1.2 Dedicated Charging Port (DCP) signaling**, and **clean Kelvin feedback routing**.

<p align="center">
  <img src="docs/images/pcb_3d.jpg" alt="XL4015E1 Buck Converter Rev 2.0 — 3D PCB Render" width="90%" />
</p>

---

## Key Specifications

| Parameter | Specification |
| --- | --- |
| **Topology** | Asynchronous Step-Down (Buck) Converter — `XL4015E1`, `180 kHz` fixed PWM |
| **Input Voltage** | **8–30 V DC** continuous (Nominal `12 V` / `24 V`; IC absolute max `40 V`) |
| **Output Voltage** | **5.00 V DC (±1%)** via `3.3 kΩ` / `1.1 kΩ` 1% feedback divider |
| **Output Current** | **3 A continuous** target (governed by thermal dissipation & inductor rating) |
| **USB Charging Profile** | **USB-A BC1.2 DCP** (`D+` and `D−` shorted via `USB_DCP`), IEC 61000-4-2 ESD protected |
| **Board Dimensions** | **75.0 × 35.0 mm** (exact fabricated Gerber outline)* |
| **PCB Stackup** | 2-Layer FR-4, `1.6 mm` thickness, **2 oz (70 µm) copper**, green solder mask |
| **Mounting Holes** | 4× M3 NPTH (`Ø3.2 mm`) at corners `(3, 3)`, `(72, 3)`, `(72, 32)`, `(3, 32)` mm |
| **Test Points** | 2× Top-layer SMD test pads (`VOUT_5V` and `GND`) near the output stage |
| **Design Rule Verification** | **0 ERC Errors** · **0 DRC Warnings** · **0 Rule Violations** ([DRC Report](manufacturing/jlcpcb/Design_Rule_Check_PCB1.html)) |

> \*Note: The schematic design-notes frame lists an early target size of `75 mm × 36 mm`; the final routed PCB and exported Gerber outline (`PCB1.GKO` / `PCB1.GM`) measure **`75.0 × 35.0 mm`**.

---

## What's New in Rev 2.0 vs. Rev 1.0 (KiCad Prototype)

Rev 1.0 was an exploratory KiCad prototype intended strictly for learning. Rev 2.0 transforms it into a robust, manufacturable board:

| Subsystem | Rev 1.0 (KiCad Prototype) | Rev 2.0 (Altium Designer Redesign) |
| --- | --- | --- |
| **EDA & Manufacturability** | KiCad 10 prototype, manual assembly | **Altium Designer 26**, full 3D STEP/STL fit check, JLCPCB Gerber + BOM + CPL |
| **Overcurrent Protection** | None | **4 A 2410 fast SMD fuse** (`F1`) directly at `VIN_RAW` |
| **Reverse Polarity** | None (instant IC failure on reversed leads) | **Low-loss P-MOSFET** (`Q1` `AOD409`) + `12 V` $V_{GS}$ Zener clamp (`D1`) + `100 kΩ` pull-down (`R1`) |
| **Input Surge / Transient** | None | **30 V / 600 W unidirectional TVS** (`CR1` `SMBJ30A`), placed *after* `Q1` so reverse polarity never blows `F1` |
| **Freewheeling Diode** | `SS54` (`40 V`, minimal margin near 30 V) | **`B560C-13-F` / `SS56` (`60 V / 5 A`, SMC)** for `2×` breakdown margin on `SW` ringing |
| **Output Protection & ESD** | None (`D+`/`D−` left floating) | **`SMBJ5.0A` OVP TVS** (`D2`) + **`USBLC6-2SC6` ESD array** (`CR3`) + **BC1.2 DCP** + grounded shield |
| **Copper & Power Routing** | `1 mm` traces on `1 oz` copper | **Wide solid `2 oz` (70 µm) Top copper pours** (`VIN_FUSED`, `VIN_PROT`, `SW`, `VOUT_5V`) |
| **Ground & Stitching** | Fragmented ground, 2 vias | **Uninterrupted Bottom `GND` plane** + **28× `0.8/0.4 mm` tented GND stitching vias** |
| **Capacitor Bank** | `0805` 10 µF MLCC (heavy DC-bias derating) | **1206 X7R/X5R MLCCs** (`2× 10 µF/50 V` in, `2× 22 µF/25 V` out) + `100 nF` HF bypass + SMD low-ESR electrolytics |
| **Feedback Stability** | `26 mm` trace routed near noisy switching loop | **Short, isolated top-edge Kelvin sense** (`FB` & `VOUT_5V`) + optional `C10` (`33 nF`, DNP) feedforward pad |
| **Mechanical & Bring-Up** | No mounting holes or test points | **4× M3 corner mounting holes**, **2× SMD test pads** (`VOUT_5V`, `GND`) |

---

## Schematic & Circuit Architecture

<p align="center">
  <img src="docs/images/schematic.jpg" alt="XL4015E1 Buck Converter Rev 2.0 — Full Block Schematic" width="100%" />
</p>

The schematic ([Sheet1.SchDoc](hardware/v2-altium/Sheet1.SchDoc)) is organized into four modular functional blocks with explicit net-class directives (`PWR_HIGH` for high-current power nets and `ANALOG_FB` for the sensitive feedback node):

1. **Input & 6-Layer Protection (`J1`, `F1`, `Q1`, `D1`, `R1`, `CR1`)**
   - Power enters through a 2-pin `5.0 mm` pitch screw terminal (`J1`) and immediately passes through a **4 A fast-acting SMD fuse (`F1`)**.
   - **Zero-drop reverse polarity protection** uses a high-side P-channel MOSFET (`Q1` `AOD409`, `-60 V`, $R_{DS(\text{on})} < 40\,\text{m}\Omega$). Under normal forward polarity, `R1` (`100 kΩ`) pulls the gate low to turn `Q1` fully on while `D1` (`BZT52C12`, `12 V` Zener) safely clamps $|V_{GS}| \le 12\,\text{V}$ up to `30 V+` input. Under reverse polarity, $V_{GS} \ge 0$ keeps `Q1` off without stressing the fuse.
   - `CR1` (`SMBJ30A`, `30 V / 600 W` unidirectional TVS) is placed **downstream of `Q1`** on `VIN_PROT` so it clamps positive inductive/load-dump spikes without tripping `F1` if `J1` is wired backwards.

2. **Multi-Stage Input Filtering (`C2`, `C3`, `C6`, `C4`)**
   - Bulk energy storage (`C2`, `220 µF / 50 V` SMD electrolytic) paired with low-ESL **1206 ceramic decoupling** (`C3`, `C6`: `2× 10 µF / 50 V`) and a dedicated **`100 nF` (`C4`) high-frequency bypass capacitor** placed immediately adjacent to `U1` pin 5 (`VIN`) and pin 1 (`GND`).

3. **XL4015E1 Buck Converter Core (`U1`, `L1`, `CR2`, `C1`, `R2`, `R3`, `C10`)**
   - `U1` (`XL4015E1`, `TO-263-5`) switches at `180 kHz` into a shielded molded **`47 µH / 5.5 A` power inductor (`L1`)** (`1265` footprint) and a **`60 V / 5 A` SMC Schottky freewheeling diode (`CR2`)**.
   - `C1` (`1 µF / 50 V` X7R `0805`) provides the required compensation/bypass path between `VC` (pin 4) and `VIN_PROT`.
   - The output voltage is regulated via the precision `1%` feedback divider:
     $$V_{\text{OUT}} = 1.25\,\text{V} \times \left(1 + \frac{R2}{R3}\right) = 1.25\,\text{V} \times \left(1 + \frac{3.3\,\text{k}\Omega}{1.1\,\text{k}\Omega}\right) = 5.00\,\text{V}$$
   - An unpopulated **`0603` feedforward capacitor footprint (`C10`, `33 nF` DNP)** is provided in parallel with `R2` for optional transient phase-margin tuning during bench load-step testing.

4. **Output Filtering, OVP/ESD & USB-A BC1.2 DCP (`C7`, `C8`, `C9`, `C5`, `D2`, `CR3`, `R4`, `LED1`, `J2`)**
   - Low-ESR output bulk capacitance (`C7`, `470 µF / 16 V`) combined with **1206 MLCCs** (`C8`, `C9`: `2× 22 µF / 25 V`) and local **`100 nF` HF bypass (`C5`)** right at `J2`.
   - `D2` (`SMBJ5.0A`, `600 W` TVS) clamps over-voltage transients on `VOUT_5V`.
   - `CR3` (`USBLC6-2SC6`) protects both `VBUS` and `D+/D−` against IEC 61000-4-2 ESD strikes. `D+` and `D−` are tied together on net `USB_DCP` to advertise **USB Battery Charging 1.2 Dedicated Charging Port (DCP)** capability, while the USB-A shell tabs (`S1`, `S2`) tie directly to the bottom `GND` plane.
   - `LED1` (emerald green `0603`) + `R4` (`1 kΩ`) indicate active `5 V` output.

---

## PCB Layout & Power/EMI/Thermal Engineering

<p align="center">
  <img src="docs/images/pcb_2d.jpg" alt="XL4015E1 Buck Converter Rev 2.0 — 2D Top/Bottom Copper Layout" width="90%" />
</p>

Designed in [PCB1.PcbDoc](hardware/v2-altium/PCB1.PcbDoc) with strict switching-regulator layout rules:

- **High-Current 2 oz Copper Pours:** Instead of narrow traces, `VIN_RAW`, `VIN_FUSED`, `VIN_PROT`, `SW`, and `VOUT_5V` use broad, low-inductance Top-layer polygon pours on **2 oz (70 µm) copper** to minimize $I^2R$ conduction loss and assist passive heatsinking.
- **Controlled `SW` Copper Island:** Because the `XL4015E1` thermal tab (pin 6) is internally connected to the switching node (`SW`), its copper island is sized generously enough for thermal spreading (`U1` → `CR2` → `L1` pad 1) while staying strictly bounded away from `FB`, `J2`, and the board edges to limit radiated $dv/dt$ EMI.
- **Solid Bottom Ground Plane + 28× Stitching Vias:** The Bottom Layer is an uninterrupted solid `GND` return plane stitched to Top-layer ground pads and shields with **28× `0.8 mm / 0.4 mm` tented vias**—including dense via fences at `C3/C6`, `CR2`, `C2`, `C7`, and `C8/C9`.
- **Quiet Top-Edge Feedback Routing:** The `VOUT_5V` sense trace taps cleanly at the output capacitor bank (`C7/C8/L1` output side) and runs along the quiet top edge of the board (`0.25–0.30 mm` trace) straight to `R2`/`R3`/`C10` and `U1` pin 2 (`FB`), completely avoiding the high-$di/dt$ switching loop.
- **Zero-Error Verification:** Final Altium DRC passes with **0 warnings and 0 rule violations** across `0.25 mm` clearances, `0.10 mm` solder-mask slivers, drill hole bounds, and silkscreen checks ([Design_Rule_Check_PCB1.html](manufacturing/jlcpcb/Design_Rule_Check_PCB1.html)).

---

## Electrical & Control Simulation (MATLAB / Simulink)

<p align="center">
  <img src="docs/images/simulink_results.png" alt="XL4015E1 Buck Converter Rev 2.0 — Simulink Switching Simulation" width="100%" />
</p>

A 100% native **MATLAB/Simulink (`R2026b`, `ode23t`, zero extra toolboxes required)** `180 kHz` cycle-by-cycle switching model ([XL4015_Buck_Rev2.slx](simulation/simulink/XL4015_Buck_Rev2.slx)) was built and verified against the Rev 2.0 hardware parasitics:

- **Modeled Power Stage & Parasitics:** `V_IN = 24.0 V`, input protection path (`F1` + `Q1 AOD409`, `70 mΩ`), `XL4015E1` switch (`50 mΩ`), `CR2` Schottky (`B560C-13-F`, `V_f = 0.50 V`, `30 mΩ`), `L1` inductor (`47 µH`, `DCR = 55 mΩ`), and `C_out = 514 µF` (`470 µF + 2× 22 µF`, `ESR_eff = 18 mΩ`).
- **Control & Dynamic Test:** `2 ms` soft-start PID voltage loop (`R2 = 3.3 kΩ`, `R3 = 1.1 kΩ`, `k_fb = 0.25`) tested across a dynamic `0.5 A → 3.0 A` load step at `t = 10 ms`.

| Simulated Metric (`V_IN = 24 V`, `f_sw = 180 kHz`) | Verified Result |
| --- | --- |
| **Steady-State `V_OUT` @ `0.5 A` (`8–9.8 ms`)** | **`4.9856 V`** |
| **Steady-State `V_OUT` @ `3.0 A` (`18–19.8 ms`)** | **`4.9997 V`** |
| **Output Voltage Ripple (p-p @ `3.0 A`)** | **`9.62 mV`** |
| **Inductor Current Ripple (p-p @ `3.0 A`)** | **`0.519 A`** *(mean `3.003 A`)* |
| **Startup Overshoot (`2 ms` Soft-Start)** | **`-2.1 mV`** *(no overshoot)* |
| **Load-Step Undershoot (`0.5 A → 3.0 A`)** | **`157.0 mV`** |
| **Simulated Conduction Efficiency @ `3.0 A`** | **`87.78%`** *(`15.00 W / 17.09 W`)* |

> **Note:** The model captures conduction losses (`F1`, `Q1`, `XL4015E1`, `CR2`, `DCR`, `ESR`) and DCM/CCM switching dynamics, while omitting MOSFET switching/gate-drive and quiescent losses; real bench efficiency at `24 V → 5 V / 3 A` is expected around `83–85%`. To reproduce the model and plots locally, open [`simulation/simulink/XL4015_Buck_Rev2.slx`](simulation/simulink/XL4015_Buck_Rev2.slx) or run [`simulation/simulink/build_buck_xl4015_sim.m`](simulation/simulink/build_buck_xl4015_sim.m) in MATLAB.

---

## LTspice Worst-Case (-40..+85 °C) & Monte Carlo Analysis

<p align="center">
  <img src="docs/images/ltspice_worst_case.png" alt="XL4015E1 Buck Converter Rev 2.0 — LTspice Worst-Case & Monte Carlo" width="100%" />
</p>

Two batch SPICE decks in [`simulation/ltspice/`](simulation/ltspice/) validate extreme fault conditions and tolerance stack-ups in **LTspice 26.1.1**:

- **Reverse Polarity (`-24 V`) & `+42 V` Load-Dump Surge (`-40 °C`, `+25 °C`, `+85 °C`)** ([`xl4015_protection_wc.cir`](simulation/ltspice/xl4015_protection_wc.cir)):
  - During `-24 V` reverse input, `Q1` (`AOD409`) blocks `VIN_PROT = -0.33 nV` with only `66.8 pA` fuse current (`F1` never trips).
  - During a `+42 V` transient surge (`> XL4015E1` `40 V` absolute max), `CR1` (`SMBJ30A`) clamps `VIN_PROT` to **`34.54 – 34.61 V`** across `-40..+85 °C`, keeping the buck IC safely within ratings while `D1` clamps `Q1` $V_{GS}$ to `-11.9 V`.
- **100-Run Feedback Tolerance Monte Carlo** ([`xl4015_fb_montecarlo.cir`](simulation/ltspice/xl4015_fb_montecarlo.cir)):
  - Sweeping `R2 (3.3 kΩ ±1%)`, `R3 (1.1 kΩ ±1%)`, and `V_ref (1.25 V ±1.5%)` across 100 runs yields **`V_OUT = 4.8943 – 5.1012 V`** (mean `4.9944 V`, $1\sigma = 53.2\,\text{mV}$), passing the **USB `4.75–5.25 V`** tolerance window on **100 / 100** runs.

---

## Bill of Materials (BOM)

All **25 populated parts** (plus 1 DNP pad `C10`) use verified LCSC/JLCPCB part numbers. See [XL4015_Buck_Rev2.0_BOM_JLCPCB.csv](manufacturing/jlcpcb/XL4015_Buck_Rev2.0_BOM_JLCPCB.csv) for direct JLCPCB upload.

| Designator | Qty | Value / Part | MPN | Package | Function | LCSC Part # |
| --- | --- | --- | --- | --- | --- | --- |
| `U1` | 1 | `XL4015E1` | `XL4015E1` | `TO-263-5` | 180 kHz 5 A Buck Regulator IC | `C51661` |
| `Q1` | 1 | `-60 V` P-MOSFET | `AOD409` | `TO-252` (DPAK) | Reverse polarity protection | `C36220` |
| `F1` | 1 | `4 A` Fast SMD Fuse | `0451004.MRL` / `LTC2410-1400TSK` | `2410` | Input overcurrent fuse | `C54824498` |
| `CR1` | 1 | `30 V / 600 W` Unidir. TVS | `SMBJ30A` | `SMB` (DO-214AA) | Input surge suppression | `C143161` |
| `D1` | 1 | `12 V / 500 mW` Zener | `BZT52C12-7-F` | `SOD-123` | `Q1` $V_{GS}$ gate clamp | `C173429` |
| `CR2` | 1 | `60 V / 5 A` Schottky | `B560C-13-F` / `SS56SMC` | `SMC` (DO-214AB) | Buck freewheeling diode | `C511862` |
| `D2` | 1 | `5.0 V / 600 W` Unidir. TVS | `SMBJ5.0A-13-F` | `SMB` (DO-214AA) | Output OVP / surge clamp | `C78423` |
| `CR3` | 1 | USB 2.0 ESD Array | `USBLC6-2SC6` | `SOT-23-6L` | IEC 61000-4-2 VBUS/D+/D− ESD | `C7519` |
| `L1` | 1 | `47 µH / 5.5 A` Shielded | `SRP1265A-470M` / `CYA1265-47UH` | `1265` (`13.8×12.8 mm`) | Main buck power inductor | `C19268672` |
| `C1` | 1 | `1 µF / 50 V` X7R | `CL21B105KBFNNNE` | `0805` | `U1` VC pin bypass | `C28323` |
| `C2` | 1 | `220 µF / 50 V` Electrolytic | `EEE-FK1H221P` | SMD `Ø10×10.2 mm` | Input bulk storage | `C2992609` |
| `C3, C6` | 2 | `10 µF / 50 V` MLCC | `CL31A106KBHNNNE` | `1206` | Input HF decoupling | `C13585` |
| `C4, C5` | 2 | `100 nF / 50 V` X7R | `CC0603KRX7R9BB104` | `0603` | Local IC & USB VBUS bypass | `C14663` |
| `C7` | 1 | `470 µF / 16 V` Electrolytic | `EEE-FK1C471P` | SMD `Ø8×10.2 mm` | Output bulk filtering | `C79121` |
| `C8, C9` | 2 | `22 µF / 25 V` X5R | `CL31A226KAHNNNE` | `1206` | Low-ESR output ripple filter | `C12891` |
| `C10` | 1 | `33 nF` *(DNP)* | — | `0603` | Optional feedforward cap (Do Not Populate) | *DNP* |
| `R1` | 1 | `100 kΩ` 1% | `RC0603FR-07100KL` | `0603` | `Q1` gate pull-down | `C25803` |
| `R2` | 1 | `3.3 kΩ` 1% | `RC0603FR-073K3L` | `0603` | Feedback upper resistor | `C22978` |
| `R3` | 1 | `1.1 kΩ` 1% | `RC0603FR-071K1L` | `0603` | Feedback lower resistor | `C137780` |
| `R4` | 1 | `1 kΩ` 1% | `RC0603FR-071KL` | `0603` | `LED1` current limiter | `C21190` |
| `LED1` | 1 | Emerald Green LED | `19-217/GHC-YR1S2/3T` | `0603` | `5 V` output status indicator | `C72043` |
| `J1` | 1 | 2-Pin `5.0 mm` Terminal | `1935161` / `KF301-5.0-2P` | THT `5.0 mm` | DC power input *(THT)* | `C474881` |
| `J2` | 1 | USB-A Female Horizontal | `61400416021` / `902-131A1011D10100` | THT USB-A | `5 V` BC1.2 DCP output *(THT)* | `C2345` |

---

## Manufacturing & JLCPCB Ordering Guide

Ready-to-upload production files are located in [`manufacturing/jlcpcb/`](manufacturing/jlcpcb/):

- **Gerbers & Drill (`.GKO` outline included):** [`XL4015_Buck_Rev2.0_Gerber_JLCPCB.zip`](manufacturing/jlcpcb/XL4015_Buck_Rev2.0_Gerber_JLCPCB.zip)
- **JLCPCB BOM:** [`XL4015_Buck_Rev2.0_BOM_JLCPCB.csv`](manufacturing/jlcpcb/XL4015_Buck_Rev2.0_BOM_JLCPCB.csv) *(25 populated parts; `C10` DNP omitted)*
- **JLCPCB Pick & Place (CPL):** [`XL4015_Buck_Rev2.0_CPL_JLCPCB.csv`](manufacturing/jlcpcb/XL4015_Buck_Rev2.0_CPL_JLCPCB.csv) *(Top layer, mm units)*
- **DRC Verification Report:** [`Design_Rule_Check_PCB1.html`](manufacturing/jlcpcb/Design_Rule_Check_PCB1.html)

### Recommended JLCPCB Settings

1. **PCB Fabrication:**
   - **Layers:** `2`
   - **Dimensions:** `75.0 mm × 35.0 mm` *(auto-detected from `PCB1.GKO`)*
   - **PCB Thickness:** `1.6 mm`
   - **Outer Copper Weight:** **`2 oz`** *(recommended for 3 A thermal/current capacity)*
   - **Surface Finish:** `HASL (with lead)` or `ENIG`
2. **PCB Assembly (PCBA):**
   - **Assembly Side:** `Top Side`
   - **Note on Through-Hole Parts (`J1`, `J2`):** Both connectors are THT components. Either select JLCPCB hand-soldering/wave-soldering for `J1`/`J2`, or omit them from PCBA and solder locally.
   - **Important Final Check:** Always inspect every diode (`CR1`, `CR2`, `D1`, `D2`), `U1`, `Q1`, `CR3`, `C2`, `C7`, and `LED1` orientation inside **JLCPCB's 3D Component Placement Viewer** before confirming payment, because third-party library zero-rotations vary between component vendors.

---

## Pinout, Bring-Up & Safety Disclaimer

### Terminal & USB Pinout

- **Input (`J1`):** Pin 1 = `+VIN` (`8–30 V DC`), Pin 2 = `GND`
- **Output (`J2`, USB-A):** Pin 1 = `VBUS` (`+5.00 V`), Pin 2/3 = `D−` / `D+` (`USB_DCP` shorted), Pin 4 = `GND`, Shell `S1`/`S2` = `GND`

### Bench Bring-Up Checklist

1. **Continuity Check:** Prior to applying power, verify no short circuit between `VIN_PROT`/`GND` and `VOUT_5V`/`GND` using a multimeter.
2. **Current-Limited Power-Up:** Set a bench supply to `12.0 V` with a `200 mA` current limit. Verify `LED1` lights cleanly and the `VOUT_5V` / `GND` test pads measure `5.00 V ±1%`.
3. **Reverse Polarity Test (Low Current):** Briefly test reversed polarity with a `100 mA` current limit to verify `Q1` blocks conduction cleanly without blowing `F1`.
4. **Load & Thermal Step Test:** Sweep an electronic load (`0.5 A → 1 A → 2 A → 3 A`) across `12 V` and `24 V` inputs while monitoring output ripple, regulation, and case temperatures of `U1`, `CR2`, and `L1`.

> [!WARNING]
> This is an **open-source hardware design** shared for educational, engineering, and prototyping purposes. Although ERC (`0 errors`) and Altium DRC (`0 warnings`, `0 rule violations`) have passed, the fabricated Rev 2.0 PCBA has not yet been certified for commercial, medical, automotive, or safety-critical unattended use. Independently inspect all Gerbers, CPL rotations, thermal limits, and electrical measurements before deploying in your application. All use is at your own risk.

---

## Repository Structure

- `docs/images/` — 3D render (`pcb_3d.jpg`), 2D copper layout (`pcb_2d.jpg`), schematic (`schematic.jpg`), Simulink results (`simulink_results.png`), and LTspice worst-case/Monte Carlo (`ltspice_worst_case.png`)
- `hardware/v2-altium/` — Portable Altium Designer 26 project (`Buck converter xl4015.PrjPcb`, `Sheet1.SchDoc`, `PCB1.PcbDoc`) and `libraries/` (`.SchLib`, `.PcbLib`, `.IntLib`, `.step`, `.stl`)
- `hardware/v1-kicad-legacy/` — Original KiCad 10 prototype archive (`Rev 1.0`) for comparison and reference
- `manufacturing/jlcpcb/` — Production Gerber ZIP (`.GKO` included), JLCPCB BOM CSV, JLCPCB CPL CSV, and Altium DRC HTML report
- `simulation/simulink/` — Native MATLAB/Simulink `180 kHz` switching model ([XL4015_Buck_Rev2.slx](simulation/simulink/XL4015_Buck_Rev2.slx)) and generator/plotting script ([build_buck_xl4015_sim.m](simulation/simulink/build_buck_xl4015_sim.m))
- `simulation/ltspice/` — LTspice worst-case (`-24 V` RPP, `+42 V` surge), 100-run Monte Carlo `.cir` decks, and MATLAB plotting script ([plot_ltspice_xl4015.m](simulation/ltspice/plot_ltspice_xl4015.m))
- `LICENSE` — MIT License

---

## License

Licensed under the [MIT License](LICENSE) — Copyright © 2026 **Hasan Berk Daşar**.
