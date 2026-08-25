# Lesson 06 — Boolean Algebra & K-Maps

This is the mathematics of combinational logic. Without it you can *copy*
circuits. With it you can **design** and **minimise** them, and read what a
synthesis tool did to your code.

**Book:** DDCA 1st ed. Chapter 2. Specifically §2.2 (p. 54), §2.3 (p. 56),
§2.5.2 (p. 67), §2.7 (p. 71), §2.9 (p. 84).

**Lab for this lesson:** `lab05` (minimisation, proved) and `lab02` (glitches, seen).

---

## 1. Truth table → equation: Sum-of-Products

Every row where the output is 1 gives you one **minterm**: an AND of all inputs,
each either plain or complemented so that the product is 1 *only* on that row.
OR all the minterms together and you have the circuit.

Worked example — output is 1 when the inputs differ (this is XOR):

| A | B | Y | minterm |
|---|---|---|---|
| 0 | 0 | 0 | |
| 0 | 1 | 1 | `~A & B` |
| 1 | 0 | 1 | `A & ~B` |
| 1 | 1 | 0 | |

```text
Y = (~A & B) | (A & ~B)
```

This procedure is **mechanical and always correct**. It never gives the smallest
circuit, and that is fine — correctness first, then minimise.

Notation you will meet in the book: minterms are numbered by their input value,
so the above is `Y = Σ(1, 2)` — "sum of minterms 1 and 2".

### Product-of-Sums: the mirror image

Take the rows where Y = **0**, write a **maxterm** for each (an OR of all inputs,
complemented so the sum is 0 only on that row), and AND them together.

For the XOR table, Y=0 on rows `00` and `11`:

```text
Y = (A | B) & (~A | ~B)
```

Both forms describe the same function. Use SoP when the output has few 1s, PoS
when it has few 0s — fewer terms means less writing and fewer gates. SoP is far
more common in RTL. Know PoS exists (DDCA §2.2.3, p. 56).

---

## 2. Boolean algebra: the toolkit

The axioms are obvious. The **theorems** are where the power is. These are
DDCA Tables 2.2 (p. 58) and 2.3 (p. 59), with the book's own names and numbers
so you can look them up:

### One variable

| # | Theorem | Dual | Name |
|---|---|---|---|
| T1 | `B & 1 = B` | `B \| 0 = B` | Identity |
| T2 | `B & 0 = 0` | `B \| 1 = 1` | Null element |
| T3 | `B & B = B` | `B \| B = B` | Idempotency |
| T4 | `~~B = B` | — | Involution |
| T5 | `B & ~B = 0` | `B \| ~B = 1` | Complements |

### Several variables

| # | Theorem | Name | What it buys you |
|---|---|---|---|
| T6 | `B & C = C & B` | Commutativity | reorder freely |
| T7 | `(B & C) & D = B & (C & D)` | Associativity | regroup freely |
| T8 | `(B&C) \| (B&D) = B & (C\|D)` | Distributivity | **factor out common terms** |
| T9 | `B \| (B & C) = B` | **Covering** | delete a redundant term entirely |
| T10 | `(B & C) \| (B & ~C) = B` | **Combining** | **the theorem K-maps automate** |
| T11 | `(B&C) \| (~B&D) \| (C&D) = (B&C) \| (~B&D)` | Consensus | the third term was never needed |
| T12 | `~(B & C) = ~B \| ~C` | **De Morgan** | slide inversions through gates |

**Learn T8, T9, T10 and T12 by heart.** Those four do almost all the work.

Note the book calls T9 *Covering* — you may see it called "absorption"
elsewhere. Same theorem.

### A worked simplification, one theorem per step

Simplify `Y = ~A·~B·~C + ~A·~B·C + ~A·B·C`:

```text
Y = ~A·~B·~C + ~A·~B·C + ~A·B·C

  = ~A·~B·(~C + C) + ~A·B·C        T8   factor ~A·~B out of the first two terms
  = ~A·~B·(1)      + ~A·B·C        T5'  ~C + C = 1
  = ~A·~B          + ~A·B·C        T1   AND with 1 does nothing
  = ~A·(~B + B·C)                  T8   factor ~A out of both terms
  = ~A·((~B + B)·(~B + C))         T8'  distribute over OR
  = ~A·(1·(~B + C))                T5'  ~B + B = 1
  = ~A·(~B + C)                    T1
  = ~A·~B + ~A·C                   T8   expand back out
```

From 9 literals down to 4. **Cite the theorem on every line** — in homework and
in code review. A derivation without justifications is a guess that happened to
work.

