`timescale 1ns/1ps

module tb;

    // Testbench signals
    reg a;
    reg b;
    wire y;

    // DUT
    cmos_and_g dut (
        .a(a),
        .b(b),
        .y(y)
    );

    initial begin

        // Waveform dump
        $dumpfile("cmos_and_g.vcd");
        $dumpvars(0, tb);

        $display("=================================");
        $display(" CMOS AND Gate Test");
        $display("=================================");
        $display(" Time\t a b | y");
        $display("---------------------------------");

        // Test 00
        a = 0;
        b = 0;
        #10;
        $display("%0t\t %b %b | %b", $time, a, b, y);

        // Test 01
        a = 0;
        b = 1;
        #10;
        $display("%0t\t %b %b | %b", $time, a, b, y);

        // Test 10
        a = 1;
        b = 0;
        #10;
        $display("%0t\t %b %b | %b", $time, a, b, y);

        // Test 11
        a = 1;
        b = 1;
        #10;
        $display("%0t\t %b %b | %b", $time, a, b, y);

        $display("---------------------------------");
        $display("Test complete.");

        #10;
        $finish;
    end

endmodule
