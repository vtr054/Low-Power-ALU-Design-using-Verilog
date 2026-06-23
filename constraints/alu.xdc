## =============================================================================
## Title       : Xilinx Basys 3 FPGA Constraints File
## Design      : alu.xdc
## Author      : FPGA Developer
## =============================================================================
## Description : This file maps the ports of a 4-bit instantiation of our 
##               parameterized ALU to the slide switches, LEDs, and 100MHz oscillator
##               on a Basys 3 board.
## =============================================================================

## Clock signal (100 MHz Oscillator)
set_property PACKAGE_PIN W5 [get_ports clk]							
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

## Slide Switches (16 Available)

# Input Operand A (4 bits) -> SW[3:0]
set_property PACKAGE_PIN V17 [get_ports {A[0]}]					
set_property IOSTANDARD LVCMOS33 [get_ports {A[0]}]
set_property PACKAGE_PIN V16 [get_ports {A[1]}]					
set_property IOSTANDARD LVCMOS33 [get_ports {A[1]}]
set_property PACKAGE_PIN W16 [get_ports {A[2]}]					
set_property IOSTANDARD LVCMOS33 [get_ports {A[2]}]
set_property PACKAGE_PIN W17 [get_ports {A[3]}]					
set_property IOSTANDARD LVCMOS33 [get_ports {A[3]}]

# Input Operand B (4 bits) -> SW[7:4]
set_property PACKAGE_PIN W15 [get_ports {B[0]}]					
set_property IOSTANDARD LVCMOS33 [get_ports {B[0]}]
set_property PACKAGE_PIN V15 [get_ports {B[1]}]					
set_property IOSTANDARD LVCMOS33 [get_ports {B[1]}]
set_property PACKAGE_PIN W14 [get_ports {B[2]}]					
set_property IOSTANDARD LVCMOS33 [get_ports {B[2]}]
set_property PACKAGE_PIN W13 [get_ports {B[3]}]					
set_property IOSTANDARD LVCMOS33 [get_ports {B[3]}]

# Opcode Selection (4 bits) -> SW[11:8]
set_property PACKAGE_PIN V2 [get_ports {opcode[0]}]					
set_property IOSTANDARD LVCMOS33 [get_ports {opcode[0]}]
set_property PACKAGE_PIN T3 [get_ports {opcode[1]}]					
set_property IOSTANDARD LVCMOS33 [get_ports {opcode[1]}]
set_property PACKAGE_PIN T2 [get_ports {opcode[2]}]					
set_property IOSTANDARD LVCMOS33 [get_ports {opcode[2]}]
set_property PACKAGE_PIN R3 [get_ports {opcode[3]}]					
set_property IOSTANDARD LVCMOS33 [get_ports {opcode[3]}]

# Control Signals -> SW[15:14]
# SW14 -> Active-low Reset (rst_n)
set_property PACKAGE_PIN T1 [get_ports rst_n]					
set_property IOSTANDARD LVCMOS33 [get_ports rst_n]
# SW15 -> ALU Enable/Low-Power Gate (enable)
set_property PACKAGE_PIN R2 [get_ports enable]					
set_property IOSTANDARD LVCMOS33 [get_ports enable]

## LEDs (16 Available)

# ALU Output (4 bits) -> LED[3:0]
set_property PACKAGE_PIN U16 [get_ports {ALU_Out[0]}]					
set_property IOSTANDARD LVCMOS33 [get_ports {ALU_Out[0]}]
set_property PACKAGE_PIN E19 [get_ports {ALU_Out[1]}]					
set_property IOSTANDARD LVCMOS33 [get_ports {ALU_Out[1]}]
set_property PACKAGE_PIN U19 [get_ports {ALU_Out[2]}]					
set_property IOSTANDARD LVCMOS33 [get_ports {ALU_Out[2]}]
set_property PACKAGE_PIN V19 [get_ports {ALU_Out[3]}]					
set_property IOSTANDARD LVCMOS33 [get_ports {ALU_Out[3]}]

# Flags Status -> LED[7:4]
# CarryOut Flag -> LED4
set_property PACKAGE_PIN W18 [get_ports CarryOut]					
set_property IOSTANDARD LVCMOS33 [get_ports CarryOut]
# Zero Flag -> LED5
set_property PACKAGE_PIN U15 [get_ports Zero]					
set_property IOSTANDARD LVCMOS33 [get_ports Zero]
# Overflow Flag -> LED6
set_property PACKAGE_PIN U14 [get_ports Overflow]					
set_property IOSTANDARD LVCMOS33 [get_ports Overflow]
# Negative Flag -> LED7
set_property PACKAGE_PIN V14 [get_ports Negative]					
set_property IOSTANDARD LVCMOS33 [get_ports Negative]