Sanity-check the result the way an engineer does: `~A·~B + ~A·C` is 1 only when
A=0, and then either B=0 or C=1. Check the original three minterms (`000`,
`001`, `011`) — all A=0, and all satisfy that. Then check `010`: A=0, B=1, C=0 →
both terms 0 → output 0, which matches the original. Correct.

> `lab05` shows you how to make that check a **proof** instead of a spot-check.

---

## 3. Karnaugh maps: minimisation you can see

Algebra works but you have to *notice* the opportunity. A K-map arranges the
truth table so that opportunities are **visually adjacent**.

The trick is the column/row ordering: **Gray code** — `00, 01, 11, 10` — where
neighbours differ in exactly one bit. So physically adjacent cells differ in one
input, which is precisely the pattern T10 (Combining) needs:

```text
(B & C) | (B & ~C) = B          ← C appears both ways, so C is irrelevant: it DROPS OUT
```

**Every K-map grouping is one application of T10.** That is the whole
mechanism. Groups of 2 eliminate 1 variable, groups of 4 eliminate 2, groups of
8 eliminate 3.

### The same example, on a map

`Y = ~A·~B·~C + ~A·~B·C + ~A·B·C` — 1s at `ABC` = `000`, `001`, `011`:

```text
              AB
         00   01   11   10
      ┌────┬────┬────┬────┐
 C=0  │ 1  │ 0  │ 0  │ 0  │
      ├────┼────┼────┼────┤
 C=1  │ 1  │ 1  │ 0  │ 0  │
      └────┴────┴────┴────┘
        └┬─┘
      vertical pair: AB=00, both C values
        -> C drops out  ->  ~A·~B

 C=1 row, columns 00 and 01: A=0, C=1, both B values
        -> B drops out  ->  ~A·C

 Y = ~A·~B + ~A·C
```

Same answer as the eight-line algebraic derivation — found in about five
seconds. That is why K-maps exist.

### The rules

1. Group **1s only**, in rectangles whose size is a power of two: 1, 2, 4, 8, 16.
2. Groups may **overlap**. Reusing a 1 costs nothing (T3, idempotency).
3. Groups **wrap around** edges — left↔right and top↔bottom. The map is a torus
   (DDCA §2.7.1 "Circular Thinking", p. 73).
4. Make each group **as large as possible** — bigger group, fewer literals.
5. Use as **few groups** as possible, but every 1 must be covered by at least
   one.
6. Read each group as a product of the variables that stayed constant within it.

Rule 3 catches everyone once. In a 4-variable map the four *corner* cells are
all mutually adjacent and form a legal group of 4.

### Beyond four variables

At 5+ variables K-maps become unmanageable, which is exactly why the
**Quine–McCluskey** algorithm exists — the same mathematics, mechanised. Your
synthesis tool runs a descendant of it on every build.

So why learn K-maps at all, if the tool does it? Three reasons:
1. To **read** what the tool produced when you are debugging a netlist.
2. To recognise when your *specification* is accidentally more complex than
   intended — a function that will not minimise is often a function you
   described awkwardly.
3. Don't cares (next section) are opportunities **only you** can declare. The
   tool cannot invent them.

### Don't cares: free optimisation

Some input combinations can never occur, or their output genuinely does not
matter. Mark them `X` on the map, then include them in a group **only when doing
so makes the group bigger**. Never build a group out of X's alone.

Worked example — a BCD digit (4 bits, valid values 0–9) and you want "is this
digit ≥ 5?". Inputs 10–15 cannot happen, so they are don't cares:

```text
              A3 A2
          00    01    11    10
        ┌─────┬─────┬─────┬─────┐
A1A0 00 │  0  │  0  │  X  │  1  │
        ├─────┼─────┼─────┼─────┤
     01 │  0  │  1  │  X  │  1  │
        ├─────┼─────┼─────┼─────┤
     11 │  0  │  1  │  X  │  X  │
        ├─────┼─────┼─────┼─────┤
     10 │  0  │  1  │  X  │  X  │
        └─────┴─────┴─────┴─────┘

Treating the X's as 1 where convenient:
  the whole A3=1 half  -> A3
  A2 & A1              -> A2·A1
  A2 & A0              -> A2·A0

Y = A3 + A2·A1 + A2·A0        (7 literals)
```

Without exploiting the don't cares you would have to enumerate 5, 6, 7, 8, 9
individually and end up with a noticeably larger circuit. Declaring don't cares
is free performance — DDCA §2.7.3, p. 77.

---

## 4. Bubble pushing and De Morgan

De Morgan (T12) says an inversion can slide **through** a gate if the gate
changes type:

```text
~(A & B) = ~A | ~B          NAND  ==  OR  with both inputs inverted
~(A | B) = ~A & ~B          NOR   ==  AND with both inputs inverted
```

