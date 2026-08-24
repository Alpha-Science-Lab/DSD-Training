`timescale 1ns/1ps

module tb_gates;

    logic a, b;
    logic y_and, y_or, y_not, y_nand, y_nor, y_xor, y_xnor;
    int errors = 0;

    gates_top dut (.*);

    initial begin
        $dumpfile("ex01.vcd");
        $dumpvars(0, tb_gates);

        for (int i = 0; i < 4; i++) begin
            {a, b} = 2'(i);
            #1;

            if (y_and  !== ( a & b)) begin errors++; $display("FAIL AND : a=%b b=%b got=%b exp=%b", a, b, y_and,  a & b); end
            if (y_or   !== ( a | b)) begin errors++; $display("FAIL OR  : a=%b b=%b got=%b exp=%b", a, b, y_or,   a | b); end
            if (y_not  !== (~a))     begin errors++; $display("FAIL NOT : a=%b got=%b exp=%b", a, y_not, ~a); end
            if (y_nand !== (~(a & b))) begin errors++; $display("FAIL NAND: a=%b b=%b got=%b exp=%b", a, b, y_nand, ~(a & b)); end
            if (y_nor  !== (~(a | b))) begin errors++; $display("FAIL NOR : a=%b b=%b got=%b exp=%b", a, b, y_nor,  ~(a | b)); end
            if (y_xor  !== ( a ^ b)) begin errors++; $display("FAIL XOR : a=%b b=%b got=%b exp=%b", a, b, y_xor,  a ^ b); end
            if (y_xnor !== (~(a ^ b))) begin errors++; $display("FAIL XNOR: a=%b b=%b got=%b exp=%b", a, b, y_xnor, ~(a ^ b)); end
        end

        if (errors == 0)
            $display("ALL TESTS PASSED (4 combinations x 7 gates)");
        else
            $display("%0d TEST(S) FAILED", errors);

        $finish;
    end

endmodule
