# Lesson 05 — The Harris & Harris Study Map

Your textbook: **David Money Harris & Sarah L. Harris, *Digital Design and
Computer Architecture*, 1st edition** (Morgan Kaufmann, 2007,
ISBN 978-0-12-370497-9).

> **Correction to earlier notes in this repo:** the PDF you have is the **1st
> edition with 8 chapters**, not the 2nd edition with 7. Section numbers differ
> between editions — notably arithmetic is **§5.2** here (it is §5.1 in later
> editions), and this edition has a whole extra chapter on memory systems. Every
> section and page number in this lesson has been checked against your actual
> file. If a reference ever fails to match, trust the book and tell me.

---

## What kind of book this is

Half digital logic (Ch 1–5), half computer architecture (Ch 6–8). Its method is
consistent and unusual: **explain the theory, build the circuit, then show the
same circuit as HDL.** Chapter 4 is a language reference, and Chapters 5, 7 and
8 return to HDL repeatedly.

```text
The book gives you WHY  — proofs, timing analysis, why circuits are built this way
The repo gives you HOW  — files, commands, waveforms, real hardware
Neither is sufficient alone. That is what "beginner to boss" requires.
```

---

## Chapter-by-chapter

| Ch | Title (page) | What is inside | How you use it |
|---|---|---|---|
| **1** | From Zero to One (3) | abstraction, number systems, **signed numbers (§1.4.6, p. 15)**, logic gates (§1.5, p. 19), noise margins (§1.6, p. 22), CMOS (§1.7, p. 26), power | Background for Ex01. Read §1.3, §1.5. **§1.4.6 is essential before Ex03** |
| **2** | Combinational Logic Design (51) | Boolean equations (§2.2, p. 54), algebra (§2.3, p. 56), bubble pushing (§2.5.2, p. 67), **X and Z (§2.6, p. 69)**, K-maps (§2.7, p. 71), mux/decoder (§2.8, p. 79), **timing & glitches (§2.9, p. 84)** | The core theory of Ex01–03. Paired with Lesson 06 |
| **3** | Sequential Logic Design (103) | latches & flip-flops (§3.2, p. 103), synchronous discipline (§3.3, p. 113), **FSMs (§3.4, p. 117)**, timing/setup/hold (§3.5, p. 133), metastability (§3.5.4, p. 143), synchronizers (§3.5.5, p. 144), parallelism (§3.6, p. 149) | The core theory of Ex04–06. Paired with Lesson 07 |
| **4** | Hardware Description Languages (167) | combinational HDL (§4.2, p. 171), structural (§4.3, p. 185), sequential (§4.4, p. 190), case/if (§4.5, p. 195), **blocking vs non-blocking (§4.5.4, p. 201)**, FSMs in HDL (§4.6, p. 206), parameters (§4.7, p. 211), **testbenches (§4.8, p. 214)** | Your syntax reference for the whole course. Verilog and VHDL appear side by side — read the left column, ignore VHDL |
| **5** | Digital Building Blocks (233) | **arithmetic (§5.2, p. 233)**: adders, subtraction (§5.2.2, p. 240), comparators (§5.2.3, p. 240), **ALU (§5.2.4, p. 242)**, shifters (§5.2.5, p. 244), multipliers (§5.2.6, p. 246); fixed/floating point (§5.3, p. 249); counters & shift registers (§5.4, p. 254); **memory arrays (§5.5, p. 257)**; FPGAs (§5.6.2, p. 268) | Feeds Ex03, Ex04, Ex08. §5.6.2 explains the chip you are targeting |
| **6** | Architecture (289) | MIPS assembly, machine code, addressing, compiling | Not needed for DSD-101. Your next mountain |
| **7** | Microarchitecture (363) | single-cycle (§7.3), multicycle (§7.4), **pipelined (§7.5)** MIPS CPUs, hazards, HDL implementation (§7.6) | The summit. After Ex09 this becomes readable |
| **8** | Memory Systems (463) | caches, virtual memory, memory-mapped I/O (§8.5, p. 494) | §8.5 is genuinely relevant if you extend Ex09 into a register-mapped system |

---

## Exact reading plan per exercise

Read **before** you write code. 30–45 minutes each.