The schematic technique (DDCA §2.5.2, p. 67) is **bubble pushing**: slide
inversion bubbles along wires until bubbles meet bubbles and **cancel** (T4,
involution). What is left is a circuit of plain ANDs and ORs that you can read
directly.

In RTL this matters in two practical ways:

```systemverilog
assign y = ~(a & b);        // these two are the SAME hardware
assign y = ~a | ~b;         // pick whichever reads better in context
```

And it explains why real chips are full of NANDs: in CMOS, an inverting gate is
the *cheap* one (Lesson 00 §4), so tools push your ANDs and ORs into NAND/NOR
forms plus inverters. Bubble pushing is how you read the result back.

---

## 5. From equation to gates, and levels of logic

Any SoP equation maps directly to **two-level logic**: a layer of AND gates
feeding one OR gate (DDCA §2.4, p. 62). Two levels means a short, predictable
delay — good.

But two-level is not always smallest. **Multilevel** logic (§2.5, p. 65) trades
depth for gate count:

```text
Y = A·B·C + A·B·D + A·E          two-level: 3 ANDs (3,3,2 inputs) + 1 OR
  = A·(B·C + B·D + E)            factored:  fewer/smaller gates, one level deeper
  = A·(B·(C + D) + E)            more factoring, deeper still
```

Each factoring saves hardware and adds delay. That tension — **area versus
speed** — never goes away; it is the same trade you will make choosing a
ripple-carry adder over a faster one in Exercise 03.

---

## 6. Timing: the physics your algebra ignores

Boolean algebra pretends gates are instant. They are not (DDCA §2.9, p. 84).

| Term | Symbol | Definition |
|---|---|---|
| **Propagation delay** | `t_pd` | **maximum** time from an input change until every output has reached its final value |
| **Contamination delay** | `t_cd` | **minimum** time before any output *starts* to change |

Between `t_cd` and `t_pd`, an output may show garbage. Delay comes from charging
real capacitance through real resistance — and it varies with temperature,
voltage, and manufacturing spread. Vendors publish worst-case numbers; DDCA
Table 2.7 (p. 88) is a typical set: NOT 30 ps, 2-input AND 60 ps, 4-input OR
90 ps.

### The critical path

`t_pd` for a whole circuit is the delay along its **longest** input-to-output
path — the *critical path*. The shortest is the *short path*, and it sets `t_cd`.

```text
A ──┬──[NOT]──[AND]──┐
    │                ├──[OR]── Y
B ──┴───────[AND]────┘

critical path : A -> NOT -> AND -> OR   (3 gates)
short path    : B -> AND -> OR          (2 gates)
```

Why you care: **the critical path sets your maximum clock frequency**
(Lesson 07 §3). A ripple-carry adder is slow precisely because each carry must
propagate through every bit position — its critical path grows with width, which
is the whole motivation for the faster adders in DDCA §5.2.1 (p. 233).

### Glitches

When two paths of different length race from the same input, the output can
change **more than once** from a **single** input transition. That is a
**glitch** (also *hazard*), DDCA §2.9.2, p. 88.

The unsettling part: a correctly minimised equation still glitches. `lab02`
builds DDCA's Figure 2.75 circuit, `Y = ~A·~B + B·C`, and shows it:

```text
Hold A=0, C=1. Drop B from 1 to 0. Algebra says Y stays 1:
    before:  Y = ~0·~1 + 1·1 = 0 + 1 = 1
    after:   Y = ~0·~0 + 0·1 = 1 + 0 = 1

But B·C dies after 60 ps while ~A·~B does not arrive until 90 ps,
so for 30 ps neither term is 1 and Y dips to 0.
```

Verified output from `make lab02`:

```text
   time(ps)  B  nb  n1  n2  y_fast  y_slow
         60  0   1   0   0     1       1
         80  0   1   0   0     0       1     <- glitch begins
         90  0   1   1   0     0       1
        110  0   1   1   0     1       1     <- glitch ends (30 ps wide)
```

The lab also shows a *slower* OR gate producing no glitch at all, because a gate
cannot output a pulse shorter than its own delay — **inertial delay**. This is
why DDCA says glitches "usually don't cause problems".

### Why you are allowed to ignore glitches

Not because they are rare, but because of **synchronous design**: from Exercise
04 on, combinational outputs are only ever *sampled at a clock edge*, long after
they have settled. Glitches happen between edges, where nothing is looking.

That guarantee is exactly what the accidental latch in `lab04` destroys — which
is why an inferred latch is a bug and not a style preference.

---

## Drills

Paper first. Full worked answers below.

