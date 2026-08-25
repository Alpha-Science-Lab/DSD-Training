# Lesson 00 — Foundations: From Electricity to Logic Gates

**Assumes:** you have never touched hardware.
**After this lesson you can:** explain why digital circuits are reliable, read
any truth table, and say exactly what a gate is made of.

**Book:** DDCA 1st ed. Chapter 1 "From Zero to One" (p. 3).
Read §1.3 (p. 7), §1.5 (p. 19), §1.6 (p. 22) alongside this lesson.

---

## 1. The one trick that makes computers possible

Here is the problem. Electricity is **continuous**: a wire can sit at 0 V,
0.4 V, 1.13 V, 2.9 V. Nature is analog and noisy. Every wire picks up
interference from its neighbours, every component is slightly the wrong value,
everything drifts when it heats up.

Now stack a billion of those on one chip and ask for a *correct* answer.

The trick is to **throw information away on purpose**:

> Declare a range of low voltages to mean `0`, a range of high voltages to
> mean `1`, and refuse to care about the exact value.

That is the **digital abstraction** (DDCA §1.3, p. 7). A gate that receives a
slightly-corrupted 0.3 V still outputs a clean, full-strength 0 V. Noise gets
**removed at every single gate** instead of accumulating.

| Wire voltage (3.3 V system) | Meaning |
|---|---|
| near 0 V | `0` |
| near 3.3 V | `1` |
| in between | **forbidden** — no defined meaning |

An analogy that holds up: consider photocopying a page a hundred times. A
photograph turns to grey mush, because each copy keeps the previous copy's
errors. Typed text survives, because each generation gets *re-read as letters*
and re-printed cleanly. Digital logic is the typed text. Every gate re-reads
and re-prints.

### Noise margins: how much abuse is allowed

Real gates promise more than "low-ish and high-ish" (DDCA §1.6.3, p. 23).
An output promises to drive **beyond** the level an input demands, and the gap
between those two promises is the **noise margin** — the amount of
interference a wire can pick up and still be understood.

```text
        output promises           input requires
   1  ──── V_OH ────────►  ...  ──── V_IH ────  "definitely 1"
                                  ▲ noise margin (high)
        forbidden zone            ▼ noise margin (low)
   0  ──── V_OL ────────►  ...  ──── V_IL ────  "definitely 0"
```

This is why "it's just 0s and 1s" is not a simplification — it is a
*guarantee* engineers designed and paid for.

**The forbidden zone matters to you later.** A signal that lands there has no
defined value. When a flip-flop is forced to sample exactly at that moment, it
can hang mid-way for an unbounded time: **metastability** (DDCA §3.5.4,
p. 143). You will meet it for real in Exercise 07, when data arrives from a PC
that has no idea what your clock is doing.

---

## 2. The transistor: a switch that electricity operates

A MOSFET is a switch with three terminals. Forget the physics; keep the
behaviour:

- **Gate** — the control knob (a voltage, not a wire you push)
- **Source / Drain** — the two ends of the switch contact

Two flavours, exact opposites (DDCA §1.7.4, p. 28):

| Type | Switch closes when gate is | Good at passing | Job in a circuit |
|---|---|---|---|
| nMOS | `1` | `0` (ground) | pull the output **down** |
| pMOS | `0` | `1` (power) | pull the output **up** |

Each type only does one job well. nMOS is a strong pull-down and a weak
pull-up; pMOS is the reverse. So they are always used **in pairs**, one to pull
up and one to pull down. That pairing is what the "C" in **CMOS** means:
*complementary*.

---

## 3. Building a NOT gate from exactly 2 transistors

```text
              power (1)
                 │
              ┌──┴──┐
   INPUT ────►│pMOS │      closes when INPUT = 0
              └──┬──┘
                 ├────────── OUTPUT
              ┌──┴──┐
   INPUT ────►│nMOS │      closes when INPUT = 1
              └──┬──┘
                 │
             ground (0)
```

Trace both cases; there are only two (DDCA §1.7.5, p. 31):

| INPUT | pMOS (closes on 0) | nMOS (closes on 1) | OUTPUT is connected to | OUTPUT |
|---|---|---|---|---|
| 0 | **closed** | open | power | **1** |
| 1 | open | **closed** | ground | **0** |

Notice: exactly one switch is closed at a time. Output is always driven, never
floating, never shorted. That is the CMOS design rule, and it is why the output
is a *clean* full-voltage signal rather than a weakened copy of the input.

**This is the whole game.** Everything else in this course — adders, memories,
a UART, a CPU — is that idea repeated. A Tang Nano 9K holds a few million
transistors. Your phone's chip holds billions of *this*.

