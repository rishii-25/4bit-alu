// 4-bit ALU with Zero, Carry and Overflow flags
//
// opcode  operation
//  000    ADD   y = a + b
//  001    SUB   y = a - b   (two's complement: a + ~b + 1)
//  010    AND   y = a & b
//  011    OR    y = a | b
//  100    XOR   y = a ^ b
//  101    SHL   y = a << 1  (logical shift left by 1)
//  110    SHR   y = a >> 1  (logical shift right by 1)
//  111    NOT   y = ~a
//
// Flags
//  zero     : y == 0
//  carry    : ADD  -> carry out of bit 3
//             SUB  -> carry out of a + ~b + 1 (1 means NO borrow, i.e. a >= b)
//             SHL  -> bit shifted out (a[3]),  SHR -> bit shifted out (a[0])
//             others -> 0
//  overflow : signed overflow, only for ADD and SUB, else 0
module alu4 (
    input      [3:0] a, b,
    input      [2:0] opcode,
    output reg [3:0] y,
    output           zero,
    output reg       carry,
    output reg       overflow
);
    // 5-bit results so bit 4 holds the carry out
    wire [4:0] add_res = {1'b0, a} + {1'b0, b};
    wire [4:0] sub_res = {1'b0, a} + {1'b0, ~b} + 5'd1;

    always @(*) begin
        // defaults: avoid latches
        y        = 4'b0000;
        carry    = 1'b0;
        overflow = 1'b0;

        case (opcode)
            3'b000: begin  // ADD
                y        = add_res[3:0];
                carry    = add_res[4];
                overflow = (a[3] == b[3]) && (y[3] != a[3]);
            end
            3'b001: begin  // SUB
                y        = sub_res[3:0];
                carry    = sub_res[4];
                overflow = (a[3] != b[3]) && (y[3] != a[3]);
            end
            3'b010: y = a & b;           // AND
            3'b011: y = a | b;           // OR
            3'b100: y = a ^ b;           // XOR
            3'b101: begin                // SHL
                y     = {a[2:0], 1'b0};
                carry = a[3];
            end
            3'b110: begin                // SHR
                y     = {1'b0, a[3:1]};
                carry = a[0];
            end
            3'b111: y = ~a;              // NOT
            default: y = 4'b0000;
        endcase
    end

    assign zero = (y == 4'b0000);
endmodule
