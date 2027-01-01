# VP15 — least inductive set and typed algebra transport (isolated)
Candidate proofs, not a claim of pass until strict replay. Reuses the exact
VP10 333-node witness and VP13 decoded graph; VP14 dependency logs must
match the archived successful run byte-for-byte. No changes to V2,
official ledger (535), the independent 101 or VP14 19 roots.

* Omega (5 roots): pairing/union give successor existence; the intersection
  of inductive sets inside an inductive set is obtained by an explicit
  instance of Separation. Extensionality gives uniqueness. Relative
  internal finiteness follows from least inductivity. This is a
  semantic theorem with assumptions (not formal syntax/derivation in ZFC).
* Algebra (4): exact binary and unary graph transport and pair-code
  uniqueness. Both directions on ambient objects; argument injectivity
  used for value equality where required.
* Pinned (25): actual ZMod 2 field, actual PUnit zero module, carrier
  equivalences, exact addition/multiplication/negation/inversion graphs
  (inverse excludes zero even though typed inverse is total), zero
  module addition/negation/scalar action, term and composite. The
  interpretation is conditional on the exact pinned diagram and injectivity
  where applicable. No arbitrary-field theorem or full descriptor proof.
* Checker: 34 explicitly named ordered roots, 27 negative controls on
  dependency-log validation, warning-as-error, standard Lean axioms only.
  Checker controls are not tests of mathematical witness mutation.
* Prior VP13 source generator and VP14 proofs are replayed first.
