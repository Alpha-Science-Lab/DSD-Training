# Lesson 02 — Testbenches and Simulation From Absolute Zero

Your RTL is the machine. The testbench is the laboratory you build AROUND it.

---

## 1. What simulation actually is

The simulator builds a software model of your chip and advances a fake clock.
Time in simulation is NOT real time:

```systemverilog
`timescale 1ns/1ps
```

means: 1 time unit = 1 nanosecond, precision 1 picosecond. When your testbench
says `#10`, simulation jumps 10 ns. A whole testbench might "run" for 1 ms of
simulated time but finish in real milliseconds. Time is fake; ORDER of events
is what matters.

---

## 2. Testbench structure (the skeleton for every exercise)

```systemverilog
`timescale 1ns/1ps

module tb_something;

    // 1) signals to poke the DUT's inputs and watch its outputs
    logic a, b;
    logic y;

    // 2) an INSTANCE of the design under test (DUT)
    something dut (
        .a (a),
        .b (b),
        .y (y)
    );

    // 3) stimulus: drive inputs over time
    initial begin
        {a, b} = 2'b00; #10;
        {a, b} = 2'b01; #10;
        {a, b} = 2'b10; #10;
        {a, b} = 2'b11; #10;
        $finish;
    end
endmodule
```

Key facts:

- `initial begin ... end` runs ONCE, statements in order.
- `#10` = wait 10 time units. Nothing else happens while waiting (in this block).
- `$finish` ends the simulation.
- A testbench has NO ports: it IS the top of the world.

---

## 3. Making it SELF-CHECKING (the senior way)

Never verify by staring at waves alone. Make the machine judge itself:

```systemverilog
    int errors = 0;

    // inside the loop:
    if (y !== expected) begin
        errors++;
        $display("FAIL: a=%b b=%b got=%b exp=%b", a, b, y, expected);
    end

    // at the end:
    if (errors == 0) $display("ALL TESTS PASSED");
    else             $display("%0d TEST(S) FAILED", errors);
```

Rules of professional checking:

- Print the INPUTS on failure so the bug is reproducible.
- Use `!==` (catches X/Z), not `!=`.
- Count failures, print a final verdict. CI machines read verdicts, not humans.

---

## 4. Display and severity tasks

| Task | Use |
|---|---|
| `$display("x=%b", x)` | always prints |
| `$info` / `$warning` / `$error` / `$fatal` | severity-tagged messages; simulators count them |

Format letters: `%b` binary, `%d` decimal, `%h` hex, `%t` time, `%0d` decimal without space padding.

---

## 5. Clocks and resets (you need this from Exercise 04 onward)

```systemverilog
logic clk = 0;
always #5 clk = ~clk;          // toggles every 5ns -> period 10ns -> 100 MHz

initial begin
    rst = 1;                   // start in reset
    repeat (2) @(posedge clk); // wait 2 clock edges
    rst = 0;                   // release reset
end
```

- `@(posedge clk)` means "WAIT until the next rising clock edge."
- `repeat (n) @(...)` repeats the wait n times.
- This `always #5 clk = ~clk;` line is simulation-only (no `assign`, runs forever).

---

## 6. Tasks: reusable test steps

```systemverilog
task automatic check(input logic [7:0] addr, input logic [7:0] exp);
    if (rdata !== exp) begin
        errors++;
        $display("FAIL addr=%h got=%h exp=%h", addr, rdata, exp);
    end
endtask
```

Call it like a command: `check(8'h00, 8'hA5);`. Tasks keep big benches sane.

---

## 7. Waveform recording

```systemverilog
initial begin
    $dumpfile("ex01.vcd");       // name of recording file
    $dumpvars(0, tb_gates);      // record EVERYTHING under tb_gates (0 = all levels)
end
```

VCD (Value Change Dump): every signal transition with its timestamp. This file
is what GTKWave opens. (Lesson 03.)

---

## 8. The complete Verilator workflow (memorize this)

```bash
# 1. lint - fast static check, catches 80% of beginner bugs
toolbox run -c dsd verilator --lint-only -Wall --top-module <top> rtl/<files>.sv tb/<tb>.sv

# 2. build + get runnable sim binary
toolbox run -c dsd verilator --binary -j 4 --top-module <top> --trace rtl/<files>.sv tb/<tb>.sv

# 3. run it (binary lives in obj_dir/, named V<topmodule>)
./obj_dir/V<topmodule>

# 4. inspect waveforms
toolbox run -c dsd gtkwave dump.vcd
```

Notes:

- `-j 4` = compile with 4 threads (speed).
- `--trace` enables VCD dumping support.
- Re-run step 2 after EVERY RTL/TB edit. Step 3 rerun only re-runs same binary.
- `obj_dir/` is generated trash - safe to delete anytime; never git-commit it.

Shortcut while learning: **EDA Playground** (edaplayground.com) runs
Verilator/Icarus in your browser - zero setup for quick syntax experiments.
Official idiomatic examples also ship with Verilator in your container:
`/usr/share/verilator/examples`.

---

## 9. What "good coverage" means for combinational designs

For N input bits, there are 2^N combinations. If small (< a few thousand),
test ALL of them — that is EXHAUSTIVE verification, a gold standard most
software never achieves. Exercise 01: 2 bits = 4 tests. Exercise 03 ALU:
you'll combine exhaustive opcodes + hand-picked corner values (max, zero,
carry-producing).

---

## Drills

1. Why does a testbench have no ports?
2. Write a clock generator for 50 MHz (20 ns period).
3. Your TB passes with zero failures but the DUT is broken. Name two possible causes.
4. What does `$dumpvars(0, tb);` do?

Answers:
1. It is the top of the simulated universe; nothing above it exists.
2. `always #10 clk = ~clk;` (half-period 10 ns).
3. (a) Checker compares wrong expected value (testbench bug), (b) checker never executes (e.g., loop/logic error). Passing ≠ correct; tests must be able to FAIL.
4. Record all signals at all hierarchy levels below tb into the VCD.

---

Next: [Lesson 03 — Reading waveforms in GTKWave](03_gtkwave_guide.md)

Book pairing: DDCA Section 4.7 covers testbenches; Section 4.5.4 is the
definitive blocking vs non-blocking explanation.
