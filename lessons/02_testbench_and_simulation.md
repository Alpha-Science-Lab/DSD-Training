# Lesson 02 — Testbenches and Simulation From Absolute Zero

Your RTL is the machine. The testbench is the **laboratory you build around
it**. Learning to build good laboratories is what separates someone who writes
Verilog from someone who ships hardware.

**Book:** DDCA 1st ed. §4.8 "Testbenches" (p. 214). The book walks the same
three-step ladder this lesson does: HDL Example 4.37 (simple), 4.38
(self-checking), 4.39 (self-checking with test vectors from a file).

---

## 1. Why verification is most of the job

In software, a bug means an update. In hardware:

- An ASIC bug means a **new mask set**: months and millions.
- An FPGA bug found on the bench means hours of blind guessing at one LED.
- A bug found in simulation means **thirty seconds** and a full view of every
  wire at every instant.

Which is why professional teams spend **more effort on verification than on
design**, and why "the testbench is the boring part" is exactly backwards. The
testbench is where you find out whether you were right.

You already have the highest-value habit available: Exercise 01's bench checks
**all four** input combinations. That is *exhaustive* verification — a standard
most software never reaches.

---

## 2. What a simulator actually does

Verilator does something surprising: it **translates your Verilog into C++ and
compiles it** into a normal executable program.

```text
gates_top.sv  ─┐
               ├─► Verilator ─► C++ source ─► g++ ─► obj_dir/Vtb_gates  ─► run it
tb_gates.sv   ─┘
```

That is why `g++` had to be installed, why the first build is slow and reruns
are instant, and why the simulator is *fast*: it is native machine code, not an
interpreter. It also explains the trade-off from Lesson 01 — the C++ uses plain
`bool`/`uint32_t`, so there is nowhere to store a third value. Hence 2-state.

Icarus Verilog takes the classic route instead: it interprets a compiled
bytecode, keeping all four values. Slower, more faithful. Use both.

### Simulated time is fake

```systemverilog
`timescale 1ns/1ps
```

"One time unit means 1 ns; round times to the nearest 1 ps." When your bench
says `#10`, the simulator's clock jumps 10 ns instantly. A testbench can
simulate a full second of hardware in a minute of real time, or spend an hour
simulating a microsecond of a big design.

**Time is fake; the ORDER of events is real.** Every bug you will chase is an
ordering bug.

Put the same `` `timescale `` in every file. Mixed timescales cause
`TIMESCALEMOD` warnings and genuinely confusing behaviour.

---

## 3. Level 1: the simple testbench

```systemverilog
`timescale 1ns/1ps

module tb_something;

    // 1) signals to drive the DUT's inputs and observe its outputs
    logic a, b;
    logic y;

    // 2) the device under test (DUT)
    something dut (.a(a), .b(b), .y(y));

    // 3) stimulus
    initial begin
        a = 0; b = 0; #10;
        a = 0; b = 1; #10;
        a = 1; b = 0; #10;
        a = 1; b = 1; #10;
        $finish;
    end

endmodule
```

Facts:

- A testbench has **no ports**. It is the top of the simulated universe.
- `initial begin ... end` runs once, statements in order, like software.
- `#10` = wait 10 time units.
- `$finish` ends the simulation. Without it, `always` blocks run forever.

This is DDCA's HDL Example 4.37 — and it is **not good enough**, because a human
must inspect the results. Humans get tired, and a human never notices the
regression six weeks later.

---

## 4. Level 2: self-checking (the only kind that counts)

Make the machine judge itself:

```systemverilog
int errors = 0;

// inside the stimulus loop:
if (y !== expected) begin
    errors++;
    $display("FAIL: a=%b b=%b got=%b exp=%b", a, b, y, expected);
end

// at the very end:
if (errors == 0) $display("ALL TESTS PASSED");
else             $display("%0d TEST(S) FAILED", errors);
```

The rules that make this professional rather than decorative:

1. **Print the inputs on failure.** "FAIL" alone is useless; you need to
   reproduce it. Include enough state to re-create the case by hand.
2. **Use `!==`, not `!=`.** `!=` returns X when either side is X, and `if (X)`
   is treated as false — so a real failure can silently pass. (On Verilator
   there is no X to catch, but write it correctly anyway: the same bench runs on
   4-state simulators, and habits transfer.)
3. **Count failures and print one final verdict.** Continuous integration reads
   verdicts; nobody scrolls 10,000 lines.
4. **Do not stop at the first failure.** Ten failures in one run is ten times
   the information.

