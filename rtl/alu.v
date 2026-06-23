// =============================================================================
// Title       : Parameterized Low-Power ALU with Operand Isolation
// Design      : alu.v
// Type        : RTL Design
// Author      : VLSI Design Engineer
// =============================================================================
// Description : This module implements a parameterized, low-power Arithmetic
//               Logic Unit (ALU). It uses two key low-power design concepts:
//               1. Operand Isolation: Disables input signal propagation into the
//                  combinational ALU core when the design is disabled.
//               2. Clock Gating (Enable-driven): Gates the output register updates
//                  using the enable signal to prevent clock/register switching.
// =============================================================================

`timescale 1ns / 1ps

module alu #(
    parameter DATA_WIDTH = 8  // Configurable operand width (e.g., 4, 8, 16, 32)
)(
    input  wire                    clk,       // Clock signal for registered outputs
    input  wire                    rst_n,     // Active-low synchronous/asynchronous reset
    input  wire                    enable,    // Low-power control signal (Enable / Isolation control)
    input  wire [DATA_WIDTH-1:0]   A,         // Input operand A
    input  wire [DATA_WIDTH-1:0]   B,         // Input operand B
    input  wire [3:0]              opcode,    // 4-bit Opcode selection

    output reg  [DATA_WIDTH-1:0]   ALU_Out,   // Registered ALU result output
    output reg                     CarryOut,  // Registered Carry flag
    output reg                     Zero,      // Registered Zero flag
    output reg                     Overflow,  // Registered Overflow flag
    output reg                     Negative   // Registered Negative flag
);

    // =========================================================================
    // 1. OPERAND ISOLATION LOGIC
    // =========================================================================
    // When enable is 0, the inputs to the combinational ALU core are isolated 
    // and forced to 0. This stops switching activity (dynamic power consumption)
    // inside the complex adder, subtractor, and shifter blocks when the ALU is idle.
    wire [DATA_WIDTH-1:0] isolated_A      = enable ? A : {DATA_WIDTH{1'b0}};
    wire [DATA_WIDTH-1:0] isolated_B      = enable ? B : {DATA_WIDTH{1'b0}};
    wire [3:0]            isolated_opcode = enable ? opcode : 4'b0000;

    // Calculate shift amount width based on log2 of DATA_WIDTH
    localparam SHIFT_LIMIT_WIDTH = $clog2(DATA_WIDTH);
    wire [SHIFT_LIMIT_WIDTH-1:0] shift_amt = isolated_B[SHIFT_LIMIT_WIDTH-1:0];

    // =========================================================================
    // 2. COMBINATIONAL ALU CORE
    // =========================================================================
    reg [DATA_WIDTH-1:0] alu_result_comb;
    reg                  carry_comb;
    reg                  overflow_comb;
    reg                  zero_comb;
    reg                  neg_comb;

    always @(*) begin
        // Default combinational outputs
        alu_result_comb = {DATA_WIDTH{1'b0}};
        carry_comb      = 1'b0;
        overflow_comb   = 1'b0;

        case (isolated_opcode)
            4'b0000: begin // 0000: ADD
                {carry_comb, alu_result_comb} = isolated_A + isolated_B;
                // Signed overflow detection: same sign inputs, different sign output
                overflow_comb = (isolated_A[DATA_WIDTH-1] == isolated_B[DATA_WIDTH-1]) &&
                                (alu_result_comb[DATA_WIDTH-1] != isolated_A[DATA_WIDTH-1]);
            end

            4'b0001: begin // 0001: SUB
                {carry_comb, alu_result_comb} = isolated_A - isolated_B;
                // Signed overflow detection: different sign inputs, output sign differs from A
                overflow_comb = (isolated_A[DATA_WIDTH-1] != isolated_B[DATA_WIDTH-1]) &&
                                (alu_result_comb[DATA_WIDTH-1] != isolated_A[DATA_WIDTH-1]);
            end

            4'b0010: begin // 0010: AND
                alu_result_comb = isolated_A & isolated_B;
                carry_comb      = 1'b0;
                overflow_comb   = 1'b0;
            end

            4'b0011: begin // 0011: OR
                alu_result_comb = isolated_A | isolated_B;
                carry_comb      = 1'b0;
                overflow_comb   = 1'b0;
            end

            4'b0100: begin // 0100: XOR
                alu_result_comb = isolated_A ^ isolated_B;
                carry_comb      = 1'b0;
                overflow_comb   = 1'b0;
            end

            4'b0101: begin // 0101: NOT A
                alu_result_comb = ~isolated_A;
                carry_comb      = 1'b0;
                overflow_comb   = 1'b0;
            end

            4'b0110: begin // 0110: Shift Left (Logical)
                alu_result_comb = isolated_A << shift_amt;
                // Carry is the last bit shifted out (if shift_amt > 0)
                if (shift_amt > 0) begin
                    carry_comb = isolated_A[DATA_WIDTH - shift_amt];
                end else begin
                    carry_comb = 1'b0;
                end
                overflow_comb = 1'b0;
            end

            4'b0111: begin // 0111: Shift Right (Logical)
                alu_result_comb = isolated_A >> shift_amt;
                // Carry is the last bit shifted out (if shift_amt > 0)
                if (shift_amt > 0) begin
                    carry_comb = isolated_A[shift_amt - 1];
                end else begin
                    carry_comb = 1'b0;
                end
                overflow_comb = 1'b0;
            end

            4'b1000: begin // 1000: Increment A
                {carry_comb, alu_result_comb} = isolated_A + 1'b1;
                // Overflow occurs if positive max value transitions to negative
                overflow_comb = (isolated_A == {1'b0, {(DATA_WIDTH-1){1'b1}}});
            end

            4'b1001: begin // 1001: Decrement A
                {carry_comb, alu_result_comb} = isolated_A - 1'b1;
                // Overflow occurs if negative min value transitions to positive
                overflow_comb = (isolated_A == {1'b1, {(DATA_WIDTH-1){1'b0}}});
            end

            4'b1010: begin // 1010: Compare A and B (Signed)
                // CMP returns: 0 if A == B, 1 if A > B, 2 if A < B
                if (isolated_A == isolated_B) begin
                    alu_result_comb = {DATA_WIDTH{1'b0}};
                end else if ($signed(isolated_A) > $signed(isolated_B)) begin
                    alu_result_comb = {{DATA_WIDTH-2{1'b0}}, 2'b01};
                end else begin
                    alu_result_comb = {{DATA_WIDTH-2{1'b0}}, 2'b10};
                end
                carry_comb    = (isolated_A < isolated_B); // Unsigned borrow indicator
                overflow_comb = 1'b0;
            end

            default: begin
                alu_result_comb = {DATA_WIDTH{1'b0}};
                carry_comb      = 1'b0;
                overflow_comb   = 1'b0;
            end
        endcase

        // Compute flag results combinationally
        zero_comb = (alu_result_comb == {DATA_WIDTH{1'b0}});
        neg_comb  = alu_result_comb[DATA_WIDTH-1];
    end

    // =========================================================================
    // 3. SYNCHRONOUS REGISTERED OUTPUT STAGE
    // =========================================================================
    // Implements clock gating behavior: outputs only update when 'enable' is high.
    // If 'enable' is low, output registers hold their values, preventing switching
    // downstream. In ASIC/FPGA synthesis, this maps to registers with clock enables (CE).
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ALU_Out  <= {DATA_WIDTH{1'b0}};
            CarryOut <= 1'b0;
            Zero     <= 1'b0;
            Overflow <= 1'b0;
            Negative <= 1'b0;
        end else if (enable) begin
            ALU_Out  <= alu_result_comb;
            CarryOut <= carry_comb;
            Zero     <= zero_comb;
            Overflow <= overflow_comb;
            Negative <= neg_comb;
        end
        // If enable is 0, registers implicitly hold their values (clock gating/enable loop)
    end

endmodule
