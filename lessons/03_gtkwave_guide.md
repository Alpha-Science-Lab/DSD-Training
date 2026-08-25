# Lesson 03 — GTKWave: Reading Waveforms

A waveform viewer is an **oscilloscope with a time machine**. You can see every
wire at every instant, scrub backwards, and zoom to picosecond resolution. No
physical instrument can do this. You will live in this tool.

**Book:** DDCA 1st ed. §2.9 "Timing" (p. 84) explains the physical phenomena —
propagation delay, contamination delay, glitches — that waveforms make visible.
§3.5 (p. 133) does the same for clocked logic.

**Lab for this lesson:** `lab02` (a real glitch at 10 ps resolution) and
`lab07` (latch vs flip-flop) are both designed to be *watched*, not just read.

---

## 1. What a VCD file is

Your testbench recorded every signal transition with its timestamp
(`$dumpfile` / `$dumpvars`). GTKWave replays that recording.

VCD is **plain text**, and Exercise 01's is under 1 KB. Open it once — knowing
what is inside removes all the mystery:

```text
$timescale 1ps $end          ← note: PICOseconds
 $scope module tb_gates $end
  $var wire 1 " a $end       ← signal `a` is abbreviated to the symbol "
  $var wire 1 # b $end
  $var wire 1 $ y_and $end
  ...
#0                           ← at time 0:
0"                             a = 0
0#                             b = 0
1&                             y_not = 1
#1000                        ← at time 1000 ps (= 1 ns):
1#                             b became 1
1%                             y_or became 1
```

Two things to notice, both practical:

1. **Only changes are recorded.** If a signal is missing from a timestamp
   block, it did not change. This is why VCDs stay small-ish and why a flat
   trace means "nothing happened", not "no data".
2. **Verilator writes the timescale as `1ps`.** Your source said
   `` `timescale 1ns/1ps ``, so GTKWave will show `1000` where you think "1 ns".
   Expect the factor of 1000 and you will never be confused by it.

---

## 2. Opening your first waveform

```bash
toolbox run -c dsd make ex01-wave
```

That builds, runs, and opens GTKWave in one step. (Or generate then open
separately: `make ex01` then `cd 01_basic_logic && toolbox run -c dsd gtkwave
ex01.vcd`.)

---

## 3. The window, pane by pane

```text
┌──────────────────┬────────────────────────────────────────────────┐
│ SST (top-left)   │  Waves  (the big pane on the right)            │
│  tb_gates        │                                                │
│    └─ dut        │  time axis along the top                       │
├──────────────────┤  one row per signal you added                  │
│ Signals          │                                                │
│  a               │                                                │
│  b               │                                                │
│  y_and ...       │                                                │
└──────────────────┴────────────────────────────────────────────────┘
```

- **SST** (Signal Search Tree), top-left: the module hierarchy. Click
  `tb_gates` to list its signals; click `dut` to descend into the design.
- **Signals list**, bottom-left: the signals of whatever you selected in SST.
- **Waves**, right: the actual traces.

**The waves pane starts empty. That is not a bug.** You must add signals.

---

## 4. Getting signals onto the screen

1. Click `tb_gates` in the SST pane.
2. Select signals in the lower-left list. `Ctrl+click` for several, `Shift+click`
   for a range.
3. Click **Append** (button under the signal list), or drag them onto the waves
   pane.

`Append` adds to the bottom, `Insert` adds above the selected row, `Replace`
swaps out the highlighted row.

Then press **Zoom Fit** (the magnifier-with-a-rectangle icon in the toolbar; also
`View → Zoom → Zoom Best Fit`). Exercise 01 lasts 4 ns, so without this you are
staring at an almost-blank pane.

> **Do this now, in this order:** `a`, `b`, then `y_and`, `y_or`, `y_not`,
> `y_nand`, `y_nor`, `y_xor`, `y_xnor`. Inputs above outputs, always. You are
> about to read a truth table off the screen.

### A detail worth understanding

In the VCD above, `tb_gates.a` and `tb_gates.dut.a` share the same symbol
(`"`). They are the *same net* — the testbench signal is wired straight to the
DUT port, so VCD stores it once. Adding either gives you an identical trace.
When hierarchy gets deep, this is how you confirm two names are actually one
wire.

---

## 5. Reading single-bit traces

```text
        0ns    1ns    2ns    3ns    4ns
         │      │      │      │      │
a    ────────────────┐             ← LOW then HIGH from 2 ns
                     └──────────
                     ┌─────
b    ─────────┐      │      ┌─────
              └──────┘      └
```

- High level = `1`, low level = `0`.
- A vertical edge = a transition at that exact timestamp.
- A flat line for the whole run = the signal never changed. Sometimes correct,
  sometimes "nobody drives this".
- **Red** normally means `X` and green-ish mid-level means `Z`.

### The X-colour warning

