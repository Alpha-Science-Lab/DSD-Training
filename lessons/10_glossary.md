# Lesson 10 — Glossary

Every term used in this course, defined once, with the lesson that teaches it
and the DDCA section that formalises it. Use this when you hit a word mid-lesson
and do not want to lose your place.

**Book references** are DDCA 1st ed. (Harris & Harris, 2007).

---

## A

**Abstraction** — deliberately ignoring lower-level detail so you can reason at
one level at a time. The organising principle of the whole field.
*Lesson 00 §9 · DDCA §1.2.1, p. 4*

**ALU (Arithmetic/Logic Unit)** — a block that performs a selected arithmetic or
logic operation on two operands, chosen by an opcode. The heart of a CPU.
*Exercise 03 · DDCA §5.2.4, p. 242*

**Always block** — a procedural block. `always_comb` for combinational logic,
`always_ff` for clocked logic, `always_latch` for intentional latches.
*Lesson 01 §7 · DDCA §4.2, §4.4*

**Arithmetic right shift (`>>>`)** — right shift that replicates the sign bit,
preserving a signed value. Contrast **logical right shift**.
*Lesson 08 §8*

**Asynchronous** — not related to your clock. Asynchronous inputs must be
synchronised before use, or they cause metastability.
*Lesson 07 §6 · DDCA §3.3.3, p. 116*

---

## B

**Baud rate** — bits per second on a serial line. 9600 baud = one bit every
104.17 µs.
*Exercise 07*

**Behavioural** — describing *what* a circuit does (`assign y = a + b;`) rather
than which gates make it. Contrast **structural**.
*DDCA §4.3, p. 185*

**Binary field** — the domain of Boolean algebra: every value is 0 or 1.
*DDCA §2.3.1, p. 57*

**Bit** — one binary digit; physically, one wire in one of two voltage states.
*Lesson 00 §1*

**Bitstream** — the configuration file that programs an FPGA to become your
circuit.
*Lesson 00 §8*

**Blocking assignment (`=`)** — executes immediately, in order, like software.
Correct in `always_comb` and testbenches; **wrong** in `always_ff`.
*Lesson 01 §8 · `lab03` · DDCA §4.5.4, p. 201*

**Boolean algebra** — the algebra of 0/1 values, with AND, OR and NOT. The
mathematics of combinational logic.
*Lesson 06 §2 · DDCA §2.3, p. 56*

**Bubble pushing** — sliding inversions through gates using De Morgan's theorem
until they cancel, so a mixed circuit becomes readable.
*Lesson 06 §4 · DDCA §2.5.2, p. 67*

**Bus** — a multi-bit signal, e.g. `logic [7:0] data`.
*Lesson 01 §4*

---

## C

**Carry (flag)** — set when an **unsigned** result does not fit in the available
bits. Simply bit N of an N-bit addition. **Not** the same as overflow.
*Lesson 08 §5 · `lab06`*

**Case statement** — multi-way branch. In combinational logic it **must** have a
`default:`, or it infers a latch.
*Lesson 01 §7 · DDCA §4.5.1, p. 198*

**CDC (Clock Domain Crossing)** — moving a signal between two unrelated clocks.
Requires a synchroniser (single bit) or a handshake/FIFO (multi-bit).
*Lesson 07 §6*

**Clock** — the periodic signal that defines when state may change. All
flip-flops in a synchronous design share one.
*Lesson 07 §2*

**Clock divider** — logic that produces a slower *enable* from a fast clock by
counting. Do **not** gate the clock itself.
*Lesson 07 §4 · Exercise 05*

**Clock skew** — the difference in arrival time of the same clock edge at
different flip-flops. Eats into your timing budget.
*DDCA §3.5.3, p. 140*

**CMOS (Complementary MOS)** — logic built from nMOS/pMOS pairs, one pulling up
and one pulling down. Everything modern is CMOS.
*Lesson 00 §2–3 · DDCA §1.7, p. 26*

**Combinational logic** — output is a pure function of present inputs. No
memory. Same inputs always give the same output.
*Lesson 00 §7 · DDCA Ch 2*

