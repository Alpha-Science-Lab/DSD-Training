// ===========================================================================
// LAB 07 — Latch vs flip-flop: level-sensitive vs edge-triggered
//
//     toolbox run -c dsd make lab07
//     toolbox run -c dsd make wave-lab07     <- this one is best seen as waves
//
// Both store one bit. They are not interchangeable, and the difference is the
// reason every design in this course is built from flip-flops only.
//
// Companion lesson: lessons/07_sequential_fsm_theory.md section 1
// Book: DDCA 1st ed. section 3.2.2 "D Latch" (p. 107),
//       section 3.2.3 "D Flip-Flop" (p. 108),
//       section 3.2.8 "Putting It All Together" (p. 112) has the timing
//       diagram this lab reproduces
// ===========================================================================
`timescale 1ns/1ps

/* verilator lint_off DECLFILENAME */

// A D latch. While clk is HIGH it is TRANSPARENT: q follows d continuously,
// like a window that is open. When clk goes LOW the window shuts and q freezes.
// `always_latch` tells the tools "yes, I meant to build memory here", so you
// get no LATCH warning -- unlike the accident in lab04.
module d_latch (
    input  logic clk, d,
    output logic q
);
    always_latch begin
        if (clk) q = d;
        // No `else` on purpose: that omission IS the memory. Verilator wants
        // `=` here rather than `<=`, because a latch is level-sensitive and so
        // behaves like combinational logic that happens to remember.
    end
endmodule

// A D flip-flop. It looks at d only at the instant clk rises, then ignores it
// completely for the rest of the cycle. A camera shutter, not a window.
module d_flipflop (
    input  logic clk, d,
    output logic q
);
    always_ff @(posedge clk) begin
        q <= d;
    end
endmodule

/* verilator lint_on DECLFILENAME */

module lab07_latch_vs_flipflop;

    logic clk;
    logic d;
    logic q_latch, q_ff;

    d_latch    u_latch (.clk, .d, .q(q_latch));
    d_flipflop u_ff    (.clk, .d, .q(q_ff));

    // 20 ns period, so each half-cycle is a roomy 10 ns.
    // clk is HIGH during t = 10..20, 30..40, 50..60, ...
    initial begin
        clk = 1'b0;
        forever #10 clk = ~clk;
    end

    // Stimulus: wiggle d at deliberately awkward moments.
    initial begin
        d = 1'b0;
        #5  d = 1'b1;   // t=5   clk LOW  : latch shut, flop nowhere near an edge
        #10 d = 1'b0;   // t=15  clk HIGH : latch is wide open, watch it follow
        #3  d = 1'b1;   // t=18  clk HIGH : latch follows again, twice in one cycle
        #14 d = 1'b0;   // t=32  clk HIGH : and again
        #20 d = 1'b1;   // t=52  clk HIGH
        #8  d = 1'b0;   // t=60  clk falls here too
    end

    // Narrator: poll once per ns and print only when something actually
    // changes. Polling keeps it deterministic and easy to follow.
    initial begin
        logic p_clk, p_d, p_ql, p_qf;

        $dumpfile("lab07_latch_vs_flipflop.vcd");
        $dumpvars(0, lab07_latch_vs_flipflop);

        $display("");
        $display("  Clock 20 ns period: HIGH during 10-20, 30-40, 50-60 ns.");
        $display("  A row is printed only when something changes.");
        $display("");
        $display("   time  clk  d | q_latch  q_ff | what happened");
        $display("   ------+-----+---+---------+------+--------------");

        p_clk = 1'bx; p_d = 1'bx; p_ql = 1'bx; p_qf = 1'bx;

        for (int t = 1; t <= 70; t++) begin
            #1;
            #0.001; // land 1 ps past the ns tick, so every update scheduled at
                    // this timestep (including the flop's non-blocking one) has
                    // completed before we read. Sampling exactly ON an edge is a
                    // race -- this is why real testbenches read on the opposite
                    // edge instead of the active one.
            if (clk !== p_clk || d !== p_d || q_latch !== p_ql || q_ff !== p_qf) begin
                $display("   %3d    %b    %b |    %b       %b   | %s",
                         t, clk, d, q_latch, q_ff,
                         (q_latch !== p_ql && q_ff === p_qf && clk) ?
                             "LATCH followed d mid-cycle (flop did not)" :
                         (q_ff !== p_qf) ?
                             "flop captured d at the clock edge" :
                         (clk !== p_clk && clk) ?
                             "clk rose: latch opens, flop samples" :
                         (clk !== p_clk && !clk) ?
                             "clk fell: latch locks its last value" :
                             "d changed, nobody reacted");
                p_clk = clk; p_d = d; p_ql = q_latch; p_qf = q_ff;
            end
        end

        $display("");
        $display("  WHAT THE TABLE PROVES");
        $display("  ---------------------");
        $display("  q_ff changes ONLY on rising clock edges (t=10,30,50,...).");
        $display("  Count them: at most one change per cycle, always at the edge.");
        $display("");
        $display("  q_latch changes whenever d moves while clk is high. Look at");
        $display("  t=15 and t=18: d moved twice inside one clock cycle and the");
        $display("  latch copied both. One 'storage element', two updates per");
        $display("  cycle, at times that depend entirely on when your data");
        $display("  happened to arrive.");
        $display("");
        $display("  WHY THAT IS FATAL FOR DESIGN");
        $display("  ----------------------------");
        $display("  1. Timing analysis dies. The tool must prove data arrives");
        $display("     before a deadline. With a flop the deadline is one instant");
        $display("     per cycle. With a latch it is a whole 10 ns window, and");
        $display("     data can also race THROUGH the open latch into the next");
        $display("     stage, so one cycle's logic borrows time from the next.");
        $display("  2. Feedback loops become live. If combinational logic feeds");
        $display("     back through a transparent latch, the loop is closed while");
        $display("     the latch is open, and the circuit oscillates.");
        $display("  3. You cannot reason about 'state at cycle N' any more,");
        $display("     because state changes between cycles too.");
        $display("");
        $display("  THE DISCIPLINE (DDCA section 3.3, p. 113)");
        $display("  -----------------------------------------");
        $display("  Use edge-triggered flip-flops for ALL state. Put pure");
        $display("  combinational logic between them. Then the entire circuit");
        $display("  advances in discrete, analysable steps, and 'what is the");
        $display("  state at cycle N' has exactly one answer.");
        $display("");
        $display("  That is why an accidental latch (lab04) is a bug and not a");
        $display("  style issue: it drops one signal out of that discipline.");
        $display("");
        $display("  NOW LOOK AT IT: make wave-lab07");
        $display("  Add clk, d, q_latch, q_ff in that order. The latch trace");
        $display("  hugs d whenever clk is high; the flop trace has square");
        $display("  corners that line up with the clock edges only.");
        $display("");

        $finish;
    end

endmodule
