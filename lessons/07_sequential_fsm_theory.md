# Lesson 07 — Sequential Logic & FSM Theory (DDCA Ch 3)

Everything with memory: registers, counters, FSMs. This is the theory behind
Exercises 04-06. Read this BEFORE Exercise 04.

---

## 1. The memory ladder: latch -> flip-flop -> register

**SR latch**: two cross-coupled NOR gates. Set input makes output 1, Reset
makes it 0. First circuit that REMEMBERS. Problem: S=R=1 is illegal.

**D latch**: level-sensitive memory. While enable is HIGH, output follows D.
When enable drops, the last value freezes. Problem: if D wiggles while enabled,
output follows every wiggle.

**D flip-flop (DFF)**: edge-triggered. Samples D ONLY at the rising clock edge,
ignores everything else. Built from two latches back-to-back (master-slave).

| Device | When it captures | RTL keyword |
|---|---|---|
| Latch | whole time enable=1 | (shouldn't appear in your RTL!) |
| Flip-flop | rising edge of clk | `always_ff @(posedge clk)` |

**Register** = N DFFs sharing one clock, storing an N-bit bus.
**Enabled FF** = mux in front: `if (en) q <= d;`
**Resettable FF** = `if (rst) q <= '0;` - synchronous reset is our default style.

## 2. The synchronous discipline (the book's central idea)

Bad things happen when logic feeds back without a clock - signals race around
loops infinitely fast, values become meaningless. The fix:

> ALL flip-flops share ONE clock. Combinational logic sits BETWEEN registers,
> never inside feedback without a register. State updates only on edges.

```text
      clk goes to every [] box
                 |
   [reg]--comb--[reg]--comb--[reg]
          ^^^^^^ bounded-delay logic ^^^^^^
```

This converts analog chaos into clean digital steps. Every design in DSD-101
follows this pattern.

## 3. Setup & hold: why clocks can't be infinitely fast

For a DFF to sample correctly:

- **Setup time (t_setup)**: D must be stable BEFORE the clock edge arrives.
- **Hold time (t_hold)**: D must stay stable AFTER the edge for a moment.

Max clock frequency comes from:

```text
T_clk >= t_pcq + t_pd + t_setup     (pcq = clock-to-Q delay of source FF)
```

The slowest path between any two registers (**critical path**) sets your FPGA's
achievable speed. Synthesis reports this as WNS/slack - remember the term.
Hold violations are fixed by adding delay, not slowing the clock.

## 4. Counters = register + arithmetic

```systemverilog
always_ff @(posedge clk) begin
    if (rst)       count <= '0;
    else if (en)   count <= count + 1'b1;
end
```

That's Ex04's up-counter: a register whose next value comes from a +1 adder.
Down/up-down counters just change the combinational function. Clock dividers =
counter where one bit (or terminal count) drives output.

## 5. Finite State Machines — the design PROCEDURE

FSMs implement any behavior expressible as states + transitions. Traffic light
(Ex06), UART byte receiver (Ex07), command parsers (Ex09) - all FSMs.

The book's 5-step method. Memorize it; we will follow it EVERY time:

```text
1. Draw the state transition diagram (states as circles, arrows labeled by inputs)
2. Choose state encoding (binary / one-hot) -> N flip-flops
3. Write NEXT-state table: f(current_state, inputs)
4. Write OUTPUT table: g(current_state [, inputs])
5. Code it: always_ff for state register + always_comb for next/output logic
```

### Moore vs Mealy

- **Moore**: outputs depend on STATE only. Clean, glitch-resistant, one-cycle
  latency. Default choice.
- **Mealy**: outputs depend on state AND current inputs. Fewer states possible,
  faster reaction, but outputs can glitch mid-cycle.

Traffic light = Moore (the light color IS the state). UART RX start-bit detect =
naturally Mealy-ish (edge-triggered response). We'll default to Moore.

### Canonical Verilog shape (three blocks - never mix them)

```systemverilog
typedef enum logic [1:0] {S_RED, S_GREEN, S_YELLOW} state_t;
state_t state, next;

always_ff @(posedge clk)                 // 1: state register ONLY
    if (rst) state <= S_RED;
    else     state <= next;

always_comb begin                        // 2: next-state logic ONLY
    case (state)
        S_RED:    next = timer_done ? S_GREEN  : S_RED;
        S_GREEN:  next = timer_done ? S_YELLOW : S_GREEN;
        default:  next = S_RED;          // catches illegal encodings!
    endcase
end

assign red_led    = (state == S_RED);    // 3: Moore output logic
assign yellow_led = (state == S_YELLOW);
assign green_led  = (state == S_GREEN);
```

Why three separate blocks? Reviewability. A senior reading your FSM wants to
verify "is the state register clean?" then "are transitions legal?" then "do
outputs match spec?" - each question maps to exactly one block.

Depth pairing: Cummings' FSM coding-style papers (sunburst-design.com/papers)
are the industry-standard treatment of exactly this pattern, and Nandland's
FSM video is the gentlest intro - both in Lesson 04. Watch/read both before
Exercise 06.

## 6. Timing of sequential circuits: what waves show you now

In GTKWave after Ex04+, expect TWO-step changes: inputs change -> nothing
visible until next clock edge -> THEN state/output update. If your output
changes WITHOUT a clock edge: you built combinational leakage (bug).
This "everything waits for the edge" look IS synchronous design working.

## Drills

1. Why is a D latch dangerous in synchronous design but a DFF safe?
2. Counter period: 12-bit counter at 27 MHz - how long to wrap around?
3. Traffic light needs min green 20 s @ 27 MHz. How many counter bits?
4. In the canonical FSM code, which block holds the reset?

Answers:
1. Latch is transparent while enabled - feedback loops see changing data and race; DFF samples once per edge, giving deterministic state updates.
2. 4096 counts / 27e6 Hz = ~151.7 us... per full wraparound = 4096/27MHz ≈ 151.7 µs.
3. 20 s x 27 MHz = 540,000,000 cycles -> need 30 bits (2^29 < 5.4e8 < 2^30). This is exactly Ex05's divider math.
4. The always_ff block - reset is part of the state REGISTER only.

---

Next: apply everything in [Exercise 02](../02_mux_decoder_encoder/) once we start it.
