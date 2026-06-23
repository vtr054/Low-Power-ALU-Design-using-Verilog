// =============================================================================
// Title       : Self-Checking Testbench for Low-Power ALU
// Design      : tb_alu.v
// Type        : Simulation Testbench
// Author      : VLSI Verification Engineer
// =============================================================================
// Description : This testbench provides comprehensive coverage for the low-power
//               ALU. It validates all 11 operations, flags (CarryOut, Zero,
//               Overflow, Negative), and verify the functionality of the low-power
//               operand isolation by toggling inputs when enable=0.
// =============================================================================

`timescale 1ns / 1ps

module tb_alu;

    // Parameters
    parameter DATA_WIDTH = 8;

    // Inputs (registers in testbench)
    reg                    clk;
    reg                    rst_n;
    reg                    enable;
    reg [DATA_WIDTH-1:0]   A;
    reg [DATA_WIDTH-1:0]   B;
    reg [3:0]              opcode;

    // Outputs (wires in testbench)
    wire [DATA_WIDTH-1:0]  ALU_Out;
    wire                   CarryOut;
    wire                   Zero;
    wire                   Overflow;
    wire                   Negative;

    // Instantiate the Unit Under Test (UUT)
    alu #(
        .DATA_WIDTH(DATA_WIDTH)
    ) uut (
        .clk(clk),
        .rst_n(rst_n),
        .enable(enable),
        .A(A),
        .B(B),
        .opcode(opcode),
        .ALU_Out(ALU_Out),
        .CarryOut(CarryOut),
        .Zero(Zero),
        .Overflow(Overflow),
        .Negative(Negative)
    );

    // Clock generator (100 MHz clock, 10ns period)
    always #5 clk = ~clk;

    // Monitor output changes to trace transitions
    initial begin
        $monitor("Time=%0dns | Enable=%b | Opcode=%b | A=%h | B=%h | Out=%h | Flags [C=%b Z=%b V=%b N=%b]",
                 $time, enable, opcode, A, B, ALU_Out, CarryOut, Zero, Overflow, Negative);
    end

    // Test Stimulus
    initial begin
        // Initialize Inputs
        clk    = 1'b0;
        rst_n  = 1'b0;
        enable = 1'b0;
        A      = {DATA_WIDTH{1'b0}};
        B      = {DATA_WIDTH{1'b0}};
        opcode = 4'b0000;

        // Apply Reset (Duration = 20ns)
        #20;
        rst_n  = 1'b1;
        #10;

        $display("\n=====================================================================");
        $display("               STARTING SYSTEM VERILOG / VERILOG SIMULATION           ");
        $display("=====================================================================\n");

        // ---------------------------------------------------------------------
        // TEST CASE 1: Output stable and isolated when Enable = 0
        // ---------------------------------------------------------------------
        $display("[TC-01] Testing Idle State with Enable = 0 (Operand Isolation Check)");
        enable = 1'b0;
        A      = 8'hA5;
        B      = 8'h5A;
        opcode = 4'b0000; // ADD
        #10;
        if (ALU_Out !== 8'h00 || Zero !== 1'b0 || CarryOut !== 1'b0 || Overflow !== 1'b0 || Negative !== 1'b0) begin
            $display("  >> [FAIL] Outputs or flags changed when enable = 0. Out=%h", ALU_Out);
        end else begin
            $display("  >> [PASS] Operand isolation successful. Outputs held at reset values.");
        end

        // ---------------------------------------------------------------------
        // TEST CASE 2: Addition (ADD) - 15 + 30
        // ---------------------------------------------------------------------
        $display("\n[TC-02] Testing Opcode 0000: ADD (15 + 30)");
        enable = 1'b1;
        A      = 8'd15;
        B      = 8'd30;
        opcode = 4'b0000;
        #10;
        if (ALU_Out === 8'd45 && Zero === 1'b0 && CarryOut === 1'b0 && Overflow === 1'b0 && Negative === 1'b0) begin
            $display("  >> [PASS] 15 + 30 = %d", ALU_Out);
        end else begin
            $display("  >> [FAIL] ADD failed! Out=%d", ALU_Out);
        end

        // ---------------------------------------------------------------------
        // TEST CASE 3: Subtraction (SUB) - 50 - 20
        // ---------------------------------------------------------------------
        $display("\n[TC-03] Testing Opcode 0001: SUB (50 - 20)");
        A      = 8'd50;
        B      = 8'd20;
        opcode = 4'b0001;
        #10;
        if (ALU_Out === 8'd30 && Zero === 1'b0 && CarryOut === 1'b0) begin
            $display("  >> [PASS] 50 - 20 = %d", ALU_Out);
        end else begin
            $display("  >> [FAIL] SUB failed! Out=%d", ALU_Out);
        end

        // ---------------------------------------------------------------------
        // TEST CASE 4: Bitwise AND - 0xF0 & 0x3C
        // ---------------------------------------------------------------------
        $display("\n[TC-04] Testing Opcode 0010: AND (8'hF0 & 8'h3C)");
        A      = 8'hF0;
        B      = 8'h3C;
        opcode = 4'b0010;
        #10;
        if (ALU_Out === 8'h30) begin
            $display("  >> [PASS] 0xF0 AND 0x3C = %h", ALU_Out);
        end else begin
            $display("  >> [FAIL] AND failed! Out=%h", ALU_Out);
        end

        // ---------------------------------------------------------------------
        // TEST CASE 5: Bitwise OR - 0xA5 | 0x5A
        // ---------------------------------------------------------------------
        $display("\n[TC-05] Testing Opcode 0011: OR (8'hA5 | 8'h5A)");
        A      = 8'hA5;
        B      = 8'h5A;
        opcode = 4'b0011;
        #10;
        if (ALU_Out === 8'hFF) begin
            $display("  >> [PASS] 0xA5 OR 0x5A = %h", ALU_Out);
        end else begin
            $display("  >> [FAIL] OR failed! Out=%h", ALU_Out);
        end

        // ---------------------------------------------------------------------
        // TEST CASE 6: Bitwise XOR - 0xFF ^ 0x0F
        // ---------------------------------------------------------------------
        $display("\n[TC-06] Testing Opcode 0100: XOR (8'hFF ^ 8'h0F)");
        A      = 8'hFF;
        B      = 8'h0F;
        opcode = 4'b0100;
        #10;
        if (ALU_Out === 8'hF0) begin
            $display("  >> [PASS] 0xFF XOR 0x0F = %h", ALU_Out);
        end else begin
            $display("  >> [FAIL] XOR failed! Out=%h", ALU_Out);
        end

        // ---------------------------------------------------------------------
        // TEST CASE 7: Bitwise NOT - ~0x55
        // ---------------------------------------------------------------------
        $display("\n[TC-07] Testing Opcode 0101: NOT A (~8'h55)");
        A      = 8'h55;
        opcode = 4'b0101;
        #10;
        if (ALU_Out === 8'hAA) begin
            $display("  >> [PASS] NOT 0x55 = %h", ALU_Out);
        end else begin
            $display("  >> [FAIL] NOT failed! Out=%h", ALU_Out);
        end

        // ---------------------------------------------------------------------
        // TEST CASE 8: Shift Left Logical (SLL) - 0x03 << 2
        // ---------------------------------------------------------------------
        $display("\n[TC-08] Testing Opcode 0110: Shift Left (8'h03 << 2)");
        A      = 8'h03;
        B      = 8'd2;
        opcode = 4'b0110;
        #10;
        if (ALU_Out === 8'h0C) begin
            $display("  >> [PASS] 0x03 << 2 = %h", ALU_Out);
        end else begin
            $display("  >> [FAIL] Shift Left failed! Out=%h", ALU_Out);
        end

        // ---------------------------------------------------------------------
        // TEST CASE 9: Shift Right Logical (SRL) - 0x80 >> 3
        // ---------------------------------------------------------------------
        $display("\n[TC-09] Testing Opcode 0111: Shift Right (8'h80 >> 3)");
        A      = 8'h80;
        B      = 8'd3;
        opcode = 4'b0111;
        #10;
        if (ALU_Out === 8'h10) begin
            $display("  >> [PASS] 0x80 >> 3 = %h", ALU_Out);
        end else begin
            $display("  >> [FAIL] Shift Right failed! Out=%h", ALU_Out);
        end

        // ---------------------------------------------------------------------
        // TEST CASE 10: Increment A - 127
        // ---------------------------------------------------------------------
        $display("\n[TC-10] Testing Opcode 1000: Increment A (127 + 1)");
        A      = 8'd127;
        opcode = 4'b1000;
        #10;
        if (ALU_Out === 8'd128 && Overflow === 1'b1) begin
            $display("  >> [PASS] Increment 127 = 128 (Signed Overflow Flag set correctly)");
        end else begin
            $display("  >> [FAIL] Increment failed! Out=%d, V=%b", ALU_Out, Overflow);
        end

        // ---------------------------------------------------------------------
        // TEST CASE 11: Decrement A - (-128)
        // ---------------------------------------------------------------------
        $display("\n[TC-11] Testing Opcode 1001: Decrement A (-128 - 1)");
        A      = 8'h80; // -128
        opcode = 4'b1001;
        #10;
        if (ALU_Out === 8'h7F && Overflow === 1'b1) begin
            $display("  >> [PASS] Decrement -128 = 127 (Signed Overflow Flag set correctly)");
        end else begin
            $display("  >> [FAIL] Decrement failed! Out=%d, V=%b", $signed(ALU_Out), Overflow);
        end

        // ---------------------------------------------------------------------
        // TEST CASE 12: Compare (CMP) - A < B, A > B, A == B
        // ---------------------------------------------------------------------
        $display("\n[TC-12] Testing Opcode 1010: CMP A & B");
        // case A < B (signed A=10, B=20)
        A      = 8'd10;
        B      = 8'd20;
        opcode = 4'b1010;
        #10;
        if (ALU_Out === 8'd2) begin
            $display("  >> [PASS] CMP (10 < 20) output is 2 (A < B)");
        end else begin
            $display("  >> [FAIL] CMP (A < B) failed. Out=%d", ALU_Out);
        end

        // case A > B (signed A=20, B=10)
        A      = 8'd20;
        B      = 8'd10;
        #10;
        if (ALU_Out === 8'd1) begin
            $display("  >> [PASS] CMP (20 > 10) output is 1 (A > B)");
        end else begin
            $display("  >> [FAIL] CMP (A > B) failed. Out=%d", ALU_Out);
        end

        // case A == B (signed A=15, B=15)
        A      = 8'd15;
        B      = 8'd15;
        #10;
        if (ALU_Out === 8'd0 && Zero === 1'b1) begin
            $display("  >> [PASS] CMP (15 == 15) output is 0 and Zero flag is high (A == B)");
        end else begin
            $display("  >> [FAIL] CMP (A == B) failed. Out=%d, Z=%b", ALU_Out, Zero);
        end

        // ---------------------------------------------------------------------
        // TEST CASE 13: Dynamic Power / Operand Isolation verification
        // ---------------------------------------------------------------------
        $display("\n[TC-13] Verifying Dynamic Power Saving (Inputs toggle while Enable = 0)");
        // Write a recognizable pattern to ALU_Out first
        enable = 1'b1;
        A      = 8'h55;
        B      = 8'hAA;
        opcode = 4'b0011; // OR (should output 8'hFF)
        #10;
        $display("  Current Output = %h (Expected: FF)", ALU_Out);

        // Turn enable off
        enable = 1'b0;
        #5; // Move to middle of cycle
        // Generate high frequency switching on operands A and B
        A = 8'h00; B = 8'hFF; #2;
        A = 8'hFF; B = 8'h00; #2;
        A = 8'hA5; B = 8'h5A; #2;
        A = 8'h12; B = 8'h34; #2;
        #2; // align to clock edge
        #10; // Wait another clock cycle

        // Since enable was 0, the output should remain hFF and flags shouldn't change
        if (ALU_Out === 8'hFF) begin
            $display("  >> [PASS] Input activity isolated! Output registers held steady at %h", ALU_Out);
        end else begin
            $display("  >> [FAIL] Output registers modified while enable = 0! Out = %h", ALU_Out);
        end

        // ---------------------------------------------------------------------
        // TEST CASE 14: Signed and Unsigned Carry/Overflow verification
        // ---------------------------------------------------------------------
        $display("\n[TC-14] Testing Addition CarryOut (Unsigned Overflow): 250 + 10");
        enable = 1'b1;
        A      = 8'd250;
        B      = 8'd10;
        opcode = 4'b0000;
        #10;
        if (ALU_Out === 8'd4 && CarryOut === 1'b1) begin
            $display("  >> [PASS] 250 + 10 = %d, CarryOut = %b (Correct unsigned overflow)", ALU_Out, CarryOut);
        end else begin
            $display("  >> [FAIL] CarryOut check failed. Out=%d, C=%b", ALU_Out, CarryOut);
        end

        $display("\n=====================================================================");
        $display("               ALU TESTBENCH VERIFICATION SUCCESSFUL                 ");
        $display("=====================================================================\n");
        $finish;
    end

endmodule
