# 📊 VLSI Design Course Project Report: Low-Power ALU Design using Verilog

---

## 🏛️ 1. Project Objective & Background

### 1.1 Objective
The goal of this project is to design, verify, and implement a **Parameterized Low-Power Arithmetic Logic Unit (ALU)** in Verilog RTL. The design incorporates two fundamental VLSI power reduction techniques: **Operand Isolation** and **Enable-driven Clock Gating (Register Gating)**. The project is designed to be fully verifiable via simulation (ModelSim, Vivado, or EDA Playground) and synthesizable for physical mapping onto a Xilinx Artix-7 FPGA.

### 1.2 The Problem Solved
In modern processors, the ALU is a primary source of dynamic power dissipation due to its wide data paths and high frequency switching. In standard ALUs, all internal sub-circuits (such as adders, logic blocks, and shifters) toggle whenever the input operands change, regardless of whether their specific output is selected. This results in significant **wasteful dynamic power**. 

This design implements **input-level operand isolation** to lock the inputs of the combinational core to zero when the ALU is disabled, completely eliminating switching activity in the adder and shifter circuitry.

---

## 📚 2. Digital Design & VLSI Concepts Used

### 2.1 Arithmetic Logic Unit (ALU) & Opcode
An ALU is a combinational digital circuit that performs arithmetic and bitwise logical operations on binary numbers. The operations are selected by a control input known as the **opcode**.