With **Verilator you will never see red**, because Verilator is 2-state — it
already turned every X into 0 before writing the VCD (Lesson 01 §3). "Hunt the
red traces" is standard advice that does not apply to our default simulator.

To make X visible in a waveform, generate the VCD with the 4-state simulator:

```bash
toolbox run -c dsd make ex01-icarus     # writes ex01.vcd with real X/Z
toolbox run -c dsd make ex01-wave       # ... but this rebuilds with Verilator
```

So: run the Icarus target, then open the VCD manually:

```bash
cd 01_basic_logic
toolbox run -c dsd make -C .. ex01-icarus
toolbox run -c dsd gtkwave ex01.vcd
```

`lab01-icarus` is the clearest demonstration — its bus literal `4'bz1x0` shows
up as genuinely mixed colours there and as flat zeros under Verilator.

---

## 6. Reading buses

Multi-bit signals appear as a band with the value written inside, and a
criss-cross at each change. Exercise 01's VCD contains one: `errors`, 32 bits
wide.

Right-click a bus → **Data Format** →

| Format | Use for |
|---|---|
| **Binary** | control signals, checking against a truth table |
| **Hex** | addresses and data buses (the default, and usually right) |
| **Decimal** | counters, timers, anything you compare to a number |
| **Signed Decimal** | two's complement values (Exercise 03!) |
| **ASCII** | UART bytes (Exercise 07 — you will literally read your typed characters) |

Two more format tricks worth knowing early:

- **Signed Decimal** on an ALU result is the difference between `11110110` and
  `-10`. After `lab06` you will understand why the viewer cannot guess which one
  you meant.
- Right-click → **Insert Analog Height** draws a bus as a staircase instead of
  numbers. A counter becomes a visible ramp, and a broken counter becomes an
  obviously wrong shape at a glance.

You can also build your own bus from separate bits: select several signals →
right-click → **Combine Down**. Handy for viewing `{a,b}` as one 2-bit value to
compare against a truth table directly.

---

## 7. Measuring time with markers

- **Left-click** in the waves pane: places the **primary marker** (a vertical
  line).
- The time readout at the top shows the marker position and, when a second
  reference exists, the **delta** between them.
- `Markers → Drop named marker` places persistent labelled markers — use them
  to tag "reset released", "first byte", "state changed".

This is how you answer real questions:

- "How long was RED held?" — marker at entry, marker at exit, read the delta
  (Exercise 06).
- "Is my baud rate right?" — marker across one bit period; it must be
  1/9600 s = 104.17 µs (Exercise 07).
- "How wide was that glitch?" — markers either side of the notch in `lab02`;
  the answer is 30 ps.

---

## 8. Navigation

| Goal | How |
|---|---|
| See the whole run | Zoom Fit (toolbar) or `View → Zoom → Zoom Best Fit` |
| Zoom in / out | toolbar magnifiers; also `View → Zoom` |
| Scroll through time | horizontal scrollbar under the waves pane |
| Jump to a time | click on the time axis |
| Find the next edge of a signal | select the row, then the `Search` menu's edge-search entries |
| Reorder rows | drag a row name up or down |
| Group related signals | drag them adjacent; put inputs above outputs |
| Hide a row | select it and use `Edit → Cut` (it stays in the VCD) |

Two habits that pay off immediately:

- **Always order rows: clock, reset, inputs, internal state, outputs.** Reading
  top-to-bottom then mirrors cause-to-effect.
- **Save your layout.** `File → Write Save File` produces `ex01.gtkw`. Reopen
  instantly with `gtkwave ex01.vcd ex01.gtkw` — same signals, same order, same
  zoom. On a design you revisit for a week, this saves an hour. `.gtkw` files are
  small and *worth committing* (which is why `.gitignore` keeps them).

---

## 9. The analysis recipe — use this every single time

1. **Zoom Fit.** Get the whole picture before any detail.
2. **Order the rows**: clock, reset, inputs, state, outputs.
3. **Set data formats** per signal: binary for control, decimal for counters,
   signed for arithmetic, ASCII for characters.
4. **Sanity-check the frame** before hunting bugs:
   - Does the clock actually toggle for the whole run?
   - Does reset assert and then *release*? (A design held in reset forever looks
     eerily like a dead design.)
   - Does the simulation last as long as you expected?
5. **Walk the transitions.** At each interesting edge ask: *given the inputs at
   this instant, is every output what the specification says?*
6. **Look specifically for:**
   - flat signals that should move (undriven, or a missing enable)
   - signals moving when they should not (a missing enable, or combinational
     leakage in what should be clocked logic)
   - values changing *between* clock edges in a synchronous design (a bug —
     Lesson 07 §6)
   - X/Z stretches, if using the 4-state simulator
7. **Cross-reference the text output.** `$display` tells you *what* failed;
   the waveform tells you *when* and *why*. Neither alone is enough.

---

## 10. Guided exercise on `ex01.vcd` — do this now

Generate and open it, add all nine signals, Zoom Fit, then answer. Real answers
follow, taken from the actual file — check yourself honestly.

