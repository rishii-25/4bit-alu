# 4-bit ALU: Simulation and Synthesis with Yosys

A 4-bit ALU in Verilog with Zero, Carry and Overflow flags, verified with an exhaustive self-checking testbench and synthesized to generic gates with Yosys.

## Block diagram
![ALU block diagram](block_diagram.png)

The 4-bit opcode selects one of eight operations through a case statement. Opcodes 8 to 15 are reserved and return 0.

| opcode | op | result |
|--------|----|--------|
| 0000 | ADD | a + b |
| 0001 | SUB | a - b (computed as a + ~b + 1) |
| 0010 | AND | a & b |
| 0011 | OR  | a \| b |
| 0100 | XOR | a ^ b |
| 0101 | SHL | a << 1 |
| 0110 | SHR | a >> 1 |
| 0111 | NOT | ~a |

Flags: **zero** (y == 0), **carry** (carry out for ADD/SUB, where SUB carry = 1 means no borrow; shifted-out bit for SHL/SHR), **overflow** (signed overflow for ADD/SUB).

## Files
| File | Purpose |
|------|---------|
| `design.v` | ALU RTL (`alu4`) |
| `tb.v` | exhaustive self-checking testbench with reference model |
| `synth_report.txt` | full Yosys log including the cell statistics |
| `netlist.v` | synthesized gate-level netlist |
| `schematic_rtl.png` | word-level schematic (after `proc; opt`) |
| `schematic_gates.png` | gate-level schematic (after `synth`) |
| `run.sh` | runs everything below in one go |

## Results

**Simulation**: all 4,096 combinations of opcode, a and b match the reference model.
```
Tests run : 4096
Mismatches: 0
PASS: all 4096 cases correct
```

**Synthesis** (`yosys -p "read_verilog design.v; synth -top alu4; stat"`, Yosys 0.33): **148 cells**.

| Cell | Count |
|------|-------|
| $_ANDNOT_ | 61 |
| $_OR_ | 36 |
| $_NOR_ | 12 |
| $_XOR_ | 11 |
| $_ORNOT_ | 10 |
| $_NAND_ | 8 |
| $_AND_ | 6 |
| $_NOT_ | 3 |
| $_XNOR_ | 1 |
| **Total** | **148** |

- 0 processes and no latch cells, so the `always @(*)` block is fully combinational (every output is assigned a default).
- Yosys check pass: 0 problems.
- The cell count can differ a little between Yosys versions.

**Post-synthesis check**: the same testbench run on `netlist.v` also gives `PASS: all 4096 cases correct`, so the synthesized gates behave like the RTL.

## Schematic
Word-level view, showing the adders, comparators for opcode decode, and the output multiplexers:

![RTL schematic](schematic_rtl.png)

The gate-level view after synthesis is in `schematic_gates.png`.

## How to run
Needs `iverilog`, `yosys` and `graphviz`:
```
sudo apt install iverilog yosys graphviz     # Ubuntu / WSL
./run.sh
```
Or step by step:
```
iverilog -g2012 -o sim design.v tb.v && vvp sim
yosys -p "read_verilog design.v; synth -top alu4; stat" | tee synth_report.txt
```

## Demo video
(add your video link here)
