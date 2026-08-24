# Lesson 01 — Verilog/SystemVerilog Syntax From Absolute Zero

Goal: after this lesson you can READ almost any simple RTL file and WRITE Exercise-01-level code with full understanding.

---

## 1. The one idea behind the whole language

> A Verilog file describes CHIPS. A `module` is a chip. Ports are its metal pins.

When you write Verilog you are not writing a program that runs top-to-bottom.
You are drawing a circuit diagram in text form. Every statement describes
hardware that exists SIMULTANEOUSLY and PERMANENTLY.

---

## 2. Anatomy of a module

```systemverilog
module gates_top (          // module NAME (must match filename!)
    input  logic a,         // direction  type  name
    input  logic b,
    output logic y_and      // commas between ports, none on last
);
    assign y_and = a & b;   // body: describe what's inside the chip

endmodule                   // every module ends with endmodule
```

Directions:

- `input`  — signal flows INTO the module
- `output` — signal flows OUT
- `inout`  — bidirectional (rare; ignore for now)

---

## 3. The four signal values (this surprises everyone)

A `logic` wire can hold FOUR values, not two:

| Value | Meaning | Real hardware equivalent |
|---|---|---|
| `0` | logic low | wire pulled to ground |
| `1` | logic high | wire pulled to power |
| `X` | **unknown** — could be 0 or 1 | un-initialized flip-flop, conflict |
| `Z` | high impedance — connected to NOTHING | wire dangling in the air |

`X` is how simulation says "you never set this." Seeing X in a waveform = bug to hunt.
`Z` usually means "you forgot to drive this" or a bus nobody owns right now.

---

## 4. Types and widths: scalars vs vectors

One bit = scalar. Many bits side by side = vector (a bus):

```systemverilog
logic        flag;       // 1 bit
logic [7:0]  byte_wide;  // 8 bits, bit 7 is the LEFTMOST/MSB, bit 0 is LSB
```

Slicing and combining:

```systemverilog
byte_wide[3]            // single bit number 3
byte_wide[7:4]          // upper nibble (4 bits)
{a, b}                  // concatenation: glue 2 one-bit wires into 2-bit bus
{4{1'b0}}               // replication: 0000 (four copies of 0)
```

For beginners: use `logic` for everything. (Old Verilog had `wire` and `reg`;
modern SystemVerilog replaces both in RTL with `logic`. You will still SEE those
words in old code.)

---

## 5. Writing numbers: the `<width>'<base><value>` pattern

```systemverilog
4'b1010     // 4 bits, binary, value 1010
8'hFF       // 8 bits, hex FF (= 255)
3'd5        // 3 bits, decimal 5
'0          // ALL zeros, auto-sized to whatever fits ("fill with zero")
2'(i)       // sizing cast: "treat i as exactly 2 bits"
42          // DANGER: unsized decimal - at least 32 bits! avoid in RTL
```

---

## 6. Continuous assignment: `assign`

```systemverilog
assign y = a & b;
```

Read it as: "wire y is SOLDERED to the result of a AND b. Forever."
Not executed once. It is an eternal truth about wires. If a or b change, y
changes automatically, instantly (after tiny gate delay), like physics.

You can ONLY use `assign` on wires you are driving combinationally, and each
wire should have exactly ONE driver (two drivers fighting = short circuit).

### Operator toolbox

| Operator | Name | Example |
|---|---|---|
| `&` | AND | `a & b` |
| `\|` | OR | `a \| b` |
| `^` | XOR | `a ^ b` |
| `~` | NOT (bitwise invert) | `~a` |
| `+` `-` `*` | arithmetic | `a + b` |
| `<<` `>>` | shift left/right | `a << 2` |
| `==` `!=` | compare (can return X!) | `a == b` |
| `===` `!==` | compare INCLUDING x/z (testbenches only) | `y !== 1'b1` |
| `? :` | conditional (a MUX!) | `s ? a : b` |

`s ? a : b` means: if s is 1, output a; if s is 0, output b. That IS a 2-to-1
multiplexer. Exercise 02 in one character... well, three.

---

## 7. Procedural blocks: when `assign` isn't enough

There are exactly THREE blocks you need:

```systemverilog
always_comb begin        // COMBINATIONAL logic (advanced assign)
    ...
end

always_ff @(posedge clk) begin   // SEQUENTIAL: runs only on clock rising edge
    ...
end

initial begin            // TESTBENCHES ONLY - runs once at time 0
    ...
end
```

Rules:

