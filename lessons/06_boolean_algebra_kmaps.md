# Lesson 06 — Boolean Algebra & K-Maps (DDCA Ch 2)

This is the mathematics of combinational logic. Without it you can copy circuits;
with it you can DESIGN and MINIMIZE them. This lesson follows DDCA Chapter 2.

---

## 1. From truth table to equation: Sum-of-Products (SoP)

Every truth table row where output = 1 is one **minterm**: an AND of all inputs
(direct) or their complements. OR all the minterms together = the circuit.

Example - "output is 1 when inputs are 01 or 10" (= XOR):

| A | B | Y |
|---|---|---|
| 0 | 0 | 0 |
| 0 | 1 | 1 | -> minterm `~A & B`
| 1 | 0 | 1 | -> minterm `A & ~B`
| 1 | 1 | 0 |

```text
Y = (~A & B) | (A & ~B)
```

Mechanical, guaranteed correct, but not minimal. That's what minimization fixes.

**Product-of-Sums** is the mirror image: take rows where Y=0, write maxterms,
AND them. SoP is more common in RTL; know PoS exists.

## 2. Boolean algebra: the simplification toolkit

The axioms feel obvious (AND/OR with 0/1), the theorems are where power lives.
Learn these five by heart:

| Theorem | Form | Use it to... |
|---|---|---|
| Complement T5 | `A & ~A = 0`, `A \| ~A = 1` | collapse terms |
| Idempotency T3 | `A & A = A` | absorb duplicates |
| Identity T1 | `A & 1 = A`, `A \| 0 = A` | delete constants |
| Distributivity T8 | `A & (B \| C) = AB \| AC` | factor / expand |
| Absorption T9? see book 2.3.3 | `A \| A&B = A` | kill redundant terms |

Worked example (from the book's style):

```text
Y = ~A(B~C + BC) + A(~C + ~B C)... start messy:
BC(~A + A) + ~AB        given some expression
= BC(1) + ~AB           complement theorem: ~A + A = 1
= BC + ~AB              identity
```

Each step cites a theorem - do the same in homework. Senior engineers simplify
equations exactly like this before touching HDL.

## 3. Karnaugh maps: simplification you can SEE

A K-map lays out the truth table so adjacent cells differ by ONE input flip:

```text
        B=0   B=1
A=0  [  0  ][  1  ]
A=1  [  1  ][  0  ]       <- XOR: no two 1s are adjacent = no grouping possible
```

vs AND-of-A-or-B (OR gate):

```text
        B=0   B=1
A=0  [  0  ][  1  ]
A=1  [  1  ][  1  ]       <- three 1s group into overlapping pairs
```

Rules:

1. Group 1s in rectangles of size 1, 2, 4, 8... (powers of 2 only).
2. Groups may wrap around edges (map is a torus).
3. Bigger group = fewer variables in the resulting product term.
4. Overlapping groups allowed; use fewest groups that cover all 1s.

Why it works: adjacent cells differing in one variable means that variable
DROPS OUT (`B~C + BC = B`). The map makes those pairs visually adjacent.

For 4+ variables K-maps get unwieldy - real tools (logic synthesis!) use the
Quine-McCluskey algorithm, same math automated.

### Don't cares (X)

Some input combinations never happen (e.g., opcodes 110/111 if unused). Mark
them X and include them in a group ONLY when it makes the group bigger. Free
optimization - synthesis tools love explicit don't-cares.

## 4. Bubble pushing (reading mixed AND/OR/NOT circuits)

DeMorgan's laws let you slide inversion bubbles through gates:

```text
NAND  ==  OR with both inputs bubbled
NOR   ==  AND with both inputs bubbled
```

Trick for reading schematics: push bubbles so bubbles meet bubbles (they
cancel). Suddenly the circuit reads as plain ANDs/ORs. In RTL this matters
when lint suggests rewriting `~(a & b)` vs `~a | ~b` - identical hardware.

## 5. Timing reality check (DDCA 2.9)

Real gates have **propagation delay** (t_pd): time from input change until
output settles. Also **contamination delay** (t_cd): minimum time before output
STARTS changing. Between t_cd and t_pd an output may briefly show garbage.

Two consequences seniors care about:

1. Critical path: longest delay chain sets max clock frequency. Ripple-carry
   adders are slow precisely because carries chain through all bits (Ex03!).
2. Glitches: even hazard-free equations glitch physically. One output may blip
   while inputs change unevenly. Harmless in synchronous design (we sample on
   clock edges), deadly in async logic. You will SEE glitches in GTKWave.

## Drills

1. Write SoP for majority-of-three (out=1 when >=2 inputs are 1). Minimize with a K-map.
2. Prove absorption `A + AB = A` using theorems.
3. A function has minterms {0,1,2} of three vars, rest don't care. Best grouping?

Answers:
1. `Y = AB + AC + BC` (three pairs of 2-groups; no 4-group exists).
2. `A + AB = A(1+B) = A*1 = A`.
3. Group {0,1} + {2} or wrap-around tricks depending on layout; with all X's free, cover everything with one big group if positions allow - draw it!

---

Next: [Lesson 07 — Sequential Logic & FSM Theory](07_sequential_fsm_theory.md) (DDCA Ch 3)

Rescue pairing: if K-maps or theorems don't click from the book alone,
**All About Circuits Vol IV** covers Boolean algebra and Karnaugh maps with
more worked examples than any other free source (see Lesson 04).
