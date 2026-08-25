# Lesson 04 — Study Resources

Every resource below has **one job**. Knowing which job you need is the skill;
collecting links is not.

```text
RESCUE      explains it more slowly when the book moves too fast
DEPTH       professional-grade treatment, once the basics have landed
PRACTICE    repetition until it is muscle memory
REALITY     production code and habits — the boss level
DICTIONARY  instant lookup of one keyword
```

**Do not open more than two of these at once.** The failure mode of a page like
this is collecting resources instead of building circuits. Your primary sources
are the textbook and this repo; everything here is a supplement for when one
specific thing is not working.

---

## Practice — the single highest-value activity here

| Resource | Role | When |
|---|---|---|
| **HDLBits** — https://hdlbits.01xz.net | PRACTICE. *The* interactive Verilog problem set: browser-based, instant grading, hundreds of problems in a deliberate order | Ex01 onward, 2–3 problems daily |
| **EDA Playground** — https://edaplayground.com | PRACTICE. Real simulators in a browser. Test a syntax idea in 20 seconds with no local setup; shareable links when asking questions | Ex01 onward |
| **Makerchip** — https://makerchip.com | PRACTICE. Browser IDE with built-in waveform view | Ex01 onward |

If you do nothing else from this page, do **HDLBits daily**. Twenty minutes a day
for a month will do more for your fluency than any video course. The problems are
small enough that you cannot hide behind copy-paste.

---

## Rescue — when something did not land

| Resource | Role | Use it for |
|---|---|---|
| **All About Circuits, Vol IV: Digital** — https://www.allaboutcircuits.com/textbook/ | RESCUE. Free textbook, slower and more example-heavy than DDCA | gates, Boolean algebra, K-maps (Lessons 00, 06) |
| **Ben Eater** (YouTube) | RESCUE / intuition. Builds a working computer from discrete chips on breadboards | making gates, latches and clocks physically real before they are abstract |
| **Nandland** — https://nandland.com + YouTube | RESCUE. Beginner-focused Verilog/FPGA explainers, no assumed background | FSMs (Ex06) and UART (Ex07) have videos that map directly onto our exercises |
| **Cameron Kirk — Verilog Fundamentals** (YouTube) | RESCUE. Clean modern SystemVerilog walkthroughs, code on GitHub | Lesson 01 syntax, if the written form is not clicking |

Ben Eater deserves special mention: watching a latch actually *hold a value* on a
breadboard, with LEDs, converts Lesson 07 §1 from words into something you have
seen happen. Worth a weekend.

---

## Depth — once the basics work

| Resource | Role | When |
|---|---|---|
| **Cummings / Sunburst Design papers** — https://www.sunburst-design.com/papers/ | DEPTH + REALITY. Free industry conference papers. **Read "Nonblocking Assignments in Verilog Synthesis, Coding Styles That Kill!" at Exercise 04**, and the FSM coding-style papers at Exercise 06 | Ex04, Ex06 |
| **Onur Mutlu — Digital Design & Computer Architecture, ETH Zürich** (YouTube, full course) | DEPTH. University lectures that follow Harris & Harris closely | Ex04 onward, one segment weekly |
| **Project F** — https://projectf.io | DEPTH. Excellent SystemVerilog + **Verilator** tutorials — exactly our toolchain | Ex05 onward |
| **MIT OCW 6.004 Computation Structures** — https://ocw.mit.edu/courses/6-004-computation-structures-spring-2017/ | DEPTH. Full course with notes and labs | after Ex09 |
| **Coursera: Digital Systems — From Logic Gates to Processors (UAB)** | DEPTH. Free to audit; a second lecturing voice if Mutlu is not working for you | Ex06+ |

The Cummings papers are the two most valuable documents on this page after the
textbook. Engineers cite them **by name** in code review. They are short, blunt,
and they permanently end the `=` vs `<=` question — read the nonblocking one right
after you finish `lab03`.

---

## Reality — production habits

| Resource | Why |
|---|---|
| **ZipCPU blog** — https://zipcpu.com | REALITY. Real-world RTL thinking, debugging discipline, formal verification. Opinionated and correct |
| **OpenCores** — https://opencores.org | REALITY. Hundreds of real open-source cores. After Ex07, read a production UART and compare it to yours — this specific exercise is how engineers level up |
| **Lushay Labs Tang Nano tutorials** — https://learn.lushaylabs.com | REALITY. *The* guide for our board with the open-source Gowin toolchain |
| **Sipeed Tang Nano 9K wiki** | REALITY. Official board docs, pinouts, constraint files |
| **Verilator's own examples** — `/usr/share/verilator/examples` in your container | REALITY. Official idiomatic patterns for our exact flow |
| **awesome-fpga / awesome-verilog** (GitHub) | Curated indexes of tools and communities |

The OpenCores comparison after Exercise 07 is worth planning for. Reading a
production UART core and asking "why did they do *that* differently from me?"
teaches things no tutorial covers: parameterisation, error flags, oversampling,
FIFO interfaces, and what production code comments look like.

---

## Dictionary — look up one thing, then close the tab

| Resource | For |
|---|---|
| **ASIC World** — https://www.asic-world.com | classic reference for every language construct |
| **ChipVerify** — https://www.chipverify.com | SystemVerilog and verification reference; the path toward UVM later |
| **VerificationGuide** — https://verificationguide.com | snippets and interview questions |
| **Verilator manual** — https://verilator.org/guide/latest/ | the authoritative answer for our tool. **The warning pages** (`verilator.org/warn/LATCH` etc.) explain each message properly — the URL is printed in every warning |

That last one matters: every Verilator warning prints its own documentation URL.
Following it is faster and more reliable than searching.

---

## Next horizons — after Exercise 09

| Resource | What it gives you |
|---|---|
| **Nand2Tetris** — nand2tetris.org (Coursera audit is free) | build an entire computer starting from NAND. The natural sequel to this course |
| **DDCA Chapters 6–8** (your textbook) | MIPS architecture, microarchitecture, memory systems. You will be able to read these after Ex09 |
| **RISC-V** (riscv.org) | the modern open ISA. Building a small RISC-V core is the standard "I can really do this" project |
| **Formal verification** (SymbiYosys, via ZipCPU) | proving properties instead of testing cases. The genuine senior skill |

---

## A schedule that works

```text
Daily     2-3 HDLBits problems                          (20 min)
Per exercise
  before  read the mapped DDCA sections (Lesson 05)     (45 min)
  before  the matching Nandland video, if one exists    (15 min)
  during  keep DDCA Chapter 4 open as reference
  after   2-3 odd-numbered book exercises               (30 min)
Weekly    one Onur Mutlu lecture segment                (60 min)
Weekend   Ben Eater series, in order                    (as long as it stays fun)

At Ex04   Cummings' nonblocking paper
At Ex06   Cummings' FSM coding-style papers
At Ex07   read a production UART on OpenCores
```

### When you are stuck, in order

1. Re-read the relevant **lesson** section and run its **lab**.
2. Read the mapped **DDCA** section — the book usually answers it directly.
3. **All About Circuits** if the concept itself is not landing.
4. **Ben Eater** if it needs to be physical to make sense.
5. Work the **debugging playbook** ([Lesson 09](09_debugging_playbook.md)).
6. **Ask me** — with what you expected, what happened, and what you have already
   ruled out.

Step 6 works far better with steps 1–5 done, and not because of etiquette:
assembling that description is itself the technique that most often produces the
answer.

---

**Back to:** [lessons index](README.md)
