#!/bin/bash
# Simulation, synthesis, schematic and post-synthesis check for the 4-bit ALU
set -e

echo "== 1. RTL simulation =="
iverilog -g2012 -o sim design.v tb.v
vvp sim

echo "== 2. Synthesis (Yosys) =="
yosys -p "read_verilog design.v; synth -top alu4; stat" > synth_report.txt
grep -A20 "Number of cells" synth_report.txt | tail -14

echo "== 3. Schematics =="
yosys -q -p "read_verilog design.v; hierarchy -top alu4; proc; opt; show -format dot -prefix schematic_rtl -colors 2 -width -stretch alu4"
dot -Tpng -Gdpi=110 schematic_rtl.dot -o schematic_rtl.png
yosys -q -p "read_verilog design.v; synth -top alu4; write_verilog -noattr netlist.v; show -format dot -prefix schematic_gates -colors 2 alu4"
dot -Tpng -Gdpi=80 schematic_gates.dot -o schematic_gates.png

echo "== 4. Post-synthesis simulation (same testbench on the netlist) =="
iverilog -g2012 -o sim_gl netlist.v tb.v
vvp sim_gl
