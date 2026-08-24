# Lessons — Beginner to Boss Curriculum

Read in order. Each lesson ends with drills. Do them on paper before moving on.

| # | Lesson | What you will master |
|---|---|---|
| 00 | [Foundations](00_foundations.md) | bits, transistors, gates, truth tables, tool vocabulary |
| 01 | [Verilog from zero](01_verilog_from_zero.md) | modules, types, assign, always blocks, golden rules, common errors |
| 02 | [Testbenches & simulation](02_testbench_and_simulation.md) | stimulus, self-checking, clocks/resets, Verilator workflow |
| 03 | [GTKWave guide](03_gtkwave_guide.md) | reading waveforms, markers, data formats, analysis recipe |
| 04 | [Resources](04_resources.md) | curated external courses, channels, practice sites mapped to each stage |
| 05 | [DDCA book map](05_ddca_book_map.md) | how to read Harris & Harris alongside every exercise |
| 06 | [Boolean algebra & K-maps](06_boolean_algebra_kmaps.md) | SoP/PoS, theorems, Karnaugh maps, don't cares, timing (DDCA Ch2) |
| 07 | [Sequential & FSM theory](07_sequential_fsm_theory.md) | latches/FFs, sync discipline, setup/hold, FSM design procedure (DDCA Ch3) |

## Textbook integration

We use *Digital Design and Computer Architecture* (Harris & Harris, 2nd ed.) as
the theory backbone. Lesson 05 maps every chapter to every DSD-101 exercise.
Rule of thumb: **the repo teaches HOW (code + tools), the book teaches WHY
(math + proofs)**. Read mapped sections before each exercise; do odd-numbered
book exercises after finishing one.

## External source roles (Lesson 04)

Every external resource is tagged by the job it does on your path to senior:

```text
RESCUE   - slower explanation when something doesn't land (AAC Vol IV, Ben Eater, Nandland)
DEPTH    - professional-grade treatment once basics click (Cummings papers, Mutlu, Project F)
PRACTICE - repetition until muscle memory (HDLBits, EDA Playground)
REALITY  - production habits and real code (ZipCPU, OpenCores, Lushay Labs)
DICTIONARY- instant keyword lookup (ASIC World, TutorialsPoint, VerificationGuide)
```

The target is unchanged: absolute zero -> senior engineer on EVERY module.
Concept -> syntax -> design -> verify -> waveforms -> boss-level review,
with a rescue line, a depth line, and practice reps for every step.

## How every exercise (01-09) will be taught

Each module follows the same ladder:

1. **Concept** — what problem does this circuit solve, in plain language
2. **Syntax toolkit** — only the new Verilog constructs this exercise needs
3. **Design** — block diagram before any code
4. **Code together** — RTL written and explained line by line
5. **Verify** — testbench strategy (exhaustive vs corner cases)
6. **Waveform analysis** — what to look for in GTKWave
7. **Boss level** — timing, lint discipline, synthesis view, how seniors review it
8. **Homework** — you modify/break/extend it yourself

## Progression map

```text
Ex01-03: combinational world  (assign, always_comb, case)
Ex04-05: clocked world        (always_ff, reset, enables, clock dividers)
Ex06:    control world        (FSMs: state register + next-state logic)
Ex07-08: interfaces & memory  (UART protocol FSMs, RAM inference)
Ex09:    integration          (hierarchy, parsing, full system bring-up)
```
