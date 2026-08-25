# Lesson 07 — Sequential Logic & FSM Theory

Everything with memory: latches, flip-flops, registers, counters, state
machines. This is the theory behind Exercises 04–07. **Read this before
Exercise 04.**

**Book:** DDCA 1st ed. Chapter 3. §3.2 (p. 103), §3.3 (p. 113), §3.4 (p. 117),
§3.5 (p. 133). The HDL forms are in §4.4 (p. 190) and §4.6 (p. 206).

**Lab for this lesson:** `lab07` (latch vs flip-flop) and `lab03` (`=` vs `<=`).

---

## 1. The memory ladder

Each rung fixes a problem in the rung below.

### SR latch — the first circuit that remembers

Two cross-coupled NOR gates (DDCA §3.2.1, p. 105). `S` (set) drives the output
to 1, `R` (reset) drives it to 0, and with both low it **holds its last value**.

The insight worth pausing on: memory does not require a special component. It
comes from **feedback** — the output is wired back to the input, so the circuit
holds itself in place. Two ordinary gates, arranged in a loop, remember.

Problem: `S=R=1` is illegal (it asks for 1 and 0 at once), and releasing both
simultaneously leaves the output undefined.

### D latch — one data input, level-sensitive

Add an enable and derive S/R from a single `D` (DDCA §3.2.2, p. 107). Illegal
states are now impossible. But:

> **While enable is HIGH the latch is TRANSPARENT** — `q` follows `d`
> continuously, like an open window. When enable falls, the window shuts and the
> last value freezes.

Problem: if `d` wobbles while enabled, `q` copies every wobble. State can change
many times per clock cycle, at times that depend on when data happened to
arrive.

### D flip-flop — edge-triggered

Two latches back to back with opposite enables (master–slave, DDCA §3.2.3,
p. 108). The result samples `d` **only at the instant the clock rises**, then
ignores it entirely until the next rising edge. A camera shutter, not a window.

| Device | Captures | RTL |
|---|---|---|
| D latch | the whole time enable is high | `always_latch` — and you should almost never write it |
| D flip-flop | at the rising clock edge only | `always_ff @(posedge clk)` |

> **`lab07` puts both in one simulation** and wiggles `d` at awkward moments.
> Verified output:
>
> ```text
>    time  clk  d | q_latch  q_ff | what happened
>      10    1    1 |    1       1   | flop captured d at the clock edge
>      15    1    0 |    0       1   | LATCH followed d mid-cycle (flop did not)
>      18    1    1 |    1       1   | LATCH followed d mid-cycle (flop did not)
>      20    0    1 |    1       1   | clk fell: latch locks its last value
> ```
>
> One storage element updated **twice inside one clock cycle** (t=15 and t=18)
> while the flip-flop held steady. Run `make lab07`, then `make wave-lab07`.

### Register, enable, reset

- **Register** = N flip-flops sharing one clock, storing an N-bit value
  (§3.2.4, p. 108).
- **Enabled flip-flop** = a mux in front: keep the old value when disabled
  (§3.2.5, p. 109).
- **Resettable flip-flop** = forced to a known value (§3.2.6, p. 110).

```systemverilog
// The four shapes you will write for the rest of the course.
always_ff @(posedge clk) q <= d;                        // plain

always_ff @(posedge clk) if (en) q <= d;                // enabled
                                                        // no else needed: this is
                                                        // sequential, holding is free

always_ff @(posedge clk) begin                          // synchronous reset
    if (rst) q <= '0;
    else     q <= d;
end

always_ff @(posedge clk or negedge rst_n) begin         // ASYNCHRONOUS reset
    if (!rst_n) q <= '0;
    else        q <= d;
end
```

Note the asymmetry with `always_comb`: **inside `always_ff` an unassigned path is
fine**, because holding the previous value is exactly what a flip-flop does. The
"every branch must assign" rule (Lesson 01 §7) applies to `always_comb` only.

### Which reset should you use?

| | Synchronous (`if (rst)`) | Asynchronous (`or negedge rst_n`) |
|---|---|---|
| Reset takes effect | at the next clock edge | immediately |
| Needs a running clock | yes | no |
| Timing analysis | simple — reset is just another input | needs care on the release edge |
| Risk | none unusual | releasing near a clock edge can cause metastability |
| **This course** | **default — use this** | only when the spec demands it |

Synchronous reset is our default: it is simpler to reason about, friendly to FPGA
fabric, and it cannot create a metastable release. The book often shows
asynchronous; that is a 2007 ASIC habit. If you use async reset, always release
it synchronously — a *reset synchroniser*.

