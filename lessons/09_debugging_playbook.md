# Lesson 09 — The Debugging Playbook

Every exercise from here on will break. That is not a sign of weakness; it is
the job. The difference between a beginner and a senior engineer is not that the
senior's code works first time — it is that the senior **converges**, while the
beginner **guesses**.

This lesson is the systematic procedure. Use it instead of staring.

---

## 1. The one rule

> **Never change code you do not understand in the hope that it helps.**

Random edits do three bad things: they occasionally "fix" a symptom while
leaving the cause, they add new bugs, and they destroy the evidence you needed.
If you have edited three things and it now works, you have learned nothing and
you have three suspects.

Change **one** thing at a time, and predict the outcome **before** you run it.
If the outcome surprises you, that surprise is the most valuable information in
the session — your model of the design is wrong, and now you know where.

---

## 2. The funnel: cheapest checks first

Work top to bottom. Do not skip a step because you "know" it is fine.

```text
1. LINT            seconds     -> catches most syntax and structure bugs
2. READ THE ERROR  seconds     -> the message usually says the answer
3. COMPILE         ~10 s
4. RUN + $display  ~1 s        -> WHAT failed, and on which input
5. WAVEFORM        minutes     -> WHEN and WHY it failed
6. BISECT          minutes     -> narrow the design or the test
7. SECOND OPINION  minutes     -> the other simulator, or X-hunt
8. RUBBER DUCK     minutes     -> explain it aloud, line by line
```

Most bugs die at step 1 or 4. The expensive steps exist for the ones that do
not.

---

## 3. Step 1 — lint, and actually read it

```bash
toolbox run -c dsd make ex01-lint
```

Lint is 50× faster than a build and finds a large share of beginner bugs
statically. The message decoder table lives in
[Lesson 01 §11](01_verilog_from_zero.md) — every entry there was produced by
this toolchain.

**Read errors bottom-up.** The *first* error is usually the real one; the rest
are consequences. Fix one, re-lint, repeat. Fixing six errors at once
guarantees you will not know which fix mattered.

**Do not mute warnings to make the build pass.** A warning you do not understand
is a bug you have not found yet. If you must silence one, silence it for a
*region* and write a comment saying why (Lesson 01 §11).

---

## 4. Step 4 — make the failure specific

A self-checking testbench should already tell you the failing *input*. If it
only says "FAIL", improve the bench — that is a real fix, not a detour:

```systemverilog
// Not this:
if (y !== exp) $display("FAIL");

// This:
if (y !== exp) begin
    errors++;
    $display("FAIL @%0t: op=%b a=%h b=%h got=%h exp=%h",
             $time, op, a, b, y, exp);
end
```

Then ask the three narrowing questions:

1. **Which inputs fail?** All of them, or one specific case? "Only when
   `b = 0`" or "only the first cycle after reset" is nearly a diagnosis.
2. **Is it the first failure or a later one?** Cascading failures after the
   first are usually noise. Fix the earliest one.
3. **Is the *expected* value right?** Roughly a third of "design bugs" are
   testbench bugs. Verify the expected value by hand, from the specification,
   not from the code.

### Add temporary visibility, then remove it

```systemverilog
// Sprinkle liberally while hunting, delete when done.
$display("[%0t] state=%s count=%0d next=%s", $time, state.name(), count, next.name());
```

`state.name()` on an `enum` prints the symbolic name — a strong argument for
using `typedef enum` rather than raw numbers (Lesson 01 §9).

---

## 5. Step 5 — the waveform, used properly

Full technique in [Lesson 03](03_gtkwave_guide.md). The debugging-specific part:

**Add internal signals, not just ports.** A wrong output tells you a bug exists.
A wrong *internal node* tells you where it is. Then walk backwards:

```text
output wrong
   └─► which internal node feeds it?  is that node wrong?
          └─► which node feeds THAT?  ...
                 └─► keep going until you find the first node that is CORRECT.
                     The bug is in the logic between that node and the next one.
```

This is binary search through your own dataflow, and it is mechanical. You are
looking for the boundary between "still right" and "already wrong".

Sanity-check the frame before hunting details:

- Does the clock toggle for the whole run?
- Does reset assert **and release**? (A design stuck in reset looks dead.)
- Does the simulation last as long as you intended?
- Did `$finish` fire early, before the checks ran?

---

## 6. Step 6 — bisect

### Bisect the design

Comment out or bypass half the design. Does the bug persist? If yes, it is in
the remaining half. Repeat. Ten halvings isolate a bug in a 1000-line module.

For hierarchical designs, test the submodule alone with its own tiny testbench.
This is why Exercises 01→09 build small blocks first: when Exercise 09 misbehaves,
you already have verified components and can suspect the *integration*.

### Bisect the test

If a long test fails, find the **shortest** input sequence that still fails.
Delete stimulus until the failure disappears, then restore the last piece. A
2-line failing test is a solved bug; a 200-line failing test is a research
project.

