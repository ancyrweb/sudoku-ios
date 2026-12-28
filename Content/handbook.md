# Sudoku — A Practical Handbook of Solving Techniques

A progressively organized reference to logical solving in standard 9 × 9 Sudoku, from singles through advanced constraint propagation, chains, uniqueness and almost locked sets.

The emphasis is on **why a deduction is valid**, how to recognize it, how to apply it, and how to avoid false positives. Examples are original, local teaching configurations unless explicitly marked as a full puzzle.

## Contents

1. [Notation and foundations](#1-notation-and-foundations)
2. [Singles](#2-singles)
3. [Naked tuples](#3-naked-tuples)
4. [Hidden tuples](#4-hidden-tuples)
5. [Locked candidates](#5-locked-candidates)
6. [Basic fish](#6-basic-fish)
7. [Finned, sashimi and generalized fish](#7-finned-sashimi-and-generalized-fish)
8. [Single-digit chains and patterns](#8-single-digit-chains-and-patterns)
9. [Wings](#9-wings)
10. [Coloring](#10-coloring)
11. [Chains, loops and forcing logic](#11-chains-loops-and-forcing-logic)
12. [Uniqueness techniques](#12-uniqueness-techniques)
13. [Almost locked sets](#13-almost-locked-sets)
14. [Other advanced methods](#14-other-advanced-methods)
15. [Solving workflow and practice](#15-solving-workflow-and-practice)
16. [Mathematical perspective and references](#16-mathematical-perspective-and-references)

> Scope: this covers the principal families and their common variants, including every technique discussed in our conversation. There are many specialist names for combinations of fish, chains and sets; no finite list of named patterns is literally exhaustive. The generalized rules explain how to reason about further variations. These are standard Sudoku rules, not Killer, diagonal or other variants.

---

## 1. Notation and foundations

### 1.1 Rules

Every row, column and 3 × 3 box contains exactly one occurrence of each digit 1–9. Each of these 27 groups is called a **house** (or unit).

A cell has 20 distinct **peers**: every other cell in its row, column or box.

```text
         c1 c2 c3 | c4 c5 c6 | c7 c8 c9
       +----------+----------+----------
    r1 |          |          |
    r2 |    X     |          |
    r3 |          |          |
       +----------+----------+----------
    r4 |          |          |
    r5 |          |          |
    r6 |          |          |
       +----------+----------+----------
    r7 |          |          |
    r8 |          |          |
    r9 |          |          |
```

The marked cell is r2c2. Boxes are numbered left to right, then top to bottom:

```text
B1 B2 B3
B4 B5 B6
B7 B8 B9
```

- **r2c5** = row 2, column 5.
- **{2,5,7}** or **257** = remaining candidates of one cell.
- **r2c5 ≠ 7** = eliminate candidate 7 from that cell.
- **r2c5 = 7** = place 7.
- **[5]** in a row diagram = already placed 5, not a candidate.
- **T** = target of an elimination.
- **A, B, C** = cells or groups defined in an example.
- **Sees** = shares at least one house; seeing is symmetric, not transitive.
- **Bivalue** = exactly two remaining candidates. **Bilocal** = a particular digit has exactly two possible positions in a house.

### 1.2 How to read the examples

An example such as

```text
row 4: c1 {2,7} | c3 {2,7} | c5 {2,5,7}
```

lists selected cells, not every cell of a complete puzzle. Unlisted cells have unspecified values/candidates, except when the text says **only**, **all positions**, or gives the complete candidate list for a specified digit/house. A statement that 6 occurs only at r4c1/r4c8 in row 4 is a required premise, not something inferred from the absence of other cells in a diagram.

All exact candidate sets already reflect legitimate preceding deductions. Local examples demonstrate conditional logical rules; they are not claims that each snippet came from a separately generated, uniquely solvable puzzle. Symmetry (transposing the grid, permuting digits, and valid row/column permutations) gives additional examples without changing the proof.

### 1.3 Candidates and basic elimination

For an unsolved cell, start with the digits not already placed in its three houses. As further logic rules digits out, update the candidate sets. A candidate is a *possibility*, not a guarantee of membership in any solution.

**Example A — three simultaneous constraints.** A cell's row excludes {1,2,3}, its column excludes {3,4,5}, and its box excludes {1,6,8}. The union excludes {1,2,3,4,5,6,8}; candidates are {7,9}.

**Example B — placement propagation.** Place 4 at r5c5. Remove 4 from r5c1, r2c5, r4c4 and all other peers containing it. Do not remove it from r1c1, which does not see r5c5.

**Example C — bookkeeping.** If r5c2 was {4,9}, it becomes {9} after the placement. If another peer was {2,4,7}, it becomes {2,7}. An empty candidate set means a contradiction or an earlier error.

### 1.4 Two different kinds of evidence

| Question | Evidence |
|---|---|
| What values can this cell contain? | Its candidate set |
| Where can digit d go in this house? | Candidate-position list |
| Can two candidates be true together? | A conflict (weak link) |
| If one candidate is false, must another be true? | A strong link |

Many apparent errors in Sudoku stem from confusing the first two.

---

## 2. Singles

### 2.1 Naked single (sole candidate)

**Rule:** if a cell has one remaining candidate, place it.

```text
Candidates before: {2,7}
A peer becomes 2:  {7}
Placement:         7
```

Examples:

1. Row 1 already contains 1–8: its sole blank must be 9. This special case is often called a full house or last digit.
2. r4c6 has {1,8}; r1c6 becomes 8. Therefore r4c6 = 1.
3. r8c8 has {3,5,7}; a naked pair in row 8 reserves {3,7}. Removing both leaves 5.
4. r3c2 contains only 6 even though no house is nearly complete. It is still a naked single.

**Edge cases:** two identical naked singles for the same digit in one house are a contradiction, not two legal placements. A candidate set of size zero is never a single. One candidate shown on an incomplete handwritten note is insufficient.

### 2.2 Hidden single (only position)

**Rule:** an unplaced digit occurring as a candidate in only one cell of a house belongs in that cell, regardless of how many other candidates it has.

**Example A — row.** In row 4, the only position for 8 is c6:

```text
r4c2 {1,4}   r4c6 {1,4,8}   r4c9 {4,7}
                                   
                  ↓
               r4c6 = 8
```

The other blanks, if any, do not contain 8.

**Example B — column.** In column 2, 5 occurs only at r7c2, whose set is {2,5,9}. Place 5 even if several cells of row 7 contain candidate 5.

**Example C — box.** In B3, 6 occurs only at r2c8, whose set is {1,6,7}. Place 6 even if other cells of row 2 and column 8 can contain 6.

**Example D — a cascade.** Suppose r4c6 = 8 above. A peer r4c2 {1,8} (in a separate example) becomes naked single 1; committing it may create another hidden single elsewhere.

**Non-example:** 8 appears once among the three cells you're looking at, but another blank of the house also contains 8. No hidden single yet.

**Difference:** a naked single is a statement about one cell; a hidden single is a statement about one digit in one house. The same placement may satisfy both.

---

## 3. Naked tuples

Also called **naked subsets**, **naked groups**, or **locked sets**.

### 3.1 General rule

Choose N distinct unsolved cells S in one house. If the union of their complete remaining candidate sets contains exactly N distinct digits D, these N digits are reserved for these N cells. Eliminate D from every other unsolved cell in that house.

```text
|S| = |union(C(cell) for cell in S)| = N
```

Proof: N different cells require N different values. They have only N allowed values between them. So all N values must be used inside S, once each. No outside cell in that same house may use one.

**Do not count candidate occurrences. Count distinct digits in the union.**

### 3.2 Naked pair

**Example A — separated cells in a row.**

```text
c1 {2,5} | c2 {1,5,8} | c3 {2,5} | c4 {2,7} | ...
    A             T1          B           T2

c2 {1,5,8} → {1,8}
c4 {2,7}   → {7}
```

A and B can be 2,5 or 5,2. You don't need to determine which.

**Example B — column.** r2c6 and r8c6 are both {3,9}. r4c6 {3,6,9} → {6}; r7c6 {1,9} → {1}.

**Example C — box.** r1c1 and r3c3 are both {4,8}. Remove 4 and 8 from all other cells of B1, e.g. r2c3 {2,4,8} → {2}. The pair is not necessarily in a common row or column.

**Example D — a locked pair in two houses.** r2c1 and r2c3 are both {2,7}. They share row 2 and B1, so eliminate both digits from r2c6 and r3c2 if present.

**Edge case:** {2} and {2,5} technically have union size 2 in a shared house. The result is valid but a naked single first is simpler: 2 then 5.

**False pair:** {2,5} and {2,5,8} have a union of size 3. The second cell can use 8; neither 2 nor 5 is reserved for just these two cells.

### 3.3 Naked triple

**Example A — identical sets.**

```text
A {1,4,7}  B {1,4,7}  C {1,4,7}  T {2,4,8}
Union {1,4,7}, size 3 → T {2,8}
```

**Example B — all bivalue (cycle).**

```text
A {1,4}  B {4,7}  C {1,7}
Union {1,4,7}
T1 {2,4,8} → {2,8}
T2 {3,7}   → {3}
```

**Example C — mixed cardinalities.** {2,3}, {2,3,8}, {3,8} reserve {2,3,8}. A target {1,2,8,9} becomes {1,9}.

**Example D — repeated pair inside triple.** {1,4}, {1,4}, {4,7}. The union is {1,4,7}; the triple is valid but contains a simpler pair. Removing 4 from the third cell solves 7.

**Example E — box triple in an intersection.** r7c4 {1,3}, r7c5 {3,5}, r7c6 {1,5}. These three cells share row 7 and B8. Remove {1,3,5} from both houses outside those three cells; e.g. r7c9 {3,8} → {8}, r8c4 {1,5,9} → {9}.

**False triple:** {1,4}, {4,7}, {1,8}. Three cells, four distinct candidates. No naked triple.

### 3.4 Naked quadruple

**Example A — four bivalue cells, closed cycle.**

One row has:

```text
c1 {1,3} | c2 {3,7} | c3 {1,2,7} | c4 {7,9}
c5 {4,9} | c6 {1,9} | c7 [5]     | c8 [6] | c9 {2,8}

Selected c1,c2,c4,c6: union {1,3,7,9}
c3 → {2}
c5 → {4}
```

(The last target c9 is now resolved to 8 once c3 = 2, assuming consistent candidates.)

**Example B — Anthony's variation.** Replace c6 {1,9} by {3,9}:

```text
{1,3}, {3,7}, {7,9}, {3,9}
```

The union is still exactly {1,3,7,9}. So the quadruple works. Moreover, after reserving the four digits, the first cell must be 1: nowhere else inside the quadruple can place 1. Even if an outside cell originally contained 1, the quadruple eliminates that occurrence first.

**Example C — uneven sizes.** {1,2,3,4}, {1,3}, {2,4}, {1,4}. Union {1,2,3,4}; a target {2,5,7} becomes {5,7}.

**Example D — a hidden structure.** {2,6}, {2,6}, {4,9}, {4,9} are formally a quadruple, but really two independent naked pairs. Either approach is valid.

**Example E — one digit appears once.** {2,3}, {3,5}, {3,5,8}, {3,8}. The union is {2,3,5,8}. The first cell must contain 2 after the four digits are reserved.

**False quadruple:** changing {3,9} in example B to {3,8,9} produces five distinct digits. No quadruple.

### 3.5 Larger tuples and edge cases

- Naked quintuple: {1,2}, {2,3}, {3,4}, {4,5}, {1,5} in a row. They reserve {1,2,3,4,5}, so a sixth cell {2,5,6} becomes 6.
- Size-six example: {1,2}, {2,3}, {3,4}, {4,5}, {5,6}, {1,6} in a house. All six digits are reserved. A seventh cell {4,6,9} becomes 9.
- A full-house tuple with as many cells as there are blanks logically reserves all remaining digits, but removes nothing from that house. It might still eliminate candidates in a second shared house.
- Fewer than N distinct candidates in N cells is a contradiction (pigeonhole principle), not a stronger tuple. Example: three cells all {2,7}.
- More than N distinct candidates is not a naked tuple. Example: three cells {1,2}, {2,3}, {3,4}.
- A target already containing none of the reserved digits is unchanged.
- If an outside cell contains *only* reserved digits, elimination empties it; that signals an inconsistent state.
- The selected cells must all share a single house. Pairwise visibility is not the stated condition; using just a scattered group of similar candidates is unsafe.
- A candidate need not occur N times, twice, or in every cell.
- If all selected cells share two houses, both houses can benefit. For size greater than three, distinct cells cannot fit in a row–box or column–box intersection.

In classic Sudoku, smaller naked or hidden subsets often suffice: with U unfilled cells in a house, a naked subset of size N corresponds to a hidden subset of size U−N in the complement. This explains why solvers focus on sizes 1–4.

### 3.6 Recognition algorithm

1. Choose a house.
2. For size N, consider cells with at most N candidates (excluding solved cells).
3. Test N-cell combinations.
4. Take the union of their candidate sets.
5. If the union has exactly N members, remove those digits from every other cell of that house.
6. Revisit singles immediately.

A useful manual shortcut: look for recurring pairs/triples, but always check the complete sets.

---

## 4. Hidden tuples

### 4.1 General rule

Instead of choosing N cells, choose N unplaced digits. If all candidate occurrences of those digits in the house are confined to exactly N cells, those cells must take those digits. Remove every *other* candidate from the selected cells.

This is the dual of the naked-subset rule.

### 4.2 Hidden pair

**Example A — row.** In row 2, 2 and 7 appear only at c1 and c5:

```text
c1 {1,2,5,7}   c5 {2,6,7,9}
         ↓              ↓
c1 {2,7}       c5 {2,7}
```

Remove 1,5,6,9 from those two cells, not 2 or 7.

**Example B — column.** In column 9, 3 and 8 have position sets {r2,r6}. r2c9 {1,3,8} → {3,8}; r6c9 {3,4,8} → {3,8}.

**Example C — box.** In B5, 1 and 9 occur only at r4c4 and r6c6. Their sets {1,4,9} and {1,5,7,9} reduce to {1,9}.

**Degenerate example:** 2 occurs only at A; 7 occurs at A and B. These two digits are still confined to A,B, but the hidden single 2 at A resolves everything.

**Non-example:** 2 occurs at A,B and 7 occurs at A,B,C. Three positions for two digits: not a hidden pair.

### 4.3 Hidden triple

**Example A — all three digits have all three positions.** In row 6, 1,4,9 appear only at c2,c5,c8:

```text
c2 {1,2,4,9} → {1,4,9}
c5 {1,3,4,9} → {1,4,9}
c8 {1,4,6,9} → {1,4,9}
```

**Example B — asymmetry.** Missing digits 2,5,8 in a column may occur as follows:

```text
2: r1,r7     5: r1,r4     8: r4,r7
r1 {2,3,5}   r4 {1,5,8}   r7 {2,6,8}
→  {2,5}     →  {5,8}     →  {2,8}
```

The digits are confined to the three cells, even though no cell contains all three.

**Example C — one digit appears once.** In B9, 2 occurs at A alone, 5 at A,B and 8 at B,C. The triple reduces A, B, C to their intersections with {2,5,8}; using hidden singles is simpler.

**Non-example:** candidate 8 also occurs in another cell of B9. You cannot ignore it merely because 2 and 5 are restricted.

### 4.4 Hidden quadruple and larger subsets

**Example A — row.** Only four cells in row 3 can contain any of {1,3,7,9}:

```text
c1 {1,2,3,7} → {1,3,7}
c4 {3,4,9}   → {3,9}
c6 {5,7,9}   → {7,9}
c9 {1,6,9}   → {1,9}
```

**Example B — column.** Digits 2,4,6,8 occur only in r1c7, r3c7, r6c7, r9c7. Their sets are {1,2,4}, {3,4,6}, {5,6,8}, {2,7,8}; strip 1,3,5,7 respectively.

**Example C — hidden quintuple.** Digits {1,2,3,4,5} occur only in five cells with sets {1,2,6}, {2,3,7}, {3,4,8}, {4,5,9}, {1,5,6}. Remove all 6–9 from these five cells.

**False positive:** four digits confined to three cells means no solution can fill the house, not a valid quadruple. Four digits confined to five cells do not establish a hidden quadruple.

### 4.5 Naked vs hidden: a complete complementary example

One row has fixed 6,7,8,9 and five blanks:

```text
A {1,2}   B {1,2}   C {1,3,4}   D {2,4,5}   E {3,5}
```

- Naked pair {1,2} in A,B removes 1 from C and 2 from D.
- Hidden triple {3,4,5} confined to C,D,E removes exactly the same candidates.
- Result: C {3,4}, D {4,5}, E {3,5}.

| Property | Naked subset | Hidden subset |
|---|---|---|
| Start with | Cells | Digits |
| Count | Union of candidate values | Union of candidate positions |
| Remove | Subset digits outside subset cells | Other digits inside subset cells |

A hidden subset only works if its position list is complete for the relevant house.

---

## 5. Locked candidates

A **house intersection** can force a digit into the cells shared by two houses. Two directions are traditionally named pointing and claiming.

### 5.1 Pointing pair/triple (box → line)

If every possible occurrence of digit d in a box lies on one row or column, that line's occurrence of d must be inside the box. Eliminate d from the line outside the box.

**Example A — pointing pair along a row.** In B1, the only possible 7s are r2c1 and r2c3.

```text
      c1 c2 c3 | c4 c5 c6 | c7 c8 c9
r1     .  .  . |
r2     7  .  7 |  x  .  x |  .  x  .
r3     .  .  . |
```

Here '.' inside B1 means not a candidate 7; 'x' marks a possible elimination if 7 existed there. Remove 7 from r2c4,c6,c8, not from either source cell.

**Example B — pointing triple along a column.** Only r4c8, r5c8, r6c8 in B6 can contain 3. Remove 3 from r1c8, r8c8, etc., outside B6.

**Example C — two digits at once.** In B4, the position sets for 2 and 8 both lie in r5c1/r5c2, possibly with r5c3 also an 8 candidate. Apply pointing separately to 2 and 8 along row 5.

**Counterexample:** B1 allows 7 at r1c3 as well as r2c1 and r2c3. Not all occurrences are on row 2; no row-pointing elimination.

### 5.2 Claiming pair/triple (line → box)

If all possible occurrences of digit d in a row or column lie in one box, the box's occurrence must be in that intersection. Remove d from the other cells of the box.

**Example A — row claiming.** Row 2 allows 7 only at r2c1 and r2c3. Therefore B1 can't contain 7 in rows 1 or 3.

**Example B — column claiming.** Column 5 allows 4 only at r4c5, r5c5 and r6c5. Remove 4 from columns 4 and 6 inside B5.

**Example C — independent restrictions.** Row 8 allows 6 only at r8c7/r8c9. B9 also has candidates 6 at r7c7 and r9c8. Claiming removes these even though B9 did not initially point along row 8.

**Non-example:** a third possibility in row 8 at c4 outside B9 invalidates this claiming argument.

### 5.3 Intersection edge cases

- If the digit has one remaining position in the source house, place it as a hidden single.
- If the two houses independently restrict d to their common intersection, there may be no new elimination.
- Two cells with the same digit candidate aren't a pointing pair unless they exhaust the source box.
- One pair of cells can form a naked pair *and* pointing/claiming patterns for either digit, if the relevant occurrence restrictions hold.
- Standard Sudoku intersections hold at most three cells. You won't find a genuine pointing quadruple.

---

## 6. Basic fish

A fish is a subset argument on **positions of a single digit** instead of the full candidate sets of cells.

**Row-based rule:** choose N distinct rows in which all remaining possible positions for digit d are restricted to N distinct columns. Each source row must place d once; the N occurrences must use different columns. Thus each of those columns has its d in one of the source rows. Remove d from other rows in those columns.

Switch rows and columns for a column-based fish.

### 6.1 X-Wing (size 2)

**Example A — row-based.** Candidate 5 positions:

```text
r2: c2, c7 ONLY
r6: c2, c7 ONLY

      c2       c7
r2     A-------B
       |       |
r4     x       .
       |       |
r6     C-------D
       |       |
r8     .       x
```

If r2c2 = 5, r6c7 = 5; otherwise r2c7 and r6c2 are 5. Either way, r4c2 and r8c7 cannot contain 5.

**Example B — column-based.** In columns 3 and 8, 2 has exactly rows 1 and 9 as possibilities in each column. Remove 2 from all other columns of rows 1 and 9, e.g. r1c5 and r9c7.

**Example C — box geometry.** Rows 1 and 2 allow 3 only at c1 and c4. Same band, different stacks; both rows can place 3 in different boxes. Remove other 3 candidates in columns 1 and 4.

**Illegal geometry:** rows 1 and 2, columns 1 and 2, both pairs restricted to B1. Two rows would be forced to place 3 in B1, which cannot happen. This candidate state has a contradiction; it is not a usable ordinary X-Wing.

**Non-example:** r2 allows 5 at c2,c7,c9. There is an extra source-row candidate: no ordinary X-Wing. A finned fish might be possible.

### 6.2 Swordfish (size 3)

**Example A — cycle with six positions, digit 7:**

```text
       c2 c5 c8
r1      7  7  .
r4      .  7  7
r8      7  .  7
```

These are the only 7 positions in r1,r4,r8. The three rows fill columns 2,5,8, so remove 7 from other rows in those columns, e.g. r3c2, r5c8 and r9c5.

**Example B — complete 3 × 3 pattern.** Rows 2,5,8 each allow 4 only at columns 1,4,7. All nine corners may contain the candidate. A Swordfish is still valid; it is not required to look like a particular geometric shape.

**Example C — irregular sets.** Rows 1,5,9 permit 6 at {c2,c6}, {c2,c6,c9}, {c6,c9}. Their union is exactly {c2,c6,c9}. Remove 6 from other rows in those columns.

**Example D — column-based.** Columns 1,4,9 allow 8 only on rows {2,6}, {2,8}, {6,8} respectively. Remove 8 from other columns in rows 2,6,8.

**Counterexample:** add c4 to the row-1 candidate list of example A, without removing anything else. Four cover columns for three rows; no basic Swordfish.

### 6.3 Jellyfish (size 4)

**Example A — digit 9, irregular pattern.**

```text
       c1 c3 c6 c8
r1      9  9  .  .
r4      .  9  9  .
r6      .  .  9  9
r9      9  .  .  9
```

Only these positions are available in the four rows. Eliminate 9 in c1,c3,c6,c8 in every other row, e.g. r2c1 and r7c8.

**Example B — unequal numbers of occurrences.** Rows r1,r3,r5,r9 allow candidate 2 at {c1,c4,c7}, {c4,c7,c9}, {c1,c9}, {c1,c4,c7,c9}. Four source rows and four cover columns. Eliminate 2 from c1,c4,c7,c9 outside the four rows.

**Example C — transpose.** Columns c1,c3,c6,c8 restrict digit 9 to row sets {1,9}, {1,4}, {4,6}, {6,9}. Remove the digit from other columns in those four rows.

### 6.4 Larger fish and general edge cases

A size-five basic fish is often called a Squirmbag; names for still larger fish vary. The same set-counting argument applies.

- A basic fish may have a source line with a single position; use that hidden single first.
- Source lines never need to have identical position lists.
- A row may contribute between one and N positions if the fish is valid. In a nondegenerate fish after singles, source lines ordinarily have at least two.
- The restricted condition is about the selected *digit*, not how many total candidates a cell holds.
- Extra candidates in cover lines outside the sources are exactly what can be removed; they do not invalidate the fish.
- Extra candidates in source lines outside the cover invalidate the basic fish.
- N source lines and fewer than N available cover lines mean a contradiction, assuming every source line still needs the digit.
- A fish with no outside targets is valid as a structure, but unproductive.
- Smaller fish may be nested inside larger ones.
- An N-row fish can have a complementary (9−N)-column fish after accounting for solved occurrences; this is why enormous ordinary fish seldom add practical value.
- Always respect box constraints, even though the proof only needs rows/columns.

---

## 7. Finned, sashimi and generalized fish

### 7.1 Finned fish

A base line has one or more extra candidate positions outside the chosen ordinary cover lines. These are **fins**. The deduction works by splitting into two cases:

- All fins false: a basic fish (possibly degenerate) exists.
- At least one fin true: any target seeing every fin is false.

Therefore remove d only from outside-base cells in the ordinary cover lines that see **every** fin. This sufficient rule handles standard finned row/column fish.

**Example A — Finned X-Wing, candidate 5.**

```text
         c2 | c4 c5 c6
r2        X |  F  .  X
r3        . |  .  .  T
-----------------------
r6        X |  .  .  X
```

All possible 5s in row 2 are c2,c4,c6, and in row 6 are c2,c6. The ordinary cover columns are c2,c6; fin r2c4 is in B2.

- If r2c4 is false, rows 2,6 form an X-Wing in c2,c6, excluding 5 from r3c6.
- If r2c4 is true, r3c6 sees it through B2.
- Remove 5 from r3c6, but **not** from r8c6 unless a separate proof applies. r8c6 does not see the fin.

**Example B — multiple fins.** Rows 2 and 6 allow 5 at {c2,c4,c5,c6} and {c2,c6}. Cover {c2,c6}, fins r2c4/r2c5. r1c6 sees both fins in B2, so remove 5 there. r8c6 sees neither. In general, seeing only one of several fins is insufficient.

**Example C — Finned Swordfish.** Digit 7: rows 1,4,8 allow {c2,c5,c6}, {c5,c8}, {c2,c8}. Base r1,r4,r8, ordinary covers c2,c5,c8; fin r1c6. Candidate 7 at r3c5 can be eliminated, because it lies in an ordinary cover and sees the fin through B2.

**Example D — Finned Jellyfish.** Digit 9: r1 {c1,c2,c3}, r4 {c3,c6}, r6 {c6,c8}, r9 {c1,c8}; covers c1,c3,c6,c8, fin r1c2. Eliminate 9 at r3c3 or r2c1 if present, but not r7c8.

### 7.2 Sashimi fish

A finned fish is often called **sashimi** when after the fins are excluded, the remaining basic fish is degenerate, for instance because one base row is left with a single position (or a smaller fish can replace part of the pattern).

**Example A — missing corner.** For 4:

```text
r2: c4 (fin), c6
r6: c2, c6

Proposed cover columns: c2,c6
Missing ordinary corner: r2c2
Target: r3c6
```

If r2c4 is false, r2c6 is forced, so r3c6 cannot be 4. If r2c4 is true, it excludes 4 from r3c6 through B2. Eliminate 4 from r3c6.

**Example B — transpose.** For 4, columns c2,c6 allow rows {4,6} and {2,6} respectively. Regard r4c2 as a fin; covers r2,r6. Target r6c3 sees the fin through B4. When the fin is false, r6c2 is forced; either way r6c3 cannot be 4.

**False positive:** In example A, r8c6 is on a cover column but does not see the fin. Sashimi doesn't permit that elimination.

### 7.3 Generalized fish: Franken and Mutant

The row/column counting proof extends to other houses. Terminology:

- **Basic:** rows versus columns, or vice versa.
- **Franken:** boxes are used alongside parallel lines in the base or cover families.
- **Mutant:** row/column mixtures and potentially boxes are allowed in broader base/cover families.
- **Endofin/cannibalistic fish:** overlapping base or cover memberships complicate the usual counting argument.

A safe sufficient rule: choose N base houses whose required placements are distinct (no available candidate satisfies two base requirements), and N cover houses containing every available base candidate. The N placements must occupy the N covers one each. Remove any digit candidate outside that base set that lies in a cover.

**Example A — mixed covers (Franken-style).** For digit 6, consider two parallel base rows and a mixed box/column cover family:

```text
Base r1: c1,c4
Base r2: c2,c4
Covers: B1 and column 4
```

Each of the two rows requires 6. Both cannot occupy B1 or column 4, so each cover must be used. Remove 6 from r3c3 (B1) and r6c4 (column 4) if present. This mixed-cover structure is equivalent to simpler locked candidates plus a subset in many grids.

**Example B — mixed bases.** Digit 8 is available in B1 only at r1c1/r2c2; in row 5 only at c1,c2. The two base houses are disjoint. Cover columns 1,2. The two required placements must occupy both columns, so r8c1/r9c2 cannot be 8.

**Example C — overlap hazard.** If the bases were row 1 and B1, a single candidate r1c1 could satisfy both base requirements. You may *not* count them as two independent required placements. More sophisticated fish count overlapping memberships or treat overlaps as fins.

**Kraken fish:** a fish with a potential target that cannot directly see every fin, but where chains establish that each true-fin case excludes the target anyway.

- Example 1: a fin F would imply A, a true candidate of digit d seeing target T; the no-fin ordinary fish excludes T. Thus T is excluded in both cases.
- Example 2: fins F1,F2; T sees F1, while F2 true implies T false via a chain. All-false fins still give the fish. Remove T; if any fin case remains unproved, don't.

This is why advanced fish quickly become applications of general forcing logic. Named complex fish variants are useful search heuristics, but the bookkeeping of base/cover multiplicity must be proved, not assumed.

---

## 8. Single-digit chains and patterns

### 8.1 Strong and weak links

Treat each candidate as a Boolean proposition, e.g. A = “r2c3 contains 5”.

- **Weak link** A - B: they cannot both be true. If A is true, B is false, and vice versa. Both may be false.
- **Strong link** A = B: at least one must be true. If A is false, B is true, and vice versa. In ordinary conjugate pairs, exactly one is true, so the link is also weak.
- A strong link arises in a house with exactly two possible positions for an unplaced digit, or in a bivalue cell between its two candidates.
- Weak links arise between candidates of the same digit in peer cells, or two distinct digits of one cell.

Here '=' is a link notation, not numeric equality.

**Example A.** 7 occurs in row 2 only at c1,c9. r2c1(7) = r2c9(7). Each negation forces the other endpoint.

**Example B.** r2c1 and r5c1 both contain 7, but column 1 also has other possible 7s. Their link is weak, not strong.

**Example C.** r4c5 {3,8}. Its digit propositions 3 and 8 are both strongly and weakly linked. If it is {3,5,8}, 3 and 8 are still weakly linked but are not strongly linked.

### 8.2 Turbot Fish (four-node X-chain)

Despite its name, a Turbot Fish is most naturally understood as two strong links separated by a weak link, all on the same digit:

```text
A = B - C = D
```

If A is false, B true ⇒ C false ⇒ D true. Hence A or D must be true. A target that sees both A and D cannot contain that digit.

**Example A — row and column links.** See the Two-String Kite below.

**Example B — different digit/geometry.** Digit 6:
- row 3 only r3c1(A), r3c4(B);
- column 5 only r1c5(C), r7c5(D);
- B,C see each other through B2. A and D are endpoints.
- T=r7c1 sees both → remove 6.

**Counterexample:** B and C both simply contain d, but don't see each other. Then they may both be true; the inference fails.

### 8.3 Skyscraper

A Turbot Fish with two parallel conjugate pairs where one candidate from each pair aligns on a perpendicular line.

**Example A — row-based, digit 7.**

```text
       c2         c5 c6
r2      B----------A
        |
        |
r6      C------------D

B and C are in c2.
```

Only r2c2(B),r2c5(A) can be 7 in r2, and only r6c2(C),r6c6(D) in r6. Since B,C share column 2, they can't both contain 7. At least one roof A,D is 7.

- T1 = r1c6 sees A through B2 and D through c6. Remove 7.
- T2 = r5c5 sees A through c5 and D through B5. Remove 7.
- r1c5 sees A but not D, so cannot be eliminated on this evidence.

**Example B — column-based.** Transpose the structure:
- c2 only r2c2(B),r5c2(A);
- c6 only r2c6(C),r6c6(D);
- shared row 2 links B,C.
- T = r6c1 sees roof r5c2 via B4 and r6c6 via row 6. Remove 7.

**Edge case:** if both roof candidates share the same perpendicular line, the two pairs form an X-Wing. If there are extra candidates in a source row, its strong link is invalid.

### 8.4 Two-String Kite

A Turbot Fish with one row conjugate pair and one column conjugate pair, linked through a box.

**Example A — digit 4.**
- Row 2 has only r2c7(A) and r2c2(B).
- Column 3 has only r3c3(C) and r7c3(D).
- B and C share B1.
- T = r7c7 sees A in column 7 and D in row 7.

```text
   B1                      A
r2  . B . | . . . | A . .
r3  . . C | . . . | . . .
       |
r7  . . D | . . . | T . .
```

At least one outer endpoint is 4. Remove 4 from T.

**Example B — transpose and relabel.** Digit 9; column 2 only r7c2(A),r2c2(B); row 3 only r3c3(C),r3c7(D); B,C share B1. Target r7c7 sees both endpoints. Remove 9.

**Non-example:** changing C to r4c3 makes B and C non-peers, so the box link is absent.

### 8.5 Empty Rectangle (grouped strong link)

Inside a box, all possible positions for one digit lie along one row and one column crossing at a corner (usually the crossing itself is not a candidate). That creates two mutually exclusive groups when the corner is absent. A conjugate pair outside the box can connect one arm to an elimination.

**Example A — digit 5.** In B1, 5 occurs only at:

```text
       c1 c2 c3
r1      .  H  H
r2      V  .  .
r3      V  .  .
```

H = {r1c2,r1c3}; V = {r2c1,r3c1}. Column 6 contains 5 only at U=r1c6 and W=r6c6. Target T=r6c1.

Proof by contradiction:
1. Suppose T=5. It removes 5 from both V positions.
2. B1 requires one 5, so one H position is true.
3. That removes 5 from U through row 1.
4. Column 6 then forces W=5.
5. W and T share row 6, contradiction. Remove 5 from T.

**Example B — transposed ER.** In B1, 6 occurs only at r2c1,r3c1 and r1c2,r1c3. Row 6 has only r6c1 and r6c6 as 6 candidates. T=r1c6. Assuming T=6 removes both row-1 arm candidates, forces a column-1 arm, excludes r6c1, forces r6c6, contradicts T through column 6.

**Example C — minimal two-candidate box.** If H and V each have just one candidate, the grouped relation is an ordinary box conjugate pair; use the same proof.

**Edge cases:**
- An extra candidate outside the two arms invalidates the grouped strong link.
- The corner may sometimes be handled by including it in an appropriate group, but the two-group exactly-one model above requires disjoint groups and the necessary conflict/coverage checks. Do not ignore a candidate at the crossing.
- The external pair must truly be conjugate. A third candidate in its house breaks the proof.

---

## 9. Wings

Wings are short patterns that force at least one occurrence of an elimination digit in a small set of possible cells.

### 9.1 XY-Wing (also called Y-Wing)

Three **bivalue** cells:
- Pivot P = {X,Y}
- Wing A = {X,Z}, seeing P
- Wing B = {Y,Z}, seeing P

If P=X, A=Z; if P=Y, B=Z. One or both wings must take Z. Remove Z from any outside cell seeing both wings. It does not need to see the pivot.

**Example A — row/column arrangement.**

```text
P = r2c2 {1,2}      A = r2c6 {1,3}
B = r5c2 {2,3}      T = r5c6 {3,8}

P ---------- A
|            |
B ---------- T
```

If P=1, A=3. If P=2, B=3. T sees A through column 6 and B through row 5. Thus T → {8}.

**Example B — box/row arrangement.**
- P=r2c2 {4,7}; A=r3c3 {4,9} (same box as P);
- B=r2c8 {7,9} (same row as P);
- T=r3c8 {2,9} sees both wings → {2}.

**Example C — wings can see each other.** P=r1c1 {1,2}, A=r1c2 {1,3}, B=r2c1 {2,3}, all in B1. Their candidate union is {1,2,3}: this is also a naked triple in B1. Remove 3 from r2c2, and the naked triple allows more eliminations.

**Non-examples:**
- Pivot {1,2,4}: P=4 need not force either wing to 3.
- Wing A {1,3,8}: if P=1, A could be 8 rather than 3.
- T sees only one wing: not enough.
- The wing cells contain unrelated common digits but one does not see P: the necessary exclusion is absent.

### 9.2 XYZ-Wing

Pivot P={X,Y,Z}, wing A={X,Z}, wing B={Y,Z}. Each wing must see P.

If P=X then A=Z; P=Y then B=Z; P=Z itself is the required occurrence. Remove Z only from targets that see **all three** cells.

**Example A.**
- P=r2c2 {1,2,3}
- A=r2c3 {1,3}
- B=r5c2 {2,3}
- T=r1c2 {3,8}

T sees P and B through column 2, A through B1. Remove 3. T=r5c3 would see A (column 3) and B (row 5), but not P, so cannot be eliminated.

**Example B — transpose.**
- P=r2c2 {4,6,9}
- A=r3c2 {4,9}
- B=r2c5 {6,9}
- T=r2c1 {7,9}
T sees all three, so becomes {7}.

**Edge case:** if all three share a house, the XYZ-Wing can just be a naked triple; remove all reserved digits where appropriate.

### 9.3 W-Wing

Two identical bivalue cells {X,Y}, often non-peers. Find a conjugate pair for X whose opposite endpoints are seen by the two bivalue cells respectively. At least one endpoint of the conjugate pair is X, so at least one bivalue cell must be Y.

**Example A.**

```text
A = r2c2 {1,6}
B = r5c5 {1,6}
U = r2c8 (candidate 1)
V = r5c8 (candidate 1)
```

Column 8 has only U and V for digit 1. A sees U, B sees V. If U=1, A=6; if V=1, B=6. T=r2c5 {3,6} sees both A and B → {3}.

**Example B — strong link in a box.**
- A=r1c1 {2,8}; B=r5c5 {2,8}
- U=r1c4 and V=r2c5 are the only 2 positions in B2.
- A sees U via row 1, B sees V via column 5.
- T=r5c1 sees A and B. Remove 8.

**Non-example:** U,V merely see one another but the house has a third 1 candidate. Both could be false; need a genuine strong link.

**Edge case:** if the two bivalue cells already see each other, they form a naked pair. A more direct elimination may suffice.

### 9.4 Longer wings and WXYZ-style deductions

The reliable generalization is not “find four cells with four digits and remove one digit” — if cells are in different houses, that alone is insufficient. Use the actual implication or counting proof.

A useful WXYZ-wing family can be described by a pivot P={W,X,Y,Z} and three wings containing {W,Z}, {X,Z}, {Y,Z} that each see P. If a target sees every possible Z source (P and all wings), Z is excluded. More general four-cell wings use restricted versus unrestricted digits, as in ALS reasoning.

**Example A — explicit four-way case analysis.** P=r2c2 {1,2,3,4}; A=r2c3 {1,4}, B=r5c2 {2,4}, C=r1c1 {3,4}. T=r1c2 sees all four cells. If P=1,2,3, the corresponding wing must be 4; if P=4 it supplies the 4 itself. Thus remove 4 from T.

**Example B — relabel and transpose.** P=r2c2 {2,5,7,9}; A=r3c2 {2,9}; B=r2c5 {5,9}; C=r1c1 {7,9}; T=r2c1 {4,9}. In every pivot case one of the four cells must be 9. Remove 9 from T.

**Edge case:** a target that misses any possible Z source is not proved false by this argument. Some of these configurations reduce to simpler subsets or smaller wings; the valid deduction matters more than the name.

---

## 10. Coloring

Coloring assigns alternating truth states to candidates. It is a visual way to exploit chains.

### 10.1 Simple Coloring: color trap

Choose one digit d. Connect conjugate pairs (exactly two possible positions in a house). Color endpoints of every connected link oppositely: e.g. red and blue. In a connected component, either every red candidate is true and every blue false, or vice versa.

If an uncolored candidate sees at least one red and one blue in the **same component**, it is false.

**Example A.** Digit 5; conjugate links A=r2c2 — B=r2c5 — C=r6c5 — D=r6c3. The first is a row-2 link, second column-5, third row-6. Colors: A red, B blue, C red, D blue. T=r1c3 sees A through B1 and D through column 3. Remove 5.

**Example B — transpose.** Candidate 8; conjugate chain r2c2(red), r5c2(blue), r5c6(red), r3c6(blue). T=r3c1 sees red r2c2 through B1 and blue r3c6 through row 3; eliminate 8.

**Non-example:** T sees a red in one independent component and a blue in another. Colors are relative within components, so they could both be false.

### 10.2 Simple Coloring: color wrap

If two same-color candidates in the same component see each other, that color cannot be true.

**Example A.** Digit 7: A=r1c1 and B=r1c3 are conjugate in row 1; B and C=r3c3 are conjugate in column 3. Color A,C red, B blue. A and C share B1, so red true would duplicate 7 in the box. Red is false; B=7.

**Example B — transpose.** Digit 2: A=r1c1 and B=r3c1 conjugate in c1; B and C=r3c3 conjugate in r3. A,C red and see each other in B1; therefore B=2.

**Contradiction warning:** if the conjugate graph contains an odd cycle, or both colors are independently impossible, the stated candidate state is inconsistent (or a link was misidentified).

### 10.3 Multiple color components

Use independent Boolean pairs (R+/R−, B+/B−). A weak link between one color of each pair rules out their simultaneous truth.

**Example A — inter-component trap.**
- A = r2c7 (R+), B = r2c2 (R−) form a row conjugate pair for 4.
- C = r3c3 (B+), D = r7c3 (B−) form a column conjugate pair.
- B sees C, so R− and B+ cannot both be true. At least one of R+ and B− is true.
- T=r7c7 sees A,D; eliminate 4.

This is the kite proof expressed in coloring form.

**Example B — one color conflicts with both colors of another pair.** For a digit, suppose red+ has members A and C, and another component has opposite members U(blue+) and V(blue−). If A sees U and C sees V, then red+ must be false: whichever blue color is true conflicts with red+. For a concrete local visibility example, A=r1c1, C=r5c5, U=r1c8, V=r5c8. Specify A,C same-color by an independently verified conjugate chain; U,V conjugate in column 8. Eliminate every red+ candidate and place every red− candidate.

**False positives:** colors are not globally true/false merely because they have the same appearance. A cross-component weak link must be established before drawing any relation.

---

## 11. Chains, loops and forcing logic

### 11.1 Remote pairs

A chain of peer-connected cells all containing exactly the same two candidates {X,Y}. Every adjacent pair takes opposite values. If an even number of cells forms the chain, the endpoints must take opposite values.

**Example A.**
- A=r1c1, B=r1c4, C=r5c4, D=r5c7, each {2,9}.
- A sees B; B sees C; C sees D.
- If A=2, B=9,C=2,D=9. If A=9, the reverse.
- T=r1c7 {2,4,9} sees both A and D, so T=4.

**Example B — longer chain.** A=r1c1, B=r1c4, C=r4c4, D=r4c7, E=r8c7, F=r8c9; all {3,6}. Consecutive cells see each other. In either alternating assignment, A,F differ. T=r8c1 sees both endpoints, so remove both 3 and 6.

**Counterexample:** A—B—C has three cells, thus A,C take the *same* digit. A target that sees A,C cannot be assumed to exclude both values. Another chain might resolve them, but parity alone does not.

### 11.2 X-Chain (single digit)

An alternating sequence of strong and weak links all on one digit. When it starts and ends with strong links, the endpoints cannot both be false.

**Example A — three links.** Turbot Fish: A=B-C=D. If A is false, D is true; remove d from common peers of A and D.

**Example B — five links.** Digit 6:
- A=r1c1, B=r1c4, C=r3c5, D=r6c5, E=r6c7, F=r9c7.
- Strong: A=B in row 1; C=D in column 5; E=F in column 7. These are exhaustive candidate pairs in their houses.
- Weak: B-C (B2), D-E (row 6).
- Therefore A=B-C=D-E=F. T=r9c1 sees A,F. Remove 6.

**Edge case:** an X-Chain may pass through boxes and is not required to look like a polygon. If one strong link is really just weak, endpoint inference fails. A target must see both endpoints, not merely two arbitrary nodes.

### 11.3 XY-Chain

A chain of bivalue cells. Successive cells see one another and share a connecting digit; the chain uses an internal strong link in each bivalue cell.

**Example A — XY-Wing as the shortest familiar XY-Chain.**

```text
A {1,3} -- P {1,2} -- B {2,3}
(3=1) - (1=2) - (2=3)
```

If A is not 3, it is 1, forcing P=2, which forces B=3. Any common peer of A and B loses 3.

**Example B — four cells, more digits.**

```text
A = r1c1 {5,2}
B = r1c4 {2,8}
C = r5c4 {8,9}
D = r5c7 {9,5}
T = r1c7 {3,5}
```

Start A≠5 ⇒ A=2 ⇒ B≠2 ⇒ B=8 ⇒ C≠8 ⇒ C=9 ⇒ D≠9 ⇒ D=5. Thus at least one endpoint contains 5, so T becomes 3.

**Example C — longer chain.** A=r2c1 {7,1}, B=r2c4 {1,3}, C=r5c4 {3,6}, D=r5c8 {6,2}, E=r8c8 {2,7}. Exactly the same alternating proof forces endpoint 7 in A or E. T=r8c1 loses 7.

**Non-example:** changing C in example B to {8,9,4} breaks the forced C=9 implication, unless an independently established strong inference takes its place.

### 11.4 Alternating Inference Chain (AIC)

This generalizes X-Chains and XY-Chains. Nodes are candidate propositions (or valid grouped propositions). Alternate strong and weak links. A chain opening and closing with strong links proves that at least one endpoint is true.

**Type 1: same-digit endpoints.** Any candidate of that digit seeing both endpoint cells is false.

Example A — XY-Chain from §11.3:

```text
(5=2)A - (2=8)B - (8=9)C - (9=5)D
```

Target r1c7 sees both 5 endpoints. Eliminate 5.

Example B — mixed house/cell links, digit 3 endpoints:
- A=r1c1 {3,5}, U=r1c4(5), W=r6c4(5), B=r6c7 {5,3}.
- Column 4 has exactly U,W for 5.
- A(3) = A(5) - U(5) = W(5) - B(5) = B(3).
- T=r1c7 sees the two 3 endpoints. Remove 3.

**Type 2: different-digit endpoints.** The conclusion still holds: one of X,Y is true. Any candidate incompatible with both endpoints is false. In a common type-2 arrangement, the endpoint cells are peers.

Example C — productive different-digit AIC:
- A=r2c2 {1,2,8}; U=r6c2(1); column 2 contains 1 only at A,U.
- V=r6c5 {1,4}; W=r2c5 {4,2}.
- A(1) = U(1) - V(1) = V(4) - W(4) = W(2).
- A and W share row 2. A(2) conflicts with A(1) inside A and with W(2) through row 2. Remove 2 from A.
- If W also contained 1 its candidate set would no longer support the given bivalue link. The proof does not require both cross-eliminations to exist.

Example D — a second different-digit chain:
- A=r3c3 {5,6,9}; U=r3c7(5); row 3 contains 5 only at A,U.
- V=r8c7 {5,2}; W=r8c3 {2,6}.
- A(5) = U(5) - V(5) = V(2) - W(2) = W(6).
- A and W see each other in column 3. Remove 6 from A because it conflicts with both endpoint propositions.

**Non-example:** different-digit endpoints in non-peer cells may yield no simple candidate elimination at all. The conclusion that at least one endpoint is true remains valid; a target must genuinely conflict with both.

The transferable principle is **common conflict of two endpoint propositions**, not a memorized shape.

### 11.5 Grouped links and grouped AICs

A node can represent a group proposition: “digit d occupies at least one cell in group G.” It is false only if every member is false.

**Example A — group strong link.** In B1, digit 5 occurs only at {r1c2,r1c3} or {r2c1,r3c1}. Call these H and V. Since B1 needs a 5, H=false implies V=true. This is the Empty Rectangle from §8.5.

**Example B — group weak link.** G={r2c1,r2c3} for digit 8 and A=r2c8(8). Every member of G sees A through row 2. A true implies G false, and G true implies A false.

**Example C — invalid group link.** Same G, A=r6c1(8). A sees r2c1 but not r2c3, so G true need not make A false. You cannot draw a weak link from A to the whole G.

Use the same endpoint logic as ordinary AIC once the grouped links have been proved.

### 11.6 Continuous and discontinuous loops

A closed alternating inference chain can establish additional deductions across its links.

**Continuous loop:** every node has one incident strong and one incident weak link. Each weak link on the loop effectively becomes strong as well: both of its endpoints cannot be false, since following the rest of the loop gives a contradiction. Any candidate incompatible with both ends of a now-exhaustive link can be eliminated.

**Example A — abstract loop.**

```text
A = B - C = D - A
```

If B and C both false, A and D must both be true, violating D-A. So B or C is true. A target conflicting with both B,C is false. The same proof applies to D-A.

**Example B — X-Wing as a loop.** For digit 5, A=r2c2, B=r2c7, C=r6c7, D=r6c2. The two rows are conjugate pairs and the column links are weak. Any other 5 candidate in c2 or c7 conflicts with both ends of one effective strong link.

**Discontinuous loop — two weak links meet at a candidate.** An assumption that the candidate is true propagates around the path and proves itself false.

**Example C.** T-A=B-C=D-T. If T true, A false, B true, C false, D true, T false. Eliminate T. This is the same proof as a common-peer elimination from A=B-C=D.

**Discontinuous loop — two strong links meet at a candidate.** Its falsity forces a contradiction, so it must be true.

**Example D.** T=A-B=T: if T is false, both A and B are true, contradicting their weak link. Hence T is true. Color wrap is a concrete instance with T=r1c3(7), A=r1c1(7), B=r3c3(7) from §10.2.

**Warning:** chain length, link parity, and whether a link really supports the assumed implication all matter. You cannot infer that an arbitrary closed shape is a valid loop.

### 11.7 Forcing chains and forcing nets

A **forcing chain** starts from a hypothetical candidate status and derives implications until a contradiction or useful consequence. A **forcing net** uses branching dependencies rather than one simple linear chain.

**Example A — contradiction.** A=r1c1 {2,7}; B=r1c4 {2,5}; C=r4c4 {5,8}; D=r4c1 {8,2}. Assume A=2. Then B=5, C=8, D=2, which conflicts with A in column 1. Therefore A≠2, so A=7.

**Example B — verity (same consequence in every branch).** P=r2c2 {1,2}; A=r2c6 {1,3}; B=r5c2 {2,3}; T=r5c6 {3,8}. Branch P=1 → A=3 → T≠3. Branch P=2 → B=3 → T≠3. Both exhaustive branches agree. (This is the XY-Wing expressed as a forcing argument.)

**Example C — forcing from a house.** Suppose a digit d can be placed at exactly three positions A,B,C. If A true implies P false, B true implies P false, and C true independently implies P false, then P is false. If you have only proved two cases, you are not done.

**Example D — branching net.** Assume T=true. This forces X=true and Y=true. From X, candidate A is false; from Y, B is false. A and B are the only places for a missing digit in a house. Contradiction. The proof depends on two branches jointly exhausting the house, not a single path.

**Example E — affirmative contradiction.** Assume candidate P false. If that eliminates all placements of a digit in a house (possibly through additional deductions), P must be true.

**Important distinction:** hypothetical assumptions used in a proof do not amount to committing guesses to the puzzle. A forcing proof closes every relevant case. Blindly following one branch that doesn't immediately contradict anything is not a deduction.

---

## 12. Uniqueness techniques

> Use these only if the puzzle is guaranteed to have exactly one solution, or if you consciously accept that extra premise. Standard row/column/box constraints alone do not guarantee uniqueness. For a strict solver, keep uniqueness methods optional.

### 12.1 Deadly rectangle: the reason

Consider r2c2, r2c3, r5c2, r5c3: two rows, two columns, **exactly two boxes** (B1 and B4).

```text
           c2 c3                 c2 c3
r2          1  7          r2      7  1
r5          7  1          r5      1  7
```

Both assignments give each affected row, column and box the same pair of digits. If none of these cells is a given clue and a solution contains either arrangement, swapping yields another valid solution. A uniquely solvable puzzle cannot allow a final assignment of this deadly form.

The **Unique Rectangle (UR)** family forces at least one of its four cells to contain a digit outside the base pair.

### 12.2 Unique Rectangle Type 1

Three corners have exactly {X,Y}; the fourth has {X,Y} plus extras. The fourth must use an extra.

**Example A — one extra.**

```text
       c2      c3
r2     {1,7}   {1,7}
r5     {1,7}   {1,7,9}
```

Therefore r5c3=9.

**Example B — multiple extras.** With base pair {2,8}, three corners are {2,8} and the fourth is {2,3,6,8}. Remove 2 and 8; it becomes {3,6}, not necessarily a single.

**Non-example:** if corners r2c2,r2c5,r5c2,r5c5 span four boxes, exchanging the pair may change box contents. This rectangle alone does not establish a deadly pattern.

### 12.3 Unique Rectangle Type 2

Two corners (typically adjacent) contain exactly the base pair and two additional corners have the same single extra digit Z. One of the latter must be Z. Any outside cell seeing both loses Z.

**Example A.**

```text
       c2       c3
r2     {1,7}    {1,7}
r5     {1,7,9}  {1,7,9}
```

Remove 9 from r5c6 (row 5) and r4c1 (B4), if candidates.

**Example B — columns instead.** Transpose: r2c2,r3c2 = {2,8}; r2c5,r3c5 = {2,6,8}. Remove 6 from r6c5 (column) and r1c4 (box).

**False positive:** extras {9} and {6} are not the same extra. At least one extra must occur, but not specifically 9 or 6. Type 3 or a chain may be useful.

### 12.4 Unique Rectangle Type 3

Two adjacent roof cells must collectively use at least one extra candidate. Treat that requirement as a virtual cell containing their union of extras. If it forms a naked subset with ordinary cells of a shared house, eliminate the reserved digits elsewhere in that house.

**Example A — virtual pair.**

```text
       c2       c3
r2     {1,7}    {1,7}
r5     {1,3,7}  {1,4,7}

r5c6 {3,4}
r5c8 {2,3,4,9} (target)
```

At least one roof is 3 or 4. The auxiliary cell r5c6 also requires one of 3,4. These two different placements exhaust {3,4} in the row, so r5c8 → {2,9}.

**Example B — virtual triple.** Base pair {2,8}; roofs r5c2 {2,3,4,8}, r5c3 {2,5,8}; auxiliary r5c6 {3,5}, r5c7 {4,5}. One roof needs a digit from {3,4,5}; two ordinary cells need distinct members of the same set. All three are reserved. Remove 3,4,5 from r5c9 {1,3,5,7} → {1,7}.

**Edge case:** every auxiliary cell must belong to a house shared by both roofs. Seeing just one roof does not justify the virtual subset. Do not remove extras from the roof cells themselves by this rule.

### 12.5 Unique Rectangle Type 4

Two adjacent extra-bearing corners share a house. If a digit of the base pair has exactly those two possible positions in that house, the other base digit must be eliminated from both roofs: otherwise they take the base pair and force the deadly rectangle.

**Example A.** Same rectangle as §12.4 example A. Suppose row 5 has candidate 1 only at r5c2,r5c3. One roof is 1. Neither can be 7, because then both roofs would contain {1,7}. Reduce to {1,3} and {1,4}.

**Example B — box strong link.** With base pair {2,8}, roofs both in B4 have sets {2,5,8}, {2,6,8}. If B4 has digit 8 only at the two roof cells, remove 2 from both.

**Non-example:** an extra third possibility for the conjugate digit in the selected shared house invalidates the argument.

### 12.6 Unique Rectangle Type 5

The same extra digit Z appears in two diagonal corners (or three corners), while the other corners contain exactly the base pair. At least one of those extra-bearing cells must take Z. A target must see every extra-bearing corner.

**Example A — diagonal roofs.** Use rows 2,5 and columns 2,3:
- r2c2 and r5c3 are {1,7,9};
- r2c3 and r5c2 are {1,7};
- T=r1c3 sees r2c2 through B1 and r5c3 via column 3. Remove 9.

**Example B — three extra-bearing corners.** r2c2, r2c3, r5c2 are {2,8,6}; r5c3 is {2,8}. T=r1c2 sees all three (first two in B1, third through c2), so remove 6.

**False positive:** T sees only two of the three extra-bearing cells. The third might take the extra; no elimination from T.

### 12.7 Unique Rectangle Type 6

Two diagonally opposite corners have extras. One base digit appears in each of the two relevant rows and columns only at the rectangle's corners. It must not be in the two extra-bearing corners: putting it there forces the base digits into all four cells.

**Example A.**

```text
       c2       c3
r2     {1,7,9}  {1,7}
r5     {1,7}    {1,7,6}
```

Suppose 1 is confined to these corners in both rows and both columns. If r2c2=1, then r5c3=1 and the other corners both become 7: deadly. The same argument applies to r5c3=1. Remove 1 from those two corners; the two pure corners become 1.

**Example B.** Put base-pair candidate 8 instead of 1 in the exclusive position lists and base pair {2,8}, with extras 5 and 6 on diagonally opposite corners. Remove 8 from those corners and place 8 in the complementary diagonal.

**Edge case:** a simple row-only X-Wing is insufficient if an additional position in a relevant column breaks the full strong-link premise used here.

### 12.8 Hidden Rectangle

Keep the same two-box rectangle. One corner A has exactly {X,Y}; its opposite D may have extra digits, as can the other corners. If X has only the two rectangle positions in row(D) and column(D), remove Y from D.

**Example A.**

```text
       c2       c3
r2 A   {1,7}    {1,7,8} B
r5 C   {1,7,6}  {1,7,9} D
```

Digit 1 is restricted to C,D in row 5 and B,D in column 3. If D were 7, B and C would both be forced 1, and A would become 7. Deadly pattern. Thus D≠7.

**Example B.** Same structure with base pair {3,8}. D has {2,3,5,8} and the two relevant strong links are on 8. Remove 3 from D.

### 12.9 Avoidable Rectangle

Already solved cells can form part of a potential deadly rectangle provided those placements were deductions, not original givens.

**Example A.**
- r2c2=1, r2c3=7, r5c2=7 were solved, not given.
- r5c3 {1,9}.
- Setting r5c3=1 would produce the interchangeable rectangle. Therefore place 9.

**Example B.** Solved (non-given) r2c2=4, r5c2=8; r2c3 {8,6}, r5c3 {4,6}. If neither unsolved cell is 6, deadly rectangle. So at least one is 6. A target r4c3 seeing both loses 6.

**Critical exception:** if any relevant already placed rectangle corner is an original given, swapping it is not legal; do not use this proof.

### 12.10 Binary Universal Grave (BUG) and BUG+1

A full BUG state is a nonempty grid remainder where every unsolved cell is bivalue and every still-needed digit in each house has exactly two candidate positions. A valid solution could be complemented by switching every unsolved cell to its other candidate; these exact-two counts preserve all houses. Hence a complete BUG is incompatible with guaranteed uniqueness.

BUG+1: all unresolved cells except one are bivalue; the exception has three candidates. Find the extra digit whose elimination would produce a full BUG. Because uniqueness rules out that state, that extra digit must be true.

**Example A — verified count premise.**
- P=r4c5 {2,5,9}; every other unsolved cell is bivalue.
- In P's row, column and box: the candidate counts for 2,5 are 2, and for 9 are 3.
- Everywhere else, every still-needed digit has exactly two positions.
- If P≠9, removing 9 from P creates a complete BUG. Therefore P=9.

**Example B — another triplet.** P=r8c2 {1,4,6}; the excess count of 4 is three in all three houses containing P; no other affected digit/house count deviates from the exact-two condition. P=4.

**Counterexample A:** one trivalent cell, but 6 appears three times in a row that does not contain it. Removing any one candidate from P does not repair that count. This is not a verified BUG+1.

**Counterexample B:** two trivalent cells. The simple BUG+1 argument does not apply; a more general BUG+n proof must establish what assignments would create a BUG.

**Counterexample C:** some still-needed digits have one position. Solve those hidden singles before testing BUG.

### 12.11 Uniqueness checklist

- Exactly two boxes for the ordinary rectangle.
- Distinct rectangle corners in two rows and two columns.
- No original clue in a rectangle corner being swapped.
- Verify every strong-link and extra-digit restriction for a subtype.
- Purposely omitted pencil marks can hide a rectangle variant: advanced solvers may allow missing base candidates when no clue blocks the swap. If in doubt, use the safer visible-candidate version.
- Never confuse a uniqueness hypothesis with a fact derived from local rules.

---

## 13. Almost locked sets

### 13.1 What is an ALS?

An **Almost Locked Set (ALS)** is N unsolved cells in one house whose complete candidate union contains N+1 distinct digits. If any one of those digits is removed from all cells of the ALS, the remaining N digits become a locked set (or an inconsistency if additional restrictions make filling it impossible).

Examples:

| Cells | Candidate sets | Union | ALS? |
|---|---|---|---|
| 1 | {2,7} | {2,7} | Yes, bivalue cell |
| 2 | {1,2}, {2,3} | {1,2,3} | Yes |
| 3 | {1,2}, {2,3}, {3,4} | {1,2,3,4} | Yes |
| 3 | {1,2,3}, {1,3}, {2,3} | {1,2,3} | No, locked triple |
| 2 | {1,2}, {3,4} | {1,2,3,4} | No, too many digits |

**Example A:** two cells {1,2},{2,3}. If 1 is excluded from the group, the two remaining digits 2 and 3 must occupy the cells.

**Example B:** three cells {1,2},{2,3},{3,4}; if 3 is excluded from the group, digits 1,2,4 are locked in the three cells. The middle becomes 2; then the first becomes 1, the last 4.

An ALS on its own does *not* let you eliminate all its candidates elsewhere. It is an incomplete subset.

### 13.2 Restricted Common Candidate (RCC)

Two disjoint ALSes A,B have a **restricted common candidate X** if they both contain X and every X occurrence in A sees every X occurrence in B. They cannot both use X.

**Example A — valid RCC.** A={r2c1{1,2}, r2c2{2,3}}; B={r5c1{1,3}}. Common 1 occurs only at r2c1 and r5c1, sharing column 1. Thus 1 is restricted.

**Example B — multiple occurrences.** A consists of r2c1 {1,2}, r2c2 {1,3}; B consists of r3c3 {1,4}. All A's 1 positions see B's 1 through B1. Digit 1 is restricted.

**Non-example:** move B to r5c1. It would see r2c1 but not r2c2; A could use 1 at r2c2 while B uses 1 at r5c1. The digit isn't an RCC on that evidence.

### 13.3 ALS-XZ

Two disjoint ALSes A,B have restricted common digit X and another common digit Z, distinct from X. Since X cannot appear in both, at least one ALS excludes X and becomes a locked set containing Z. Thus at least one Z occurrence in A∪B must be true. Any external Z candidate seeing every Z occurrence in both sets can be eliminated.

**Example A.**
- A: r2c1 {1,2}, r2c2 {2,3}, union {1,2,3}.
- B: r5c1 {1,3}, union {1,3}.
- X=1: all occurrences of 1 in A and B are in column 1.
- Z=3: at r2c2 and r5c1.
- T=r5c2 {3,8} sees both Z occurrences. Remove 3.

Cases:
- If A does not place 1, A must place 2 and 3.
- If A does place 1, B cannot place 1, therefore B places 3.
- Either way T≠3.

**Example B — two multicell ALSes.**
- A: r2c1 {1,2}, r2c2 {2,3}.
- B: r5c1 {1,4}, r5c3 {3,4}.
- Restricted X=1 (column 1), common Z=3 at r2c2,r5c3.
- T=r5c2 sees both, so loses 3.

**Edge case:** if Z occurs in multiple cells of one ALS, a target must see every such occurrence, not merely one representative.

**Non-example:** only one digit is common between A,B and it is X. The usual singly-linked ALS-XZ has no second digit Z to eliminate.

### 13.4 Doubly linked ALS-XZ

Suppose disjoint ALSes have two distinct RCCs X and Y. Both restricted digits must occur exactly once across the union: there are N+M cells and, in the per-set counts, just enough capacity for N+M placements after excluding duplicated uses of X,Y. Each ALS misses exactly one of its N+1 digits, and the total two missing memberships must be one X and one Y. Every other digit in each ALS must occur within that ALS.

This gives additional eliminations:
- A target seeing every X (or Y) occurrence in both ALSes cannot contain that digit.
- A target seeing every occurrence of another digit within an individual ALS cannot contain that digit.

**Example A.**
- A: r2c1 {1,2}, r2c2 {2,3}; union {1,2,3}.
- B: r5c1 {1,4}, r5c2 {3,4}; union {1,3,4}.
- RCCs 1 (column 1) and 3 (column 2).
- 1 and 3 are each guaranteed somewhere in A∪B. Remove candidate 1 at r8c1 or 3 at r8c2 if present.
- A must use 2, so any cell seeing both A's 2 positions (e.g. r2c6) loses 2.
- B must use 4, so a cell seeing both B's 4 positions (e.g. r5c6) loses 4.

**Example B — single-cell sets.** A=r2c1 {5,8}, B=r2c3 {5,8}. Both shared digits are RCCs. This is simply a naked pair. Remove 5 and 8 from other cells in row 2 and B1.

**Edge case:** A,B can have other common digits. Only the two proven RCCs get the restricted-use argument; handle other digits within their guaranteed source set. Overlapping ALSes need additional rules because counting memberships may double-count cells. The disjoint forms here avoid that hazard.

### 13.5 ALS-XY-Wing and ALS chains

An ALS-XY-Wing uses three ALSes A,B,C. A/B share RCC X, B/C share RCC Y with X≠Y, and A/C share a third digit Z. In the disjoint case with different connection RCCs, one endpoint ALS must place Z. Eliminate Z at cells seeing every Z occurrence in the endpoints.

**Example A — ordinary XY-Wing as ALS chain.**
- A=r2c2 {1,3}
- B=r2c5 {1,4}
- C=r5c5 {4,3}
- RCCs 1 and 4, endpoint Z=3.
- T=r5c2 sees A,C. Remove 3.

**Example B — multicell middle ALS.**
- A=r2c2 {1,3}
- B={r2c5 {1,5},r2c6 {4,5}}, union {1,4,5}
- C=r5c6 {4,3}
- A/B share restricted 1 (row 2), B/C restricted 4 (column 6).
- If A does not contain 3, it must contain 1; B then cannot use 1, so it must use 4 and 5; C cannot use 4 and must be 3.
- T=r5c2 sees all endpoint 3 candidates. Remove 3.

**Example C — longer chain.** The XY-Chain from §11.3 Example B is also an ALS chain made up of single-cell ALSes. Each successive RCC differs from the preceding one.

**Non-example:** adjacent connections using the same RCC can invalidate the reasoning. Excluding that digit in the middle ALS locks the *other* digits, not that same excluded digit. More complicated overlapping or doubly-linked ALS chains require explicit link admissibility checks.

### 13.6 Death Blossom

A stem cell has candidates X1,...,Xk. For each of those candidates, find a disjoint petal ALS that contains the stem digit as an RCC with the stem. All petals contain another common digit Z. Whatever value the stem takes, its corresponding petal cannot use that value; the petal then becomes a locked set containing Z. A target that sees all possible Z positions across all petals loses Z.

**Example A — three petals.**
- Stem r2c2 {1,2,3}
- Petal A=r2c3 {1,9}
- Petal B=r5c2 {2,9}
- Petal C=r1c1 {3,9}
- Z=9; each petal sees the stem at its restricted digit.
- T=r1c2 sees all three petals (two through B1, one through column 2). Remove 9.

**Example B — a multicell petal.**
- Stem r2c2 {1,2}
- Petal A={r2c5 {1,4},r2c6 {4,9}}, union {1,4,9}
- Petal B=r5c2 {2,9}
- Stem=1 locks A into {4,9}, so r2c6 is 9; stem=2 forces B=9.
- T=r5c6 sees both possible 9 source cells. Remove 9.

A two-candidate stem is often another form of ALS-XY-Wing. Larger blossoms use the same exhaustive branch proof.

**Edge cases:** missing a petal for even one available stem digit makes the basic argument incomplete. Seeing one Z occurrence per petal is not sufficient if a petal has more than one. Overlapping petals exist in advanced solvers; handle them only when each individual locking argument is verified.

---

## 14. Other advanced methods

### 14.1 Sue de Coq (two-sector disjoint subsets)

Combine cells in a row/box or column/box intersection with additional cells outside the intersection in each house. A simple common form uses two intersection cells with four total candidates, plus a row-only bivalue and a box-only bivalue with complementary disjoint digit pairs.

**Example A — two intersection cells.**

```text
Intersection of row 2 and B1:
r2c1 {1,3}, r2c2 {2,4}

Row-only auxiliary: r2c5 {1,2}
Box-only auxiliary: r3c3 {3,4}
```

The two intersection cells must take two distinct digits among {1,2,3,4}. They cannot both take {1,2} because the row-only auxiliary also needs one; similarly they cannot both take {3,4} because the box-only auxiliary needs one. Therefore the intersection uses one from each pair. With its auxiliary cell, each pair is reserved in its relevant house.

- Remove 1,2 from other cells of row 2 (except the intersection cells and row auxiliary).
- Remove 3,4 from other cells of B1 (except the intersection cells and box auxiliary).

For example r2c8 {1,2,7} → {7}; r1c3 {3,4,9} → {9}.

**Example B — three intersection cells.** r2c1 {1,3}, r2c2 {2,4}, r2c3 {3,5}. Auxiliaries r2c5 {1,2} and r3c1 {3,4}. The intersection union has five digits. At most one of each complementary pair can occupy the intersection, so one cell must use 5, and the other two must use one from each pair.
- Remove {1,2,5} from the rest of the row, except its auxiliary as appropriate.
- Remove {3,4,5} from the rest of the box, except its auxiliary as appropriate.
- In this specific configuration r2c3 must be 5.

**Non-example:** choosing overlapping auxiliary pairs {1,2} and {2,3} does not give the partition argument above. Other extended Sue de Coq variants exist, but require a new counting proof.

### 14.2 Pattern Overlay / digit templates

A digit template specifies the nine cells in which one particular digit appears: exactly one per row, column and box. For a standard 9 × 9 grid, before clues there are 46,656 possible templates for a digit. Filter them with all given, solved and legitimately eliminated positions.

- If no surviving template contains a cell, remove that digit from the cell.
- If all surviving templates contain a cell, place the digit there.
- If an unplaced digit has no viable template, the grid is inconsistent.

**Example A — intersection of two hypothetical surviving templates.** Suppose exhaustive template filtering for 5 gives two templates:
- T1 = {r1c1,r2c4,r3c7,r4c2,r5c5,r6c8,r7c3,r8c6,r9c9}.
- T2 = {r1c1,r2c4,r3c7,r4c2,r5c5,r6c8,r7c6,r8c9,r9c3}.
Both are valid row/column/box templates. The six common positions are forced. Any 5 candidate absent from both is false. Their remaining differing positions are not individually decided.

**Example B — single template.** If the only surviving template for 8 is T1 above (with 8 as its digit), every position in it can be placed. Merely finding one compatible template without exhausting others cannot justify this conclusion.

**Edge case:** single-digit templates do not automatically guarantee consistency between *different* digits. Two independently plausible templates may overlap, which is not allowed in a full grid. Template filtering can be extended to compare compatible templates across digits.

### 14.3 Trial and error, backtracking and constraint search

These are algorithmic solution methods, not usually considered human pencil-and-paper techniques.

- **Backtracking:** choose a cell, try one candidate, propagate constraints; undo the choice if it leads to a contradiction. Explore all relevant branches.
- **MRV (minimum remaining values):** prefer the unsolved cell with the fewest candidates.
- **LCV (least constraining value):** optionally order candidates by how little they constrain peers.
- **Exact cover / Algorithm X:** encode each possible assignment as a row satisfying four requirements: one value in its cell, one occurrence of the digit in its row, one in its column, one in its box. Find a set of assignments covering every requirement exactly once.
- **SAT:** represent each candidate assignment as a Boolean and encode exactly-one constraints.

**Example A — backtracking.** A has candidates {2,7}. Trying 2 causes some other cell to have no candidates; undo and try 7. If 2 has been rigorously refuted, 7 is a proved placement.

**Example B — multiple solutions.** Both branches lead to complete valid grids. The puzzle is not unique. Returning only the first found grid proves existence, not uniqueness.

**Example C — exact cover.** Assignment r2c3=7 covers cell(r2,c3), row-digit(r2,7), column-digit(c3,7), box-digit(B1,7). Any solution containing this assignment excludes all competing assignments covering one of these four constraints.

---

## 15. Solving workflow and practice

### 15.1 A practical scan order

| Priority | Technique | What to inspect |
|---:|---|---|
| 1 | Naked and hidden singles | Cells with low candidate counts; digit positions |
| 2 | Locked candidates | Box–line intersections |
| 3 | Naked/hidden pairs and triples | Repeated candidate sets / restricted positions |
| 4 | Quadruples | N cells/N values or vice versa |
| 5 | X-Wing, Swordfish, Jellyfish | One digit, candidate position grids |
| 6 | Skyscraper, Kite, ER | Conjugate links and box groups |
| 7 | XY-Wing, XYZ-Wing, W-Wing | Bivalue/trivalue cells; shared peers |
| 8 | Coloring and short X/XY-Chains | Conjugate graph, alternating links |
| 9 | Unique Rectangles, BUG+1 (optional) | Only if uniqueness is a premise |
| 10 | Finned fish, longer chains, ALS | Candidate links and group counts |
| 11 | Forcing nets, templates, search | Exhaustive logical cases or branching |

Restart from the simplest applicable rule after any new placement or elimination. This is important: an advanced elimination usually clears the way for multiple simple deductions.

### 15.2 Recognition exercises (answers below)

Each setup is local and uses the same notation as the examples. When the problem states "only," take that occurrence list as exhaustive.

1. In a house, A={2,5}, B={5,8}, C={2,8}, T={5,7,8}. What can you eliminate?
2. A={2,5}, B={5,8}, C={2,9}. Is this a naked triple?
3. A={1,3}, B={3,7}, C={7,9}, D={3,9}, T={1,2,3,7}. What follows?
4. Digits 4,9 in a house appear only at A={1,4,6,9}, B={4,5,9}. Reduce both.
5. The only possible 6s in B2 are r1c4,r1c6. Can r1c9 contain 6? What about r2c5?
6. Column 8 has possible 3s only at r4c8,r6c8. Can r5c7 contain 3?
7. For digit 4, row 1 positions {c2,c6} and row 8 positions {c2,c6}; target r4c6. Identify the fish.
8. For digit 9, rows 1,4,7 positions {c1,c5}, {c5,c8}, {c1,c8}. Remove 9 from r2c8?
9. For digit 5, r2 {c2,c4,c6}, r6 {c2,c6}. Can you eliminate r3c6? r8c6?
10. Pivot r2c2 {1,2}, wings r2c6 {1,8}, r5c2 {2,8}; target r5c6 {4,8}. Which wing?
11. Same as 10, but pivot {1,2,8}. Is r5c6 still necessarily not 8?
12. A={3,7}, B={3,7}, C={3,7} in one house. What is wrong?
13. UR in two boxes: three corners {4,6}; last {4,6,8,9}. With uniqueness, reduce the last.
14. Digit 2 has conjugate links A=B-C=D; T sees only A. Can you remove 2?
15. Two disjoint ALSes share X as an RCC and another digit Z. T sees every Z occurrence of A but only some of B. Can you remove Z on this basis?
16. Cell P contains {1,5,9}; an implication proof assuming each of P=1, P=5, P=9 independently forces Q≠7. What follows?
17. Two candidates of a color component have the same color and see each other. What follows?
18. In a sequence of four peer-connected identical bivalue cells, A and D are endpoints. T sees both endpoints. What follows?

### 15.3 Answers and reasoning

1. Naked triple, union {2,5,8}. T becomes {7}.
2. No; four distinct digits {2,5,8,9}, not three.
3. Naked quadruple {1,3,7,9}. T becomes {2}. A must be 1 because only A can place 1 within the tuple.
4. Hidden pair: both become {4,9}; their other candidates are removed.
5. Pointing pair. r1c9 cannot contain 6 (same row, outside B2). r2c5 is already not a 6 candidate because the two supplied positions exhaust B2.
6. Claiming column into B6. r5c7 loses 3.
7. Row-based X-Wing, remove 4 from r4c6.
8. Yes, Swordfish: three rows cover exactly three columns and target is outside the base rows.
9. Finned X-Wing; r3c6 sees the fin and is a cover candidate, so remove 5 there. r8c6 does not see the fin, so not via this rule.
10. XY-Wing. One of the wings must contain 8; target sees both, so becomes 4.
11. No: XYZ-Wing requires that the target also see P, and r5c6 does not see r2c2.
12. Three cells have only two available digits; contradiction, not a triple.
13. UR Type 1; last becomes {8,9}. Without uniqueness, not justified.
14. No, the true endpoint might be D and T doesn't see it.
15. No, the guaranteed Z may occupy the unseen position. Additional evidence is required.
16. Q≠7 (forcing verity), because all possibilities for P were covered.
17. That color is false, the other color in the same component is true.
18. Remote pairs: A,D must take opposite values. Remove both of their digits from T.


### 15.4 A full, original, verified practice puzzle

This 29-clue grid was generated for this handbook. A backtracking solver verified exactly one completion. Begin with singles; the worked checkpoint shows a real eliminatory naked pair in the resulting candidate state. Periods are blanks.

```text
3.....6..
.295..7..
...92..4.
87..69.3.
..1..8.6.
......8.2
..6.9..5.
.9...12.6
..7.8.4..
```

**Worked checkpoint:** one valid sequence of singles (other orders may also work):

1. r1c8 = 2 — hidden single in row 1.
2. r1c9 = 9 — hidden single in row 1.
3. r9c8 = 9 — hidden single in row 9.
4. r6c1 = 9 — hidden single in row 6.
5. r5c7 = 9 — hidden single in row 5.
6. r6c2 = 6 — hidden single in row 6.
7. r3c1 = 7 — hidden single in column 1.
8. r3c6 = 6 — hidden single in row 3.
9. r2c1 = 6 — hidden single in row 2.
10. r9c4 = 6 — hidden single in row 9.
11. r4c3 = 2 — hidden single in column 3.
12. r5c4 = 2 — hidden single in row 5.
13. r1c4 = 8 — hidden single in column 4.

After these moves, the grid is:

```text
3..8..629
6295..7..
7..926.4.
872.69.3.
..12.896.
96....8.2
..6.9..5.
.9...12.6
..768.49.
```

In column 1, r5c1 and r8c1 both have exactly {4,5}. This is a naked pair. The eliminations are:

- r7c1: {1,2,4} → {1,2}.
- r9c1: {1,2,5} → {1,2}.

Continue solving from there, or use the completed grid below to check your result.

**Solution (spoiler)**

```text
345817629
629543718
718926345
872469531
531278964
964135872
286394157
493751286
157682493
```

---

## 16. Mathematical perspective and references

### 16.1 Unifying framework: constraint satisfaction

A standard Sudoku is a constraint satisfaction problem (CSP):

- 81 variables, each with a domain contained in {1,...,9}.
- 27 AllDifferent constraints, each on nine variables.
- Original given clues restrict domains to singletons.
- Each candidate elimination is a sound domain reduction preserving the possible solutions (or preserving the unique solution when that is an explicit premise).

A naked tuple is a tight Hall set: N cells have exactly N allowable values. Hall's marriage theorem motivates the stronger matching-based propagation: if a collection of cells has fewer available values than cells, no injective assignment is possible. Hidden tuples are the dual constraint on possible positions of digits. Basic fish apply the same counting logic to where one digit can occur across rows and columns.

### 16.2 How techniques relate

```text
Constraint propagation
├── Domain cardinality
│   ├── Naked singles
│   ├── Naked tuples
│   ├── Hidden singles and tuples (position dual)
│   └── Almost locked sets
├── House intersections
│   ├── Pointing / claiming
│   └── Sue de Coq
├── Position cardinality
│   ├── Basic fish
│   ├── Finned / sashimi fish
│   └── Generalized fish and templates
├── Boolean inference
│   ├── Conjugate links
│   ├── Turbot fish, Skyscrapers, Kites, ERs
│   ├── Wings, coloring, remote pairs
│   ├── X-Chains, XY-Chains, AICs, loops
│   └── Forcing chains and nets
└── Additional assumption: uniqueness
    ├── Unique / Hidden / Avoidable Rectangles
    └── BUG / BUG+n
```

This classification is pedagogical, not exclusive. One deduction may belong to several families. For instance, an X-Wing can be a fish and an alternating loop, an XY-Wing is a short XY-Chain and a small ALS-based pattern, and a Kite can be a Turbot Fish and a multi-color inference.

### 16.3 A checklist before making any elimination

1. Have I accounted for every candidate in the relevant cells?
2. Have I accounted for every position of the relevant digit in the required house?
3. Is every link truly strong/weak as claimed?
4. Are all selected cells in the required common house or properly linked?
5. Does the target actually conflict with every forced alternative?
6. Do all hypothetical branches conclude the same result?
7. If uniqueness is involved, do I have that premise and are the cells eligible to swap?
8. Have I preserved at least one candidate for every unresolved cell and at least one position for every unplaced house digit?

### 16.4 References and further reading

The definitions and specialist naming were cross-checked against the HoDoKu documentation, a well-established open-source Sudoku solver reference. The examples, diagrams, exercises and explanations in this handbook were independently constructed; no source puzzle was copied.

- [HoDoKu — solving techniques index and trainer](https://hodoku.sourceforge.net/en/index.php)
- [General fish and base/cover counting](https://hodoku.dev/tech_fishg)
- [Finned and sashimi fish](https://hodoku.dev/tech_fishfs)
- [Complex fish](https://hodoku.dev/tech_fishc)
- [Single-digit patterns](https://hodoku.dev/tech_sdp)
- [Coloring](https://hodoku.dev/tech_col)
- [Chains and loops](https://hodoku.sourceforge.net/en/tech_chains.php)
- [Uniqueness, rectangles and BUG](https://hodoku.dev/tech_ur)
- [Almost locked sets and Death Blossom](https://hodoku.dev/tech_als)
- [Sue de Coq](https://hodoku.dev/tech_misc)

For training, focus on reproducing the proof of each elimination before studying its visual shape. Once you understand set counting, strong/weak inference links, and exhaustive cases, many supposedly separate techniques turn out to be the same logic expressed in different forms.