**Combining (T10)** — the theorem `B·C + B·~C = B`, which every K-map grouping
applies.
*Lesson 06 §2–3 · DDCA Table 2.3, p. 59*

**Contamination delay (`t_cd`)** — the **minimum** time before an output *starts*
to change. Sets the hold-time margin.
*Lesson 06 §6 · DDCA §2.9.1, p. 84*

**Controlling value** — the input value that determines a gate's output alone:
`0` for AND, `1` for OR. Why X does not always propagate.
*Lesson 01 §3 · `lab01`*

**Covering (T9)** — the theorem `B + B·C = B`; deletes a redundant term.
*Lesson 06 §2 · DDCA Table 2.3, p. 59*

**Critical path** — the slowest input-to-output path in a block. Determines
`t_pd`, and therefore maximum clock frequency.
*Lesson 06 §6, Lesson 07 §3 · DDCA §2.9.1, p. 84*

---

## D

**De Morgan's theorem (T12)** — `~(A & B) = ~A | ~B`, and its dual. Lets you
convert between NAND/OR and NOR/AND forms.
*Lesson 06 §4 · DDCA Table 2.3, p. 59*

**Decoder** — converts an N-bit code into one of 2^N one-hot outputs.
*Exercise 02 · DDCA §2.8.2, p. 82*

**D flip-flop (DFF)** — edge-triggered one-bit memory. Samples `d` only at the
clock edge. The building block of all state in this course.
*Lesson 07 §1 · `lab07` · DDCA §3.2.3, p. 108*

**D latch** — level-sensitive one-bit memory. Transparent while enabled. Avoid.
*Lesson 07 §1 · `lab07` · DDCA §3.2.2, p. 107*

**Don't care (X in a K-map)** — an input combination that cannot occur or whose
output does not matter. Include it in a group only when it makes the group
bigger. Free optimisation.
*Lesson 06 §3 · DDCA §2.7.3, p. 77*

**Duality** — swap AND↔OR and 0↔1 in any Boolean identity and it remains true.
*DDCA §2.3, p. 57*

**DUT (Device Under Test)** — the module a testbench instantiates and exercises.
Also UUT (Unit Under Test).
*Lesson 02 §3 · DDCA §4.8, p. 214*

---

## E–F

**Enable** — a control input that decides whether a register updates. Implemented
as `if (en) q <= d;`.
*Lesson 07 §1 · DDCA §3.2.5, p. 109*

**Encoder** — the inverse of a decoder: converts a one-hot input to a binary
code. A **priority encoder** resolves multiple simultaneous inputs by rank.
*Exercise 02*

**Exhaustive verification** — testing every possible input combination. For N
inputs that is 2^N cases; when feasible it is a **proof**, not a sample.
*Lesson 02 §10 · `lab05`*

**Fixed point** — representing fractions by declaring some bits fractional.
Addition works unchanged; multiplication needs realignment.
*Lesson 08 §10 · DDCA §5.3.1, p. 249*

**Flag** — a status bit output alongside a result: Carry, Zero, Overflow,
Negative.
*Lesson 08 §5 · Exercise 03*

**Flip-flop** — see **D flip-flop**.

**Forbidden zone** — the voltage band between valid `0` and valid `1`. A signal
there has no defined logic value.
*Lesson 00 §1 · DDCA §1.6.2, p. 22*

**FPGA (Field Programmable Gate Array)** — a chip of reconfigurable logic blocks
and interconnect. Loading a bitstream makes it *become* your circuit.
*Lesson 00 §8 · DDCA §5.6.2, p. 268*

**FSM (Finite State Machine)** — next-state logic + state register + output
logic. The general form of "behaviour that depends on history".
*Lesson 07 §5 · Exercise 06 · DDCA §3.4, p. 117*

**Full adder** — adds three bits (a, b, carry-in) producing sum and carry-out.
*Lesson 08 §9 · DDCA §5.2.1, p. 233*

**Functionally complete** — a set of gates sufficient to build any Boolean
function. `{NAND}` alone qualifies; so does `{NOR}`.
*Lesson 00 §4*