### 2.2 Flags Generation
Status flags provide metadata about the execution of the operation, which is critical for branch control in CPUs:
*   **CarryOut (C):** Set if the operation results in a carry-out or borrow from the most significant bit (MSB).
*   **Zero (Z):** Set if the final output vector is exactly zero.
*   **Negative (N):** Set if the MSB of the output is `1` (indicating a negative number in 2's complement).
*   **Overflow (V):** Set if a signed arithmetic operation results in a value that exceeds the signed number range (e.g., adding two positive numbers yields a negative number).

### 2.3 Dynamic Power in VLSI
Dynamic power in CMOS circuits is dominated by the charging and discharging of load capacitances and is modeled by:

$$P_{\text{dynamic}} = \alpha \cdot C \cdot V_{\text{dd}}^2 \cdot f$$

Where:
*   $\alpha$ is the **switching activity factor** (probability of transitioning from $0 \rightarrow 1$).
*   $C$ is the **load capacitance**.
*   $V_{\text{dd}}$ is the **supply voltage**.
*   $f$ is the **clock frequency**.

### 2.4 Operand Isolation
Operand isolation target $\alpha$ (switching activity). By inserting gating logic (like AND gates or multiplexers) at the inputs of the combinational blocks, we force the inputs of these blocks to a constant state (usually all zeros) when the unit is not active. Because the inputs do not change, the switching activity $\alpha$ falls to **zero**, meaning $P_{\text{dynamic}}$ within those blocks drops to zero.

### 2.5 Clock Gating / Enable-Driven Registers
Clock gating targets the clock network, which can consume up to 40% of a chip's dynamic power. By disabling the clock signal or using register enable (CE) loops, we prevent the clock pins of the output flip-flops from toggling when the ALU is disabled, avoiding dynamic power waste in the output registers and downstream buses.

---

## 🎛️ 3. ALU Design Specification

### 3.1 Opcode and Operation Selection
The ALU supports 11 primary operations, defined as follows:

| Opcode | Operation | Expression | Flags Affected |
| :--- | :--- | :--- | :--- |
| `0000` | ADD | $A + B$ | C, Z, V, N |
| `0001` | SUB | $A - B$ | C, Z, V, N |
| `0010` | AND | $A \ \& \ B$ | Z, N |
| `0011` | OR | $A \ \| \ B$ | Z, N |
| `0100` | XOR | $A \ \wedge \ B$ | Z, N |
| `0101` | NOT A | $\sim A$ | Z, N |
| `0110` | SLL | $A \ll B$ | C (last bit out), Z, N |
| `0111` | SRL | $A \gg B$ | C (last bit out), Z, N |
| `1000` | INC A | $A + 1$ | C, Z, V, N |
| `1001` | DEC A | $A - 1$ | C, Z, V, N |
| `1010` | CMP | $(A==B)?0:(A>B)?1:2$ | C, Z |

---

## 📝 4. RTL Code Explanation

The design implemented in [alu.v](file:///c:/Users/VTR054/Documents/Projects/Diploma/VLSI/Low-Power%20ALU%20%28Arithmetic%20Logic%20Unit%29%20Design%20using%20Verilog/rtl/alu.v) uses the following structure:

1.  **Isolation Logic:**
    ```verilog
    wire [DATA_WIDTH-1:0] isolated_A      = enable ? A : {DATA_WIDTH{1'b0}};
    wire [DATA_WIDTH-1:0] isolated_B      = enable ? B : {DATA_WIDTH{1'b0}};
    wire [3:0]            isolated_opcode = enable ? opcode : 4'b0000;
    ```
    *Explanation:* If `enable` is `0`, `isolated_A` and `isolated_B` remain stable at `0` even if `A` and `B` toggle at high frequencies. This isolates the downstream combinational multiplexers and logic blocks from input transitions.

2.  **Combinational Core:**
    A large `case` statement evaluates the output based on `isolated_opcode`. Operations are performed using standard synthesizable operators (`+`, `-`, `&`, `|`, `^`, `<<`, `>>`).

3.  **Registered Output Stage:**
    ```verilog
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ALU_Out  <= 8'h00;
            // ... reset flags
        end else if (enable) begin
            ALU_Out  <= alu_result_comb;
            // ... update flags
        end
    end
    ```
    *Explanation:* The outputs update only when `enable` is high. Vivado compiles this into registers with Clock Enable (`CE`) pins.

---

## 🧪 5. Verification & Simulation Strategy

### 5.1 The Testbench (`tb_alu.v`)
The testbench is structured to automatically verify all 11 operations, the four flags, and operand isolation. It is self-checking, meaning it evaluates the results and displays a clear `[PASS]` or `[FAIL]` status in the transcript log.

### 5.2 Verification of Operand Isolation
In **Test Case 13**, we test operand isolation:
1.  We set `enable` to `0`.
2.  We toggle the input pins `A` and `B` rapidly.
3.  We check that the output register `ALU_Out` remains static at its last updated value (which was `8'hFF`).
4.  In the simulation waveform, the internal combinational inputs of the ALU block are locked at zero, validating that no gates are switching inside the ALU.

---

## 🛠️ 6. FPGA Physical Implementation

### 6.1 Resource Constraints (Basys 3)
For a direct physical demonstration, an 8-bit or 16-bit ALU requires too many input switches (22 switches for 8-bit). Therefore, for FPGA mapping, we instantiate the module with `DATA_WIDTH = 4`.
This maps:
*   **Switches [3:0]**: Operand A
*   **Switches [7:4]**: Operand B
*   **Switches [11:8]**: Opcode
*   **Switch 14**: Active-low Reset
*   **Switch 15**: Enable
*   **LEDs [3:0]**: ALU Result
*   **LEDs [7:4]**: Flags (CarryOut, Zero, Overflow, Negative)

### 6.2 Implementation Flow in Vivado
1.  **Synthesis:** Translates Verilog RTL into a gate-level netlist of Look-Up Tables (LUTs) and D-Flip Flops (FDRE).
2.  **Implementation (Place & Route):** Maps the netlist onto physical slices of the Artix-7 chip and routes the copper wires.
3.  **Bitstream Generation:** Creates the `.bit` configuration file to flash onto the FPGA board.

---

## 📈 7. Synthesis & Power Reports Discussion

### 7.1 Interpreting Power Reports
When Vivado compiles a project, it generates a power report (`report_power`).
*   **Static Power (Leakage):** The power consumed by transistors even when no clock is active. It is dependent on device temperature and gate leakage.
*   **Dynamic Power:** The power consumed by clock toggles, logic gates switching, and I/O buffer transitions.
*   **Analysis:** In this project, the dynamic power shows a marked reduction when `enable` is low because the switching activity factor ($\alpha$) of the internal logic nets drops to zero.

---

## 🐙 8. GitHub Repository Strategy

To create a standout portfolio project on GitHub:
1.  **Repository Name:** `low-power-alu-verilog`
2.  **Description:** "A parameterized 8-bit/16-bit Low-Power ALU in Verilog implementing Operand Isolation and Clock Gating, synthesizable for Xilinx Basys 3."
3.  **Tags:** `verilog`, `vlsi`, `digital-design`, `low-power-vlsi`, `fpga-development`, `vivado`, `modelsim`, `rtl-design`.
4.  **Recommended Commit Structure:**
    *   `feat: initial folder structure setup`
    *   `feat: implement parameterized ALU with operand isolation`
    *   `feat: add self-checking testbench module`
    *   `feat: add Basys 3 FPGA constraint file`
    *   `docs: create comprehensive README and reports`

---

## 💬 9. VLSI Technical Interview Preparation Guide

Here are 5 common interview questions related to this project that you may face during technical interviews:

### Q1: What is the difference between clock gating and operand isolation?
*   **Answer:** Clock gating cuts off the clock signal (or disables clock toggles) to sequential registers, stopping power consumption in flip-flops and clock distribution networks. Operand isolation gates the inputs to combinational logic networks (like adders or multipliers) when they are idle, preventing unnecessary logic switching.

### Q2: Why did you force the isolated inputs to zero instead of leaving them floating or using other values?
*   **Answer:** In digital CMOS logic, floating inputs (high-impedance/Z) are highly problematic because the input voltage can drift to midway between $V_{\text{dd}}$ and ground, causing both PMOS and NMOS transistors in the input buffer to turn on simultaneously, creating a short-circuit path that dramatically increases leakage current. Forcing the inputs to a stable digital logic level (such as `0` or `1`) ensures transistors remain fully off or fully on, minimizing power.

### Q3: How does the compiler implement your enable signal under synthesis for a register?
*   **Answer:** Under synthesis targeting FPGA architectures, the compiler maps the synchronous enable logic to the built-in **Clock Enable (CE)** pin of the device D flip-flops (FDRE). In ASIC technologies, the compiler uses a **Clock Gating Cell** (typically an AND gate with a latch to prevent glitches) to gate the clock signal before it reaches the flip-flop clock pin.

### Q4: If the operand isolation logic requires additional gates (like AND gates), doesn't that increase power consumption?
*   **Answer:** Yes, adding isolation gates increases the circuit's **area** and adds a small amount of static leakage power and dynamic power in the isolation gates themselves. However, this overhead is extremely small compared to the power saved by preventing massive bit-toggles across an entire 16-bit or 32-bit adder/subtractor and shifter array. This is a classic engineering trade-off where a small overhead leads to a large net power saving.

### Q5: How do you verify signed overflow in an ALU addition?
*   **Answer:** Signed overflow occurs when adding two numbers of the same sign produces a result of the opposite sign. In our Verilog code, it is verified by:
    ```verilog
    overflow_comb = (isolated_A[DATA_WIDTH-1] == isolated_B[DATA_WIDTH-1]) &&
                    (alu_result_comb[DATA_WIDTH-1] != isolated_A[DATA_WIDTH-1]);
    ```
    This matches the standard logic: positive + positive = negative (overflow), or negative + negative = positive (overflow).

---

## 🏁 10. Conclusion
This project successfully demonstrates the design and verification of a Parameterized Low-Power ALU in Verilog. By implementing operand isolation and register enable logic, we have built a design that is optimized for low-power VLSI design. The self-checking testbench guarantees design correctness, and the project is fully structured for an impressive GitHub portfolio upload.