---

## 2. The synchronous discipline

Unclocked feedback is chaos. DDCA §3.3.1 (p. 113) shows the failure modes: a
ring of inverters oscillates forever, and a race between two paths gives
different answers on different chips. The fix is a rule, not a circuit:

> **All flip-flops share one clock. Combinational logic sits only *between*
> registers. State changes only on clock edges.**

```text
        clk ───┬──────────┬──────────┬────
               │          │          │
        ──►[ reg ]──comb──►[ reg ]──comb──►[ reg ]──►
                    ▲                ▲
              bounded delay    bounded delay
              must finish inside one clock period
```

What this buys you:

1. **Time becomes discrete.** "The state at cycle 7" is a well-defined thing.
2. **Analysis becomes possible.** One question per path: does it settle within
   one clock period? A tool can check that automatically.
3. **Glitches stop mattering.** Combinational outputs are only read at edges,
   long after settling (Lesson 06 §6).
4. **Composability.** Any two synchronous blocks can be connected and the result
   is still analysable.

Every design in DSD-101 follows this. Both major bug classes we have met —
the accidental latch (`lab04`) and blocking assignment in `always_ff` (`lab03`) —
are violations of this discipline, which is why they matter so much.

---

## 3. Setup, hold, and where clock speed comes from

A flip-flop is not instantaneous. Its datasheet gives four numbers:

| Symbol | Name | Meaning |
|---|---|---|
| `t_setup` | setup time | `d` must be **stable before** the clock edge |
| `t_hold` | hold time | `d` must **stay stable after** the edge |
| `t_pcq` | clock-to-Q propagation | worst-case delay from edge to `q` settled |
| `t_ccq` | clock-to-Q contamination | best-case delay before `q` starts moving |

Around each edge there is a small window during which `d` must not move. Violate
it and the flop may capture the wrong value — or go metastable (§6 below).

### The setup constraint — this sets your clock frequency

For data leaving one flop, crossing logic, and arriving at the next flop before
the next edge (DDCA Equation 3.12, p. 136):

```text
T_c  ≥  t_pcq  +  t_pd  +  t_setup
```

Rearranged for the only term you actually control (Equation 3.13):

```text
t_pd  ≤  T_c − (t_pcq + t_setup)
```

`t_pcq + t_setup` is the **sequencing overhead** — cycle time you spend on the
flip-flops rather than on useful logic.

**Worked example.** Suppose `t_pcq` = 0.5 ns, `t_setup` = 0.3 ns, and your
combinational logic's critical path is `t_pd` = 4.2 ns.

```text
T_c ≥ 0.5 + 4.2 + 0.3 = 5.0 ns   ->   f_max = 1/5.0 ns = 200 MHz
```

Now suppose you target the Tang Nano 9K's 27 MHz clock (37.04 ns period). Your
logic budget is:

```text
t_pd ≤ 37.04 − (0.5 + 0.3) = 36.24 ns
```

Enormous headroom — which is why beginner FPGA designs at 27 MHz essentially
never fail timing. The lesson is not "timing does not matter"; it is *know where
your headroom is*, because Exercise 03's ripple-carry adder and Exercise 09's
integrated system are where it starts to disappear.

Synthesis reports this as **slack** and **WNS** (worst negative slack). Positive
slack = met timing. Negative = failed. Learn the words now.

### The hold constraint — and why it is scarier

For data **not** to race through and corrupt the *same* edge (Equations 3.14 and
3.15, p. 137):

```text
t_ccq + t_cd  ≥  t_hold        ->        t_cd  ≥  t_hold − t_ccq
```

Notice what is absent: **`T_c` does not appear.** So:

> A hold violation **cannot be fixed by slowing the clock.** The only fix is to
> add delay to the logic — i.e. redesign.

DDCA is blunt about it (p. 137): a setup failure means shipping a slower part; a
hold failure on an ASIC means months and millions to re-spin. On an FPGA the
tools fix hold automatically inside a clock domain, so you will rarely meet it —
but you must know why the two constraints are not symmetric.

Most flip-flops are designed with `t_hold` ≤ `t_ccq` so that back-to-back flops
with no logic between them are always safe (Equation 3.16).

---

## 4. Counters: a register plus arithmetic

```systemverilog
always_ff @(posedge clk) begin
    if (rst)          count <= '0;
    else if (en)      count <= count + 1'b1;
end
```

