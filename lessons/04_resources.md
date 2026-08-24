# Study Resources — Curated External References

Every resource below plays one of four roles. Know which you need:

```text
RESCUE   - explains it slower when Harris/Harris moves too fast
DEPTH    - professional-grade treatment once basics click
PRACTICE - hands-on repetition until it's muscle memory
REALITY  - production-grade code/habits (the boss level)
```

## Practice (do daily - highest value of anything on this page)

| Resource | Role | Stage |
|---|---|---|
| **HDLBits** — https://hdlbits.01xz.net | PRACTICE: THE interactive Verilog problem set. Browser-based, instant grading. Do every problem in order. | Ex01 onward |
| **EDA Playground** — https://edaplayground.com | PRACTICE: full simulators in your browser. Test any syntax idea in seconds without the toolbox. Paste sim links when asking questions. | Ex01 onward |
| **Makerchip** — https://makerchip.com | PRACTICE: browser IDE with built-in waveforms; used by official OSFPGA primer | Ex01 onward |

## Video courses & channels

| Resource | Role | Stage |
|---|---|---|
| **Ben Eater** (YouTube) | RESCUE/intuition: builds a computer from raw chips on breadboards. Watching gates physically work cements what HDL hides. | Before/alongside Ex01 |
| **Nandland** (YouTube + nandland.com) | RESCUE: beginner-friendly Verilog/FPGA explainers; his FSM and UART videos map directly to Ex06-07 | Ex02 onward |
| **Onur Mutlu - Digital Design & Computer Architecture, ETH Zurich** (YouTube, full course) | DEPTH: university lectures following Harris & Harris chapter by chapter | Ex04 onward |
| **Cameron Kirk - Verilog Fundamentals** (YouTube playlist) | RESCUE: clean modern SV syntax walkthroughs; code on GitHub (MIT) | Ex01 |
| **STFleming sv-tute** (GitHub) | DEPTH: short SV lessons using VERILATOR specifically - same toolchain as us | Ex01 |
| **Crash Course Computer Science** (YouTube) | Intuition: light big-picture context. Watch at 1.25x when tired | Anytime |

## Written courses & tutorials

| Resource | Role | Stage |
|---|---|---|
| **Cummings / Sunburst Design papers** — https://www.sunburst-design.com/papers/ | DEPTH+REALITY: free industry conference papers. Must-reads: *"Nonblocking Assignments in Verilog Synthesis, Coding Styles That Kill!"* (the final word on `=` vs `<=`) and his FSM coding-style papers. Seniors cite these by name in code review. | Ex04 onward |
| **Project F** — https://projectf.io | DEPTH: excellent SystemVerilog + Verilator tutorials (dividers, multiplication, displays). Matches our stack exactly | Ex05 onward |
| **ASIC World** — https://www.asic-world.com | DICTIONARY: classic reference for every language construct | Always |
| **All About Circuits, Vol IV: Digital** — https://www.allaboutcircuits.com/textbook/ | RESCUE: free textbook that explains gates, Boolean algebra and K-maps even slower than DDCA. Use whenever a concept didn't land | Ex01-03 |
| **TutorialsPoint Verilog** — https://www.tutorialspoint.com/verilog/index.htm | DICTIONARY: look up any keyword, see quick examples | Always |
| **VerificationGuide** — https://verificationguide.com | DICTIONARY + interview prep: SV snippets and common questions | Ex07+ |
| **learn_digital_verilog** (GitHub, CC BY 4.0) | PRACTICE: 10-module open course with examples/testbenches for iverilog & Verilator | Supplement all |
| **ZipCPU blog** — https://zipcpu.com | REALITY: real-world RTL thinking, debugging discipline, formal verification | Ex07 onward |
| **Lushay Labs Tang Nano tutorials** — https://learn.lushaylabs.com | REALITY: THE guide for our target board (Tang Nano 9K) with the open Gowin toolchain | FPGA challenges |
| **Sipeed Tang Nano 9K wiki** | REALITY: official board docs, pinouts, constraints files | FPGA challenges |
| **Coursera: Digital Systems - From Logic Gates to Processors (UAB)** | DEPTH alternative: university course, free to audit - a second lecture voice if Mutlu isn't clicking | Ex06+ |
| **MIT OCW 6.004 Computation Structures** — https://ocw.mit.edu/courses/6-004-computation-structures-spring-2017/ | DEPTH: full MIT course with notes and labs; architecture companion to DDCA Ch6-7 | After Ex09 |

## Reading real production code (the actual boss level)

| Resource | Why |
|---|---|
| **OpenCores.org** | Hundreds of real open-source RTL designs (UARTs, RAM controllers, CPUs). After Ex07-08, read a production UART core and compare it to yours - this is how seniors level up |
| **awesome-verilog / awesome-fpga** (GitHub lists) | Curated indexes of tools, books, communities |
| **Verilator's own examples** (in your container: `/usr/share/verilator/examples`) | Official idiomatic patterns for exactly our workflow |

## Big-picture / next horizon

| Resource | When |
|---|---|
| **Nand2Tetris** (nand2tetris.org; Coursera audit = free) | After Ex09 - build a whole computer from NAND up |
| **Harris & Harris, DDCA** (your textbook) | Reference always; see Lesson 05 map |
| **ChipVerify SystemVerilog tutorials** — https://www.chipverify.com | Career track toward professional verification (UVM later) |

## Suggested rhythm (updated)

- Daily: 2-3 HDLBits problems (15 min)
- Per exercise: matching Nandland video BEFORE we start; ASIC World/TutorialsPoint for new keywords
- Stuck? All About Circuits Vol IV first, then Ben Eater, THEN ask me
- Weekly: one Onur Mutlu lecture segment for depth
- At Ex04: read the Cummings nonblocking paper - it permanently ends the `=` vs `<=` confusion
- Weekend deep-dive: Ben Eater series in order
