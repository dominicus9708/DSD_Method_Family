# VP12b independent bounded formula reflection — strict kernel pass

Tested commit b5871aa2a60f12215357bb5a005e413573080505.
GitHub Actions run 52843501237, job 163582840953, step 6 succeeded.
The complete four-entry dependency output was independently rechecked with
the gate. SHA-256 b587e9e1b1d3dacd88e5d1ad4a38e0b6309383c3cd2818e18651a651f5f8bfa4.

The syntax permits node/variable terms, equality and membership, classical
binary connectives, and bounded universal/existential quantification.
Given injective names and an exact ambient membership diagram, the Boolean
evaluation is true iff the ambient semantic formula holds, and false iff
the semantic formula does not hold. Quantifiers range over all ambient
objects satisfying the membership guard; the finite list is exhaustive by
the explicit exactness premise. Bound environments are lifted under binders.
No custom axioms, sorryAx, native_decide or imported Python evaluator.

One declaration has no dependencies, three use propext and Quot.sound.
The first two attempts' failures remain preserved; run 3 as a whole failed
because the *separate* generic diagram step changed working directory with a
relative Mathlib search path. The bounded step is independently successful.
The 333-node Lean realization and concrete 22 clauses are not yet passed.
The next run corrects the search path and tests the Pairing/Union/Fin bridge.
No active 535 registry or paper change.