That is it — a register whose next value comes from an adder (DDCA §5.4.1,
p. 254). Change the combinational function and you change the counter:

| Want | Next-state function |
|---|---|
| up | `count + 1` |
| down | `count - 1` |
| up/down | `dir ? count - 1 : count + 1` |
| count to N then wrap | `(count == N) ? '0 : count + 1` |
| shift register | `{count[N-2:0], serial_in}` |

The last row is worth noticing: a shift register is *also* just a register with a
different next-state function. `lab03`'s three-flop chain is exactly this.

### Clock dividers, with Tang Nano 9K numbers

You cannot slow a clock down by ANDing it with something — that produces a
glitchy mess called a gated clock, and it breaks the synchronous discipline.
Instead, **count** at full speed and produce a slow *enable* or *toggle*.

The board's clock is **27 MHz**. To blink an LED once per second:

```text
counts needed = 27,000,000 per second
bits needed   = ceil(log2(27,000,000)) = 25      (2^24 = 16.8M < 27M < 33.5M = 2^25)
```

```systemverilog
localparam int DIV = 27_000_000 - 1;      // 0 .. 26,999,999 inclusive
logic [24:0] tick_count;
logic        tick;

always_ff @(posedge clk) begin
    if (rst) begin
        tick_count <= '0;
        tick       <= 1'b0;
    end else if (tick_count == DIV) begin
        tick_count <= '0;
        tick       <= 1'b1;               // one-cycle pulse, once per second
    end else begin
        tick_count <= tick_count + 1'b1;
        tick       <= 1'b0;
    end
end
```

`tick` is a **one-cycle-wide enable**, not a new clock. Everything still runs on
the single 27 MHz clock and simply *does something* when `tick` is high. That is
the correct pattern for Exercise 05, and it keeps the whole design in one clock
domain.

Useful reference numbers for a 27 MHz clock:

| Interval | Cycles | Counter bits |
|---|---|---|
| 1 µs | 27 | 5 |
| 1 ms | 27,000 | 15 |
| 100 ms | 2,700,000 | 22 |
| 1 s | 27,000,000 | 25 |
| 20 s | 540,000,000 | 30 |

**Simulation tip:** never simulate a real 1-second divider — that is 27 million
clock edges of waiting. Parameterise the divide value and override it in the
testbench:

```systemverilog
module blinker #(parameter int DIV = 27_000_000) (...);
// TB: blinker #(.DIV(10)) dut (...);   // 10 cycles instead of 27 million
```

This is the single most useful parameterisation habit in FPGA work.

---

## 5. Finite State Machines

An FSM is the general form of "a circuit that does different things depending on
what happened before". Traffic lights (Ex06), UART framing (Ex07), command
parsing (Ex09) — all FSMs.

Structurally (DDCA Figure 3.22, p. 117): **next-state logic**, a **state
register**, and **output logic**. `k` flip-flops give up to 2^k states.

### Moore vs Mealy

| | **Moore** | **Mealy** |
|---|---|---|
| Outputs depend on | state only | state **and** current inputs |
| Output timing | changes only after a clock edge | can change mid-cycle with the input |
| Glitches | no — outputs come from registered state | possible |
| States needed | sometimes more | sometimes fewer |
| Reaction speed | one cycle later | same cycle |

**Default to Moore.** Its outputs are clean and registered, which keeps the
synchronous discipline intact. Use Mealy only when you specifically need a
same-cycle response.

For a traffic light, Moore is the natural fit: the light colour *is* the state.

### The design procedure — follow it every single time

DDCA §3.4.1 (p. 117) walks this with a worked example. Memorise the five steps:

```text
1. Draw the state transition DIAGRAM
   circles = states, arrows = transitions, arrow labels = input conditions
2. Choose an ENCODING
   binary (fewest flops) or one-hot (fastest, simplest next-state logic)
3. Write the STATE TRANSITION TABLE
   current state + inputs -> next state
4. Write the OUTPUT TABLE
   state -> outputs        (Moore)
   state + inputs -> outputs (Mealy)
5. CODE it: three separate blocks
```

Do steps 1–4 **on paper before touching the keyboard.** An FSM you coded without
drawing is an FSM you cannot verify, because you have no independent statement of
what it should do.

### The book's example is your Exercise 06

DDCA §3.4.1 designs a **traffic-light controller** for the intersection of
Academic Ave. and Bravado Blvd., with two traffic sensors — state diagram,
encoding, transition table, equations, and the HDL in §4.6 (p. 206). Read it
before Exercise 06 and you will be implementing a worked example instead of
inventing from nothing.

