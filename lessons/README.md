# Lessons — Beginner to Boss

The target has not changed: **absolute zero → senior-level understanding of
every module.** Theory you can defend, code you can verify, and hardware that
works.

```bash
toolbox run -c dsd make            # see every available command
toolbox run -c dsd make ex01       # lint + build + run Exercise 01
toolbox run -c dsd make labs       # run all 7 teaching labs
```

---

## Read in this order

| # | Lesson | You will be able to | Read before |
|---|---|---|---|
| 00 | [Foundations](00_foundations.md) | explain why digital logic is reliable; read any truth table; say what a gate is made of | Ex01 |
| 01 | [Verilog from zero](01_verilog_from_zero.md) | read any simple RTL file; write it deliberately; decode every tool warning | Ex01 |
| 02 | [Testbenches & simulation](02_testbench_and_simulation.md) | write a self-checking bench; prove your test can fail; drive the toolchain | Ex01 |
| 03 | [GTKWave](03_gtkwave_guide.md) | read waveforms, measure with markers, find bugs visually | Ex01 |
| 04 | [Resources](04_resources.md) | know which external source to reach for, and when | anytime |
| 05 | [DDCA book map](05_ddca_book_map.md) | use Harris & Harris efficiently instead of reading it cover to cover | anytime |
| 06 | [Boolean algebra & K-maps](06_boolean_algebra_kmaps.md) | minimise equations by hand and prove the result correct | Ex02, Ex03 |
| 07 | [Sequential logic & FSMs](07_sequential_fsm_theory.md) | design with flip-flops, compute f_max, write a proper FSM | **Ex04** |
| 08 | [Numbers & arithmetic](08_numbers_and_arithmetic.md) | two's complement, and why carry ≠ overflow | **Ex03** |
| 09 | [Debugging playbook](09_debugging_playbook.md) | converge on bugs instead of guessing | Ex02 onward |
| 10 | [Glossary](10_glossary.md) | look up any term, with its lesson and book section | anytime |

**Note the ordering wrinkle:** Lesson 08 is needed for Exercise 03, which comes
before Exercise 04 (Lesson 07). Numbering follows file order; the **"Read
before"** column is the real sequence.

Suggested path: `00 → 01 → 02 → 03` (get running), then `06 → 08` (theory for
Ex01–03), then `07` before Exercise 04. Keep `05`, `09` and `10` open as
references.

---

## Labs — where the theory actually happens

Seven self-contained, runnable demonstrations. Each prints its own lesson.
Details in [labs/README.md](labs/README.md).

| Lab | Shows you | Belongs with |
|---|---|---|
| [01](labs/lab01_four_values.sv) | 0/1/X/Z, controlling values, tri-state contention | Lesson 01 §3 |
| [02](labs/lab02_glitch_timing.sv) | a real 30 ps glitch, and a slow gate erasing it | Lesson 06 §6 |
| [03](labs/lab03_blocking_vs_nonblocking.sv) | one symbol turning 3 flip-flops into 1 | Lesson 01 §8 |
| [04](labs/lab04_latch_trap.sv) | an accidental latch, holding state | Lesson 01 §7 |
| [05](labs/lab05_kmap_equivalence.sv) | K-map minimisation proved over all inputs | Lesson 06 §3 |
| [06](labs/lab06_twos_complement.sv) | carry vs overflow, all four combinations | Lesson 08 §5 |
| [07](labs/lab07_latch_vs_flipflop.sv) | level-sensitive vs edge-triggered, side by side | Lesson 07 §1 |

**Predict before you run.** A wrong prediction teaches more than a right one.

---

## Your toolchain has two simulators, on purpose

| | Verilator | Icarus Verilog |
|---|---|---|
| Speed | very fast (compiles to C++) | slower |
| Lint | excellent — most of your bugs die here | none |
| X / Z | **2-state**: silently becomes 0 | **true 4-state** |
| Use for | everyday work, all linting | anything about X/Z; a second opinion |

