// ===========================================================================
// LAB 02 — Propagation delay, critical path, and glitches
//
//     toolbox run -c dsd make lab02
//     toolbox run -c dsd make wave-lab02      <- then LOOK at it
//
// This is the exact circuit from the textbook: DDCA 1st ed. Figure 2.75
// (section 2.9.2 "Glitches", p. 88), whose minimised equation is
//
//     Y = ~A & ~B  |  B & C
//
// The equation is correct AND minimal. The circuit still produces a wrong
// answer for a moment. Nothing is broken -- this is what real gates do.
//
// Gate delays: the book's Table 2.7 (p. 88) lists NOT = 30 ps, 2-input
// AND = 60 ps. Delays below are in picoseconds to match.
//
// Companion lesson: lessons/06_boolean_algebra_kmaps.md section 6
// ===========================================================================
`timescale 1ps/1ps

/* verilator lint_off DECLFILENAME */

// ---------------------------------------------------------------------------
// The circuit, built from individual gates so each delay is explicit.
// A fast OR (20 ps) and a slow OR (90 ps) share the same inputs, so you can
// watch one gate show the glitch and the other erase it.
// ---------------------------------------------------------------------------
module glitch_circuit (
    input  logic a, b, c,
    output logic y_fast,     // OR gate with 20 ps delay
    output logic y_slow,     // OR gate with 90 ps delay
    output logic nb, n1, n2  // internal nodes, exposed so you can trace them
);
    assign #30 nb = ~b;          // NOT gate on B          30 ps
    assign #60 n1 = ~a & nb;     // AND gate: ~a & ~b      60 ps
    assign #60 n2 = b & c;       // AND gate: b & c        60 ps

    assign #20 y_fast = n1 | n2; // OR       20 ps
    assign #90 y_slow = n1 | n2; // OR       90 ps
    // A also needs an inverter, but A is held constant in this experiment,
    // so its delay never matters. Only paths from a CHANGING input count.
endmodule

/* verilator lint_on DECLFILENAME */

module lab02_glitch_timing;

    logic a, b, c;
    logic y_fast, y_slow, nb, n1, n2;

    glitch_circuit dut (.*);

    initial begin
        $dumpfile("lab02_glitch_timing.vcd");
        $dumpvars(0, lab02_glitch_timing);

        $display("");
        $display("  Circuit: Y = ~A&~B | B&C     (DDCA Figure 2.75)");
        $display("  Delays : NOT 30ps, AND 60ps, fast OR 20ps, slow OR 90ps");
        $display("");

        // Hold A=0, C=1. Start with B=1, let everything settle.
        a = 1'b0; b = 1'b1; c = 1'b1;
        #500;

        $display("  Before: A=%b B=%b C=%b -> Y = ~0&~1 | 1&1 = 0 | 1 = 1", a, b, c);
        $display("          y_fast=%b y_slow=%b   (settled, correct)", y_fast, y_slow);
        $display("");
        $display("  Now B falls 1 -> 0. Algebra says Y stays 1:");
        $display("          after:  Y = ~0&~0 | 0&1 = 1 | 0 = 1");
        $display("  Watch what the gates actually do (t = 0 is the B edge):");
        $display("");
        $display("      time(ps)  B  nb  n1  n2  y_fast  y_slow");

        // Print a snapshot every 10 ps across the interesting window.
        b = 1'b0;                               // the single input transition
        for (int t = 0; t <= 200; t += 10) begin
            $display("      %8d  %b   %b   %b   %b     %b       %b",
                     t, b, nb, n1, n2, y_fast, y_slow);
            #10;
        end

        #500;
        $display("");
        $display("  Settled again: y_fast=%b y_slow=%b   (both correct)", y_fast, y_slow);
        $display("");
        $display("  WHAT HAPPENED");
        $display("  -------------");
        $display("  Two paths race from B to Y:");
        $display("    short path  B -> AND(B&C) -> OR          =  60 + or");
        $display("    long path   B -> NOT -> AND(~A&~B) -> OR = 30+60 + or");
        $display("  The term holding Y high (B&C) dies at 60 ps. The term that");
        $display("  should take over (~A&~B) does not arrive until 90 ps.");
        $display("  For 30 ps NEITHER term is 1, so Y dips. That dip is a GLITCH");
        $display("  (also called a static-1 hazard).");
        $display("");
        $display("  Why y_slow never shows it: a gate cannot output a pulse");
        $display("  shorter than its own delay. The 90 ps OR is too sluggish to");
        $display("  reproduce a 30 ps dip, so it filters it out. This is called");
        $display("  inertial delay, and it is why the book says glitches usually");
        $display("  do not cause problems.");
        $display("");
        $display("  Why you can ignore glitches in THIS course: every design from");
        $display("  Exercise 04 on is synchronous. Combinational output is only");
        $display("  read at a clock edge, long after it has settled. Glitches");
        $display("  happen between edges, where nobody is looking.");
        $display("");
        $display("  Now run:  toolbox run -c dsd make wave-lab02");
        $display("  Add b, n1, n2, y_fast, y_slow. Zoom into t=500000..500200.");
        $display("  You will SEE the notch in y_fast and its absence in y_slow.");
        $display("");

        $finish;
    end

endmodule