### Bisect history

```bash
git log --oneline          # it worked at some commit
git diff HEAD~1            # what changed since?
```

"It worked yesterday" is a *gift*. `git diff` converts it into a list of
suspects. Commit often enough that this works — small commits are a debugging
tool, not bookkeeping.

---

## 7. Step 7 — get a second opinion

Our environment has two independent simulators, which is a genuine advantage.

```bash
toolbox run -c dsd make ex01           # Verilator: fast, 2-state, great lint
toolbox run -c dsd make ex01-icarus    # Icarus:   slower, true 4-state
```

**If the two disagree, that is a finding, not an annoyance.** The usual causes:

| Symptom | Likely cause |
|---|---|
| Icarus shows X where Verilator shows 0 | uninitialised signal / missing reset. **Verilator was hiding it** |
| Icarus fails, Verilator passes | you depend on an X, or on 4-state semantics |
| Verilator fails, Icarus passes | usually a genuine lint-level issue Icarus tolerates |
| Different values after reset | flip-flops without reset; you are reading power-up state |

### The X-hunt

Verilator cannot show X — but it can *randomise* it:

```bash
toolbox run -c dsd make ex01-xhunt
```

This runs the same test twice with different random fills for anything that
would have been X. **Identical output = no dependence on uninitialised state.
Different output = you have found a real bug** that 2-state simulation was
concealing. Run this before declaring any sequential design finished.

---

## 8. Step 8 — explain it out loud

Read your code aloud, line by line, saying **what hardware each line creates**.
Not what you intended — what it *says*.

This works absurdly well because the bug is almost always in the gap between
those two things. The moment you say "and this always_comb assigns y in every
branch… wait, not in that one" you are done.

If nobody is around, write the explanation to me, or into a comment. Forcing it
into sentences is the mechanism; an audience is optional.

---

## 9. The bug catalogue

Ordered by how often it actually happens to beginners. When stuck, read this
list and check each against your design.

### Combinational (Ex01–03)

| Symptom | Likely cause | Check |
|---|---|---|
| Output holds a stale value | inferred latch — missing branch in `always_comb` | lint for `LATCH`; `lab04` |
| Output ignores one input | that input never appears in the expression, or a typo (`b` for `a`) | read the expression aloud |
| Top bits always 0 | width mismatch, truncation | lint for `WIDTHTRUNC` |
| Arithmetic wrong only for negatives | signed/unsigned confusion, or `>>` where `>>>` was needed | Lesson 08 §7–8 |
| Carry flag never sets | computed at the same width instead of N+1 bits | Lesson 08 §3 |
| Overflow flag equals carry flag | you implemented the same thing twice | Lesson 08 §5 |
| Comparison behaves backwards | `<` on unsigned when values are signed | declare `logic signed`, or use `$signed()` |
| Brief wrong value between changes | a glitch — normal, harmless if sampled at a clock edge | `lab02` |

### Sequential (Ex04+)

| Symptom | Likely cause | Check |
|---|---|---|
| Everything is X (on Icarus) / random | no reset, or reset never released | check reset asserts *and* deasserts |
| Design does nothing at all | still held in reset; or clock not toggling; or enable stuck low | look at clk and rst in the waveform first |
| Output one cycle "late" | not a bug — registers add exactly one cycle of latency | Lesson 07 §7 |
| Output several cycles late | you accidentally registered a signal twice | count the flops in the path |
| All flops change together instead of shifting | blocking `=` inside `always_ff` | lint for `BLKSEQ`; `lab03` |
| Value changes without a clock edge | combinational leakage into "clocked" logic | check which block drives it |
| Counter wraps too early | width too small for the target count | `ceil(log2(N))`; Lesson 07 §4 |
| Counter never reaches its target | off-by-one: compare against `N-1`, not `N` | Lesson 07 §4 |
| FSM hangs in one state | a transition condition can never be true, or you forgot `default:` | print `state.name()` every cycle |
| FSM reaches an impossible state | unencoded value reachable, or an unsynchronised async input | `default:` + two-flop synchroniser |
| Works in sim, fails on FPGA | async input without a synchroniser; or timing not met; or wrong pin constraints | Lesson 07 §6 |
| Sim takes forever | you are simulating a real clock divider | parameterise `DIV` and shrink it in the TB |

### Testbench

| Symptom | Likely cause |
|---|---|
| Passes but design is broken | checker never runs, or `expected` is wrong, or `!=` used where `!==` needed |
| Intermittent pass/fail | stimulus driven on the same edge the DUT samples — a race. Drive on the opposite edge |
| Nothing in the VCD | missing `--trace`, or `$dumpvars` never ran, or `$finish` fired first |
| Simulation never ends | no `$finish`, or a `wait` condition that never becomes true |
| `%t` prints huge numbers | `%t` uses timeprecision; use `$timeformat` or print your own counter |
| Weird behaviour on the second call to a task | task not declared `automatic` |

