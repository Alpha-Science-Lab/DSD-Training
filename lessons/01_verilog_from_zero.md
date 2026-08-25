# Lesson 01 — Verilog / SystemVerilog From Absolute Zero

**After this lesson you can:** read any simple RTL file, write Exercise-01-level
code deliberately, and understand every warning your tools produce.

**Book:** DDCA 1st ed. Chapter 4 "Hardware Description Languages" (p. 167).
The Verilog halves of §4.2 (p. 171) and §4.4 (p. 190) are your reference for
life. The book uses older spelling (`reg`, `wire`, `always @(*)`); §12 below is
the translation table.

**Labs for this lesson:** `lab01` (X/Z), `lab03` (`=` vs `<=`), `lab04` (latches).

---

## 1. The one idea behind the entire language

> A Verilog file is a **circuit diagram written as text**. A `module` is a chip.
> Its ports are the metal pins.

This is not a metaphor to be polite about. It changes how you read code:

```systemverilog
assign y = a & b;
```

A programmer reads: "compute a AND b, store it in y." **Wrong.**
A hardware engineer reads: "there is an AND gate; its inputs are permanently
soldered to `a` and `b`, its output is permanently soldered to `y`."

It is not a step that happens. It is a **fact that is always true**. If `a`
changes, `y` changes by itself, because copper does that. Nothing "runs".

Consequences that trip up every programmer:

| Programming intuition | Hardware reality |
|---|---|
| lines execute in order | all statements exist simultaneously |
| a variable holds a value over time | a wire *is* whatever drives it, right now |
| a loop repeats over time | a loop **duplicates hardware** (4 iterations = 4 copies) |
| `if` chooses a path | `if` builds a **multiplexer**; both paths physically exist |
| calling a function is cheap | instantiating a module costs real gates |
| unused code is harmless | unused logic still burns area until optimised away |

Read that table again after Exercise 03. It will be uncomfortable now and
obvious then.

---

## 2. Anatomy of a module

```systemverilog
`timescale 1ns/1ps          // time unit / precision (see Lesson 02)

module gates_top (          // module NAME — must match the FILENAME
    input  logic a,         // direction   type   name
    input  logic b,
    output logic y_and      // commas between ports, none after the last
);

    assign y_and = a & b;   // the body: what is inside the chip