| Exercise | Read this first | Pages | Why |
|---|---|---|---|
| **Ex01** gates | §1.3, §1.5, §1.7.5–1.7.6 | 7, 19–22, 31–33 | what a gate is, and what it is made of |
| **Ex02** mux/decoder/encoder | §2.8, then §4.2.4 | 79–84, 175 | the book *derives* the mux; §4.2.4 shows the HDL |
| **Ex03** adders/ALU | **§1.4.5–1.4.6**, §5.2.1–5.2.4 | 14–19, 233–244 | signed numbers first, then adders, then the ALU. Table 5.1 (p. 243) is a real ALU opcode map |
| **Ex04** registers/counters | §3.2 (all), §4.4 | 103–112, 190–194 | latch → flop → register → enable → reset, in that order |
| **Ex05** clock divider / 7-seg | §3.5.1–3.5.2, §5.4.1 | 134–139, 254 | where your maximum clock frequency comes from |
| **Ex06** FSM | **§3.4 (all)**, then §4.6 | 117–132, 206–211 | §3.4.1 is *literally a traffic-light controller* — the same project |
| **Ex07** UART | §3.5.4–3.5.5, §3.4.3, §4.6 | 143–148, 126, 206 | metastability and synchronizers: mandatory for external inputs |
| **Ex08** RAM | §5.5 (all), esp. §5.5.8 | 257–266 | §5.5.8 "Memory HDL" is the inference pattern you need |
| **Ex09** integration | §4.7, §4.8, revisit §3.4.4 | 211–218, 129 | parameterisation, testbenches, factoring one big FSM into several |
| **After Ex09** | §7.1–7.3, then §8.5 | 363–380, 494 | build a CPU; then talk to it |

### Two highlights worth flagging now

**DDCA §3.4.1 (p. 117) is Exercise 06.** The book designs a traffic-light
controller for an intersection of "Academic Ave." and "Bravado Blvd.", complete
with state diagram, state transition table, encoding, and equations. When you
reach Exercise 06, read that section first and you will be *implementing a
worked example* rather than inventing from scratch.

**DDCA Figure 2.75 (§2.9.2, p. 88) is `lab02`.** The glitch lab in this repo
builds the book's exact circuit, `Y = ~A·~B + B·C`, with the book's gate delays
from Table 2.7 (p. 88), and shows the hazard at 10 ps resolution. Read the
section, then run `make lab02`, and the static-1 hazard stops being a diagram.

---

## How to actually read a technical book

Most people fail at textbooks by reading them like novels. Do this instead:

```text
1. SKIM the mapped sections first: headings, figures, bold terms. 5 minutes.
2. READ properly, but STOP at every worked Example and try it yourself
   before reading the solution. This is where the learning happens.
3. CODE the repo exercise. The book's circuit, in your own RTL.
4. RETURN to the section afterwards. It reads differently now -- you will
   notice sentences you skipped that answer questions you have since had.
5. DO 2-3 odd-numbered end-of-chapter exercises. Solutions to odd-numbered
   problems are published by the publisher.
```

Step 4 is the one people skip and the one that compounds. The second reading
costs 10 minutes and moves knowledge from "I saw that" to "I know that".

Also: the **Interview Questions** at the end of each chapter (e.g. p. 48,
p. 100, p. 165) are short, sharp self-tests. Do them.

---

## Translating the book's Verilog

The book is from 2007, before SystemVerilog was standard practice. Convert as
you read:

| Book | This repo | Note |
|---|---|---|
| `wire y;` | `logic y;` | |
| `reg q;` | `logic q;` | `reg` never meant "register" |
| `always @(*)` | `always_comb` | ours is checked by the tool |
| `always @(posedge clk)` | `always_ff @(posedge clk)` | ours is checked by the tool |
| `input [3:0] a` | `input logic [3:0] a` | |
| `parameter N = 8` | `parameter int N = 8` | |
| positional instantiation `dut(a,b,c,y)` | named `dut(.a(a), .b(b), ...)` | positional breaks silently when ports are reordered |
| `dut (a, b, c, y);` in TB | `dut (.*);` | fine in benches |

The **rules are identical**; only the spelling improved. Full table in
[Lesson 01 §12](01_verilog_from_zero.md).

Also note the book's `assign` examples sometimes include `#delay` (§4.2.10,
p. 182). That is simulation-only modelling — never in synthesisable RTL. We use
it in `lab02` precisely *because* that lab is about simulated timing.

---

## Where the book and this repo differ, and why

| Topic | Book | Us | Reason |
|---|---|---|---|
| Language | Verilog-2001 + VHDL | SystemVerilog | modern tooling checks intent |
| Reset style | mostly asynchronous | **synchronous** | FPGA-friendly, simpler timing |
| Target | generic / Altera-era | Tang Nano 9K + Verilator | free, open, and on your desk |
| Verification | inspect-then-self-check | self-checking from day one | it is the habit that scales |
| Simulator values | 4-state assumed | Verilator is **2-state** | know this or you will misread X (Lesson 01 §3) |

That last row is the biggest practical gap between the book and your keyboard.
The book assumes X propagates and shows red in a waveform; your default
simulator silently makes it 0. Use `make <target>-icarus` when the topic is X.

---

## A realistic schedule

The book is 500+ pages of relevant material. Do not read it front to back.

```text
Per exercise : read the mapped sections     (~45 min)
While coding : keep Chapter 4 open          (reference, not reading)
After coding : 2-3 odd-numbered exercises   (~30 min)
Weekly       : one Interview Questions set  (~15 min)
```

By Exercise 09 you will have read essentially all of Chapters 1–5 — the entire
digital-logic half — without ever sitting down to "read a textbook".

**Next:** [Lesson 06 — Boolean Algebra & K-Maps](06_boolean_algebra_kmaps.md) (DDCA Ch 2)