### The canonical three-block shape

```systemverilog
// 1. TYPES: named states. Never bare numbers.
typedef enum logic [1:0] {
    S_RED    = 2'b00,
    S_GREEN  = 2'b01,
    S_YELLOW = 2'b10
} state_t;

state_t state, next;

// 2. STATE REGISTER — the only sequential block. Reset lives here, and
//    nothing else does.
always_ff @(posedge clk) begin
    if (rst) state <= S_RED;
    else     state <= next;
end

// 3. NEXT-STATE LOGIC — purely combinational. No clock, no reset.
always_comb begin
    next = state;                    // default: stay put. Kills latch risk dead.
    case (state)
        S_RED:    if (timer_done) next = S_GREEN;
        S_GREEN:  if (timer_done) next = S_YELLOW;
        S_YELLOW: if (timer_done) next = S_RED;
        default:  next = S_RED;      // catches illegal/corrupted encodings
    endcase
end

// 4. OUTPUT LOGIC — Moore: a pure function of state.
assign red_led    = (state == S_RED);
assign yellow_led = (state == S_YELLOW);
assign green_led  = (state == S_GREEN);
```

Why three blocks and not one clever one? **Reviewability.** A reviewer asks
three questions and each maps to exactly one block:

1. Is the state register clean, with reset and nothing else? → block 2
2. Are all transitions legal and complete? → block 3
3. Do the outputs match the specification? → block 4

The `next = state;` default on the first line of `always_comb` is the habit worth
copying. It makes an inferred latch structurally impossible and it encodes the
right default behaviour ("stay in this state unless told otherwise").

And keep `default:` even when you have covered every named state: with 2 bits and
3 states, `2'b11` is reachable if a cosmic ray or a bad reset corrupts the
register, and `default` guarantees recovery instead of a permanent hang.

### Encoding choice

| Encoding | 5 states needs | Next-state logic | Use when |
|---|---|---|---|
| **Binary** | 3 flops | more complex | states are many, flops are scarce |
| **One-hot** | 5 flops | very simple, very fast | FPGAs — flip-flops are abundant, and this is often the faster result |

On an FPGA, one-hot is frequently the better choice, and synthesis tools will
sometimes re-encode for you (DDCA §3.4.2, p. 123). Write it readably with an
`enum` and let the tool decide.

---

## 6. Metastability and synchronisers — mandatory for Exercise 07

Everything above assumed inputs change safely away from clock edges. An input
from **outside** your clock domain — a button, a UART line from a PC — obeys no
such rule. Eventually it will change exactly inside the setup/hold window.

When that happens the flip-flop can enter **metastability** (DDCA §3.5.4,
p. 143): its output hovers between 0 and 1 for an unbounded time before
resolving randomly. It is not a design mistake you can eliminate; it is physics.
You can only make it *arbitrarily unlikely*.

The fix is the **two-flop synchroniser** (§3.5.5, p. 144):

```systemverilog
logic btn_meta, btn_sync;

always_ff @(posedge clk) begin
    btn_meta <= btn_raw;    // may go metastable -- accepted
    btn_sync <= btn_meta;   // by now it has almost certainly resolved
end
// use btn_sync everywhere. NEVER use btn_raw in logic.
```

The first flop may be metastable; it is given a full clock period to settle
before the second flop samples it. This does not make failure impossible — it
makes the mean time between failures astronomically long (often longer than the
age of the universe), which is the engineering standard.

Rules to internalise now:

1. **Every asynchronous input gets a two-flop synchroniser before use.**
2. **Never feed a raw async signal into two different places** — they can resolve
   differently and your design sees contradictory values.
3. Multi-bit async buses need more than this (handshakes or FIFOs) — beyond our
   scope, but know that per-bit synchronisers are *not* sufficient for a bus.

Exercise 07's UART RX line comes from a PC. This is where you use it.

---

## 7. Reading sequential waveforms

After Exercise 04, waveforms change character. Three checks, every time:

1. **Registered outputs change only just after a rising clock edge.** That
   staircase look *is* the discipline working.
2. **An input change takes effect on the NEXT edge.** New engineers read this as
   "one cycle late". It is not late; it is correct, and it is what makes timing
   analysis possible.
3. **A registered output changing without a clock edge is a bug** —
   combinational logic has leaked into something you believed was clocked.