1. Write the SoP equation for **majority-of-three** (output 1 when two or more
   inputs are 1). Then minimise it with a K-map. How many literals did you save?
2. Prove the Covering theorem `A + A·B = A` using only T8, T2 and T1.
3. A BCD digit (4 bits, values 0–9 only) feeds a circuit that outputs 1 when the
   digit is ≥ 5. Minimise using don't cares, and say what you would get *without*
   them.
4. Convert `~(A | B | C)` into a form using only AND and NOT.
5. Given NOT = 30 ps, AND = 60 ps, OR = 90 ps, compute `t_pd` and `t_cd` for
   `Y = (~A & B) | C`.
6. In one sentence, why does every K-map grouping of two adjacent cells remove
   exactly one variable?
7. `Y = A·B + ~A·C + B·C`. One term is redundant. Which, and by which theorem?
8. You minimise an expression and want certainty you did not change the
   function. What do you do?

### Answers

1. **SoP** (1s at `011`, `101`, `110`, `111`):
   ```text
   Y = ~A·B·C + A·~B·C + A·B·~C + A·B·C        12 literals
   ```
   K-map (AB across in Gray order, C down):
   ```text
              AB
         00   01   11   10
    C=0 │ 0 │ 0 │ 1 │ 0 │
    C=1 │ 0 │ 1 │ 1 │ 1 │
   ```
   Three overlapping pairs: the `AB=11` column → `A·B`; `C=1` with `A=1` → `A·C`;
   `C=1` with `B=1` → `B·C`.
   ```text
   Y = A·B + A·C + B·C                          6 literals
   ```
   **Saved 6 literals — half the circuit.** No group of 4 exists (the four 1s do
   not form a rectangle). This is exactly `lab05`, which proves the two forms
   are identical over all 8 inputs.

2. ```text
   A + A·B = A·1 + A·B      T1  (write A as A·1)
           = A·(1 + B)      T8  (factor out A)
           = A·1            T2' (1 + anything = 1)
           = A              T1
   ```

3. Minterms 5,6,7,8,9 are 1; 0–4 are 0; **10–15 are don't cares**. Grouping the
   X's in where useful gives:
   ```text
   Y = A3 + A2·A1 + A2·A0        7 literals
   ```
   (`A3` covers 8 and 9 by taking the whole upper half; `A2·A1` covers 6,7;
   `A2·A0` covers 5,7.)
   Without don't cares, 10–15 must be forced to 0, so the `A3` group cannot
   expand and you are left enumerating each valid case — a distinctly larger
   circuit. The don't cares were free, and only a human who knows "BCD never
   exceeds 9" could declare them.

4. De Morgan (T12), applied to three terms:
   `~(A | B | C) = ~A & ~B & ~C`.

5. Paths: `A → NOT → AND → OR` = 30 + 60 + 90 = **180 ps**;
   `B → AND → OR` = 60 + 90 = 150 ps; `C → OR` = 90 ps.
   `t_pd` = the longest = **180 ps** (the critical path).
   `t_cd` = the shortest = **90 ps** (the short path, via C).

6. Because Gray-code ordering makes adjacent cells differ in exactly one
   variable, so that variable appears both plain and complemented across the
   pair, and T10 (`B·C + B·~C = B`) eliminates it.

7. `B·C` is redundant, by **T11 (Consensus)**: with `A·B` and `~A·C` already
   present, `B·C` is covered — if B and C are both 1, then either A is 1 (so
   `A·B` fires) or A is 0 (so `~A·C` fires). So `Y = A·B + ~A·C`.

8. Build **both** versions as separate modules, instantiate them side by side,
   sweep **every** input combination, and count mismatches. For N inputs that is
   2^N cases; if N is small the sweep is exhaustive and therefore a proof, not a
   sample. This is exhaustive equivalence checking — `lab05`, and the same idea
   professionals run with formal tools on circuits too large to enumerate.

---

## Before moving on

- [ ] Can go truth table → SoP → K-map → minimal equation without notes
- [ ] Know T8, T9, T10, T12 by name and by heart
- [ ] Ran `lab05` and understand why 8 cases constitute a proof
- [ ] Ran `lab02` and can explain the 30 ps glitch and why the slow OR hides it
- [ ] Can state why synchronous design makes glitches harmless
- [ ] Read DDCA §2.3, §2.7, §2.9

**Next:** [Lesson 07 — Sequential Logic & FSM Theory](07_sequential_fsm_theory.md) (DDCA Ch 3)

**Rescue:** if K-maps or the theorems will not click from the book alone, *All
About Circuits Vol IV* works through more examples than any other free source
(see [Lesson 04](04_resources.md)).
