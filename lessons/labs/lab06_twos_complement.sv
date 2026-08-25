// ===========================================================================
// LAB 06 — Two's complement: carry and overflow are NOT the same flag
//
//     toolbox run -c dsd make lab06
//
// Exercise 03 asks your ALU for a Carry flag AND an Overflow flag. Most people
// assume they are two names for the same event. They are completely
// independent: this lab shows all four combinations happening for real.
//
// Everything here is done in the testbench with $display, because this lab is
// about what the BITS MEAN. You build the actual adder hardware in Exercise 03.
//
// Companion lesson: lessons/08_numbers_and_arithmetic.md
// Book: DDCA 1st ed. section 1.4.5 "Binary Addition" (p. 14),
//       section 1.4.6 "Signed Binary Numbers" (p. 15),
//       Examples 1.10 and 1.11 (p. 16-17), section 5.2.2 "Subtraction" (p. 240)
// ===========================================================================
`timescale 1ns/1ps

module lab06_twos_complement;

    localparam int N = 4;      // 4 bits: unsigned 0..15, signed -8..+7

    logic [N-1:0] a, b;
    logic [N:0]   wide;        // N+1 bits so the carry has somewhere to land
    logic [N-1:0] sum;
    logic         carry, overflow, zero;

    // Report one addition from every angle at once.
    task automatic show_add(input logic [N-1:0] aa, bb, input string note);
        a = aa;
        b = bb;
        wide     = {1'b0, aa} + {1'b0, bb};
        sum      = wide[N-1:0];
        carry    = wide[N];
        zero     = (sum == '0);
        // Signed overflow: two positives made a negative, or two negatives
        // made a positive. The sign bit is the top bit.
        overflow = (~aa[N-1] & ~bb[N-1] &  sum[N-1])
                 | ( aa[N-1] &  bb[N-1] & ~sum[N-1]);
        #1;
        $display("   %b + %b = %b | %2d + %2d = %2d %s | %3d + %3d = %3d %s | C=%b V=%b Z=%b  %s",
                 a, b, sum,
                 a, b, sum, carry ? "BAD " : "ok  ",
                 $signed(a), $signed(b), $signed(sum), overflow ? "BAD " : "ok  ",
                 carry, overflow, zero, note);
    endtask

    initial begin
        $dumpfile("lab06_twos_complement.vcd");
        $dumpvars(0, lab06_twos_complement);

        $display("");
        $display("=====================================================");
        $display(" PART 1 - the same bits are two different numbers");
        $display("=====================================================");
        $display("  A 4-bit pattern has no sign. YOU choose how to read it.");
        $display("");
        $display("   bits | as unsigned | as signed (two's complement)");
        $display("   -----+-------------+-----------------------------");
        for (int i = 0; i < 16; i++) begin
            logic [3:0] v;
            v = 4'(i);
            $display("   %b |     %2d      |            %3d", v, v, $signed(v));
        end
        $display("");
        $display("  Unsigned: every bit has weight +2^k, so range is 0..15.");
        $display("  Signed  : the TOP bit alone has weight -2^(N-1) = -8, the");
        $display("            rest stay positive, so range is -8..+7.");
        $display("  Only the top bit's weight changes sign. That one change is");
        $display("  the whole two's complement system.");

        $display("");
        $display("=====================================================");
        $display(" PART 2 - negating a number (DDCA Example 1.10)");
        $display("=====================================================");
        $display("  Recipe: invert every bit, then add 1.");
        $display("");
        $display("   x  | bits | ~bits | ~bits+1 | reads as");
        $display("   ---+------+-------+---------+---------");
        for (int i = 1; i <= 5; i++) begin
            logic [3:0] v, inv, neg;
            v   = 4'(i);
            inv = ~v;
            neg = inv + 4'd1;
            $display("   %2d | %b | %b  | %b   |   %3d", i, v, inv, neg, $signed(neg));
        end
        $display("");
        $display("  Why that recipe works: ~x + x is all-ones, which IS -1 in");
        $display("  two's complement. So ~x = -1 - x, and ~x + 1 = -x. Done.");

        $display("");
        $display("=====================================================");
        $display(" PART 3 - one adder serves both worlds");
        $display("=====================================================");
        $display("  The SAME bit-level addition is correct for unsigned and for");
        $display("  signed numbers. That is why two's complement won: the");
        $display("  hardware does not need to know which kind you meant.");
        $display("");
        $display("   bits: a + b = sum  | unsigned (0..15)  | signed (-8..+7)      | flags");
        $display("   -------------------+-------------------+----------------------+------");
        show_add(4'd3,  4'd4,  "both views fine");
        show_add(4'd7,  4'd1,  "SIGNED broke, unsigned fine");
        show_add(4'd15, 4'd1,  "UNSIGNED broke, signed fine");
        show_add(4'd8,  4'd8,  "BOTH broke");
        show_add(4'd12, 4'd5,  "unsigned broke only");

        $display("");
        $display("  READ THE FLAG COLUMNS. All four combinations occur:");
        $display("    C=0 V=0   3 + 4       both answers right");
        $display("    C=0 V=1   7 + 1       unsigned 8 is right, signed -8 is wrong");
        $display("    C=1 V=0   15 + 1      unsigned 0 is wrong, signed 0 is right");
        $display("    C=1 V=1   8 + 8       both wrong");
        $display("");
        $display("  So:");
        $display("    CARRY    = the UNSIGNED answer did not fit. It is simply");
        $display("               bit N of the result: the column that fell off.");
        $display("    OVERFLOW = the SIGNED answer did not fit. Detected when");
        $display("               two same-signed inputs produce the other sign.");
        $display("  Two questions, two flags. Your ALU reports both and lets the");
        $display("  reader decide which one they care about.");

        $display("");
        $display("=====================================================");
        $display(" PART 4 - subtraction is addition in disguise");
        $display("=====================================================");
        $display("  A - B  ==  A + (-B)  ==  A + ~B + 1");
        $display("  So a subtractor is just an adder with B inverted and a 1");
        $display("  fed into the carry-in. No second circuit needed.");
        $display("");
        $display("   A - B     | via A + ~B + 1 | signed result | carry-out | check");
        $display("   ----------+----------------+---------------+-----------+------");
        for (int i = 0; i < 4; i++) begin
            logic [3:0] aa, bb, res;
            logic [4:0] w;
            int         got, want;
            case (i)
                0: begin aa = 4'd7; bb = 4'd3; end
                1: begin aa = 4'd3; bb = 4'd5; end
                2: begin aa = 4'd0; bb = 4'd1; end
                default: begin aa = 4'd5; bb = 4'd5; end
            endcase
            w    = {1'b0, aa} + {1'b0, ~bb} + 5'd1;
            res  = w[3:0];
            got  = int'($signed(res));
            want = int'(aa) - int'(bb);
            $display("   %2d - %2d   |    %b       |     %3d       |     %b     | %s",
                     aa, bb, res, got, w[4],
                     (got == want) ? "correct" : "MISMATCH");
        end
        $display("");
        $display("  That carry-out column is the BORROW, inverted: carry-out = 1");
        $display("  means A was big enough and no borrow was needed. This is why");
        $display("  a subtractor and an adder are the same box with one control");
        $display("  bit -- exactly what your Exercise 03 ALU will do for SUB.");

        $display("");
        $display("=====================================================");
        $display(" PART 5 - the shift trap (>> vs >>>)");
        $display("=====================================================");
        $display("  Shifting right by 1 should halve a number. Which shift you");
        $display("  use decides whether that stays true for negatives.");
        $display("");
        $display("   value | bits | >> 1  (logical) | >>> 1 (arithmetic)");
        $display("   ------+------+-----------------+-------------------");
        for (int i = 0; i < 3; i++) begin
            logic signed [3:0] v;
            case (i)
                0: v = 4'sd6;
                1: v = -4'sd6;
                default: v = -4'sd2;
            endcase
            $display("    %3d  | %b |  %b = %3d    |  %b = %3d",
                     v, v, v >> 1, $signed(v >> 1), v >>> 1, $signed(v >>> 1));
        end
        $display("");
        $display("  >>  shifts a 0 in from the left, destroying the sign bit.");
        $display("  >>> copies the existing sign bit, preserving the sign.");
        $display("  Use >>> for signed values, >> for unsigned. Getting this");
        $display("  wrong turns -6/2 into +5.");

        $display("");
        $display("=====================================================");
        $display(" WHY THIS MATTERS OUTSIDE CLASS");
        $display("=====================================================");
        $display("  In 1996 Ariane 5 flight 501 was destroyed 40 seconds after");
        $display("  launch. Cause: a value overflowed a 16-bit range in the");
        $display("  guidance computer. The code was fine on Ariane 4, whose");
        $display("  engine produced smaller numbers. Cost: about $7 billion.");
        $display("  (DDCA tells this story next to Example 1.9, p. 16.)");
        $display("  Overflow flags exist so software can notice. Wire them up.");
        $display("");

        $finish;
    end

endmodule
