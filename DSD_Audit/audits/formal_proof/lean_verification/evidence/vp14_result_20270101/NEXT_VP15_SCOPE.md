# Next narrow bridge: actual typed algebra (VP15 planning, not implemented)

Use the same VP10 pinned witness and VP13 actual graph decode. Do not
introduce a new model or claim arbitrary-field Theorem 7.1. Plan:

1. Construct typed GF(2) carrier equivalence, using f injective and exact
   node 2 members 0/1. Map typed 0,1 to those actual ambient objects.
2. Binary operations are graphs on *Kuratowski-coded* argument pairs:
   derive actual pair-coordinate equivalence and no junk rows, then
   prove exact graph correspondences to typed addition and multiplication.
   Cover both diagonal and off-diagonal cases; no independent reinvention
   of the witness tables. Negation/inversion use unary graph domains;
   explicitly inspect whether inversion includes zero or only nonzero.
3. For W, use VP14's actual singleton carrier; instantiate zero vector
   space over the decoded field with typed addition/negation/scalar action.
   Show graph equality for actual operation codes, not just all equations
   by subsingleton. Include zero code and scalar domain.
4. Connect term/composite graph to that typed W via VP14; then separately
   assemble full formation descriptor and exact clauses. Source proof of
   arbitrary base/field Thm7.1 and syntax ZFC Cor7.2 remain distinct.
5. Independent controls: swap 0/1, flip a nontrivial GF(2) row, replace
   pair key by wrong typed pair, omit a row or introduce a junk row,
   test inverse zero domain explicitly. Do not measure mathematical
   validity as a percentage. Check actual minimized Lean root types.

This is only a proposed next scope, not a proof or implemented test.
