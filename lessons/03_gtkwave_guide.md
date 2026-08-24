# Lesson 03 — GTKWave From Absolute Zero: Reading Waveforms

Waveforms are the X-ray of your design. You will live in this tool. Master it early.

---

## 1. What a VCD file is

Your testbench recorded every signal's value at every moment of simulated time
(`$dumpfile` / `$dumpvars`). GTKWave just replays that recording. You can:

- see any signal at any time,
- scrub back and forth freely (unlike real hardware!),
- catch 1-nanosecond glitches invisible to print statements.

---

## 2. Opening your first waveform

```bash
cd .../DSD-Training/01_basic_logic
toolbox run -c dsd gtkwave ex01.vcd
```

## 3. The window, pane by pane

```text
+----------------+--------------------+--------------------------------+
| SST (top-left) | Signals (bottom-l) |   Waves (right, the big one)   |
| module         | names of signals   | time axis on top               |
| hierarchy      | you chose to view  | one row per signal             |
+----------------+--------------------+--------------------------------+
```

- **SST**: tree of modules (`tb_gates` -> `dut`). Click to navigate hierarchy.
- **Signals list**: click a name in SST to list its signals below.
- **Waves pane**: actual traces over time.

## 4. Getting signals into the Waves pane

1. Click `tb_gates` in SST.
2. Select signals in the lower-left list (`a`, `b`, `y_and`, ...). Ctrl+click for multiple.
3. Click the **Append** button (bottom of signal list) — or drag-and-drop them onto the waves pane.

Nothing visible until you do this step. Empty wave pane = no signals added yet.

## 5. First thing ALWAYS: Zoom Fit

Press **Zoom Fit** (magnifier icon with rectangle in toolbar). Now all 4 ns of
simulation fit on screen. For Exercise 01 you will literally see the whole test.

## 6. Reading the traces

For single bits:

```text
a    ────┐ ┌─────┐ ┌────        rising edge = 0->1 transition
         └─┘     └─┘            falling edge = 1->0

y_not ┐┌────┐┌────                 value flips exactly when a flips
      └┘    └┘
```

- High level = logic 1, low = logic 0.
- A vertical line = a transition at that timestamp.
- **RED trace = X (unknown)** — a bug. Hunt it.
- Flat line forever = signal never changes (maybe never driven).

For buses (multi-bit): shown as hex text by default with transition markers.
Right-click the bus -> **Data Format** -> Binary/Decimal/Hex/ASCII as needed.
(Use Binary for truth-table checking; Decimal for counters.)

## 7. Measuring time: markers

- **Left-click** anywhere: places the primary marker (yellow line).
- Right-click -> **Drop Marker**: secondary marker.
- The status bar shows the delta between markers = elapsed simulated time between two events.
- Example use: measure "how long is RED light held" in the traffic FSM (Ex 06) by marker-to-marker.

## 8. Navigation essentials

| Action | How |
|---|---|
| Fit everything | Zoom Fit button |
| Zoom in/out | magnifier +/- buttons; mouse wheel scrolls horizontally |
| Jump to time | click on the time axis |
| Find next edge | select signal, then Search -> Rise/Fall |
| Compare two signals visually | put related signals adjacent (drag rows); e.g. `a` above `y_not` |

## 9. The analysis recipe (use this every exercise)

1. Zoom Fit. Get the overview.
2. Group input signals together, outputs together (drag rows).
3. Set Data Format per signal type (binary for control, decimal/hex for data).
4. Step through transitions with markers; for each interesting event verify:
   "given inputs at time T, is each output what the truth table/spec says?"
5. Look specifically for: red X stretches, unexpected glitches (brief wrong
   blips), stuck-flat signals.
6. Cross-check against `$display` output from the sim run — text tells you WHAT
   failed, waveform tells you WHY/WHEN.

## 10. Pro habits

- Save your signal layout: File -> Write Save File (`ex01.gtkw`). Reopen later
  with `gtkwave ex01.vcd ex01.gtkw` — same view instantly.
- When a wave looks WRONG, first suspect the RTL, second the TB, third your
  understanding of the spec. All three happen constantly.
- Waveforms also reveal SIMULATION artifacts: tiny delays between input change
  and output change are gate propagation delays — normal and physical.

---

## Exercise for right now (do it!)

Open `ex01.vcd` and answer:

1. At which times does `b` rise?
2. During the interval where `a=1,b=1`, list expected values of all 7 outputs, then verify each trace.
3. Is there ANY red (X) anywhere? Why not?
4. Measure with markers: total simulation duration?

Answers: 1) at t=2ns and... (read it yourself!) 2) AND=1 OR=1 NOT(a)=0 NAND=0 NOR=0 XOR=0 XNOR=1 3) No - every output was assigned combinationally from defined inputs 4) ~4ns (4 loop iterations x #1).

---

Next: apply all three lessons in [Exercise 01 walkthrough](../01_basic_logic/) then proceed to Exercise 02.

Book pairing: DDCA Section 2.9 explains propagation delay and glitches - the
physical phenomena you will actually SEE in these waveforms once designs grow.