---

## G–H

**Gated clock** — ANDing a clock with an enable. Produces glitches and breaks
timing analysis. Use a *clock enable* on the flip-flops instead.
*Lesson 07 §4*

**Glitch (hazard)** — more than one output transition from a single input
transition, caused by unequal path delays. Harmless in synchronous design
because outputs are only sampled at clock edges.
*Lesson 06 §6 · `lab02` · DDCA §2.9.2, p. 88*

**Gray code** — an ordering where consecutive values differ in exactly one bit.
Why K-map axes are labelled `00, 01, 11, 10`.
*Lesson 06 §3*

**Half adder** — adds two bits, producing sum and carry. No carry-in.
*Lesson 08 §9*

**Hazard** — see **glitch**. (Chapter 7 uses the word for a different
pipelining concept.)

**HDL (Hardware Description Language)** — a language for describing circuits.
Verilog, SystemVerilog, VHDL.
*Lesson 00 §8 · DDCA Ch 4*

**Hierarchy** — building large designs from instantiated smaller modules. One of
the three complexity-management tools.
*Lesson 01 §10 · DDCA §1.2, p. 4*

**Hold time (`t_hold`)** — how long data must remain stable **after** a clock
edge. A hold violation **cannot** be fixed by slowing the clock.
*Lesson 07 §3 · DDCA §3.5.1, p. 134*

---

## I–L

**Idempotency (T3)** — `B & B = B`. Why overlapping K-map groups are free.
*Lesson 06 §2*

**Inertial delay** — a gate cannot output a pulse shorter than its own delay, so
slow gates filter narrow glitches. Verified in `lab02`.
*Lesson 06 §6*

**Inferred latch** — a latch created accidentally, because an `always_comb` path
left an output unassigned. A bug, not a style issue.
*Lesson 01 §7 · `lab04`*

**Instantiation** — creating a copy of a module inside another module. Each
instance is real, separate hardware.
*Lesson 01 §10*

**K-map (Karnaugh map)** — a truth table arranged in Gray-code order so that
minimisation opportunities become visually adjacent groups.
*Lesson 06 §3 · DDCA §2.7, p. 71*

**Latch** — see **D latch**.

**Lint** — static analysis of source code without simulating. The cheapest and
highest-yield debugging step available.
*Lesson 02 §9, Lesson 09 §3*

**Literal** — one appearance of a variable in an equation. `A·B + A·C` has 4
literals. The usual measure of circuit size in minimisation.
*Lesson 06 §1*

**Logical right shift (`>>`)** — right shift filling with 0. Correct for
unsigned values, wrong for negative signed values.
*Lesson 08 §8*

**LSB / MSB** — Least / Most Significant Bit. In `logic [7:0] d`, `d[0]` is LSB
and `d[7]` is MSB.
*Lesson 01 §4*

---

## M–N

**Maxterm** — an OR of all inputs, complemented so the term is 0 on exactly one
row. Used in Product-of-Sums.
*Lesson 06 §1 · DDCA §2.2.3, p. 56*

**Mealy machine** — an FSM whose outputs depend on state **and** current inputs.
Faster reaction, can glitch.
*Lesson 07 §5 · DDCA §3.4.3, p. 126*

**Metastability** — a flip-flop hovering between 0 and 1 for an unbounded time
after its setup/hold window was violated. Unavoidable in principle; made
arbitrarily unlikely by synchronisers.
*Lesson 07 §6 · DDCA §3.5.4, p. 143*

**Minterm** — an AND of all inputs, complemented so the term is 1 on exactly one
row. Used in Sum-of-Products.
*Lesson 06 §1 · DDCA §2.2.2, p. 54*

**Moore machine** — an FSM whose outputs depend on state only. Clean, registered
outputs. **The default choice.**
*Lesson 07 §5 · DDCA §3.4.3, p. 126*

**MOSFET** — the transistor used in digital logic; a voltage-controlled switch.
*Lesson 00 §2 · DDCA §1.7.4, p. 28*