### Compute `expected` a *different* way from the design

This is the subtlest and most important rule. If your bench computes the
expected value using the same expression as the DUT, you have tested that your
typing is consistent — not that your logic is right. A shared misunderstanding
passes.

```systemverilog
// WEAK: same expression as the DUT. A wrong idea passes twice.
if (y_and !== (a & b)) ...

// STRONGER: an independent formulation.
if (y_and !== ((a == 1'b1 && b == 1'b1) ? 1'b1 : 1'b0)) ...

// STRONGEST: an explicit table someone wrote down from the specification.
localparam logic [3:0] AND_TRUTH = 4'b1000;  // for {a,b} = 11,10,01,00
if (y_and !== AND_TRUTH[{a, b}]) ...
```

`lab05` does this deliberately: it checks a majority-of-three circuit against
`$countones(...) >= 2`, which is a different *idea*, not a different spelling.

Exercise 01's bench currently uses the weak form. Strengthening it is your
first homework in Lesson 09.

### Level 3: test vectors from a file

For bigger blocks, keep stimulus and expected results in a text file and loop
over it (`$readmemb`, `$fscanf`). Benefits: the vectors can be generated by a
script or a reference C model, and non-Verilog people can review them. DDCA
Example 4.39 (p. 216) shows the pattern; you will want it around Exercise 07.

---

## 5. Clocks and resets

You need these from Exercise 04 onward. **Write them exactly like this:**

```systemverilog
logic clk;
logic rst = 1'b1;                  // start asserted

// Clock: initialise AND toggle in ONE process.
initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;         // half-period 5 ns -> 10 ns period -> 100 MHz
end

// Reset: hold for a couple of edges, then release away from an active edge.
initial begin
    repeat (2) @(posedge clk);
    @(negedge clk) rst = 1'b0;
end
```

**Why not the idiom every tutorial shows?**

```systemverilog
logic clk = 0;
always #5 clk = ~clk;              // <-- Verilator -Wall REJECTS this
```

Two things write `clk` (the initialiser and the `always`), which Verilator flags
as `PROCASSINIT`. The `forever`-inside-`initial` version has a single writer and
is clean everywhere. (This repo's earlier lesson taught the broken form; it is
fixed here.)

Period arithmetic, since it is easy to get backwards:

| Wanted frequency | Period | Half-period → `#N` |
|---|---|---|
| 100 MHz | 10 ns | `#5` |
| 50 MHz | 20 ns | `#10` |
| 27 MHz (Tang Nano 9K) | ~37.037 ns | `#18.5` |
| 1 MHz | 1000 ns | `#500` |

- `@(posedge clk)` = "wait until the next rising edge."
- `repeat (n) @(posedge clk);` = wait n edges.

### Drive stimulus away from the active edge

The most common testbench bug is a **race with your own DUT**:

```systemverilog
@(posedge clk);
d = 1'b1;          // BAD: changes d at the same instant the DUT samples it.
                   // Does the flop see the old or new value? Undefined by luck.
```

```systemverilog
@(negedge clk) d = 1'b1;   // GOOD: change data half a cycle from the edge
```

Rule: **the design acts on the rising edge, so the testbench acts on the
falling edge.** Drive on the negedge, and check on the negedge too. Real
hardware has setup/hold times for exactly this reason (Lesson 07); your bench
should respect the same discipline.

`lab03` and `lab07` both demonstrate what goes wrong without this, and `lab07`
even shows a sampling process reading a value before the DUT has updated it.

---

## 6. Display, formatting, and severity

| Task | Use |
|---|---|
| `$display("...")` | print with a newline. Your workhorse |
| `$write` | print with no newline (build a line piecewise) |
| `$monitor("...")` | print automatically whenever any listed signal changes |
| `$time` | current simulated time |
| `$error` / `$warning` / `$info` | tagged messages; simulators count them |
| `$fatal` | print and abort immediately |
| `$finish` | end the simulation normally |

Format specifiers:

| Code | Meaning |
|---|---|
| `%b` | binary |
| `%d` | decimal (space-padded) |
| `%0d` | decimal, no padding — use this in messages |
| `%h` | hex |
| `%s` | string |
| `%t` | time (formats in *precision* units — 1 ps here, so `#5` prints `5000`) |
| `%%` | a literal `%` |

**`%t` gotcha:** with `1ns/1ps` it prints picoseconds, so 5 ns shows as `5000`.
Either call `$timeformat(-9, 0, " ns", 8);` once at the start, or print your own
counter. `lab07` prints its own loop counter for exactly this reason.