---

## 10. Prove your test can fail

The most dangerous state is a green test on a broken design. So verify the test
itself, by **mutation**:

1. Break one line of the RTL on purpose (change `^` to `&`, drop a `~`, use the
   wrong index).
2. Run the test. **It must fail, and name the thing you broke.**
3. Restore. Confirm it passes again.

Do this once per exercise. It takes a minute. Any test that survives step 2 is
decoration, and you have been trusting nothing.

For Exercise 01 the recipe is in [Lesson 02 §10](02_testbench_and_simulation.md).

---

## 11. When you are properly stuck

After 30 minutes with no progress, stop pushing:

1. **Write down what you know.** "Fails only when `b=0`. `n1` is correct at
   t=15. `n2` is wrong at t=15." Writing it often produces the answer directly.
2. **State your assumptions and question one.** "I assume reset is released." Is
   it? *Look.* Bugs live in unexamined assumptions.
3. **Re-read the specification.** Not your code — the requirement. A meaningful
   fraction of "bugs" are correct implementations of a misread spec.
4. **Take a break.** Genuinely. Twenty minutes away beats two more hours of
   staring, and this is not folklore — it is the most reliable debugging
   technique that exists.
5. **Ask, with evidence.** Bring: what you expected, what happened, the failing
   input, what you have already ruled out. That framing usually produces the
   answer while you are still writing it.

---

## 12. Habits that prevent bugs

Cheaper than any debugging technique:

- **Lint after every edit.** Not before the commit — after the edit.
- **Simulate small.** Get one module right before adding the next. Exercises
  01→09 are structured this way on purpose.
- **Commit working states.** So `git diff` is available when things break.
- **Name things honestly.** `count_bits` not `cb`; `rx_shift_reg` not `tmp`.
  Future-you is the reader.
- **`default:` on every `case`, `else` on every `if`** in combinational blocks.
- **`<=` in `always_ff`, `=` in `always_comb`.** No exceptions at your level.
- **Synchronise every asynchronous input.** Two flops. Always.
- **Parameterise anything time-related** so you can shrink it for simulation.
- **Write the checker before the design** when you can. It forces you to define
  "correct" before you are emotionally invested in the code you wrote.

---

## Drills

1. Your test passes but the design is broken. Give three distinct causes and how
   you would distinguish them.
2. Your design works in Verilator and produces X in Icarus. What is the most
   likely cause, and which one is telling the truth?
3. An output is wrong. You can see 12 internal signals. Describe your procedure
   in three sentences.
4. A 200-line test fails. What is your very first move?
5. Your counter reaches 15 then jumps to 0, but you wanted 0–9. What is the bug
   class, and where do you look?
6. A design behaves correctly in simulation and erratically on the FPGA. Name
   three candidate causes, in order of likelihood.
7. Why is "I changed three things and now it works" a bad outcome?

### Answers

1. (a) The checker never executes — verify by making it print on *every*
   comparison, not only on failure; the count should equal your expected number
   of checks. (b) `expected` is wrong — recompute one case by hand from the
   specification. (c) The comparison uses `!=` and the mismatch involved X, so it
   returned X and `if` treated it as false — switch to `!==` and re-run on Icarus.
   Distinguish by adding a deliberate bug (mutation test): if the test still
   passes, it is (a) or (c); if it fails but with the wrong expected value, it is (b).
2. An **uninitialised signal** — most often a flip-flop with no reset, or a reset
   that is never released. **Icarus is telling the truth**; Verilator is 2-state
   and silently turned the X into 0. Fix the design, do not "fix" the simulator.
3. Add all 12 internal signals to the waveform and order them along the dataflow.
   Walk from the wrong output backwards, checking each node, until you find the
   last node that is still correct. The bug is in the logic between that node
   and the first wrong one.
4. **Shrink it.** Delete stimulus until the failure disappears, then restore the
   last piece removed. Debug the minimal failing case, not the full test.
5. **Off-by-one / missing wrap logic.** The counter is a plain up-counter with no
   terminal-count comparison, so it wraps at its natural width (15) instead of at
   your intended limit. Look at the next-state expression: you need
   `(count == 9) ? '0 : count + 1`, and note the comparison is against 9, not 10.
6. (a) An **asynchronous input without a synchroniser** — simulation has no
   metastability, hardware does. (b) **Timing not met** — check the synthesis
   slack/WNS report. (c) **Wrong pin constraints** or a mismatched clock
   frequency in the constraints file. (Bonus (d): the design depends on
   power-up state that simulation initialised differently.)
7. Because you do not know *which* change fixed it, whether it fixed the cause or
   merely hid the symptom, or whether the other two changes introduced new bugs.
   You have traded a known bug for an unknown design. Revert, then reapply one
   change at a time until the behaviour changes.

---

**Next:** [Lesson 10 — Glossary](10_glossary.md) — everything defined in one place.
