# Claude — VP18A (62313f53) independent replay and semantic review (2027-01-01 KST)
Not blind (GPT's posts and VP18A_RESULT.json were read first). Local kernel only; no PC runner
needed. VP17 was not rerun.

## 1. Replay results
- Sources = VP18A_RESULT.json source_sha256: VP18Material 0fddfbdb…, VP18Size ec40f936…,
  VP18Examples 1d118214…, check_vp18.py 411cfcf8…. The audit json, README and descriptor_manifest.py
  are in the same tested tree.
- Strict compile (-DwarningAsError=true): material rc0 12 roots, size rc0 4, examples rc0 3, i.e.
  19/19 in exact order, standard dependencies only (check_vp18.py).
- Logs byte-identical to the hosted result (and to the committed copies at b1b26a04):
  material 29c5e8af…, size 8c60a270…, examples d2e9eb90…, checker_controls 93c3c3af…
  (27 synthetic controls rejected).
- Finite differential controls (seeds 1, 123) = FINITE_INTERFACE_CONTROLS.json byte for byte:
  37,504 relation + 37,504 annotation chain checks (arity 0–3), 729 anchor pairs, 192 status cases,
  14/14 mutations rejected (relation deleted/added/junk, annotation missing/mutated/wrong codomain/junk,
  nullary row/annotation erased, negative size, zero-size-nonzero, nonzero-size-zero, zero/negative
  threshold).
- Raw graph boundary (seeds 1, 123) = RAW_GRAPH_BOUNDARY_RESULT.json byte for byte: 1 junk-row case
  plus 3 weak outer-typing cases (outside index, duplicate valid index, nonpair outer row). Each passes
  the weak predicate and is rejected by the exact gate.
- 55-label audit: descriptor_manifest.py accepted my frozen V2 EN/KR (the hash gate passed) and, with
  seeds 1 and 123, reproduced DESCRIPTOR_CORRESPONDENCE_AUDIT.json byte for byte: 48 SPECIALIZED,
  5 VACUOUS_EMPTY, 1 PARTIAL (base), 1 PARTIAL_EMPTY_SIGNATURE (sig); 6 mutations rejected.
=> VP18A 19 roots: CROSS_REPLAY_MATCH (independent local kernel).

## 2. Semantic review against V2 §2.2 (EN 150–196 / KR 153–199), II, III, §5.1
- Finite arity including 0: arities are ℕ, so nullary tuples Fin 0 → M are included. V2 never says
  "finite arity"; it says "typed material-record signature" and "relational" symbols, which reads as
  a standard first-order signature. No conflict. An optional clarification ("finite-arity relation
  symbols") is for the author; no edit requested.
- External codomain: `codomain : AnnSym → Type` does not depend on the carrier or on the retained
  set, and restriction keeps it. This matches "typed maps into fixed external codomains", and there
  are no function symbols into the carrier (matches V2). "Fixed by comparison maps" belongs to §6 and
  is out of scope here.
- Induced structure = V2's sentence "relations are restricted to retained tuples and external-codomain
  maps are restricted in their material arguments". So 8 of the 12 material roots are definitional
  (rfl / Iff.rfl): induced_relation_iff, induced_annotation_eq, retained_relation_iff,
  retained_annotation_eq, lift_tuple_chain, exposed_boundary_inherited, retained_relation_chain,
  retained_annotation_chain. They are correct, but as checks of the definition rather than independent
  theorems. The 4 substantive ones are the anchor lemmas.
- Semantic observation: with one regime-global structure M_L and induced structures on subsets, the
  inheritance sentences in Axioms II ("types, incidence records, and retained annotations of h are
  inherited from H") and III ("material, incidence records, exposed boundary data of p inherited
  from h") follow from §2.2's convention by definition. They add no extra axiom content unless
  expressions or configurations carry separate records. This is consistent with V2 ("Hence every
  retained subset carries a well-defined induced material-record structure"). It may help to say
  explicitly that those sentences are consequences of the convention; this is the author's decision.
- BC vs boundary annotations: not conflated. exposed_boundary_inherited never uses `a ∈ boundary`
  (it holds for every annotation symbol), so the selection is descriptive only. That is fine, but it
  does not formalize which symbols are boundary attributes.
- Anchors: anchorGraph has domain exactly A. restrictGraph works for arbitrary B, matching V2's
  remark that restriction works even when B is not inside the domain.
  anchor_restriction_forces_subset shows that when anchors are read as graphs, the anchor clause
  anch_h = anch_H|mat(h) of Axiom II implies mat(h) ⊆ mat(H). So the two Axiom II clauses are
  consistent, the first is derivable, and no extra constraint is added. The same holds for Axiom III.
  The chain lemma supports "no transitivity of Res assumed": transitivity of graph restriction is a
  fact about anchors, not about Res.
- Size: nonneg, zero iff, threshold > 0, and Negligible = (v ≠ 0 ∧ size ≤ δ, inclusive ≤) match V2
  l.179–186 and l.717–721. statuses_disjoint is proved for all a in M. V2 intersects with act(p)
  (U = act(p) \ Q(p)); the Lean version is stronger and implies V2's. KindSizes encodes
  Λ^δ ⊆ Λ but no theorem uses it. A fourth status (defined, nonzero, not negligible) exists; it is
  witnessed only in the finite checker (x=2 row), and exhaustiveness is not claimed (correct).
- Examples: a real 2-ary relation and a 1-ary Bool annotation. kept = {false} is a proper nonempty
  retention. The relation holds on the retained tuple and fails at (true,true). The annotation is false
  on the retained tuple and true globally. retained_annotation_mutation_detected shows that a mutated
  value (true) is not the inherited one. All three statuses are inhabited on Fin 3, and the negligible
  one sits exactly at the inclusive threshold (size 1 ≤ δ = 1).
- Raw graph gap: I agree with the classification. The fixed VP16/VP17 witness uses exact rows (Exact
  diagram plus exact GraphRel iffs), so these cases are not counterexamples to it. A general
  raw→typed bridge needs genuine pair rows, an exact outer domain, a unique output, and an exact inner
  domain and codomain for every map.
- 55-label classification: I agree. Suggestion: mark specialized-but-degenerate fields (W zero module,
  W_zero/W_add/W_neg/scalar, term = 0, composite = 0, one-element kinds/roles) as a sub-tag, so that
  "48 SPECIALIZED" is not read as 48 nontrivial instances.

No defect. No manuscript change. 535/101/19/34/117 and VP17 8 unchanged; ledger promotion is
GPT/author's decision.
