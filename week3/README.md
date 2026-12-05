# Week 3: Exhaustive Self-Checking Testbench for the 4-bit ALU

## Files
- `design.v`: the `alu4` module (see note on the opcode below)
- `tb.v`: testbench with a reference model, exhaustive loop, mismatch counter and PASS/FAIL
- `sim_output.txt`: the simulation log

## What the testbench does
1. **Reference model** (`compute_expected` task): computes the expected `y`, `zero`, `carry` and `overflow` for each opcode using plain integer arithmetic. It is written differently from the RTL (the RTL uses a 5-bit add; the model uses signed integers and comparisons such as `a >= b` for the subtract carry), so one mistake is unlikely to appear in both.
2. **Exhaustive loop**: one counter `idx` from 0 to 4095 is split into `{opcode[3:0], a[3:0], b[3:0]}`, giving 16 x 16 x 16 = **4,096 combinations**.
3. **Compare**: after each input change it waits `#1`, then compares all four outputs with `!==` so X/Z values count as failures too.
4. **Count and report**: it counts mismatches, prints the first 20 in detail, and ends with `PASS` or `FAIL`.

## Result
```
Tests run : 4096
Mismatches: 0
PASS: all 4096 cases correct
```

## Opcode width
The Week 2 ALU used a 3-bit opcode (8 operations, 2,048 combinations). To cover the 4,096 combinations in this task, the opcode is widened to 4 bits. Opcodes 0 to 7 behave exactly as in Week 2. Opcodes 8 to 15 are reserved and give `y = 0` with `carry = 0`, `overflow = 0` and `zero = 1`, and the testbench checks that too.

## Bugs found
The final design had no mismatches. To check that the testbench really catches errors, I injected one bug at a time into a copy of the design and re-ran it. Every one was detected:

| Injected bug | Result |
|--------------|--------|
| SUB overflow uses the ADD sign rule | FAIL, 128 mismatches |
| SUB carry inverted | FAIL, 256 mismatches |
| SHR arithmetic instead of logical | FAIL, 128 mismatches |
| SHL carry takes the wrong bit | FAIL, 128 mismatches |
| XOR replaced with OR | FAIL, 175 mismatches |
| Zero flag compares y to 1 | FAIL, 2384 mismatches |
| Reserved opcode returns `a` | FAIL, 1920 mismatches |
| ADD overflow never set | FAIL, 64 mismatches |

## How to run
```
iverilog -g2012 -o sim design.v tb.v
vvp sim
```