**Multiplexer (mux)** — selects one of several inputs based on a select signal.
`assign y = s ? a : b;` is a 2:1 mux.
*Exercise 02 · DDCA §2.8.1, p. 79*

**NAND** — `~(a & b)`. Functionally complete, and cheaper than AND in CMOS.
*Lesson 00 §4*

**Netlist** — a design expressed as gate instances and the wires between them.
Synthesis output.
*Lesson 00 §8*

**Noise margin** — how much interference a signal can absorb and still be read
correctly. The reason the digital abstraction works.
*Lesson 00 §1 · DDCA §1.6.3, p. 23*

**Non-blocking assignment (`<=`)** — sample all right-hand sides, then update all
left-hand sides simultaneously. **Mandatory in `always_ff`.**
*Lesson 01 §8 · `lab03` · DDCA §4.5.4, p. 201*

---

## O–P

**One-hot** — an encoding where exactly one bit is 1. Common for FSM state on
FPGAs: more flip-flops, simpler and faster next-state logic.
*Lesson 07 §5 · DDCA §3.4.2, p. 123*

**Overflow (flag)** — set when a **signed** result does not fit. Detected when
two same-signed operands produce the opposite sign. **Independent of carry.**
*Lesson 08 §5 · `lab06`*

**Parameter** — a compile-time constant that can be overridden per instance.
`localparam` cannot be overridden.
*Lesson 01 §9 · DDCA §4.7, p. 211*

**Parity** — one bit indicating whether the number of 1s is even or odd.
Computed as reduction XOR: `^data`.
*Lesson 00 §6, Lesson 01 §4*

**Place & route** — deciding where each logic element physically sits and how
wires connect them. Runs after synthesis.
*Lesson 00 §8*

**Product-of-Sums (PoS)** — AND of maxterms, derived from the rows where the
output is 0.
*Lesson 06 §1 · DDCA §2.2.3, p. 56*

**Propagation delay (`t_pd`)** — **maximum** time from an input change until all
outputs have settled. Along the critical path.
*Lesson 06 §6 · DDCA §2.9.1, p. 84*

---

## Q–R

**Quine–McCluskey** — an algorithm that performs K-map minimisation
systematically, for any number of variables. What your synthesis tool descends
from.
*Lesson 06 §3*

**Reduction operator** — a unary operator applied across all bits of a bus:
`^data` (parity), `|data` (non-zero?), `&data` (all ones?).
*Lesson 01 §4 · DDCA §4.2.3, p. 174*

**Register** — N flip-flops sharing a clock, storing an N-bit value.
*Lesson 07 §1 · DDCA §3.2.4, p. 108*

**Regularity** — making blocks uniform so they compose, e.g. one full-adder
repeated N times. A complexity-management tool.
*Lesson 00 §9 · DDCA §1.2, p. 4*

**Reset** — forcing state to a known value. **Synchronous** reset takes effect at
a clock edge (our default); **asynchronous** reset acts immediately.
*Lesson 07 §1 · DDCA §3.2.6, p. 110*

**Ripple-carry adder** — N full adders chained so each carry feeds the next.
Simple; delay grows linearly with width.
*Lesson 08 §9 · DDCA §5.2.1, p. 233*

**RTL (Register Transfer Level)** — the style of HDL that maps cleanly onto
registers plus combinational logic between them. "Synthesisable RTL" means
staying in this style.
*Lesson 00 §8*

---

## S

**Sequencing overhead** — `t_pcq + t_setup`: the part of each clock period spent
on flip-flops rather than useful logic.
*Lesson 07 §3 · DDCA §3.5.2, p. 136*

**Sequential logic** — logic with memory; output depends on input history.
*Lesson 00 §7 · DDCA Ch 3*

**Setup time (`t_setup`)** — how long data must be stable **before** a clock
edge. Combined with `t_pd` and `t_pcq`, it sets maximum clock frequency.
*Lesson 07 §3 · DDCA §3.5.1, p. 134*

**Sign extension** — widening a signed value by replicating its sign bit, so the
value is preserved. Zero-extension is correct only for unsigned.
*Lesson 08 §7*