- `initial` NEVER goes in synthesizable RTL. Ever.
- Inside procedural blocks you use statements in ORDER: `if`, `else`,
  `case`, `for`, etc.

### if / case inside always_comb

```systemverilog
always_comb begin
    if (sel)
        y = a;
    else
        y = b;
end
```

```systemverilog
always_comb begin
    case (op)                    // op is e.g. 2 bits wide
        2'b00: y = a & b;
        2'b01: y = a | b;
        2'b10: y = a ^ b;
        default: y = '0;         // ALWAYS have a default - prevents latches!
    endcase
end
```

**The latch trap:** in `always_comb`, every path must assign EVERY output.
Miss one branch and synthesis builds a LATCH (memory element you did not want).
Verilator warns about this. Take warnings seriously.

---

## 8. Blocking `=` vs non-blocking `<=` (THE golden rule)

```systemverilog
// combinational -> blocking =
always_comb begin
    y = a & b;
end

// sequential (clocked) -> non-blocking <=
always_ff @(posedge clk) begin
    q <= d;
end
```

Why: `<=` means "compute all right-hand sides NOW, update all left-hand sides
at the clock edge, simultaneously" — which is exactly how physical flip-flops
behave. Using `=` inside `always_ff` creates sim/synth mismatches and races.

Memorize this table:

| Block | Assignment | Reason |
|---|---|---|
| `assign` | n/a | continuous |
| `always_comb` | `=` | order matters within the block |
| `always_ff` | `<=` | simultaneous flip-flop update |
| `initial` (TB) | `=` | software-like test code |

For the complete engineering reasoning (race conditions, scheduling regions),
read Clifford Cummings' paper *"Nonblocking Assignments in Verilog Synthesis,
Coding Styles That Kill!"* when you reach Exercise 04 - it ends all confusion
permanently. Quick syntax lookups: TutorialsPoint Verilog, VerificationGuide
(see Lesson 04).

---

## 9. Parameters, localparams, enums (writing code humans can read)

```systemverilog
module counter #(
    parameter int WIDTH = 8          // configurable knob, set per-instance
)(
    input  logic clk,
    output logic [WIDTH-1:0] count
);
    localparam int MAX = 2**WIDTH-1; // constant computed inside, not configurable
```

```systemverilog
typedef enum logic [1:0] {RED, GREEN, YELLOW} light_t;  // named states (Ex 06!)
light_t state, next_state;
```

Never write magic numbers like `2'b10` deep inside logic when a name would do.

---

## 10. Hierarchy: chips inside chips

```systemverilog
module top (input logic a, b, output logic sum);

    half_adder u_half (             // instance name u_half (u_ prefix convention)
        .a   (a),                   // .port_name(signal_name)
        .b   (b),
        .sum (sum)
    );

endmodule
```

Or connect by name matching: `half_adder u_half (.*)` — auto-connects ports to
same-named signals (what our testbench used).

---

## 11. Errors you WILL meet (and what they mean)

| Message | Real meaning | Fix |
|---|---|---|
| `DECLFILENAME` | filename != module name | rename file or module |
| `TIMESCALEMOD` | some modules have `timescale`, others don't | add same timescale everywhere |
| `LATCH` / inferred latch warning | an `always_comb` path doesn't assign an output | cover all branches + default |
| `UNOPTFLAT` | combinational feedback loop (output feeds its own inputs) | redesign; real circuits can't do this |
| width mismatch warnings | 8-bit thing assigned into 3-bit thing | size things explicitly (`2'(i)`) |

---

## Drills

1. Declare: an 16-bit input bus called `data_in`, a 1-bit output `parity`.
2. Write an `assign` making `parity` = XOR of all 8 LOW bits of data_in XOR all 8 HIGH bits. (Hint: `^data_in[15:8] ^ ^data_in[7:0]` — check yourself.)
3. What values can a logic signal hold?
4. Why does `case` need `default`?
5. Which assignment operator belongs in `always_ff`?

Answers:
1. `input logic [15:0] data_in` / `output logic parity`
2. `assign parity = (^data_in[15:8]) ^ (^data_in[7:0]);` (`^bus` reduces XOR across all bits)
3. 0, 1, X, Z
4. Missing branches infer latches in combinational blocks
5. `<=`

---

Next: [Lesson 02 — Testbenches and simulation](02_testbench_and_simulation.md)

Book pairing: DDCA Chapter 4 is the language reference for everything here.
Note it uses older style (`reg`/`wire`, `always @(*)`) - we use modern
SystemVerilog (`logic`, `always_comb`, `always_ff`). Same rules, newer spelling.
