# ⚡ Parameterized Low-Power ALU Design using Verilog

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)
[![Language: Verilog-2001](https://img.shields.io/badge/Language-Verilog--2001-green.svg)](https://en.wikipedia.org/wiki/Verilog)
[![Category: VLSI / Digital Design](https://img.shields.io/badge/Category-VLSI%20%2F%20Digital%20Design-orange.svg)](#)

A comprehensive, industry-relevant VLSI design project implementing a **Parameterized Low-Power Arithmetic Logic Unit (ALU)** in Verilog-2001. This project demonstrates RTL-level low-power optimization techniques—specifically **Operand Isolation** and **Enable-Based Clock Gating (CE)**—to significantly reduce dynamic power consumption during idle states. It serves as an excellent portfolio proof-of-work for digital design engineers, VLSI design graduates, and FPGA hobbyists.

---

## 📖 1. Project Explanation

### Simple Explanation (For Beginners)
An **Arithmetic Logic Unit (ALU)** is the computational heart of any processor—it does the math (adding, subtracting) and logic (ANDing, ORing). In battery-powered devices (like smartphones and smartwatches), every computation drains battery life. A **Low-Power ALU** is designed to "freeze" or "sleep" when it is not needed. If it isn't executing an instruction, it blocks incoming signal transitions so that it doesn't waste energy toggling its internal switches, extending battery life.

### Technical Explanation (For Engineers)
A conventional ALU continuously updates its internal combinational networks (like adders and shifters) whenever its input signals toggle, even if the select lines (opcodes) are not choosing those functions. This results in **unnecessary switching activity**, which is the main source of **dynamic power consumption ($P_{dynamic} = \alpha C V_{dd}^2 f$)**. 
This project solves that by integrating:
1. **Operand Isolation:** Applying logic gates/multiplexers at the inputs of the combinational ALU core, controlled by an `enable` signal. When `enable` is low, inputs are masked to zero, preventing any combinational transitions inside.
2. **Synchronous Enable-Driven Registers:** Gating the clock/register transitions at the output. When `enable` is low, output registers hold their values, preventing dynamic toggling of downstream busses.

### 🔄 Design Workflow
```
Input Operands (A, B, opcode)
       │
       ▼
Low-Power Control Logic (enable)
       │
       ├─── [enable = 0] ──► Isolate Operands (Hold internal inputs at 0) ──► No Switching (Low Power)
       │
       └─── [enable = 1] ──► Pass Inputs to ALU Core ──► Perform Operations ──► Generate Result & Flags (C, Z, V, N)
                                                                                  │
                                                                                  ▼
                                                                        Registered Output Updates
```

---

## 💼 2. Industry Relevance

In modern processor design (CPUs, DSPs, IoT microcontrollers, and AI accelerators), the ALU is a frequent source of power dissipation due to wide data path widths (32-bit/64-bit) and high clock frequencies.
- **Embedded Systems & IoT:** Minimizing dynamic power extends sensor node lifetimes from months to years.
- **Mobile Processors:** Operand isolation and clock gating are standard practices in ARM cores to manage thermal envelopes.
- **AI Hardware (TPUs/Accelerators):** Systolic arrays use massive grids of Multiply-Accumulate (MAC) units. Gating inactive processing elements is crucial to keep heat generation in check.

---

## 🛠️ 3. Tech Stack Options

This project is structured to adapt to three different learning tiers:

| Option | Difficulty | Target Hardware / Software | Key Concepts Demonstrated | Hardware Needed? |
| :--- | :--- | :--- | :--- | :--- |
| **Option A (Easy)** | Beginner | ModelSim / EDA Playground | basic Verilog, 4-bit ALU, combinational flags | No |
| **Option B (Rec.)** | Intermediate | Xilinx Vivado, Verilog | 8-bit parameterized design, physical switch/LED mapping, simulation | Optional (Vivado has Virtual simulation) |
| **Option C (Adv.)** | Advanced | Vivado + Power Analyzer | 16-bit design, operand isolation, Vivado Power Report analysis | No (Analyzed via CAD flow) |

> [!TIP]
> **Recommended Option for Students:** Start with **Option B/C combined** (which is implemented in this repository). The design is fully parameterized (`parameter DATA_WIDTH = 8`), so you can simulate it as 8-bit, synthesize it as 16-bit, or scale it to 4-bit for hardware constraint testing on entry-level FPGAs.

---

## 🎛️ 4. Project Architecture

The ALU consists of input ports, a control/enable block for operand isolation, a combinational math-and-logic block, and a clock-synchronized output register stage.

### 📐 Text-Based Architecture Diagram
```
              +----------------------------------------------+
              |               Low-Power ALU                  |
              |                                              |
 A ---------->| +----------------+                           |
              | |  Operand       |                           |
 B ---------->| |  Isolation     |-----> isolated_A --------+|
              | |  (AND Gates /  |-----> isolated_B --------+|  +---------------+
opcode ------>| |  Muxes)        |-----> isolated_opcode --->|--| Combinational |
              | +----------------+                           |  | ALU Core      |
              |         ▲                                    |  +---------------+
enable ------>|---------+----------------------------+       |          |
              |                                      |       |          v
              |                                      v       |  +---------------+
clk --------->|-----------------------------------> [CLK-G] -|->| Output Regs   |--> ALU_Out
rst_n ------->|--------------------------------------------->|  | & Flags (C,Z, |--> CarryOut, Zero,
              |                                              |  |  V, N)        |    Overflow, Negative
              +----------------------------------------------+  +---------------+
```

### 🔢 Opcode & Operation Table

The ALU supports **11 operations** selected via a 4-bit opcode:

| Opcode | Operation | Category | Description | Flag Actions | Low-Power Behavior (Enable=0) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `0000` | **ADD** | Arithmetic | $ALU\_Out = A + B$ | CarryOut, Zero, Overflow, Negative | Isolated (A, B, opcode forced to 0) |
| `0001` | **SUB** | Arithmetic | $ALU\_Out = A - B$ | CarryOut, Zero, Overflow, Negative | Isolated (A, B, opcode forced to 0) |
| `0010` | **AND** | Logical | $ALU\_Out = A \ \& \ B$ | Zero, Negative | Isolated (A, B, opcode forced to 0) |
| `0011` | **OR** | Logical | $ALU\_Out = A \ \| \ B$ | Zero, Negative | Isolated (A, B, opcode forced to 0) |
| `0100` | **XOR** | Logical | $ALU\_Out = A \ \wedge \ B$ | Zero, Negative | Isolated (A, B, opcode forced to 0) |
| `0101` | **NOT** | Logical | $ALU\_Out = \sim A$ | Zero, Negative | Isolated (A, B, opcode forced to 0) |
| `0110` | **SLL** | Shift | $ALU\_Out = A \ll B[log_2(W)-1:0]$ | CarryOut (last shifted out), Zero, Negative | Isolated (A, B, opcode forced to 0) |
| `0111` | **SRL** | Shift | $ALU\_Out = A \gg B[log_2(W)-1:0]$ | CarryOut (last shifted out), Zero, Negative | Isolated (A, B, opcode forced to 0) |
| `1000` | **INC** | Arithmetic | $ALU\_Out = A + 1$ | CarryOut, Zero, Overflow, Negative | Isolated (A, B, opcode forced to 0) |
| `1001` | **DEC** | Arithmetic | $ALU\_Out = A - 1$ | CarryOut, Zero, Overflow, Negative | Isolated (A, B, opcode forced to 0) |
| `1010` | **CMP** | Compare | $Out = (A==B)?0:(A>B)?1:2$ | Zero, Negative, CarryOut (borrow) | Isolated (A, B, opcode forced to 0) |

---

## 📁 5. Folder Structure

```
Low-Power-ALU-Verilog/
├── rtl/               # Core synthesizable Verilog source code
│   └── alu.v          # Parameterized ALU with Operand Isolation
├── tb/                # Verification testbench suite
│   └── tb_alu.v       # Self-checking testbench module
├── constraints/       # FPGA Physical constraints (Switches & LEDs)
│   └── alu.xdc        # Xilinx Design Constraints file (Basys 3)
├── simulation/        # Waveform configurations and simulator project setups
├── waveforms/         # Exported screenshots of verified waveforms
├── reports/           # Generated Vivado synthesis and power reports
├── images/            # README schematic drawings and flowcharts
├── docs/              # Detailed engineering design report
│   └── report.md      # Comprehensive course report
├── README.md          # Project landing documentation (This file)
└── .gitignore         # Ignores build workspace junk files
```

---

## 🚀 6. How to Simulate

You can verify this design using three methods depending on your installed software toolchain:

### Option A: Cloud Simulation (EDA Playground - No Install Required)
1. Go to [EDA Playground](https://www.edaplayground.com/).
2. Copy the contents of `rtl/alu.v` into the design pane (`design.sv` or `design.v`).
3. Copy the contents of `tb/tb_alu.v` into the testbench pane (`testbench.sv` or `testbench.v`).
4. On the left pane:
   - Select **Tool & Simulator** -> **Icarus Verilog 0.10.0** (or Aldec Riviera PRO).
   - Tick the **Open EPWave after run** box.
5. Click **Run** (top left). The simulator console will display self-checking log outputs, and a waveform viewer will open automatically.

### Option B: Local Simulation (ModelSim / QuestaSim)
1. Launch ModelSim.
2. Select **File -> New -> Project**. Name it `LowPowerALU`.
3. Add `rtl/alu.v` and `tb/tb_alu.v` to the project.
4. Right-click on files and select **Compile -> Compile All**. Verify that compilation finishes with no errors.
5. Go to the **Library** tab, expand the `work` library, right-click `tb_alu`, and click **Simulate**.
6. In the wave pane, add signals to view: `add wave -r /*`.
7. Type `run -all` in the command prompt. Look for the `LOW-POWER ALU TESTBENCH COMPLETED` message in the transcript window.

### Option C: Xilinx Vivado Simulator (XSim)
1. Open Xilinx Vivado.
2. Click **Create Project**. Name it `Low_Power_ALU`. Select **RTL Project**.
3. Add `rtl/alu.v` as a design source, and `tb/tb_alu.v` as a simulation source.
4. Click **Run Simulation** -> **Run Behavioral Simulation** in the Flow Navigator.
5. The waveform window will load. You can group signals and view transitions on A, B, opcode, enable, and ALU_Out.

---

## 📈 7. Waveform Analysis

When examining your simulation waveforms, pay attention to these check-points to confirm correct functionality:

1. **Active Operations Verification:**
   - On the rising edge of `clk` when `enable` is `1`, `ALU_Out` must update to match the selected operation.
   - For example: If `opcode` = `0000` (ADD), `A` = `0F`, `B` = `1E`, the next clock cycle should show `ALU_Out` = `2D`.
2. **Flag Behavior Check:**
   - Under `opcode = 1010` (CMP) where $A = 15, B = 15$, `Zero` flag must pulse high on the clock edge.
   - Under `opcode = 1000` (INC) where $A = 127$ (in 8-bit signed integer format), `Overflow` must pulse high indicating signed overflow.
3. **Operand Isolation Verification (Crucial for Low-Power proof):**
   - Locate **Test Case 13** in the waveforms ($t \approx 180\text{ns}$ to $220\text{ns}$).
   - Observe that `enable` falls to `0`. 
   - Observe that inputs `A` and `B` switch values rapidly (e.g. from `00` to `FF` and back).
   - Observe that `ALU_Out` remains completely flat (stable at `FF`) and the internal combinational outputs do not toggle, validating that power is conserved.

---

## ⚡ 8. FPGA Synthesis & Power Analysis

### Vivado Project Configuration
To generate reports demonstrating your hardware utilization and power reduction:
1. Set the top module as `alu.v` (default).
2. Click **Run Synthesis** in the Vivado Flow Navigator.
3. Once completed, select **Open Synthesized Design**.
4. In the main menu, click **Report Power** (or type `report_power` in the Tcl Console) to generate the dynamic and static power estimations.
5. Notice how Vivado handles clock gating and logic isolation. In FPGAs, enabling inputs to registers maps to **Clock Enable (CE)** pins of LUT-based register groups, effectively gating register toggles.

### Checking Utilization Reports
To check how many resource elements are consumed on the FPGA chip:
1. Select **Report Utilization** in the Synthesized Design view.
2. An 8-bit ALU configuration uses approximately:
   - **LUTs (Look-Up Tables):** ~45 (depends on compiler optimization).
   - **FDRE (D-Flip Flops with Clock Enable):** ~12 (8 for ALU output, 4 for status flags).

---

## 📸 9. Screenshots Checklist for Lab Reports / GitHub

If you are using this project for your VLSI laboratory submission or GitHub showcase, capture the following screenshots:
- [ ] **Vivado Project Manager:** showing folders `alu.v`, `tb_alu.v`, and `alu.xdc` added correctly.
- [ ] **Simulation Waveform - Complete Run:** Zoom fit showing all test cases finishing with `$finish`.
- [ ] **Simulation Waveform - Operand Isolation (Zoomed):** showing inputs toggling while `enable = 0` and outputs remaining flat.
- [ ] **Synthesis Schematic (RTL Schematic):** Go to `Open Elaborated Design -> Schematic` to see the logic gates representation.
- [ ] **Vivado Power Analyzer Report:** Screenshot showing estimated dynamic vs static power distribution.
- [ ] **Utilization Bar Chart:** Showing the percentage of LUTs and registers used on the targeted Artix-7 device.

---

## 🔮 10. Future Improvements
- **Multi-cycle multiplier integration:** Add an isolated pipelined Booth Multiplier for advanced math.
- **Clock Gate Cells:** Use native technology-specific clock gating cells (`BUFGCE`) instead of RTL-inferred register-enable logic.
- **Dynamic Voltage Scaling (DVFS):** Design a test environment demonstrating scaling operating voltage alongside frequency.

---

## 🎓 11. Learning Outcomes
- Understood the difference between combinational logic toggling and sequential register updating.
- Experienced the design of RTL structures that suppress switching activity (Operand Isolation).
- Designed self-checking simulation models to automate verification.
- Learned constraints configuration for mapping ports to FPGA physical boards.