**Sign/magnitude** — a signed representation with a separate sign bit. Has two
zeros and breaks ordinary addition. Not used.
*Lesson 08 §4 · DDCA §1.4.6, p. 15*

**Slack** — timing margin. Positive = met timing; negative = failed. **WNS** is
the worst (most negative) slack in the design.
*Lesson 07 §3*

**SoP (Sum-of-Products)** — OR of minterms, derived from the rows where the
output is 1. The standard starting form.
*Lesson 06 §1 · DDCA §2.2.2, p. 54*

**SR latch** — two cross-coupled NOR gates; the first circuit that remembers.
Illegal state when both inputs are asserted.
*Lesson 07 §1 · DDCA §3.2.1, p. 105*

**Static discipline** — the rules about valid input/output voltage levels that
make the digital abstraction reliable.
*Lesson 00 §1 · DDCA §1.6.5, p. 24*

**Structural** — describing a circuit as instantiated components and wires,
rather than behaviour.
*DDCA §4.3, p. 185*

**Synchroniser** — two flip-flops in series used to bring an asynchronous signal
safely into your clock domain.
*Lesson 07 §6 · DDCA §3.5.5, p. 144*

**Synchronous design** — one clock, all state in flip-flops, combinational logic
only between registers. The discipline that makes design analysable.
*Lesson 07 §2 · DDCA §3.3, p. 113*

**Synthesis** — translating RTL into a gate/LUT netlist for a target device.
*Lesson 00 §8 · DDCA §4.1.3, p. 169*

---

## T–Z

**Testbench** — non-synthesisable module that instantiates the DUT, drives
stimulus, and checks results.
*Lesson 02 · DDCA §4.8, p. 214*

**Test vector** — one set of inputs plus the expected outputs.
*Lesson 02 §4 · DDCA §4.8, p. 214*

**Timescale** — `` `timescale unit/precision ``. Defines what `#1` means and how
finely time is rounded.
*Lesson 02 §2 · DDCA §4.2.10, p. 182*

**Transparent** — a latch's state while enabled: output follows input
continuously. The property that makes latches unsuitable for our designs.
*Lesson 07 §1 · `lab07`*

**Tri-state** — a driver that can release a wire entirely, outputting `Z`. Lets
several devices share one bus, one at a time.
*Lesson 01 §3 · `lab01` · DDCA §2.6.2, p. 70*

**Truth table** — every input combination and the corresponding output. A
complete specification of a combinational circuit.
*Lesson 00 §5*

**Two's complement** — signed representation where the top bit has weight
−2^(N−1). One zero, and ordinary addition works. Universal.
*Lesson 08 §4 · `lab06` · DDCA §1.4.6, p. 15*

**UART** — Universal Asynchronous Receiver/Transmitter. Serial protocol: start
bit, data bits, optional parity, stop bit.
*Exercise 07*

**VCD (Value Change Dump)** — a plain-text waveform file recording every signal
transition with a timestamp. What GTKWave reads.
*Lesson 03 §1*

**Verilator** — our primary simulator: compiles Verilog to C++, very fast,
excellent lint, **2-state** (X and Z become 0).
*Lesson 02 §2*

**Vector** — a multi-bit signal. See **bus**.

**WNS (Worst Negative Slack)** — the worst timing margin in the design. Negative
means timing failed.
*Lesson 07 §3*

**X** — unknown value. The simulator saying "you never defined this". Verilator
cannot represent it; Icarus can.
*Lesson 01 §3 · `lab01` · DDCA §2.6.1, p. 69*

**XOR** — `a ^ b`, true when inputs differ. The most useful two-input gate:
adders, parity, comparison, controllable inversion, encryption.
*Lesson 00 §6*

**Z** — high impedance; no driver on the wire. Legitimate on a shared bus, a bug
elsewhere.
*Lesson 01 §3 · `lab01` · DDCA §2.6.2, p. 70*

**Zero flag** — set when a result is all zeros. `assign zero = ~|result;`
*Lesson 08 §5*

---

**Back to:** [lessons index](README.md)
