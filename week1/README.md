# Week 1: 1-bit Full Adder and 4-bit Ripple-Carry Adder

## Files
- `design.v`: `full_adder` and `ripple_carry_adder4` modules
- `tb.v`: exhaustive self-checking testbench
- `waveform.png`: waveform screenshot from EPWave

## What I built
- **full_adder**: `sum = a ^ b ^ cin`, `cout = (a & b) | (cin & (a ^ b))`
- **ripple_carry_adder4**: four full adders chained. Each stage's `cout` is wired to the next stage's `cin` through the internal wire `c[3:1]`.

## Verification
The testbench tests every input combination and compares the DUT output with Verilog's `+` operator:
- 1-bit full adder: all 8 combinations
- 4-bit adder: 16 x 16 x 2 = 512 combinations (a, b, cin)

Result: `PASS: 8 full-adder + 512 ripple-carry combinations correct`

## How to run
```
iverilog -g2012 -o sim design.v tb.v
vvp sim
gtkwave dump.vcd
```
Also run on EDA Playground with Icarus Verilog 12.0 and EPWave.

## Waveform
`a` steps from 0 to F in order while `b` and `cin` cycle faster, so every combination appears. `cout` goes high whenever `a + b + cin >= 16`.

## Carry propagation
- Stage N needs the carry from stage N-1 before its `sum` and `cout` are final, so the carry travels from bit 0 up to bit 3.
- Worst case is `1111 + 0001`: the carry ripples through all four stages.
- Delay grows linearly with the number of bits (about N x one full-adder carry delay). This is why wider adders use carry-lookahead.
- In this RTL the `assign` statements have zero delay, so the ripple is not visible as separate steps in the simulation. It is a property of the hardware structure.