`lab07`'s waveform is the reference picture: the flop's trace has square corners
locked to clock edges; the latch's trace hugs `d` whenever the clock is high.

---

## Drills

1. Why is a D latch dangerous in synchronous design while a D flip-flop is safe?
2. A 12-bit counter runs at 27 MHz. How long until it wraps around?
3. A traffic light must hold green for at least 20 s at 27 MHz. How many counter
   bits, and what value do you count to?
4. In the canonical three-block FSM, which block contains the reset? Why only
   that one?
5. Why does an unassigned path inside `always_ff` **not** create a latch, when
   the same thing inside `always_comb` does?
6. `t_pcq` = 0.4 ns, `t_setup` = 0.2 ns, critical path `t_pd` = 3.4 ns. What is
   the maximum clock frequency?
7. Your design fails hold time. Your colleague suggests lowering the clock
   frequency. Respond.
8. Why keep `default:` in an FSM `case` that already lists every named state?
9. A push-button is wired straight into your FSM's next-state logic. What is
   wrong and what is the fix?
10. You need a 1 Hz blink from a 27 MHz clock, and you must simulate the design
    in under a second of wall-clock time. How?

### Answers

1. A latch is **transparent** while enabled, so data can flow *through* it
   mid-cycle: state changes at unpredictable times, feedback loops close while it
   is open (causing oscillation), and one cycle's logic can steal time from the
   next, which destroys timing analysis. A flip-flop samples once per edge, so
   state changes at exactly one predictable instant per cycle.
2. 2^12 = 4096 counts. 4096 / 27×10^6 = **151.7 µs** per full wrap.
3. 20 s × 27×10^6 = **540,000,000** cycles. 2^29 = 536,870,912 < 540,000,000 <
   2^30, so you need **30 bits**, and you count to 539,999,999 (i.e. compare
   against `DIV = 540_000_000 - 1`).
4. The **`always_ff` state-register block**. Reset's only job is to force the
   *state* to a known value; the combinational next-state and output blocks are
   pure functions of state and inputs, so they need no reset and would only be
   confused by one.
5. Because holding the previous value is exactly what a flip-flop *does* — the
   storage element already exists, so "no assignment" means "keep the register's
   value", which is free. In `always_comb` there is no storage element, so "keep
   the old value" forces the tool to *invent* one, and that invention is the
   latch.
6. `T_c ≥ 0.4 + 3.4 + 0.2 = 4.0 ns`, so `f_max = 1 / 4.0 ns = **250 MHz**`.
7. It will not help. The hold constraint is
   `t_cd ≥ t_hold − t_ccq` — the clock period `T_c` does not appear in it, so
   changing the clock changes nothing. A hold violation is a race *within* one
   edge, and the only fix is to increase the contamination delay through the
   logic, i.e. redesign the path.
8. Because the encoding has unused values. Three states in 2 bits leaves `2'b11`
   reachable through corruption, a bad power-up, or an incomplete reset. Without
   `default` the FSM has no defined transition out of that value and can hang
   forever; with it, the machine self-heals to a known state.
9. The button is **asynchronous** to your clock, so it will eventually change
   inside the setup/hold window and drive the state register metastable — and
   because it feeds several places in the next-state logic, different flops can
   resolve differently and the FSM can enter an impossible state. Fix: pass it
   through a **two-flop synchroniser** and use only the synchronised version,
   everywhere.
10. Parameterise the divider (`parameter int DIV = 27_000_000`) and override it
    from the testbench (`blinker #(.DIV(10)) dut (...)`). The synthesised
    hardware keeps the real value; simulation uses a tiny one. Do not simulate
    27 million clock edges to watch one LED toggle.

---

## Before moving on

- [ ] Ran `lab07` and can explain the two mid-cycle latch updates
- [ ] Ran `lab03` and can state the `=` / `<=` rule and its consequence
- [ ] Can write the canonical three-block FSM from memory
- [ ] Can compute f_max from `t_pcq`, `t_pd`, `t_setup`
- [ ] Can explain why hold violations ignore the clock period
- [ ] Know the two-flop synchroniser and when it is required
- [ ] Read DDCA §3.2, §3.3, §3.4; skim §3.5

**Next:** [Lesson 08 — Numbers & Arithmetic](08_numbers_and_arithmetic.md), required before Exercise 03.

**Depth:** Clifford Cummings' FSM coding-style papers are the industry-standard
treatment of exactly the three-block pattern above; Nandland's FSM video is the
gentlest introduction. Both in [Lesson 04](04_resources.md).