---

## 4. NAND: the gate that can build every other gate

Put two pMOS in **parallel** on top and two nMOS in **series** underneath
(DDCA §1.7.6, p. 31). The output gets pulled down only when *both* nMOS
conduct, i.e. only when both inputs are 1:

| A | B | A NAND B |
|---|---|---|
| 0 | 0 | 1 |
| 0 | 1 | 1 |
| 1 | 0 | 1 |
| 1 | 1 | **0** |

NAND is **functionally complete**: with NAND alone you can build anything.

```text
NOT a    = a NAND a
a AND b  = NOT(a NAND b)     = (a NAND b) NAND (a NAND b)
a OR  b  = (NOT a) NAND (NOT b)
```

Check the first one yourself: feed the same signal into both inputs. Rows
`00` and `11` are the only reachable ones, giving 1 and 0 — an inverter.

Two reasons this matters:

1. **Conceptually**: there is no magic ingredient in a computer. One repeated
   switch pattern is sufficient. (Nand2Tetris builds an entire computer on
   exactly this observation.)
2. **Practically**: in CMOS, NAND and NOR are *cheaper and faster* than AND and
   OR, because AND is literally built as NAND followed by NOT. Series nMOS
   pull-down is naturally inverting; non-inverting gates cost extra. This is
   why real synthesised netlists are full of NANDs.

---

## 5. Truth tables: a circuit's complete ID card

For a circuit with **no memory**, list every possible input combination and the
output for each. That table is not a description of the circuit — it *is* the
circuit, completely specified.

- 1 input → 2 rows
- 2 inputs → 4 rows
- 3 inputs → 8 rows
- N inputs → **2^N rows**

That exponential is the good news and the bad news. Good: for small circuits
you can test *every* case and be genuinely finished — see `lab05`. Bad: at 32
inputs there are 4 billion rows, which is why Chapter 2's algebra exists.

---

## 6. The seven gates of Exercise 01

| Gate | Verilog | Says | Reads as |
|---|---|---|---|
| AND | `a & b` | both | "and" |
| OR | `a \| b` | at least one | "or" |
| NOT | `~a` | the opposite | "not" |
| NAND | `~(a & b)` | not both | "nand" |
| NOR | `~(a \| b)` | neither | "nor" |
| XOR | `a ^ b` | **exactly one** — they differ | "difference detector" |
| XNOR | `~(a ^ b)` | they are the same | "equality detector" |

Learn the *meaning*, not the symbol:

- **AND** = a strict door: every condition must hold.
- **OR** = a lenient door: any condition will do.
- **XOR** = "are these different?"
- **XNOR** = "are these the same?" — a 1-bit comparator.

**XOR earns special attention.** It is the most useful two-input gate in
computing, and it shows up everywhere you will go:

- the sum bit of an adder is `a ^ b ^ carry_in` (Exercise 03)
- parity/error detection is XOR across a whole bus (Exercise 07's UART option)
- `x ^ 1` inverts a bit, `x ^ 0` leaves it alone → a *controllable* inverter,
  which is how one adder does subtraction too (Exercise 03, `lab06`)
- comparing two buses for equality is XOR then NOR
- encryption reduces, at the bottom, to XOR

If you only ever develop intuition for one gate, make it XOR.

---

## 7. Combinational vs sequential — the great divide

|  | Combinational | Sequential |
|---|---|---|
| Memory | none | yes (flip-flops) |
| Output depends on | present inputs **only** | present inputs **and history** |
| Same inputs twice | always same output | may differ |
| Examples | gates, mux, adder, decoder | counter, register, FSM, CPU |
| Verilog | `assign`, `always_comb` | `always_ff @(posedge clk)` |
| DSD-101 | Exercises 01–03 | Exercises 04–09 |

This is the sharpest test you have. "Same inputs, different output" **proves**
a circuit has memory. That is not an abstraction — `lab04` demonstrates it by
feeding a supposedly-combinational block the same input twice and getting two
different answers, because a branch was forgotten and a latch appeared.

> Run `toolbox run -c dsd make lab04` after this lesson. It is the fastest way
> to make this table feel real.

---

## 8. Decoding the vocabulary

| Term | Plain meaning |
|---|---|
| **HDL** | Hardware Description Language. Verilog/SystemVerilog. Text that *describes circuits*, not steps to execute |
| **RTL** | Register Transfer Level. The dialect of HDL that maps cleanly onto real registers + logic. "Write synthesisable RTL" = stay in that dialect |
| **Simulator** | Runs a software model of your circuit so you can test it before committing to hardware. Ours: Verilator (fast, 2-state) and Icarus (slower, 4-state) |
| **Lint** | Static analysis: reads your code and reports suspicious patterns without simulating. Seconds, not minutes. Catches most beginner bugs |
| **Synthesis** | Translates RTL into actual gates/lookup-tables for a real device |
| **Place & route** | Decides where each gate physically sits and how wires connect them |
| **Bitstream** | The configuration file that programs an FPGA |
| **FPGA** | A chip full of reconfigurable logic. You load a bitstream and it *becomes* your circuit. Ours: Tang Nano 9K |
| **Testbench** | Simulation-only code that surrounds your design, drives inputs, and checks outputs automatically |
| **Waveform / VCD** | A recording of every signal's value over simulated time; viewed in GTKWave |

The workflow, now readable:

```text
write RTL ─► lint ─► write testbench ─► simulate ─► inspect waveforms
                                             │
                                     fix ◄───┘
                                      │
                                      ▼
                          synthesise ─► place & route ─► bitstream ─► FPGA
```

**Rule zero: never go to hardware before simulation passes.** On an FPGA a
wrong circuit shows you one dark LED and no reason. In simulation you can see
every wire at every instant, and step backwards in time.

---

## 9. Why this abstraction ladder is the real skill

DDCA opens with this idea (§1.2, p. 4) and it is worth taking seriously,
because it is what makes the rest survivable:

```text
application software   ← programs
operating systems
architecture           ← instruction set (DDCA Ch 6)
microarchitecture      ← how the CPU is built (Ch 7)
logic                  ← gates, flip-flops  (Ch 2, 3)  ◄── YOU ARE HERE
digital circuits       ← CMOS gate design   (Ch 1)
analog circuits        ← transistors as amplifiers
devices                ← physics
```

Nobody holds all of it at once. You work at one level, *trusting* the level
below and *serving* the level above. When you write `a & b` you are trusting
transistors you will never look at.

The book's other two tools for managing complexity are worth naming now
because we use both throughout: **hierarchy** (build small blocks, combine
them — literally the shape of Exercises 01→09) and **regularity** (make blocks
uniform so they compose, e.g. one full-adder repeated four times).

---

## Drills

Do them on paper first. Answers below — no peeking, the point is the attempt.

1. How many rows does a 3-input AND truth table have? Which rows output 1?
2. Prove NOR is also functionally complete by building NOT from one NOR gate.
3. Which single gate answers "are these two bits equal?"
4. A wire on a 3.3 V system sits at 1.7 V. Is that a valid bit? What is the
   name for a flip-flop that samples it at the wrong moment?
5. In CMOS, why are nMOS transistors always used to pull *down* and never up?
6. A block outputs 1, then later outputs 0 for the *same* inputs. What have you
   proven about it?
7. Write `a XOR b` using only AND, OR, NOT. (Hint: "differ" means one is 1 and
   the other is 0 — two ways for that to happen.)
8. Why does a real synthesised chip contain far more NAND gates than AND gates?

### Answers

1. **8 rows** (2³). Only `111` outputs 1.
2. `NOT x = x NOR x`. With both inputs tied together only rows `00`→1 and
   `11`→0 are reachable, which is inversion.
3. **XNOR.**
4. **No** — it is in the forbidden zone, so it has no defined logic value. A
   flip-flop that samples it can enter **metastability** (DDCA §3.5.4, p. 143).
5. Because an nMOS conducts well to ground but poorly toward the supply: it
   would deliver a weakened `1` and destroy the noise margin the whole digital
   abstraction depends on. pMOS handles the pull-up.
6. That it **has memory** — it is sequential, not combinational. If you wrote
   it inside `always_comb`, you have an accidental latch (`lab04`).
7. `(a & ~b) | (~a & b)`.
8. Because CMOS pull-down structures are naturally inverting: NAND is 4
   transistors, while AND is a NAND *plus* an inverter (6 transistors, and
   slower). Synthesis prefers the cheaper gate.

---

## Before moving on

- [ ] Ran `make lab04` and understood the "same input, two outputs" proof
- [ ] Can draw the 2-transistor NOT gate from memory
- [ ] Can state the meaning of all 7 gates without looking
- [ ] Read DDCA §1.3 and §1.5

**Next:** [Lesson 01 — Verilog from absolute zero](01_verilog_from_zero.md)

**If something here did not land:** All About Circuits Vol IV explains gates
more slowly, and Ben Eater's breadboard videos let you *watch* physical gates
switch. Both are in [Lesson 04](04_resources.md).
