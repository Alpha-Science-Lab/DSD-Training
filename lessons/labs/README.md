# Teaching Labs

Each lab is a **self-contained SystemVerilog file** that prints its own lesson
to the terminal. No setup, no files to edit: run it, read it, and for the
visual ones open the waveform.

```bash
toolbox run -c dsd make labs            # run everything
toolbox run -c dsd make lab01           # one lab
toolbox run -c dsd make lab01-icarus    # same lab on the 4-state simulator
toolbox run -c dsd make wave-lab07      # open that lab's waveform in GTKWave
```

Run the second simulators often. Verilator is a **2-state** simulator: it
collapses X and Z to 0 for speed. Icarus Verilog keeps all four values, so
whenever a lesson is about X or Z, the Icarus run is the one that shows the
truth. The regular run shows what you get if you never check.

## The labs

| Lab | File | Teaches | Why it matters |
|---|---|---|---|
| 01 | `lab01_four_values.sv` | 0/1/X/Z, controlling values, `===` vs `==`, tri-state drivers, contention | X/Z are how simulators tell you "you never defined this". You cannot debug what you cannot see |
| 02 | `lab02_glitch_timing.sv` | propagation/contamination delay, critical path, static-1 hazard, inertial delay filtering | The exact circuit of DDCA Figure 2.75, shown at 10 ps resolution: a genuinely minimal equation still glitches |
| 03 | `lab03_blocking_vs_nonblocking.sv` | `=` vs `<=`, line-order dependence, why `<=` is mandatory in `always_ff` | Same code, one symbol different: three flip-flops become one. Invisible without simulation |
| 04 | `lab04_latch_trap.sv` | inferred latches, CASEINCOMPLETE, why every case needs `default` | A forgotten branch makes synthesis build memory you never asked for; the lab shows the latch actually holding state |
| 05 | `lab05_kmap_equivalence.sv` | truth table -> SoP -> K-map minimization -> equivalence proof, the "plausible but wrong" trap | Proof-by-exhaustion: 3 inputs = 8 cases = a proof, not a test. Also shows a simplification that feels right and is wrong |
| 06 | `lab06_twos_complement.sv` | two's complement, negation recipe, carry vs overflow (all 4 combinations), subtraction-by-adding, `>>` vs `>>>` | The exact knowledge Exercise 03's ALU flags need; includes the Ariane 5 overflow story |
| 07 | `lab07_latch_vs_flipflop.sv` | level-sensitivity vs edge-triggering, transparency, why latches break timing analysis | Before Exercise 04, so you know WHY flops are the discipline and not just the default |

## How to study a lab

1. **Predict before running.** Read the header comment, form an exact
   expectation of the table you will see. A wrong prediction is worth more
   than a right one.
2. **Run it.** `toolbox run -c dsd make lab0X`.
3. **Run the other simulator.** If the two disagree, one of them is lying
   about your design — usually about X/Z, occasionally about
   standards-compliance. Find out which.
4. **Break it on purpose.** Every lab invites an experiment in its own text
   (delete the `lint_off` lines, change one symbol, drop one `else`).
   Rebuild. Watch the lesson turn into a different lesson.
5. **Write the one-line takeaway** in your own words. If you cannot: tell me
   which sentence in the lab made no sense, and we fix the lab, not just you.

## Why these exist

Lessons 00–08 are theory in prose: they tell you what will happen. Labs are
the place where it actually happens. If the theory seemed obvious, the lab
will usually show you it was not; if the lab seems obvious, the theory was
carrying you.

The labs are also your **toolchain self-test**: `make labs` passing on both
simulators means your environment is healthy and every lesson's code example
is real enough to run.