endmodule                   // every module ends here
```

Directions:

- `input` — signal enters the module
- `output` — signal leaves it
- `inout` — bidirectional; only for real chip pads (see `lab01`'s shared bus)

**Filename must equal module name.** Verilator enforces this with
`DECLFILENAME`. It looks fussy until a project has 200 files and you need to
find `uart_rx` instantly.

---

## 3. The four values — and the truth about our simulator

The language defines **four** values, not two:

| Value | Meaning | Physical situation |
|---|---|---|
| `0` | logic low | driven to ground |
| `1` | logic high | driven to supply |
| `X` | **unknown** | never initialised, or two drivers fighting |
| `Z` | **high impedance** | nothing is driving this wire at all |

`X` is the simulator saying *"you never defined this, and I refuse to guess."*
`Z` means the wire is floating — legitimate on a shared bus where one device
talks at a time, a bug anywhere else.

### The part most tutorials get wrong

**Verilator is a 2-state simulator.** It collapses `X` and `Z` to `0` to run
fast. So:

```systemverilog
logic never_assigned;
$display("%b", never_assigned);   // Verilator: 0     Icarus: x
$display("%b", 4'bz1x0);          // Verilator: 0000  Icarus: z1x0
```

Both outputs are real; `lab01` prints them side by side. What this means for
you:

- **An X-bug is invisible in Verilator.** It will not show red in your
  waveform, because there is no X to show.
- Verilator compensates with *lint*: it reports `UNDRIVEN` when a signal has no
  driver, catching the most common cause of X **statically**, before running.
- When you actually need to see X/Z, use the 4-state simulator:
  `make lab01-icarus`, or `make ex01-icarus`.
- To hunt X-dependence in Verilator, randomise it: `make ex01-xhunt` runs the
  same test twice with different random fills for uninitialised values.
  **Same output twice = safe. Different output = you depend on an X.**

### X does not always spread

The intuitive gem, verified in `lab01`:

```text
0 & X = 0     ← 0 alone decides an AND. X is blocked.
1 & X = X     ← genuinely unknown
1 | X = 1     ← 1 alone decides an OR. X is blocked.
0 | X = X     ← genuinely unknown
```

`0` for AND and `1` for OR are called **controlling values**. This is why one
uninitialised signal does not always poison an entire chip — and why X bugs are
sometimes intermittent rather than total.

---

## 4. Widths: scalars and vectors

```systemverilog
logic        flag;        // 1 bit
logic [7:0]  data;        // 8 bits. bit 7 is the MSB (leftmost), bit 0 the LSB
logic [15:0] addr;        // 16 bits
```

Use `[high:low]` — descending — always. It is universal convention and mixing
directions in one project causes genuinely nasty bugs.

```systemverilog
data[3]         // one bit
data[7:4]       // upper nibble, 4 bits wide
{a, b}          // CONCATENATION: glue two 1-bit signals into a 2-bit bus
{4{1'b1}}       // REPLICATION: 1111
{data, 8'h00}   // 16 bits: data in the high byte, zeros in the low
^data           // REDUCTION XOR: xor all 8 bits together -> 1 bit (parity!)
&data           // reduction AND: 1 only if every bit is 1
|data           // reduction OR: 1 if any bit is set  (a cheap "is non-zero?")
```

Reduction operators are one of Verilog's genuinely elegant features
(DDCA §4.2.3, p. 174). `|data` as "is this bus non-zero" and `^data` as
"parity" will both save you writing loops.

**Types:** in modern RTL use `logic` for everything. `wire` is only needed when
a net has **multiple drivers** (a tri-state bus — see `lab01`, where `logic`
would be a compile error). Old code says `reg` and `wire`; §12 translates.

---

## 5. Writing numbers: `<width>'<base><value>`

```systemverilog
4'b1010     // 4 bits, binary
8'hFF       // 8 bits, hex     = 255
8'o17       // 8 bits, octal
3'd5        // 3 bits, decimal
16'h0000    // explicit zero, 16 bits
'0          // all-zeros, auto-sized to fit the target  (SystemVerilog)
'1          // all-ONES, auto-sized  (not "the number 1"! a classic trap)
4'b1010_1100 // underscores are ignored: use them, they aid reading
2'(i)       // CAST: "treat i as exactly 2 bits"
4'sd7       // signed decimal 7
42          // DANGER: unsized -> at least 32 bits. Avoid in RTL
```

**Always size your literals.** Unsized numbers silently become 32-bit and
produce width-mismatch warnings that hide real bugs among the noise.

`'0` vs `'1` deserves emphasis: `count <= '1;` sets **every bit** to 1
(`4'b1111` = 15), not the value one. Write `4'd1` when you mean one.

### Width mismatches are not pedantry

```systemverilog
logic [3:0] small;
logic [7:0] big;
assign small = big;      // WIDTHTRUNC: top 4 bits silently vanish
assign big   = small;    // WIDTHEXPAND: zero-extended (usually fine)
```

Verilator reports both. Truncation warnings are where real bugs live — a
counter that wraps early, an address that loses its top bits. Fix them by
resizing deliberately rather than muting the warning.

---

## 6. `assign` — continuous assignment

```systemverilog
assign y = a & b;
```

Rules:

- Only for **combinational** logic.
- **Exactly one driver per signal.** Two `assign`s to the same `logic` is a
  compile error; on a `wire` it is a physical short (`lab01`, part 4).
- The right-hand side may be any expression; the left side is a wire.

### Operator toolbox

| Operator | Name | Note |
|---|---|---|
| `&` `\|` `^` | bitwise AND / OR / XOR | operate bit-by-bit on buses |
| `~` | bitwise NOT | inverts every bit |
| `&&` `\|\|` `!` | **logical** AND / OR / NOT | collapse to 1 bit; for conditions |
| `+` `-` `*` | arithmetic | `*` is expensive in hardware; `/` usually unsynthesisable |
| `<<` `>>` | shift left / right (logical) | fills with 0 |
| `>>>` | arithmetic right shift | copies the sign bit — see `lab06` |
| `==` `!=` | equality | **returns X if either side has X** |
| `===` `!==` | equality including X/Z | **testbenches only**, not synthesisable |
| `<` `>` `<=` `>=` | comparison | mind `<=`: also the non-blocking operator |
| `? :` | conditional | this is a **multiplexer** |
| `{}` `{{}}` | concatenate / replicate | |
| `&x` `\|x` `^x` | reduction | one operand, one bit out |

Two traps worth memorising:

1. **`&` vs `&&`.** On single bits they agree. On buses they do not:
   `4'b1010 & 4'b0110` = `4'b0010`, but `4'b1010 && 4'b0110` = `1`. Use `&` for
   data, `&&` for conditions.
2. **Precedence** (DDCA §4.2.6, p. 178). `~` binds tightest; arithmetic beats
   comparison; comparison beats `&`; `&` beats `|`; `? :` is weakest. When in
   doubt, **parenthesise**. Nobody has ever been criticised in review for extra
   brackets.

### The ternary IS a multiplexer

```systemverilog
assign y = sel ? a : b;      // sel=1 -> a, sel=0 -> b
```

That is a complete 2:1 multiplexer — the first task of Exercise 02, in one
line. And it nests:

```systemverilog
assign y = sel[1] ? (sel[0] ? d3 : d2)
                  : (sel[0] ? d1 : d0);   // a 4:1 mux
```

Which is *exactly* the "two stages of 2:1 muxes" hierarchy the book analyses in
DDCA Figure 2.74 (§2.9.1, p. 88). The nesting in your text mirrors the physical
nesting of the gates.

---

## 7. Procedural blocks

Three blocks, three jobs. Never mix them up.

```systemverilog
always_comb begin              // combinational logic, richer than assign
    ...
end

always_ff @(posedge clk) begin // sequential: only acts on the clock edge
    ...
end

initial begin                  // TESTBENCH ONLY. runs once, from time 0
    ...
end
```

- `initial` **never** appears in synthesisable RTL.
- Inside a block, statements are ordered: `if`, `else`, `case`, `for`.
- `always_comb` / `always_ff` are SystemVerilog's improvement over plain
  `always`: they tell the tool your *intent*, so it can **check** it. If your
  `always_comb` accidentally implies memory, you get a warning instead of
  silence. Use them. They exist to catch your mistakes.

### `if` and `case` inside `always_comb`

```systemverilog
always_comb begin
    case (op)
        2'b00:   y = a & b;
        2'b01:   y = a | b;
        2'b10:   y = a ^ b;
        default: y = '0;      // ALWAYS present. see below
    endcase
end
```

### The latch trap — the #1 beginner bug

**In `always_comb`, every possible path must assign every output.**

Miss one and the tool reasons: "on that path the output keeps its old value…
keeping a value requires storage… I shall build a **latch**." You now have
accidental memory in supposedly-combinational logic, and your circuit's output
depends on history.

Two defences, either is fine:

```systemverilog
// (a) cover every case
always_comb begin
    case (sel)
        2'b00:   y = d[0];
        2'b01:   y = d[1];
        2'b10:   y = d[2];
        default: y = d[3];
    endcase
end

// (b) assign a default first, then override
always_comb begin
    y = 1'b0;                 // unconditional, so nothing can be missed
    case (sel)
        2'b00: y = d[0];
        2'b01: y = d[1];
    endcase
end
```

Same rule for `if`: every `if` needs an `else`, or a pre-assigned default.

> **`lab04` demonstrates this in 30 seconds.** It feeds the same input twice
> and gets two different answers. Run it: `toolbox run -c dsd make lab04`.

---

## 8. Blocking `=` vs non-blocking `<=` — the golden rule

```systemverilog
always_comb begin
    y = a & b;          // blocking = in combinational
end

always_ff @(posedge clk) begin
    q <= d;             // non-blocking <= in sequential
end
```

| Block | Operator | Reason |
|---|---|---|
| `assign` | n/a | continuous |
| `always_comb` | `=` | evaluate in order, like an expression |
| `always_ff` | `<=` | every flip-flop updates **simultaneously** |
| `initial` (TB) | `=` | it is test code, behave like software |

**Why `<=` in clocked logic:** it means *"read every right-hand side first,
then update every left-hand side together."* Real flip-flops all capture on the
same edge, so `<=` is a description of physics. With `=`, the result depends on
the order you happened to type your lines — and copper has no idea what order
you typed things in.

```systemverilog
// non-blocking: 3 flip-flops, a shift register
q1 <= d;  q2 <= q1;  q3 <= q2;     // q1's OLD value goes to q2

// blocking: 1 flip-flop fanned out 3 ways
q1  = d;  q2  = q1;  q3  = q2;     // q1 already = d, so all three get d
```

> **`lab03` runs both and prints the difference as a table.** It is the single
> most convincing five minutes in this course:
> `toolbox run -c dsd make lab03`.

Verilator also catches it statically (`BLKSEQ`: "blocking assignment in
sequential block"). For the full engineering argument, read Clifford Cummings'
*"Nonblocking Assignments in Verilog Synthesis, Coding Styles That Kill!"* when
you reach Exercise 04. DDCA covers it in §4.5.4 (p. 201).

---

## 9. Parameters, localparams, enums

```systemverilog
module counter #(
    parameter int WIDTH = 8               // a knob, settable per instance
)(
    input  logic             clk,
    input  logic             rst,
    output logic [WIDTH-1:0] count
);
    localparam int MAX = 2**WIDTH - 1;    // derived constant, not settable
    ...
endmodule

// instantiate with a different size:
counter #(.WIDTH(12)) u_big_counter (.clk, .rst, .count(wide_count));
```

`parameter` = configurable from outside. `localparam` = computed inside, cannot
be overridden. Parameterising is how one well-tested module serves the 4-bit,
8-bit and 16-bit cases in Exercise 03 instead of three copy-pasted ones
(DDCA §4.7, p. 211).

```systemverilog
typedef enum logic [1:0] {S_RED, S_GREEN, S_YELLOW} state_t;
state_t state, next;
```

Named states make Exercise 06 readable *and* make waveforms readable — GTKWave
shows `S_GREEN` instead of `01`. Never bury a bare `2'b10` deep in logic.

---

## 10. Hierarchy: chips inside chips

```systemverilog
module top (input logic a, b, output logic sum, carry);

    half_adder u_ha (          // u_ prefix = "instance", a common convention
        .a     (a),            // .port_name (signal_it_connects_to)
        .b     (b),
        .sum   (sum),
        .carry (carry)
    );

endmodule
```

Three connection styles, in increasing terseness:

```systemverilog
half_adder u_ha (.a(a), .b(b), .sum(sum), .carry(carry));  // explicit
half_adder u_ha (.a, .b, .sum, .carry);                    // shorthand when names match
half_adder u_ha (.*);                                      // auto-connect everything by name
```

`.*` is what `tb_gates.sv` uses. It is excellent in testbenches (fewer lines to
get wrong) and debated in production RTL, because it hides the interface from
the reader. Prefer explicit or shorthand in real designs; `.*` in benches.

**Never connect by position** — `half_adder u_ha (a, b, sum, carry)` is legal
and silently breaks the day someone reorders the port list.

---

## 11. Errors you will actually meet

Every message below was produced by the real toolchain in this repo.

| Message | What it means | Fix |
|---|---|---|
| `DECLFILENAME: Filename 'x' does not match MODULE name: 'y'` | filename ≠ module name | rename the file, or the module |
| `TIMESCALEMOD` | some files declare `` `timescale ``, others do not | put the same `` `timescale `` in every file |
| `LATCH: Latch inferred for signal 'y'` | an `always_comb` path leaves `y` unassigned | cover all branches, or pre-assign a default (§7) |
| `CASEINCOMPLETE: Case values incompletely covered` | a `case` is missing values | add `default:` |
| `BLKSEQ: Blocking assignment in sequential block` | you used `=` inside `always_ff` | use `<=` (§8) |
| `COMBDLY: Non-blocking assignment in combinational process` | you used `<=` inside `always_comb`/`always_latch` | use `=` |
| `UNDRIVEN: Signal is not driven` | nothing assigns this signal — the classic X source | drive it, or delete it |
| `UNUSEDSIGNAL: Bits of signal are not used` | you declared/read less than you thought | often a *symptom* of a forgotten branch — investigate before muting |
| `WIDTHTRUNC` | assigning wide into narrow; bits are being discarded | resize deliberately |
| `WIDTHEXPAND` | assigning narrow into wide | usually benign; size the literal to silence it |
| `MULTIDRIVEN` | two processes drive one signal | pick one owner per signal |
| `UNOPTFLAT` | combinational feedback loop (output feeds its own input) | redesign — real gates cannot do this without a register |
| `PROCASSINIT` | `logic clk = 0;` **and** an `always` writing `clk` | initialise and drive in one process (Lesson 02 §5) |

**Never mute a warning you do not understand.** When you must mute one
locally, say why:

```systemverilog
/* verilator lint_off UNUSEDSIGNAL */
// d[3] is intentionally reserved for the 8-bit variant
input logic [3:0] d,
/* verilator lint_on UNUSEDSIGNAL */
```

Turn lint off for a *region*, never for a whole file.

---

## 12. Reading the book's older Verilog

DDCA Chapter 4 is worth every minute, but it predates SystemVerilog's tidier
keywords. Translate as you read:

| Book (Verilog-2001) | This repo (SystemVerilog) | Why ours is better |
|---|---|---|
| `wire y;` | `logic y;` | one type for almost everything |
| `reg q;` | `logic q;` | `reg` never meant "register"; it confused everyone for 20 years |
| `always @(*)` | `always_comb` | the tool now checks you did not create a latch |
| `always @(posedge clk)` | `always_ff @(posedge clk)` | the tool now checks it really is a flip-flop |
| `input [3:0] a` | `input logic [3:0] a` | explicit type |
| `parameter N = 8;` | `parameter int N = 8;` | typed constants |
| `1'bx` in RTL | avoid in RTL; fine in TB `===` checks | |

The **rules are identical**; only the spelling improved. When a book example
uses `reg` inside `always @(posedge clk)`, that is our `logic` inside
`always_ff`.

---

## Drills

1. Declare a 16-bit input bus `data_in` and a 1-bit output `parity`.
2. Write one `assign` that makes `parity` the XOR of all 16 bits. Then write it
   again using only the two bytes separately, and argue they are the same.
3. What four values can a `logic` signal hold? Which two does Verilator model?
4. `0 & X` is `0` but `1 & X` is `X`. Explain in one sentence.
5. Why does `case` inside `always_comb` need `default`?
6. Which assignment operator belongs in `always_ff`, and what does it mean?
7. What does `count <= '1;` do to an 8-bit `count`? What did the author
   probably intend?
8. `assign y = a + b > c & d;` — add the brackets that make the intent
   unambiguous, given `+` > `>` > `&`.
9. You get `WIDTHTRUNC` on `assign small4 = big8;`. Give two different correct
   fixes and say when each is right.
10. Write a 4:1 mux twice: once with nested ternaries, once with `always_comb` +
    `case`. Which would you rather review?

### Answers

1. `input logic [15:0] data_in;` and `output logic parity;`
2. `assign parity = ^data_in;` — reduction XOR over all 16 bits. Equivalently
   `assign parity = (^data_in[15:8]) ^ (^data_in[7:0]);` XOR is associative, so
   grouping the bits any way you like gives the same answer. The first form is
   what you should write.
3. `0`, `1`, `X`, `Z`. Verilator models only `0` and `1` — it maps `X`/`Z` to
   `0` (`lab01`).
4. `0` is AND's **controlling value**: it determines the output alone, so the
   unknown input cannot affect the result. `1` is not controlling for AND, so
   the answer genuinely depends on the unknown.
5. Because an uncovered case leaves the output unassigned on that path, and the
   only hardware that can "keep the old value" is a storage element — so
   synthesis infers a latch.
6. `<=`, non-blocking: sample every right-hand side, then update every
   left-hand side simultaneously — which is what physical flip-flops sharing a
   clock edge actually do.
7. It sets `count` to `8'b11111111` (255), because `'1` means *all bits one*.
   The author almost certainly meant `8'd1`.
8. `assign y = ((a + b) > (c & d));` — though the original parses as
   `(a+b) > (c & d)` only if you trust the table; brackets remove all doubt and
   cost nothing.
9. (a) `assign small4 = big8[3:0];` — correct when you genuinely want the low
   nibble; the intent is now explicit. (b) widen the destination to
   `logic [7:0] small4;` — correct when the truncation was the bug. Choose by
   asking which one the *specification* wanted.
10. Ternary: `assign y = s[1] ? (s[0] ? d3 : d2) : (s[0] ? d1 : d0);`
    Case version:
    ```systemverilog
    always_comb begin
        case (s)
            2'b00:   y = d0;
            2'b01:   y = d1;
            2'b10:   y = d2;
            default: y = d3;
        endcase
    end
    ```
    The `case` version, for anything wider than 2:1 — it scales to 8:1 without
    becoming unreadable, and the `default` protects you.

---

## Before moving on

- [ ] Ran `lab01`, `lab03`, `lab04` and can state each one's takeaway
- [ ] Understand that Verilator hides X, and know two ways to see it anyway
- [ ] Can state the `=` / `<=` rule without hesitation
- [ ] Know why every `case` needs `default`
- [ ] Read the Verilog parts of DDCA §4.2 and §4.4

**Next:** [Lesson 02 — Testbenches and simulation](02_testbench_and_simulation.md)
