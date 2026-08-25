# Lesson 08 — Numbers & Arithmetic

**Read this before Exercise 03.** Exercise 03 asks for an ALU with Carry, Zero
and Overflow flags. Producing those flags correctly is impossible without the
material below, and this is the gap where most self-taught engineers quietly
develop wrong intuitions.

**Book:** DDCA 1st ed. §1.4 "Number Systems" (p. 9) — especially §1.4.5 (p. 14)
and §1.4.6 (p. 15) — and §5.2 "Arithmetic Circuits" (p. 233).

**Lab for this lesson:** `lab06`. Run it as you read; every table below is
printed by it.

---

## 1. Bits have no type

This is the central idea, and it is genuinely strange at first:

> A bit pattern carries **no** information about what it means. `1110` is just
> four wires. *You* decide whether it means 14, or −2, or an opcode, or a
> character. The hardware never knows.

The same four wires, under two conventions:

| bits | as unsigned | as signed (two's complement) |
|---|---|---|
| `0000` | 0 | 0 |
| `0111` | 7 | 7 |
| `1000` | 8 | **−8** |
| `1110` | 14 | **−2** |
| `1111` | 15 | **−1** |

Verified by `lab06`, part 1 — it prints all 16.

In Verilog the *declaration* chooses the interpretation for arithmetic and
comparison, not the wires:

```systemverilog
logic        [3:0] u;    // unsigned by default
logic signed [3:0] s;    // signed
$signed(u)               // reinterpret the same bits as signed
$unsigned(s)             // and back
```

Get this wrong and `if (a < b)` silently answers the wrong question. It is one of
the top sources of subtle RTL bugs.

---

## 2. Unsigned binary

Each bit `i` has weight `2^i`:

```text
1011 = 1×8 + 0×4 + 1×2 + 1×1 = 11
```

An N-bit unsigned number covers **0 … 2^N − 1**.

| N | Range | Common name |
|---|---|---|
| 4 | 0 … 15 | nibble |
| 8 | 0 … 255 | byte |
| 16 | 0 … 65,535 | halfword |
| 32 | 0 … 4,294,967,295 | word |

### Hex, and why engineers think in it

One hex digit = exactly four bits, so hex is binary with less writing
(DDCA §1.4.3, p. 11). Converting is pure lookup, done in groups of four from the
right:

```text
1011_0110  ->  B6
   B    6
```

**Memorise this table.** You will read hex for the rest of your career:

| hex | bin | dec | | hex | bin | dec |
|---|---|---|---|---|---|---|
| 0 | 0000 | 0 | | 8 | 1000 | 8 |
| 1 | 0001 | 1 | | 9 | 1001 | 9 |
| 2 | 0010 | 2 | | A | 1010 | 10 |
| 3 | 0011 | 3 | | B | 1011 | 11 |
| 4 | 0100 | 4 | | C | 1100 | 12 |
| 5 | 0101 | 5 | | D | 1101 | 13 |
| 6 | 0110 | 6 | | E | 1110 | 14 |
| 7 | 0111 | 7 | | F | 1111 | 15 |

Landmarks worth knowing cold: `8'hFF` = 255 = all ones; `8'h80` = 128 = only the
top bit; `8'h0F` = low nibble mask; `8'hAA` = `10101010` and `8'h55` = `01010101`
(the classic alternating test patterns — you will use these in Exercise 08 to
catch stuck bits).

---

## 3. Binary addition and carry

Column by column, right to left, carrying when a column exceeds 1
(DDCA §1.4.5, p. 14):

```text
   111        <- carries
   0111  (7)
 + 0101  (5)
 ------
   1100  (12)
```

When the result does not fit in N bits, the final carry falls off the top. That
lost bit is the **carry out**:

```text
   1111  (15)
 + 0001  (1)
 ------
  10000  (16) -> only 0000 is kept, carry out = 1
```

> **Carry out = 1 means the unsigned result did not fit.** Nothing more, nothing
> less. It is simply bit N of the full result.

In Verilog, capture it by computing one bit wider:

```systemverilog
logic [7:0] a, b, sum;
logic [8:0] wide;

assign wide  = {1'b0, a} + {1'b0, b};   // zero-extend both to 9 bits
assign sum   = wide[7:0];
assign carry = wide[8];                  // the bit that would have been lost
```

Zero-extending explicitly (`{1'b0, a}`) rather than relying on implicit
promotion is the habit that avoids width warnings and genuine bugs.

---

## 4. Two's complement

We need negative numbers. Two schemes exist; only one is used
(DDCA §1.4.6, p. 15).

### The one that fails: sign/magnitude

Top bit is the sign, remaining bits the magnitude. Intuitive, and broken:

- `+5` = `0101`, `−5` = `1101`
- `5 + (−5)` = `0101 + 1101` = `10010` — nonsense
- Two different zeros exist: `0000` and `1000`
- Addition needs a completely separate comparison-and-subtract circuit

### The one that works: two's complement

**One change:** the top bit's weight becomes **negative**.

```text
Unsigned 4-bit:   weights  +8  +4  +2  +1
Two's complement: weights  −8  +4  +2  +1
                            ↑
                     only this changed
```

That single change delivers everything:

```text
1110  =  −8 + 4 + 2 + 0  =  −2
1000  =  −8              =  −8      (most negative)
0111  =   4 + 2 + 1      =  +7      (most positive)
1111  =  −8 + 4 + 2 + 1  =  −1      (all ones = −1, always)
0000  =   0                          (exactly one zero)
```

An N-bit two's complement number covers **−2^(N−1) … +2^(N−1) − 1**:

| N | Range |
|---|---|
| 4 | −8 … +7 |
| 8 | −128 … +127 |
| 16 | −32,768 … +32,767 |
| 32 | −2,147,483,648 … +2,147,483,647 |

Note the asymmetry: one more negative value than positive, because zero occupies
a positive-side slot. So `−(−128)` is not representable in 8 bits — a real edge
case, and the source of a famous class of bugs.

### Negating: invert and add one

```text
To get −x:  invert every bit, then add 1.

+2 = 0010
     1101      invert
   + 1
   ------
     1110  =  −2   ✓
```

**Why it works** — worth understanding rather than memorising:
`~x + x` is all-ones, and all-ones is `−1`. So `~x = −1 − x`, therefore
`~x + 1 = −x`. Two lines of algebra, no magic.

`lab06` part 2 prints this for several values.

### The payoff: one adder for both worlds

The same bit-level addition is correct for unsigned **and** signed
interpretations. The hardware does not need to know which you meant.

```text
1111 + 0001 = 0000
  unsigned: 15 + 1 = 0   (wrong — carry out flagged it)
  signed:   −1 + 1 = 0   (correct)
```

Identical gates, two valid readings. **This is why two's complement won.**

---

## 5. Carry vs Overflow — the distinction Exercise 03 hinges on

They are **not** the same flag. They answer different questions:

| Flag | Question | Computed as |
|---|---|---|
| **Carry (C)** | did the **unsigned** result fit? | bit N of the (N+1)-bit sum |
| **Overflow (V)** | did the **signed** result fit? | two same-signed inputs produced the opposite sign |

```systemverilog
// Overflow: adding two positives gave a negative,
//           or adding two negatives gave a positive.
assign overflow = (~a[N-1] & ~b[N-1] &  sum[N-1])    // pos + pos = neg
                | ( a[N-1] &  b[N-1] & ~sum[N-1]);   // neg + neg = pos
```

Note that adding numbers of *opposite* sign can never overflow — the result is
always between them, hence closer to zero. Only same-signed additions can escape
the range.

**All four combinations occur.** From `make lab06`, verified:

```text
   bits: a + b = sum  | unsigned (0..15)  | signed (-8..+7)      | flags
   0011 + 0100 = 0111 |  3 +  4 =  7 ok   |   3 +   4 =   7 ok   | C=0 V=0
   0111 + 0001 = 1000 |  7 +  1 =  8 ok   |   7 +   1 =  -8 BAD  | C=0 V=1
   1111 + 0001 = 0000 | 15 +  1 =  0 BAD  |  -1 +   1 =   0 ok   | C=1 V=0
   1000 + 1000 = 0000 |  8 +  8 =  0 BAD  |  -8 +  -8 =   0 BAD  | C=1 V=1
```

Read row 2 and row 3 carefully — they are the proof that one flag cannot do both
jobs. Your ALU reports both, and the *reader* decides which one applies to the
numbers they think they are using.

The **Zero flag** is easy by comparison, and there is a neat idiom for it:

```systemverilog
assign zero = ~|sum;      // reduction NOR: 1 only when every bit is 0
assign zero = (sum == '0); // equivalent and more obvious; either is fine
```

---

## 6. Subtraction is addition in disguise

```text
A − B  =  A + (−B)  =  A + ~B + 1
```

So a subtractor is an adder with `B` inverted and a 1 injected into the carry-in.
No second arithmetic circuit is needed (DDCA §5.2.2, p. 240).

Which gives the standard **add/subtract unit** — and the reason Exercise 03's ALU
can implement both ADD and SUB with one adder:

```systemverilog
// sub = 0 -> A + B      sub = 1 -> A - B
assign b_operand = sub ? ~b : b;
assign wide      = {1'b0, a} + {1'b0, b_operand} + {8'b0, sub};
```

The trick is the *controllable inverter* — recall from Lesson 00 §6 that
`x ^ 1 = ~x` and `x ^ 0 = x`, so `b ^ {N{sub}}` inverts B only when `sub` is 1.
XOR earning its reputation again.

For subtraction, carry-out is the **inverse of borrow**: carry-out = 1 means A
was large enough and no borrow was needed. `lab06` part 4 prints that column.

---

## 7. Sign extension

Widening a number must preserve its value. How you do it depends on the
interpretation:

```systemverilog
logic [3:0] small;
logic [7:0] big;

assign big = {4'b0000, small};              // ZERO-extend: correct for unsigned
assign big = {{4{small[3]}}, small};        // SIGN-extend: replicate the sign bit
assign big = 8'(signed'(small));            // same thing, using casts
```

```text
small = 1110 (= −2 signed)
  zero-extended: 0000_1110 = 14      <- value changed. wrong for signed.
  sign-extended: 1111_1110 = −2      <- value preserved. correct.
```

Getting this backwards turns small negative numbers into large positive ones —
a bug that only shows up for negative inputs, so a test suite that only uses
positives will pass happily.

---

## 8. Shifting

| Operator | Name | Fills with | Correct for |
|---|---|---|---|
| `<<` | shift left | 0 | both (multiply by 2^k) |
| `>>` | logical right shift | 0 | **unsigned** divide |
| `>>>` | arithmetic right shift | copy of the sign bit | **signed** divide |

From `make lab06` part 5, verified:

```text
   value | bits | >> 1  (logical) | >>> 1 (arithmetic)
      6  | 0110 |  0011 =   3    |  0011 =   3
     -6  | 1010 |  0101 =   5    |  1101 =  -3
     -2  | 1110 |  0111 =   7    |  1111 =  -1
```

`−6 >> 1` gives **+5**. Using the wrong shift on signed data does not produce a
slightly wrong answer; it produces a wrong *sign*.

Two more facts worth having:

- Shifting is how you multiply and divide by powers of two, and it is nearly
  free in hardware (just rewiring). `x * 10` = `(x << 3) + (x << 1)`.
- `>>>` only behaves arithmetically if the operand is **declared signed**. On an
  unsigned variable it acts like `>>`. Declare types deliberately.

---

## 9. Building adders (preview of Exercise 03)

### Half adder — two inputs, no carry in

```systemverilog
assign sum   = a ^ b;      // XOR again
assign carry = a & b;
```

### Full adder — three inputs

```systemverilog
assign sum   = a ^ b ^ cin;
assign carry = (a & b) | (cin & (a ^ b));
```

### Ripple-carry adder — chain N full adders

Each stage waits for the previous stage's carry (DDCA §5.2.1, p. 233):

```text
  a3 b3      a2 b2      a1 b1      a0 b0
   │  │       │  │       │  │       │  │
  ┌▼──▼┐    ┌─▼──▼┐    ┌─▼──▼┐    ┌─▼──▼┐
  │ FA │◄───│ FA  │◄───│ FA  │◄───│ FA  │◄── cin
  └─┬──┘    └──┬──┘    └──┬──┘    └──┬──┘
   s3         s2         s1         s0
   ▲──── the carry must ripple all the way across ────▲
```

The critical path runs through **every** stage, so delay grows **linearly with
width**: `t_pd ≈ N × t_carry`. A 32-bit ripple-carry adder is unusably slow,
which is exactly the motivation for carry-lookahead and prefix adders in the
book. Connect this to Lesson 07 §3: the adder's critical path is what caps your
clock frequency.

For Exercise 03's 4-bit and 8-bit adders, ripple-carry is entirely appropriate —
and building the slow one first is the right way to understand why the fast ones
exist.

### The ALU

DDCA §5.2.4 (p. 242) builds one from a single adder, AND/OR gates, a
controllable inverter on B, and a mux to select the result. Table 5.1 (p. 243)
gives a real opcode map. Compare it against the DSD-101 README's opcode table
when you start Exercise 03 — noticing where they differ, and why, is a good
exercise in itself.

---

## 10. Fixed point (brief, for later)

There are no fractions in hardware unless you build them. The cheap approach is
**fixed point**: declare that some bits are fractional (DDCA §5.3.1, p. 249).

```text
8-bit value, 4 integer bits and 4 fraction bits ("Q4.4"):
  0110_1000  =  0110 . 1000  =  6 + 0.5  =  6.5
  fraction weights: 1/2, 1/4, 1/8, 1/16
```

The elegance: **addition and subtraction are unchanged** — the same integer adder
works, you just interpret the bits differently. Multiplication needs a shift
afterwards to realign the binary point.

Floating point (§5.3.2, p. 250) is much more complex and not needed in this
course. Fixed point is what you would reach for in Exercise 09 if you extended
the ALU.

---

## Drills

1. Convert `1101_0110` to hex and to unsigned decimal.
2. What is `8'hC5` in binary and in unsigned decimal?
3. Write `−7` as a 4-bit and as an 8-bit two's complement number. Show the
   invert-and-add-1 work.
4. What is the range of a 6-bit two's complement number?
5. `0110 + 0101` in 4 bits. Give the sum, C, V, Z, and state whether the unsigned
   and signed readings are each correct.
6. `1001 + 1100` in 4 bits. Same four questions.
7. Explain in one sentence why adding a positive and a negative number can never
   overflow.
8. Sign-extend `4'b1010` to 8 bits. Zero-extend it too. Give both decimal
   values and say which is right if the value was signed.
9. Compute `−12 >>> 2` and `−12 >> 2` on 8 bits. Which is `−12/4`?
10. An 8-bit ALU computes `A − B` with `A = 8'h20`, `B = 8'h30`. Give the result
    bits, the signed value, and the carry-out. What does the carry-out tell you?
11. Why is `−(−128)` a problem in 8-bit two's complement?

### Answers

1. `1101_0110` → nibbles `1101`=D, `0110`=6 → **`0xD6`**. Decimal:
   128+64+16+4+2 = **214**.
2. `C`=`1100`, `5`=`0101` → **`1100_0101`** = 128+64+4+1 = **197**.
3. 4-bit: `+7` = `0111`; invert → `1000`; +1 → **`1001`**.
   8-bit: `+7` = `0000_0111`; invert → `1111_1000`; +1 → **`1111_1001`**.
   (Note the 8-bit form is the 4-bit form sign-extended — as it must be.)
4. −2^5 … 2^5−1 = **−32 … +31**.
5. `0110`(6) + `0101`(5) = `1011`. **C=0, V=1, Z=0.**
   Unsigned: 6+5 = 11 = `1011` ✓ **correct**.
   Signed: 6+5 should be 11, but `1011` reads as **−5** ✗ — overflowed the +7
   limit, which is exactly what V=1 announced.
6. `1001`(9 or −7) + `1100`(12 or −4) = `1_0101` → sum `0101`. **C=1, V=1, Z=0.**
   Unsigned: 9+12 = 21, does not fit in 0…15 ✗ (C=1 flagged it).
   Signed: −7 + −4 = −11, does not fit in −8…+7 ✗ (V=1 flagged it: two negatives
   produced `0101` = +5).
7. Because the sum of a positive and a negative always lies numerically between
   the two operands, so it is no further from zero than the larger magnitude —
   and both operands were already in range.
8. Sign-extend: `1111_1010` = **−6**. Zero-extend: `0000_1010` = **+10**.
   The original `4'b1010` is −6 as a signed value, so **sign-extension is
   correct**; zero-extension silently changed the value.
9. `−12` = `1111_0100`.
   `>>> 2` → `1111_1101` = **−3** ✓ (this is −12/4).
   `>> 2` → `0011_1101` = **+61** ✗.
10. `8'h20` = 32, `8'h30` = 48. `A + ~B + 1` = `0010_0000` + `1100_1111` + 1
    = 240 = `0_1111_0000`. Result bits **`1111_0000`**, signed value **−16** ✓
    (32−48). Carry-out = **0**, meaning a borrow *was* needed — i.e. A < B as
    unsigned values. Carry-out on subtraction is the inverted borrow.
11. `−128` = `1000_0000`. Invert → `0111_1111`, add 1 → `1000_0000` = **−128
    again**. `+128` is outside the 8-bit signed range, so negation overflows and
    returns the input. Any code that assumes `−(−x) == x` is wrong at exactly
    this one value — a genuine source of shipped bugs.

---

## Before moving on

- [ ] Ran `lab06` and can explain all four C/V flag combinations
- [ ] Can convert bin↔hex↔dec fluently, without a calculator
- [ ] Can negate a two's complement number and explain *why* invert-and-add-1 works
- [ ] Know the difference between `>>` and `>>>`, and when each is correct
- [ ] Know how one adder performs subtraction
- [ ] Read DDCA §1.4.5, §1.4.6, and §5.2.1–5.2.4

**You are now ready for Exercise 03.**

**Next:** [Lesson 09 — the debugging playbook](09_debugging_playbook.md)
