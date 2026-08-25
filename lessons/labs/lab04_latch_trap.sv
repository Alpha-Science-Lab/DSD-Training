// ===========================================================================
// LAB 04 — The inferred latch: how to accidentally build memory
//
//     toolbox run -c dsd make lab04
//
// The most common beginner bug in combinational logic. You write an
// always_comb block, forget one branch, and synthesis silently gives you a
// storage element you never asked for. The circuit then REMEMBERS things,
// which is the opposite of combinational.
//
// Companion lesson: lessons/01_verilog_from_zero.md section 7
// Book: DDCA 1st ed. section 4.5.1 "Case Statements" (p. 198) and
//       section 4.4.5 "Latches" (p. 195)
// ===========================================================================
`timescale 1ns/1ps

/* verilator lint_off DECLFILENAME */

// --- BROKEN: sel = 2'b11 is not covered, so y has no assignment on that path.
// The only way hardware can "not change" a value is to store it, so the tool
// builds a latch. Note the two lint_off lines: remove them and Verilator
// refuses to compile. That refusal is the feature.
module mux4_broken (
    input  logic [1:0] sel,
    /* verilator lint_off UNUSEDSIGNAL */
    // Bonus clue: because the 2'b11 branch is missing, d[3] is never read.
    // The linter notices that too and reports UNUSEDSIGNAL -- two independent
    // warnings pointing at the same single mistake.
    input  logic [3:0] d,
    /* verilator lint_on UNUSEDSIGNAL */
    output logic       y
);
    /* verilator lint_off CASEINCOMPLETE */
    /* verilator lint_off LATCH */
    always_comb begin
        case (sel)
            2'b00: y = d[0];
            2'b01: y = d[1];
            2'b10: y = d[2];
            // 2'b11 forgotten. This single omission creates the latch.
        endcase
    end
    /* verilator lint_on LATCH */
    /* verilator lint_on CASEINCOMPLETE */
endmodule

// --- FIXED version 1: cover every case explicitly. --------------------------
module mux4_fixed_default (
    input  logic [1:0] sel,
    input  logic [3:0] d,
    output logic       y
);
    always_comb begin
        case (sel)
            2'b00:   y = d[0];
            2'b01:   y = d[1];
            2'b10:   y = d[2];
            default: y = d[3];   // every path now assigns y
        endcase
    end
endmodule

// --- FIXED version 2: assign a default FIRST, then override. ----------------
// Some engineers prefer this because it is impossible to forget a branch.
module mux4_fixed_predefault (
    input  logic [1:0] sel,
    input  logic [3:0] d,
    output logic       y
);
    always_comb begin
        y = 1'b0;                // unconditional default, always executed
        case (sel)
            2'b00: y = d[0];
            2'b01: y = d[1];
            2'b10: y = d[2];
            2'b11: y = d[3];
        endcase
    end
endmodule

/* verilator lint_on DECLFILENAME */

module lab04_latch_trap;

    logic [1:0] sel;
    logic [3:0] d;
    logic y_broken, y_fixed_a, y_fixed_b;

    mux4_broken          u_broken (.sel, .d, .y(y_broken));
    mux4_fixed_default   u_fixed_a(.sel, .d, .y(y_fixed_a));
    mux4_fixed_predefault u_fixed_b(.sel, .d, .y(y_fixed_b));

    initial begin
        $dumpfile("lab04_latch_trap.vcd");
        $dumpvars(0, lab04_latch_trap);

        $display("");
        $display("  A 4:1 mux where the sel = 2'b11 branch was forgotten.");
        $display("  d = 4'b1010, so d[3]=1 d[2]=0 d[1]=1 d[0]=0");
        $display("");
        $display("   sel | broken | fixed(default) | fixed(pre-default)");
        $display("   ----+--------+----------------+-------------------");

        d = 4'b1010;

        // Walk sel through 00, 01, 10, then the uncovered 11.
        for (int s = 0; s < 4; s++) begin
            sel = 2'(s);
            #1;
            $display("    %02b |   %b    |       %b        |         %b",
                     sel, y_broken, y_fixed_a, y_fixed_b);
        end

        $display("");
        $display("  Look at the sel=11 row. The two fixed versions produce a");
        $display("  defined answer. The broken one produces whatever it produced");
        $display("  on the PREVIOUS row -- it is holding a stale value.");
        $display("");
        $display("  Proof that it is really memory, not coincidence: we now go");
        $display("  back to sel=11 twice, arriving from a different direction.");
        $display("");

        sel = 2'b00; #1;
        $display("    sel=00 first  -> broken y = %b   (following d[0]=0)", y_broken);
        sel = 2'b11; #1;
        $display("    then sel=11   -> broken y = %b   (stuck at the old value)", y_broken);

        sel = 2'b01; #1;
        $display("    sel=01 first  -> broken y = %b   (following d[1]=1)", y_broken);
        sel = 2'b11; #1;
        $display("    then sel=11   -> broken y = %b   (stuck at the NEW old value)", y_broken);

        $display("");
        $display("  Same input (sel=11), two different outputs. A combinational");
        $display("  circuit CANNOT do that: its output is a pure function of its");
        $display("  present inputs. This one depends on history, so it is not");
        $display("  combinational any more. You built a latch by accident.");
        $display("");
        $display("  WHY IT IS BAD, not just untidy:");
        $display("    - Latches are level-sensitive, so they are transparent for");
        $display("      part of the time and hard to time-analyse. Synthesis");
        $display("      tools cannot guarantee your clock frequency any more.");
        $display("    - Simulation and synthesis can disagree about the value.");
        $display("    - The bug is invisible until one rare input shows up.");
        $display("");
        $display("  HOW TO NEVER HIT IT:");
        $display("    1. every case gets a `default:`");
        $display("    2. every if gets an `else`  (or assign a default first)");
        $display("    3. lint before you simulate, and never ignore LATCH");
        $display("");
        $display("  TRY IT: delete the lint_off CASEINCOMPLETE / lint_off LATCH");
        $display("  lines in this file, then run `make lab04` again. Verilator");
        $display("  stops with:");
        $display("    %%Warning-CASEINCOMPLETE: Case values incompletely covered");
        $display("    %%Warning-LATCH: Latch inferred for signal 'y'");
        $display("  That is your linter saving you before hardware ever exists.");
        $display("");

        $finish;
    end

endmodule
