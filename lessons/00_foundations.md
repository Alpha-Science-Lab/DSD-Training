# Lesson 00 — Foundations: From Electricity to Logic Gates

This lesson assumes you have NEVER done anything with hardware. Read slowly. Do the drills at the end.

---

## 1. A bit is a voltage

Inside every chip are billions of tiny wires. Each wire is either at low voltage (~0 V) or high voltage (~1-3.3 V). Humans find exact voltages annoying, so we only use two words:

| Wire voltage | We call it |
|---|---|
| Low | `0` |
| High | `1` |

That is all a **bit** is: "which of two states is this wire in?"

A voltage between low and high is **forbidden territory**. A signal stuck there has no defined value. This state has a name — **metastability** — and it causes real hardware failures. Remember it.

---

## 2. The transistor: a switch controlled by electricity

A transistor (MOSFET) is a switch. It has 3 terminals:

- **Gate** — the control input
- **Source/Drain** — the connection it opens or closes

There are two flavors, and they behave as opposites:

| Type | Turns ON when gate is... | When ON, it connects its wire to... |
|---|---|---|
| NMOS | `1` | Ground (`0`) — pulls things DOWN |
| PMOS | `0` | Power rail (`1`) — pulls things UP |

Everything digital — your phone, a GPU, an FPGA — is arrangements of these two switches.

---

## 3. Building the NOT gate from 2 transistors

```text
        power rail (= 1)
             |
         [PMOS]   <- gate wired to INPUT
             |
INPUT -------+------- OUTPUT
             |
         [NMOS]   <- gate wired to INPUT
             |
       ground rail (= 0)
```

Walk through both cases:

| INPUT | PMOS (ON when 0) | NMOS (ON when 1) | OUTPUT |
|---|---|---|---|
| 0 | ON -> output connected to 1 | OFF | **1** |
| 1 | OFF | ON -> output connected to 0 | **0** |

The output is always the opposite of the input. That circuit IS the NOT gate.

---

## 4. NAND: the gate that can build everything

Put two PMOS in parallel (top) and two NMOS in series (bottom). Result:

| A | B | A NAND B |
|---|---|---|
| 0 | 0 | 1 |
| 0 | 1 | 1 |
| 1 | 0 | 1 |
| 1 | 1 | 0 |

Output goes LOW only if BOTH inputs are HIGH.

**Why care? NAND alone can build NOT, AND, OR, XOR — everything.** You could theoretically build an entire computer from one type of gate. Real chips don't do this, but it proves gates are just Lego bricks.

---

## 5. Truth tables: the complete ID card of a circuit

For any circuit with no memory, you can write EVERY possible input combination and the output for each. That table fully defines the circuit. Two inputs = 4 rows (2^2). N inputs = 2^N rows.

## 6. The seven gates of Exercise 01

| Gate | Expression | True when... |
|---|---|---|
| AND | `a & b` | both inputs are 1 |
| OR | `a \| b` | at least one input is 1 |
| NOT | `~a` | input is 0 (output = opposite) |
| NAND | `~(a & b)` | NOT(AND) — false only when both 1 |
| NOR | `~(a \| b)` | NOT(OR) — true only when both 0 |
| XOR | `a ^ b` | inputs are DIFFERENT |
| XNOR | `~(a ^ b)` | inputs are SAME (a 1-bit equality tester) |

Memorize the *meaning*, not just symbols:

- AND = "both" (strict AND-gate bouncer)
- OR = "any"
- XOR = "difference detector"
- XNOR = "sameness detector"

XOR is the most important gate in computing: it appears in adders (sum bit), parity checks, comparisons, and cryptography.

---

## 7. Combinational vs Sequential — the most important split in digital design

| | Combinational | Sequential |
|---|---|---|
| Memory? | None. Output = pure function of current inputs | Has memory (flip-flops) |
| Output depends on | Present inputs only | Past history too |
| Example | Adder, MUX, decoder | Counter, register, CPU |
| Verilog keyword | `assign`, `always_comb` | `always_ff @(posedge clk)` |

Exercises 01–03 are combinational. Exercise 04 onward introduces the clock and sequential logic.

---

## 8. What "RTL", "HDL", and all these tools actually are

- **HDL** (Hardware Description Language): Verilog/SystemVerilog. Text that DESCRIBES circuits.
- **RTL** (Register Transfer Level): the style of HDL code that maps cleanly to real registers + logic.
- **Simulator** (Verilator): runs your described circuit in software so you can test it before paying for silicon.
- **Synthesis**: converts RTL into actual logic gates for a real device.
- **FPGA** (e.g., Tang Nano 9K): a reprogrammable chip whose logic blocks YOU configure. Perfect for learning.
- **Testbench**: a simulation-only wrapper that feeds inputs into your design and checks outputs automatically.

The golden workflow (from the README, now decoded):

```text
write RTL -> write testbench -> simulate -> inspect waves -> fix -> synthesize -> program FPGA
```

Rule zero: **never go to hardware before simulation passes.**

---

## Drills (do on paper, answers below)

1. Fill the truth table for a 3-input AND. How many rows?
2. Your friend says "NOR is universal too." Prove it by building NOT from NOR.
3. What single gate tells you if two bits are equal?
4. A wire sits at 1.7 V on a 3.3 V system. Is that a valid bit?

### Answers

1. 8 rows (2^3); output is 1 only for `111`.
2. NOT x = `x NOR x`. (NOR with itself flips the bit.)
3. XNOR.
4. No. It's in the forbidden region; value undefined (metastability risk).

---

Next: [Lesson 01 — Verilog syntax from absolute zero](01_verilog_from_zero.md)

Book pairing: DDCA Chapter 1 covers this material with full depth - read
sections 1.5 (logic gates) and skim 1.7 (CMOS transistors) when ready.

If any concept here doesn't land: **All About Circuits Vol IV (Digital)** and
**Ben Eater's breadboard videos** explain gates even more slowly, with physical
hardware you can watch switch (see Lesson 04).
