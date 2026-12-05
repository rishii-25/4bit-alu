// Week 3: exhaustive self-checking testbench for alu4
// Loops over all 4,096 combinations of {opcode[3:0], a[3:0], b[3:0]},
// compares every output with a reference model, counts mismatches,
// and finishes with PASS or FAIL.
module tb;
    // DUT connections
    reg  [3:0] a, b;
    reg  [3:0] opcode;
    wire [3:0] y;
    wire       zero, carry, overflow;

    // Reference model outputs
    reg  [3:0] exp_y;
    reg        exp_zero, exp_carry, exp_ovf;

    // Helpers and counters
    integer sa, sb, sres;            // signed copies for the overflow check
    integer idx;                     // 0..4095: packs {opcode, a, b}
    integer errors, tests;

    alu4 dut (.a(a), .b(b), .opcode(opcode), .y(y),
              .zero(zero), .carry(carry), .overflow(overflow));

    // ---------------- Reference model ----------------
    // Written with integers/behavioural operators, not the RTL's
    // 5-bit add trick, so a mistake in one is unlikely to repeat in the other.
    task compute_expected;
        begin
            exp_y     = 4'd0;
            exp_carry = 1'b0;
            exp_ovf   = 1'b0;
            sa = $signed(a);
            sb = $signed(b);
            case (opcode)
                4'd0: begin                              // ADD
                    exp_y     = a + b;
                    exp_carry = ((a + b) > 15);
                    sres      = sa + sb;
                    exp_ovf   = (sres > 7) || (sres < -8);
                end
                4'd1: begin                              // SUB
                    exp_y     = a - b;
                    exp_carry = (a >= b);                // 1 = no borrow
                    sres      = sa - sb;
                    exp_ovf   = (sres > 7) || (sres < -8);
                end
                4'd2: exp_y = a & b;                     // AND
                4'd3: exp_y = a | b;                     // OR
                4'd4: exp_y = a ^ b;                     // XOR
                4'd5: begin exp_y = a << 1; exp_carry = a[3]; end   // SHL
                4'd6: begin exp_y = a >> 1; exp_carry = a[0]; end   // SHR
                4'd7: exp_y = ~a;                        // NOT
                default: exp_y = 4'd0;                   // 8-15 reserved
            endcase
            exp_zero = (exp_y == 4'd0);
        end
    endtask

    // ---------------- Test loop ----------------
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb);
        errors = 0;
        tests  = 0;

        for (idx = 0; idx < 4096; idx = idx + 1) begin
            {opcode, a, b} = idx[11:0];
            #1;                                  // let combinational outputs settle
            compute_expected;
            tests = tests + 1;

            // !== also catches X/Z on any output
            if (y !== exp_y || zero !== exp_zero ||
                carry !== exp_carry || overflow !== exp_ovf) begin
                errors = errors + 1;
                if (errors <= 20)                // keep the log readable
                    $display("MISMATCH op=%0d a=%0d b=%0d | got y=%0d z=%b c=%b v=%b | exp y=%0d z=%b c=%b v=%b",
                             opcode, a, b, y, zero, carry, overflow,
                             exp_y, exp_zero, exp_carry, exp_ovf);
            end
        end

        $display("----------------------------------------");
        $display("Tests run : %0d", tests);
        $display("Mismatches: %0d", errors);
        if (errors == 0) $display("PASS: all %0d cases correct", tests);
        else             $display("FAIL: %0d mismatches", errors);
        $finish;
    end
endmodule
