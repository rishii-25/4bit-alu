// Exhaustive self-checking testbench for alu4
// 8 opcodes x 16 x 16 = 2048 cases, checked against a behavioural reference model
module tb;
    reg  [3:0] a, b;
    reg  [2:0] opcode;
    wire [3:0] y;
    wire       zero, carry, overflow;

    reg  [3:0] exp_y;
    reg        exp_zero, exp_carry, exp_ovf;
    integer    sa, sb, sres;       // signed values for the overflow check
    integer    op, i, j, errors, tests;

    alu4 dut (.a(a), .b(b), .opcode(opcode), .y(y),
              .zero(zero), .carry(carry), .overflow(overflow));

    // Reference model: written differently from the RTL on purpose
    task compute_expected;
        begin
            exp_carry = 0;
            exp_ovf   = 0;
            sa = $signed(a);
            sb = $signed(b);
            case (opcode)
                3'b000: begin
                    exp_y     = a + b;
                    exp_carry = ((a + b) > 15);
                    sres      = sa + sb;
                    exp_ovf   = (sres > 7) || (sres < -8);
                end
                3'b001: begin
                    exp_y     = a - b;
                    exp_carry = (a >= b);          // no borrow
                    sres      = sa - sb;
                    exp_ovf   = (sres > 7) || (sres < -8);
                end
                3'b010: exp_y = a & b;
                3'b011: exp_y = a | b;
                3'b100: exp_y = a ^ b;
                3'b101: begin exp_y = a << 1; exp_carry = a[3]; end
                3'b110: begin exp_y = a >> 1; exp_carry = a[0]; end
                3'b111: exp_y = ~a;
            endcase
            exp_zero = (exp_y == 0);
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb);
        errors = 0;
        tests  = 0;

        for (op = 0; op < 8; op = op + 1)
            for (i = 0; i < 16; i = i + 1)
                for (j = 0; j < 16; j = j + 1) begin
                    opcode = op; a = i; b = j;
                    #1;
                    compute_expected;
                    tests = tests + 1;
                    if (y !== exp_y || zero !== exp_zero ||
                        carry !== exp_carry || overflow !== exp_ovf) begin
                        errors = errors + 1;
                        $display("FAIL op=%b a=%0d b=%0d | y=%0d z=%b c=%b v=%b | exp y=%0d z=%b c=%b v=%b",
                                 opcode, a, b, y, zero, carry, overflow,
                                 exp_y, exp_zero, exp_carry, exp_ovf);
                    end
                end

        if (errors == 0) $display("PASS: all %0d ALU test cases correct", tests);
        else             $display("FAIL: %0d of %0d cases wrong", errors, tests);
        $finish;
    end
endmodule
