// Exhaustive self-checking testbench for the 4-bit ripple-carry adder
// and a separate exhaustive check of the 1-bit full adder.
module tb;
    reg  [3:0] a, b;
    reg        cin;
    wire [3:0] sum;
    wire       cout;
    reg  [4:0] expected;
    integer i, j, k, errors;

    // 1-bit full adder check
    reg  fa_a, fa_b, fa_cin;
    wire fa_sum, fa_cout;
    integer n;

    ripple_carry_adder4 dut (.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));
    full_adder fa_dut (.a(fa_a), .b(fa_b), .cin(fa_cin), .sum(fa_sum), .cout(fa_cout));

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb);
        errors = 0;

        // ---- 1-bit full adder: all 8 combinations ----
        for (n = 0; n < 8; n = n + 1) begin
            {fa_a, fa_b, fa_cin} = n;
            #1;
            if ({fa_cout, fa_sum} !== fa_a + fa_b + fa_cin) begin
                errors = errors + 1;
                $display("FAIL full_adder a=%b b=%b cin=%b -> cout=%b sum=%b",
                         fa_a, fa_b, fa_cin, fa_cout, fa_sum);
            end
        end

        // ---- 4-bit ripple-carry adder: all 512 combinations ----
        for (i = 0; i < 16; i = i + 1)
            for (j = 0; j < 16; j = j + 1)
                for (k = 0; k < 2; k = k + 1) begin
                    a = i; b = j; cin = k;
                    #1;                          // let outputs settle
                    expected = a + b + cin;      // 5 bits holds the carry
                    if ({cout, sum} !== expected) begin
                        errors = errors + 1;
                        $display("FAIL a=%0d b=%0d cin=%0d -> got %0d, expected %0d",
                                 a, b, cin, {cout, sum}, expected);
                    end
                end

        if (errors == 0) $display("PASS: 8 full-adder + 512 ripple-carry combinations correct");
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule
