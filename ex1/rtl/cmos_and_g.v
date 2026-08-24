`timescale 1ns/1ps

`define SYNTH

module cmos_and_g (
    input  a,
    input  b,
    output y
);

`ifndef SYNTH

    supply1 vdd;
    supply0 gnd;

    wire nand_out;

    // -------------------------
    // NAND pull-up network
    // PMOS: parallel
    // -------------------------
    pmos p1(nand_out, vdd, a);
    pmos p2(nand_out, vdd, b);

    // -------------------------
    // NAND pull-down network
    // NMOS: series
    // -------------------------
    wire n1;

    nmos n1_t(nand_out, n1, a);
    nmos n2_t(n1, gnd, b);

    // -------------------------
    // Inverter
    // -------------------------
    pmos p3(y, vdd, nand_out);
    nmos n3(y, gnd, nand_out);

`else

    assign y = a & b;

`endif

endmodule