`$error` is worth adopting over `$display("FAIL...")` once you are comfortable:
simulators tally errors automatically, and CI can fail the build on a non-zero
count without parsing your text.

---

## 7. Tasks and functions: keeping big benches sane

```systemverilog
// task: can consume TIME (contains delays / waits)
task automatic write_byte(input logic [7:0] data);
    @(negedge clk);
    wdata <= data;
    we    <= 1'b1;
    @(negedge clk);
    we    <= 1'b0;
endtask

// function: NO time, returns a value. Good for reference models.
function automatic logic [7:0] expected_alu(
    input logic [2:0] op,
    input logic [7:0] x, y
);
    case (op)
        3'b000:  return x + y;
        3'b001:  return x - y;
        3'b010:  return x & y;
        default: return '0;
    endcase
endfunction
```

Always write `automatic`. Without it, locals are *static* (shared between
calls), which causes baffling bugs the moment you call a task twice.

- **task** = a procedure that takes time. Use for bus transactions.
- **function** = pure computation, returns immediately. Use for reference
  models and checkers.

By Exercise 07 your bench will have `send_uart_byte()` and
`expect_uart_byte()`, and the test body will read like English. That is the goal.

---

## 8. Recording waveforms

```systemverilog
initial begin
    $dumpfile("ex01.vcd");      // output filename
    $dumpvars(0, tb_gates);     // record everything under tb_gates (0 = all levels)
end
```

- `$dumpvars(0, top)` — all signals, all hierarchy depth. Fine for these
  exercises.
- `$dumpvars(1, top)` — only that level, no children. Useful for huge designs.
- VCD is plain text: every value change with a timestamp. Human-readable if you
  ever need to check what was recorded (`ex01.vcd` is under 1 KB — open it).
- Verilator needs `--trace` at build time for `$dumpvars` to do anything. The
  Makefile already passes it.

VCD files grow fast on real designs. FST (`--trace-fst`) is compressed and
GTKWave reads it too; switch when files get inconvenient.

---

## 9. The workflow, as commands you will actually type

Everything is in the Makefile, so the short version is:

```bash
toolbox run -c dsd make ex01          # lint + build + run, prints PASS/FAIL
toolbox run -c dsd make ex01-wave     # ... then open the waveform
toolbox run -c dsd make ex01-icarus   # re-run on the 4-state simulator
toolbox run -c dsd make ex01-xhunt    # run twice with random X-fill
toolbox run -c dsd make clean         # delete all generated files
```

The long version, which the Makefile is running for you — know it, because you
will need it when something is unusual:

```bash
# 1) LINT. Seconds. Do this after every edit, before anything else.
verilator --lint-only -Wall --top-module tb_gates rtl/gates_top.sv tb/tb_gates.sv

# 2) BUILD. Verilog -> C++ -> executable.
verilator --binary --timing --trace -Wall -j 4 \
          --top-module tb_gates rtl/gates_top.sv tb/tb_gates.sv

# 3) RUN. The binary is obj_dir/V<top-module>.
./obj_dir/Vtb_gates

# 4) LOOK.
gtkwave ex01.vcd
```

Flags worth knowing:

| Flag | Why |
|---|---|
| `--lint-only` | check without building. Fastest feedback loop you have |
| `-Wall` | all warnings on, and warnings are errors. Keep it on |
| `--binary` | produce a standalone executable simulator |
| `--timing` | support `#delay` and `@(edge)` in testbenches (needed for ours) |
| `--trace` | enable VCD output |
| `-j 4` | compile with 4 threads |
| `--top-module X` | which module is the top. For a bench, the bench |
| `-o NAME` | rename the output binary |

**Lint first, always.** It is 50× faster than a build and catches the majority
of beginner mistakes — every message in Lesson 01 §11 came from lint.

`obj_dir/` is generated. Deleting it is always safe; it is in `.gitignore` and
must never be committed.

---

## 10. What "enough testing" means

| Strategy | When | Method |
|---|---|---|
| **Exhaustive** | small combinational blocks (≤ ~16 inputs) | loop over all 2^N inputs. This is a **proof** |
| **Directed** | anything with structure | hand-pick cases: zero, max, min, carry, overflow, empty, full, first, last |
| **Random / constrained-random** | large state spaces | generate inputs, check against a reference model |
| **Corner cases** | always | boundaries and transitions, where nearly all real bugs live |

Exercise-by-exercise:

- **Ex01** (2 inputs): exhaustive, 4 cases. Already a proof.
- **Ex02** (mux/decoder/encoder): exhaustive. A 4:1 mux has 4 data + 2 select =
  64 combinations — trivial.