```bash
make lab01           # Verilator
make lab01-icarus    # Icarus — same file, different truth
make ex01-xhunt      # randomise X-fill; differing output = real bug
```

**If the two disagree, that is a finding.** Usually it means an uninitialised
signal that Verilator was hiding. See [Lesson 09 §7](09_debugging_playbook.md).

---

## How every exercise (01–09) is taught

```text
1. Concept        what problem does this circuit solve, in plain language
2. Book first     read the mapped DDCA sections (Lesson 05)
3. Syntax toolkit only the new constructs this exercise needs
4. Design         block diagram / state diagram BEFORE any code
5. Code together  RTL written and explained line by line
6. Verify         testbench strategy: exhaustive vs directed vs corner cases
7. Prove the test mutation-test it, so you know it can fail
8. Waveforms      what to look for, and what wrong looks like
9. Boss level     timing, lint discipline, what synthesis produced, how a senior reviews it
10. Homework      you extend it, and you break it on purpose
```

Step 7 is the one most courses omit, and it is the one that makes the rest
trustworthy.

---

## Progression map

```text
Ex01-03   combinational       assign, always_comb, case, arithmetic
                              theory: Lessons 06 + 08
Ex04-05   clocked             always_ff, reset, enables, clock dividers
                              theory: Lesson 07
Ex06      control             FSMs: state register + next-state + output logic
                              the book designs this exact traffic light (DDCA 3.4.1)
Ex07-08   interfaces & memory UART protocol FSMs, synchronisers, RAM inference
Ex09      integration         hierarchy, command parsing, full system bring-up
```

---

## Progress checklist

### Setup
- [x] `dsd` toolbox container with Verilator 5.046, GTKWave, Icarus, make, g++
- [x] `make ex01` passes
- [x] `make labs` passes on both simulators

### Foundations
- [ ] Lesson 00 read, drills done on paper
- [ ] Lesson 01 read, drills done
- [ ] Lesson 02 read, **mutation test performed on Exercise 01**
- [ ] Lesson 03 read, `ex01.vcd` opened and all seven questions answered
- [ ] All 7 labs run and each one's takeaway written in your own words

### Theory
- [ ] Lesson 06 — can go truth table → K-map → minimal equation unaided
- [ ] Lesson 08 — can explain all four carry/overflow combinations
- [ ] Lesson 07 — can write the three-block FSM from memory; can compute f_max

### Book
- [ ] DDCA §1.3, §1.5 (gates)
- [ ] DDCA §1.4.5–1.4.6 (signed numbers) — before Ex03
- [ ] DDCA §2.3, §2.7, §2.9 (algebra, K-maps, timing)
- [ ] DDCA §3.2, §3.3, §3.4 (flip-flops, discipline, FSMs) — before Ex04
- [ ] DDCA §4.2, §4.4, §4.5.4, §4.8 (HDL reference)

### Exercises
- [x] **Ex01** basic gates — built, linted, simulated, all 4 combinations pass
- [ ] Ex01 FPGA challenge on the Tang Nano 9K
- [ ] Ex02 mux / decoder / encoder
- [ ] Ex03 adders / ALU
- [ ] Ex04 registers / counters
- [ ] Ex05 clock divider / 7-segment
- [ ] Ex06 FSM traffic light
- [ ] Ex07 UART TX/RX
- [ ] Ex08 RAM
- [ ] Ex09 UART-controlled ALU

---

## The standing rules

1. **Lint before you simulate.** Seconds versus minutes, and it finds most bugs.
2. **Never trust a test you have not seen fail.** Mutation-test every exercise.
3. **Simulation passes before hardware.** Always.
4. **One change at a time**, with a prediction stated first.
5. **`<=` in `always_ff`, `=` in `always_comb`.** No exceptions at this level.
6. **`default:` on every case, `else` on every combinational if.**
7. **Synchronise every asynchronous input.** Two flip-flops.
8. **Read the warning.** It usually contains the answer, and a documentation URL.

---

**Start here:** [Lesson 00 — Foundations](00_foundations.md)
