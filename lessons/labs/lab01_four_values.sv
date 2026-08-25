// ===========================================================================
// LAB 01 — The four logic values: 0, 1, X, Z
//
// Run it twice, on two different simulators, and compare:
//     toolbox run -c dsd make lab01           <- Verilator (2-state)
//     toolbox run -c dsd make lab01-icarus    <- Icarus    (4-state)
//
// The two answers DISAGREE. That disagreement is the whole lesson:
// X is a property of the SIMULATOR's model, not of your circuit. Verilator
// is fast because it only tracks 0 and 1; Icarus is slower but tells the
// truth about the language.
//
// Companion lesson: lessons/01_verilog_from_zero.md section 3
// Book: DDCA 1st ed. section 2.6 "X's and Z's, Oh My" (p. 69),
//       section 4.2.8 "Z's and X's" (p. 179)
// ===========================================================================
`timescale 1ns/1ps

// A tri-state driver: when oe ("output enable") is low, it lets go of the
// wire entirely. Letting go is NOT driving 0 -- it is driving nothing: Z.
/* verilator lint_off DECLFILENAME */
module tri_driver (
    input  logic data,
    input  logic oe,
    output wire  pad      // note: `wire`, not `logic` -- see part 4 below
);
    assign pad = oe ? data : 1'bz;
endmodule
/* verilator lint_on DECLFILENAME */

module lab01_four_values;

    // Deliberately never assigned. In real hardware this is a wire nobody
    // soldered. In a 4-state simulator its value is X.
    //
    // Note what happens if you delete the two lint_off/lint_on lines: Verilator
    // refuses to build and reports UNDRIVEN. It cannot SIMULATE X, but its
    // linter catches the most common CAUSE of X before you ever run anything.
    // That trade is why we always lint first.
    /* verilator lint_off UNDRIVEN */
    logic undriven;
    /* verilator lint_on UNDRIVEN */

    logic       a;
    logic [3:0] pattern;

    // Two drivers, one wire. Exactly what a shared bus looks like.
    logic bus_data_a, bus_oe_a;
    logic bus_data_b, bus_oe_b;
    wire  shared_bus;

    tri_driver drv_a (.data(bus_data_a), .oe(bus_oe_a), .pad(shared_bus));
    tri_driver drv_b (.data(bus_data_b), .oe(bus_oe_b), .pad(shared_bus));

    initial begin
        $dumpfile("lab01_four_values.vcd");
        $dumpvars(0, lab01_four_values);

        a = 1'b0;

        $display("");
        $display("=====================================================");
        $display(" PART 1 - which simulator am I?");
        $display("=====================================================");
        if (undriven === 1'bx)
            $display("  undriven signal reads as 'x'  -> 4-STATE simulator (Icarus)");
        else
            $display("  undriven signal reads as '%b'  -> 2-STATE simulator (Verilator)", undriven);
        $display("  Lesson: an X bug is INVISIBLE on a 2-state simulator.");

        $display("");
        $display("=====================================================");
        $display(" PART 2 - X does NOT always spread");
        $display("=====================================================");
        $display("  Guess each answer before reading it.");
        $display("    0 & X = %b     <- 0 wins: AND with 0 is 0 whatever X is", 1'b0 & undriven);
        $display("    1 & X = %b     <- no idea: the answer really is unknown", 1'b1 & undriven);
        $display("    1 | X = %b     <- 1 wins: OR with 1 is 1 whatever X is", 1'b1 | undriven);
        $display("    0 | X = %b     <- no idea again", 1'b0 | undriven);
        $display("  The name for 0-on-AND and 1-on-OR is the CONTROLLING value:");
        $display("  it decides the output alone, so it blocks X from spreading.");

        $display("");
        $display("=====================================================");
        $display(" PART 3 - why testbenches use === and !== ");
        $display("=====================================================");
        $display("    a == undriven  = %b   <- == answers X when either side is X", a == undriven);
        $display("    a === undriven = %b   <- === always answers a clean 0 or 1", a === undriven);
        $display("  An `if` treats X as false, so `if (y == exp)` can quietly");
        $display("  skip a real failure. `!==` compares X as a value and catches it.");

        $display("");
        $display("=====================================================");
        $display(" PART 4 - Z: the wire nobody is driving");
        $display("=====================================================");
        pattern = 4'bz1x0;
        $display("    literal 4'bz1x0 reads back as %b", pattern);

        // Only driver A talks. B has let go.
        bus_data_a = 1'b1; bus_oe_a = 1'b1;
        bus_data_b = 1'b0; bus_oe_b = 1'b0;
        #1;
        $display("    A drives 1, B is off      -> shared_bus = %b  (fine)", shared_bus);

        // Nobody talks. The bus floats.
        bus_oe_a = 1'b0;
        #1;
        $display("    both off                  -> shared_bus = %b  (floating = Z)", shared_bus);

        // Both talk, and they disagree. This is a short circuit.
        bus_oe_a = 1'b1; bus_data_a = 1'b1;
        bus_oe_b = 1'b1; bus_data_b = 1'b0;
        #1;
        $display("    A drives 1, B drives 0    -> shared_bus = %b  (contention!)", shared_bus);
        $display("  On silicon that last line is a wire from power to ground.");
        $display("  Rule: exactly one driver per wire, always.");

        $display("");
        $display("=====================================================");
        $display(" TAKEAWAYS");
        $display("=====================================================");
        $display("  X = simulator saying 'you never defined this'.");
        $display("  Z = nothing is driving this wire at all.");
        $display("  Verilator hides both. Use `make <target>-icarus` to see them,");
        $display("  or `make ex01-xhunt` to expose X-dependence as randomness.");
        $display("");

        $finish;
    end

endmodule
