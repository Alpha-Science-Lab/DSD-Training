// ===========================================================================
// LAB 05 — Proving a Boolean simplification is correct
//
//     toolbox run -c dsd make lab05
//
// You will simplify equations by hand for the rest of this course. This lab
// gives you the tool that tells you whether your hand-simplification was
// right: build both versions, feed EVERY possible input to both, compare.
// For a circuit with few inputs that is not a sample, it is a PROOF.
//
// The technique is called exhaustive equivalence checking. Professionals run
// the same idea with formal tools on circuits far too big to enumerate.
//
// Companion lesson: lessons/06_boolean_algebra_kmaps.md
// Book: DDCA 1st ed. section 2.2 "Boolean Equations" (p. 54),
//       section 2.3.5 "Simplifying Equations" (p. 61),
//       section 2.7 "Karnaugh Maps" (p. 71)
// ===========================================================================
`timescale 1ns/1ps

/* verilator lint_off DECLFILENAME */

// ---------------------------------------------------------------------------
// FUNCTION UNDER STUDY: majority-of-three.
// Output 1 when two or more of the three inputs are 1. (A voting circuit --
// real spacecraft use this to survive a failed sensor.)
//
// Truth table, with each row that outputs 1 written as a minterm:
//
//   A B C | Y |  minterm
//   ------+---+-----------
//   0 0 0 | 0 |
//   0 0 1 | 0 |
//   0 1 0 | 0 |
//   0 1 1 | 1 |  ~A &  B &  C
//   1 0 0 | 0 |
//   1 0 1 | 1 |   A & ~B &  C
//   1 1 0 | 1 |   A &  B & ~C
//   1 1 1 | 1 |   A &  B &  C
// ---------------------------------------------------------------------------

// Version 1: straight from the truth table. OR together every minterm.
// Always correct, never minimal. 4 AND gates of 3 inputs + 1 OR of 4 inputs.
module majority_sop (
    input  logic a, b, c,
    output logic y
);
    assign y = (~a &  b &  c)
             | ( a & ~b &  c)
             | ( a &  b & ~c)
             | ( a &  b &  c);
endmodule

// Version 2: minimised with a Karnaugh map.
//
//          AB
//        00  01  11  10
//   C=0   0   0   1   0
//   C=1   0   1   1   1
//
// Three pairs of adjacent 1s, each pair dropping one variable:
//   AB=11 column (both C)   -> A & B
//   C=1,A=1 (B both values) -> A & C
//   C=1,B=1 (A both values) -> B & C
// 3 AND gates of 2 inputs + 1 OR of 3 inputs. Smaller and faster.
module majority_minimized (
    input  logic a, b, c,
    output logic y
);
    assign y = (a & b) | (a & c) | (b & c);
endmodule

// Version 3: a simplification that FEELS right and is not.
// "Two or more are 1... so A&B, or C is set." Plausible. Wrong.
module majority_wrong (
    input  logic a, b, c,
    output logic y
);
    assign y = (a & b) | c;
endmodule

/* verilator lint_on DECLFILENAME */

module lab05_kmap_equivalence;

    logic a, b, c;
    logic y_sop, y_min, y_bad;

    int mismatch_min = 0;
    int mismatch_bad = 0;
    int ones = 0;

    majority_sop       u_sop (.a, .b, .c, .y(y_sop));
    majority_minimized u_min (.a, .b, .c, .y(y_min));
    majority_wrong     u_bad (.a, .b, .c, .y(y_bad));

    initial begin
        $dumpfile("lab05_kmap_equivalence.vcd");
        $dumpvars(0, lab05_kmap_equivalence);

        $display("");
        $display("  MAJORITY-OF-THREE, three different equations, all 8 inputs.");
        $display("");
        $display("   A B C | expect | SoP | K-map | 'AB+C' | notes");
        $display("   ------+--------+-----+-------+--------+------");

        for (int i = 0; i < 8; i++) begin
            logic expect_y;

            {a, b, c} = 3'(i);
            #1;

            // Independent reference model: count the 1s and compare to 2.
            // Written a completely different way from the RTL on purpose --
            // if you compute the expected value the same way as the design,
            // a shared misunderstanding passes the test.
            expect_y = (($countones({a, b, c})) >= 2);

            if (y_min !== expect_y) mismatch_min++;
            if (y_bad !== expect_y) mismatch_bad++;
            if (expect_y) ones++;

            $display("   %b %b %b |   %b    |  %b  |   %b   |   %b    | %s",
                     a, b, c, expect_y, y_sop, y_min, y_bad,
                     (y_bad !== expect_y) ? "<-- 'AB+C' is WRONG here" : "");
        end

        $display("");
        $display("  RESULTS");
        $display("  -------");
        $display("    truth table has %0d rows that output 1", ones);
        $display("    K-map version   : %0d mismatches out of 8", mismatch_min);
        $display("    'AB+C' version  : %0d mismatches out of 8", mismatch_bad);
        $display("");

        if (mismatch_min == 0)
            $display("  PROVEN: the K-map form is identical to the truth-table form.");
        else
            $display("  The K-map form differs -- the minimisation was wrong.");

        if (mismatch_bad != 0)
            $display("  CAUGHT: 'AB+C' looked reasonable and is not the same circuit.");

        $display("");
        $display("  WHY THIS IS A PROOF AND NOT A TEST");
        $display("  ----------------------------------");
        $display("  3 inputs means 2^3 = 8 possible input combinations, and we");
        $display("  tried all 8. There is no 9th case hiding. For combinational");
        $display("  logic with a handful of inputs, exhaustive testing is total.");
        $display("  Exercise 01 does the same thing: 2 inputs = 4 combinations,");
        $display("  all four checked, so those 7 gates are proven correct.");
        $display("");
        $display("  WHY MINIMISE AT ALL");
        $display("  -------------------");
        $display("    SoP form  : 4 three-input ANDs + 1 four-input OR  = 12 literals");
        $display("    K-map form: 3 two-input ANDs   + 1 three-input OR =  6 literals");
        $display("  Half the gates: less silicon, less power, shorter critical");
        $display("  path. Synthesis tools do this automatically now, but you must");
        $display("  read a K-map to understand what the tool did and to spot the");
        $display("  cases it cannot help with.");
        $display("");
        $display("  THE HABIT TO STEAL");
        $display("  ------------------");
        $display("  Whenever you rewrite an expression 'to clean it up', keep the");
        $display("  old version, instantiate both, and sweep every input. If the");
        $display("  mismatch count is not 0, your cleanup changed the circuit.");
        $display("");

        $finish;
    end

endmodule
