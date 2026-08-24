# The Harris & Harris Study Map — Using DDCA as Your Textbook

Your textbook: *Digital Design and Computer Architecture*, 2nd ed., Harris & Harris.
This map tells you WHAT to read BEFORE each DSD-101 exercise, and why.

---

## What the book is

Half digital logic (Ch 1-5), half computer architecture (Ch 6-7). It teaches
design the professional way: **theory first, then the same circuit as Verilog.**
DSD-101 gives you the hands-on loop (code -> simulate -> waves -> FPGA); the
book gives you the mathematical backbone. Together they are a full education.

## Chapter-by-chapter: what's inside and when YOU need it

| Chapter | Contents | DSD-101 use |
|---|---|---|
| **1 From Zero to One** | bits, gates, truth tables, CMOS transistors, power | Background for Ex01. Read 1.5 (logic gates), skim 1.7 (CMOS) once - our Lesson 00 covers the same ground |
| **2 Combinational Logic Design** | Boolean algebra, SoP/PoS, Karnaugh maps, MUX/decoders, propagation delay, glitches | Core theory for Ex01-03. See Lesson 06. Sections 2.7 (K-maps) and 2.9 (timing/glitches) are must-reads |
| **3 Sequential Logic Design** | latches vs flip-flops, registers, synchronous design, FSM design procedure, Moore/Mealy, setup/hold time, counters | Core theory for Ex04-06. See Lesson 07 |
| **4 Hardware Description Languages** | Verilog AND VHDL side by side: combinational (4.2), sequential (4.4), blocking vs non-blocking (4.5.4), FSMs in Verilog (4.5.5), parameters, testbenches (4.7) | Your syntax reference forever. When Lesson 01 feels dense, read the Verilog halves of Ch4 slowly - it explains the WHY behind every rule we follow |
| **5 Digital Building Blocks** | ripple-carry & faster adders, subtractors, ALU construction, shifters, multipliers, memory arrays (SRAM/DRAM/ROM), logic arrays | Directly feeds Ex03 (ALU) and Ex08 (RAM). Read 5.1-5.2 before Ex03; 5.5 before Ex08 |
| **6 Architecture** | MIPS assembly, machine code, C compilation | Not needed for DSD-101; your next mountain after Ex09 |
| **7 Microarchitecture** | single-cycle & pipelined MIPS processors, hazards | The summit. After Ex09 you can read 7.1-7.3 and actually UNDERSTAND a CPU |

## Reading rhythm that works

```text
Before starting an exercise : read its mapped sections (~30-45 min)
While coding                : keep Section 4.x open as reference
After finishing             : do 2-3 odd-numbered book exercises
                              (solutions PDF exists on the official page)
```

## Precise pointers per DSD-101 exercise

| Exercise | Read before coding | Key sections |
|---|---|---|
| Ex01 gates | Lesson 00 + skim Ch1 | 1.5.7 XNOR, 1.7.5-1.7.6 |
| Ex02 MUX/decoder/encoder | Lesson 06 + 2.8 | 2.8.1 multiplexers, 2.8.2 decoders |
| Ex03 adders/ALU | 5.1-5.3 | 5.1.1 half/full adder, 5.1.2 ripple-carry, 5.3 ALUs |
| Ex04 registers/counters | Lesson 07 + 3.2 | 3.2.3 D flip-flop, 3.2.5 enable, 3.2.6 reset |
| Ex05 clock divider / 7-seg | 3.5 (timing) | 3.5.2-3.5.5 clocking constraints |
| Ex06 FSM | Lesson 07 + 3.4 | FSM design example 3.4.1, encodings 3.4.2, Moore/Mealy 3.4.3 |
| Ex07 UART | 3.4 again + 4.5.5 | FSMs in SystemVerilog |
| Ex08 RAM | 5.5 | 5.5.6 SRAM, 5.5.8 ROM/array implementations |
| Ex09 integration | review 4.6 (typo watch!) + all above | - |
| After Ex09 | 7.1-7.3 | build a CPU next |

## Why the book matters even though we write SystemVerilog differently

The book sometimes uses older Verilog style (`reg`/`wire`, `always @(*)`).
We use modern SystemVerilog (`logic`, `always_comb`, `always_ff`). The RULES are
identical; only spelling differs. Translation table lives in Lesson 01.

## Golden pairing

```text
Book says WHY   (math, proofs, timing analysis)
Repo says HOW   (files, commands, workflow, hardware)
You need both   - that's what beginner-to-boss means
```
