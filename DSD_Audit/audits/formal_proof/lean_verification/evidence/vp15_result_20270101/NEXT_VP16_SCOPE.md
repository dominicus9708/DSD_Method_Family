# Proposed VP16 — complete source-descriptor assembly (not executed)

Scope: the same 333-node witness, not the arbitrary base/field theorem.
The frozen EN source (SHA256 9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7)
defines the primitive/full model in Definition 2.2 and full descriptor in
Definition 6.1. The latter is a typed descriptor, not merely a list of
55 finite record labels. VP12e proves the 22 bounded clauses and semantic
sentence; VP13 decodes the field-level record; VP14 handles internal
finite families; VP15 handles least inductive object and typed algebra
if its strict run passes. The following is a partition for the next
source bridge, **not** a coverage certificate.

## Descriptor field partition (55 pinned labels)

- Inherited comparison, record signature and material structure (13):
  field, zero, one, add, mul, neg, inv, base, support, sig, material,
  material_rel, material_ann. Check exact root labels/record typing,
  decoded field and base support map, empty material signature and
  relations/annotations; do not substitute an arbitrary unrelated base.
- Primitive carriers and anchoring (6): expr, config, matdata, active,
  expr_anchors, cfg_anchors. Check the outer and inner graphs, exact
  domains and codomains, zero extra keys, and anchored support identity.
- Primitive relations and predicates (7): expr_adm, expr_des,
  restriction, realization, cfg_adm, coherent, boundary. Check the exact
  typed relations and truth sets; prove axioms I, II, III as assertions
  of the assembled descriptor, not only separate finite row formulas.
- Derived Stage IV and primitive active-star (5): psi, active_star,
  desc, cfg_class, active_union. Check witness quantifiers in Psi,
  contextual admission, union, and three closure outputs. Preserve
  candidate config even where not describable in general.
- Stage V (11): kinds, value_spaces, value_zero, negligible_kinds,
  sizes, thresholds, assign_domains, assign_maps, assign_graphs,
  local_domains, local_graphs. (Stage V domain and local
  restriction should be checked as distinct objects even when nodes
  coincide.) Check all exact total maps on declared domains, pointed
  spaces, empty negligible family in this witness (lack of positive
  instance is not general validation), Axiom V and local restrictions.
- Stage VI (5): roles, role, universe, channel_pred, channels.
  Decode nested tuples, exact typed candidate universe, all 3
  predicates, admitted set; distinguish absent candidate from zero
  value even though this minimal witness has no absent candidate.
- Stage VII (8): W, W_zero, W_add, W_neg, scalar, term, families,
  composite. Use typed algebra transport and exact domain of term,
  finite families and sum; check no extra rows in composite. Retain
  internal vs external finiteness assumptions.

Counts: 13 + 6 + 7 + 5 + 11 + 5 + 8 = 55.
Assembly requires exact correspondence for each field, well-typed
descriptor, the four primitive axioms and all three closures as
propositions about that descriptor in one theorem. It also needs
explicit correspondence from assembled data to the original
parameter-free sentence, so that shared finite objects/labels do not
mask a missing obligation. Clause semantic proof and actual typed
interpretation must be kept distinguishable until joined.

## Controls
Missing/duplicated field, swapped equal-valued record labels, wrong
field type even where node equality holds, corrupted outer vs inner
anchor, extra role row, assignment-domain mismatch, missing family or
term, missing primitive or closure assertion. A decoder test and kernel
equivalence test are distinct. Maintain versioned source hashes and
the official 535, previously independent 101, VP14 19 and VP15 count
separately. No change to manuscript, no claim of first-order ZFC
syntactic derivation without a formal calculus proof.
