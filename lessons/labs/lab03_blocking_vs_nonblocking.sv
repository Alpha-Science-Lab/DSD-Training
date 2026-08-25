// ===========================================================================
// LAB 03 — Blocking (=) vs non-blocking (<=): the same code, two circuits
//
//     toolbox run -c dsd make lab03
//
// This is the single most valuable experiment in sequential design. The first
// two modules below are character-for-character identical except for one
// symbol. They describe DIFFERENT HARDWARE. Once you have seen this output
// you will never again wonder which operator to use.
//
// Companion lesson: lessons/01_verilog_from_zero.md section 8
// Book: DDCA 1st ed. section 4.5.4 "Blocking and Nonblocking Assignments",
//       p. 201 (the summary rules are on p. 205)
// ===========================================================================
`timescale 1ns/1ps

/* verilator lint_off DECLFILENAME */

// --- The right way: non-blocking. Three flip-flops in a chain. --------------
module shift_nonblocking (
    input  logic clk, rst, d,
    output logic q1, q2, q3
);
    always_ff @(posedge clk) begin
        if (rst) begin
            q1 <= 1'b0;
            q2 <= 1'b0;
            q3 <= 1'b0;
        end else begin
            q1 <= d;      // "sample every right-hand side, then update together"
            q2 <= q1;     // q1 here means q1 BEFORE this clock edge
            q3 <= q2;
        end
    end
endmodule

// --- The wrong way: blocking. Collapses to ONE flip-flop. -------------------
module shift_blocking (
    input  logic clk, rst, d,
    output logic q1, q2, q3
);
    /* verilator lint_off BLKSEQ */
    always_ff @(posedge clk) begin
        if (rst) begin
            q1 = 1'b0;
            q2 = 1'b0;
            q3 = 1'b0;
        end else begin
            q1 = d;       // executes immediately, like a software statement
            q2 = q1;      // q1 ALREADY holds d, so q2 becomes d too
            q3 = q2;      // and q3 as well. All three get d on the same edge.
        end
    end
    /* verilator lint_on BLKSEQ */
endmodule

// --- Blocking, written backwards. Accidentally correct. ---------------------
// Proof that with blocking assignments the ORDER OF YOUR LINES silently
// changes the hardware. That is the whole objection to using them here.
module shift_blocking_reversed (
    input  logic clk, rst, d,
    output logic q1, q2, q3
);
    /* verilator lint_off BLKSEQ */
    always_ff @(posedge clk) begin
        if (rst) begin
            q1 = 1'b0;
            q2 = 1'b0;
            q3 = 1'b0;
        end else begin
            q3 = q2;
            q2 = q1;
            q1 = d;
        end
    end
    /* verilator lint_on BLKSEQ */
endmodule

/* verilator lint_on DECLFILENAME */

module lab03_blocking_vs_nonblocking;

    logic clk;
    logic rst = 1'b1;
    logic d   = 1'b0;

    logic n1, n2, n3;   // non-blocking version
    logic b1, b2, b3;   // blocking version
    logic r1, r2, r3;   // blocking, reversed order

    shift_nonblocking       u_nb  (.clk, .rst, .d, .q1(n1), .q2(n2), .q3(n3));
    shift_blocking          u_b   (.clk, .rst, .d, .q1(b1), .q2(b2), .q3(b3));
    shift_blocking_reversed u_rev (.clk, .rst, .d, .q1(r1), .q2(r2), .q3(r3));

    // Clock generator, 10 ns period = 100 MHz.
    // Initialise and toggle inside ONE process. Writing `logic clk = 0;` and
    // then toggling it in a separate `always` gives two writers for one
    // variable, which Verilator -Wall rejects (PROCASSINIT).
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("lab03_blocking_vs_nonblocking.vcd");
        $dumpvars(0, lab03_blocking_vs_nonblocking);

        $display("");
        $display("  Three modules, same three lines, one symbol different:");
        $display("    non-blocking : q1 <= d;  q2 <= q1;  q3 <= q2;");
        $display("    blocking     : q1  = d;  q2  = q1;  q3  = q2;");
        $display("    reversed     : q3  = q2; q2  = q1;  q1  = d;");
        $display("");
        $display("  We push a single one-cycle pulse in and watch it travel.");
        $display("");
        $display("   cycle |  <=  chain  |  =  chain   | reversed =");
        $display("         | q1 q2 q3    | q1 q2 q3    | q1 q2 q3");
        $display("   ------+-------------+-------------+------------");

        // Hold reset over two clock edges so every flop starts at a known 0.
        // Without this, flops power up unknown (X on a 4-state simulator).
        repeat (2) @(posedge clk);
        @(negedge clk) rst = 1'b0;

        // Drive stimulus on the FALLING edge: far away from the rising edge
        // the design samples on. This avoids a race between the testbench and
        // the DUT, and is standard practice in every real testbench.
        @(negedge clk) d = 1'b1;

        for (int cyc = 1; cyc <= 5; cyc++) begin
            @(negedge clk);           // one posedge has just been sampled
            if (cyc == 1) d = 1'b0;   // pulse was exactly one cycle wide
            $display("     %0d    |  %b  %b  %b    |  %b  %b  %b    |  %b  %b  %b",
                     cyc, n1, n2, n3, b1, b2, b3, r1, r2, r3);
        end

        $display("");
        $display("  READ THE TABLE");
        $display("  --------------");
        $display("  <= chain    : the 1 moves one column per cycle,");
        $display("                q1 -> q2 -> q3. Three real flip-flops.");
        $display("                This is a SHIFT REGISTER.");
        $display("  = chain     : all three go high on the SAME cycle and clear");
        $display("                together. The 1 never travels, because q1 was");
        $display("                already updated when line 2 read it. Synthesis");
        $display("                gives ONE flip-flop fanned out to 3 outputs.");
        $display("  reversed =  : behaves like the <= version, purely because the");
        $display("                lines happen to be in the opposite order.");
        $display("");
        $display("  THE RULE (no exceptions at your level)");
        $display("    always_ff  -> <=          always_comb -> =");
        $display("");
        $display("  WHY: <= means 'sample every right-hand side, THEN update every");
        $display("  left-hand side simultaneously'. Real flip-flops all capture on");
        $display("  the same edge, so <= describes reality. With = the result");
        $display("  depends on the order you typed the lines, and no piece of");
        $display("  copper knows what order you typed things in.");
        $display("");
        $display("  Your linter already knows this. Delete the lint_off BLKSEQ");
        $display("  lines in this file and rebuild: Verilator reports a blocking");
        $display("  assignment in a sequential block. Lint first, always.");
        $display("");

        $finish;
    end

endmodule