1. At which times does `b` **rise**? At which time does it **fall**?
2. `y_not` changes only once in the whole run. At what time, and why only once?
3. In the interval where `a=1, b=1`, write down all seven outputs from the
   screen, then compare with the truth tables in Lesson 00 §6.
4. `y_or` goes high and never returns to 0. Is that a bug? Justify from the
   stimulus.
5. How long is the whole simulation? What does the last timestamp in the file
   correspond to in your testbench source?
6. Is there any red (X) anywhere? Give **two** independent reasons why not.
7. Set `errors` to Decimal. What is its value throughout, and what would you
   expect to see if you broke one gate in the RTL?

### Answers (verified against the generated file)

1. `b` **rises at 1 ns and at 3 ns**; it **falls at 2 ns**. The testbench loops
   `{a,b}` through `00, 01, 10, 11` with `#1` between, so `b` is the
   fast-toggling bit.
2. At **2 ns**, when `a` goes 0→1. `y_not = ~a` depends on `a` alone, and `a`
   changes exactly once in this run (at 2 ns). A signal's trace only moves when
   something it actually depends on moves — reading that off a waveform is how
   you confirm your dependencies match your intent.
3. From 3 ns to 4 ns (`a=1, b=1`): `y_and=1`, `y_or=1`, `y_not=0`, `y_nand=0`,
   `y_nor=0`, `y_xor=0`, `y_xnor=1`.
4. **Not a bug.** After 1 ns the stimulus is `01`, `10`, `11` — at least one
   input is high in every remaining case, so `a|b` stays 1. The waveform is
   telling the truth about a test that simply never returns to `00`.
5. **4 ns** (last timestamp `#4000` in picoseconds). It corresponds to the 4th
   `#1` in the loop, immediately after which `$finish` executes.
6. (a) Every output is driven by an `assign` from inputs that were both defined
   at time 0, so no signal was ever unknown. (b) Even if one had been, Verilator
   is 2-state and would have written `0` rather than X — you would need the
   Icarus VCD to see it. Both reasons matter; the second is the one people forget.
7. `errors` is **0** for the entire run. If you broke a gate (Lesson 02 §10's
   mutation test), you would see it step 1, 2, 3, 4 at successive nanoseconds —
   the waveform showing you not just *that* the test failed but *which
   iterations* failed.

---

## 11. Reading sequential waveforms (from Exercise 04 onward)

Once there is a clock, the whole picture changes shape and you must read it
differently:

```text
clk    ┌──┐  ┌──┐  ┌──┐  ┌──┐
     ──┘  └──┘  └──┘  └──┘  └──

en   ──────┐
           └────────────────────      en drops mid-cycle...

count  0   │  1   │  2   │  2         ...and count freezes at the NEXT edge,
     ──────┴──────┴──────┴──────      not at the instant en dropped
```

The three things to check every time:

1. **Outputs change only just after a rising clock edge.** Everything waits for
   the edge. That staircase look *is* synchronous design working.
2. **An input change takes effect on the NEXT edge**, not immediately. New
   engineers read this as "my design is one cycle late". It is not late; it is
   correct. The one-cycle latency is what makes timing analysis possible.
3. **If a registered output changes without a clock edge, you have a bug** —
   combinational logic leaking into something you believed was clocked.

`lab07` is built to show you exactly this contrast: the flip-flop's trace has
square corners locked to the clock edges, while the latch's trace hugs `d`
whenever the clock is high. Run `make wave-lab07` and put them side by side.

---

## 12. Pro habits

- When a wave looks wrong, suspect in this order: **(1) your understanding of
  the specification, (2) the testbench, (3) the RTL.** Beginners always assume
  (3). In practice (1) and (2) are more common, and checking them is faster.
- Add the *internal* signals, not only ports. A wrong output tells you there is
  a bug; a wrong internal node tells you *where* it is. This is why `lab02`
  exposes `nb`, `n1`, `n2` — the glitch is only explicable once you can see the
  two racing paths.
- Tiny skews between an input change and an output change are **propagation
  delay** — physical and correct, not a bug (DDCA §2.9.1, p. 84).
- Do not fix anything you cannot first *see*. If the waveform does not show the
  bug, add signals or add a testbench case until it does. A fix applied to an
  unobserved bug is a guess.

---

## Before moving on

- [ ] Opened `ex01.vcd` and answered all seven questions in §10
- [ ] Saved a `.gtkw` layout and reopened it
- [ ] Ran `make wave-lab02` and measured the 30 ps glitch with markers
- [ ] Ran `make wave-lab07` and compared latch vs flip-flop traces
- [ ] Know why Verilator waveforms never show red

**Next:** [Lesson 05 — the DDCA book map](05_ddca_book_map.md) if you want the
reading plan, or straight to [Lesson 06 — Boolean algebra & K-maps](06_boolean_algebra_kmaps.md)
for the theory behind Exercises 01–03.
