# Week 2: 4-bit ALU in Verilog

## Files
- `design.v`: `alu4` module
- `tb.v`: exhaustive self-checking testbench
- `block_diagram.png`: ALU block diagram
- `waveform.png`: (add your EPWave screenshot here)

## Interface
| Port | Dir | Width | Meaning |
|------|-----|-------|---------|
| a, b | in | 4 | operands |
| opcode | in | 3 | selects the operation |
| y | out | 4 | result |
| zero | out | 1 | 1 when y == 0 |
| carry | out | 1 | carry out (see below) |
| overflow | out | 1 | signed overflow (ADD, SUB only) |

## Opcodes
| opcode | op | result |
|--------|----|--------|
| 000 | ADD | a + b |
| 001 | SUB | a - b, computed as a + ~b + 1 (two's complement) |
| 010 | AND | a & b |
| 011 | OR  | a \| b |
| 100 | XOR | a ^ b |
| 101 | SHL | a << 1 (logical) |
| 110 | SHR | a >> 1 (logical) |
| 111 | NOT | ~a |

## Flags
- **Zero**: set when the result `y` is 0.
- **Carry**: ADD: carry out of bit 3. SUB: carry out of `a + ~b + 1`, which is 1 when there is no borrow (a >= b). SHL: the bit shifted out (a[3]). SHR: the bit shifted out (a[0]). Logic ops: 0.
- **Overflow** (signed): ADD overflows when a and b have the same sign but y has a different sign. SUB overflows when a and b have different signs and y's sign differs from a's. Other ops: 0.

## Design notes
- Subtraction reuses the adder: `a - b = a + ~b + 1`.
- A 5-bit intermediate result holds the carry out in bit 4.
- The `case` statement selects the operation from the opcode. Defaults are assigned at the top of the `always @(*)` block so no latches are inferred.

## Verification
The testbench tries every opcode with every a and b: 8 x 16 x 16 = 2048 cases. Each is compared with a reference model written differently from the RTL (using signed integers for the overflow check). Result: `PASS: all 2048 ALU test cases correct`.

## How to run
```
iverilog -g2012 -o sim design.v tb.v
vvp sim
gtkwave dump.vcd
```