- **Ex03** (ALU): 8-bit ALU is 2^19 combinations — feasible but wasteful. Do
  **exhaustive over opcodes** crossed with **directed operands**: 0, 1, max,
  min, values that produce carry, values that produce overflow, values that
  produce zero. `lab06` gives you the exact set that matters.
- **Ex04+** (sequential): coverage is about **sequences**, not values. Reset
  behaviour, enable held low, counter wrap, back-to-back operations.
- **Ex07** (UART): send every byte value 0–255 through TX into RX and compare.
  Then the corner cases: back-to-back frames, a frame with no gap, a deliberately
  broken stop bit.

### Your test must be able to fail

A test that cannot fail is worse than no test: it produces false confidence.
So **prove it can fail**, by mutation:

1. Open `01_basic_logic/rtl/gates_top.sv`.
2. Break one line on purpose: change `assign y_xor = a ^ b;` to `a & b`.
3. `toolbox run -c dsd make ex01` → it must report a FAIL naming XOR.
4. Put it back. Confirm PASS returns.

If step 3 still printed "ALL TESTS PASSED", your testbench was decoration.
Do this once per exercise, forever. It takes a minute and it is the only way to
know your bench is alive.

---

## Drills

1. Why does a testbench have no ports?
2. Write a clock generator for 50 MHz, in the form this lesson recommends, and
   say why `logic clk = 0; always #5 clk = ~clk;` is rejected by our flow.
3. Your bench reports zero failures but the design is broken. Name three
   distinct causes.
4. What does `$dumpvars(0, tb);` do, and what must the build command include for
   it to work?
5. Why should the expected value be computed differently from the DUT's logic?
6. You write `@(posedge clk); data = 8'hFF;` and the DUT sometimes sees `hFF`
   and sometimes the old value. Diagnose and fix.
7. `%t` prints `20000` where you expected `20`. Why, and give two fixes.
8. An 8-bit ALU with a 3-bit opcode: how many input combinations exist? Is
   exhaustive testing wise? What do you do instead?
9. Give the fastest command that catches a missing `default:` in a `case`.

### Answers

1. It is the top of the simulated universe — nothing instantiates it, so there
   is nothing for ports to connect to.
2. 50 MHz = 20 ns period = 10 ns half-period:
   ```systemverilog
   logic clk;
   initial begin
       clk = 1'b0;
       forever #10 clk = ~clk;
   end
   ```
   The rejected form has **two writers** for `clk` (the declaration initialiser
   and the `always` block), which Verilator reports as `PROCASSINIT`.
3. (a) The checker computes the wrong expected value — a bench bug.
   (b) The checker never executes (loop bounds wrong, condition never true, or
   `$finish` runs before the checks).
   (c) The checker compares with `!=` and the mismatch involved X, so the
   comparison returned X and `if` treated it as false.
   (Bonus (d): the bench never exercised the broken case at all.)
4. Records every signal at every hierarchy level below `tb` into the VCD. The
   build must include `--trace`.
5. Otherwise you only verify that you typed the same expression twice. A
   misunderstanding of the specification is duplicated into both the design and
   the check, and passes.
6. It is a race: you change `data` at the same simulation instant the DUT samples
   it, so the outcome depends on process ordering. Fix by driving on the
   opposite edge: `@(negedge clk) data = 8'hFF;`
7. `%t` prints in *timeprecision* units; with `1ns/1ps` that is picoseconds.
   Fix by calling `$timeformat(-9, 0, " ns", 8);` once, or by printing your own
   integer time counter.
8. 2^8 × 2^8 × 2^3 = 524,288. Technically runnable, but it wastes effort on
   thousands of uninteresting middle values while proving nothing extra. Instead:
   exhaustive over the 8 opcodes, crossed with directed operands (0, 1, 127,
   128, 255, and pairs chosen to produce carry, overflow, and zero).
9. `verilator --lint-only -Wall --top-module <top> <files>` — it reports
   `CASEINCOMPLETE` (and `LATCH`) in about a second, without building anything.

---

## Before moving on

- [ ] Did the mutation test in §10 and watched Exercise 01 genuinely FAIL
- [ ] Can write a clock + reset generator from memory, in the correct idiom
- [ ] Know why stimulus is driven on the *opposite* clock edge
- [ ] Can explain why `expected` should be computed independently

**Next:** [Lesson 03 — Reading waveforms in GTKWave](03_gtkwave_guide.md)
