# B05.2 design handoff — actual staged symmetry and strict-isomorphism invariance

Status: DESIGN_REVIEWED / LEAN_PROOF_NOT_RUN. V2 Def 6.15, Thm 6.19, source SHA256 9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7.

## Decisions after reviewing B04/B06

Reuse B04.rinv and rcomp on the carrier/kind/role/value reindex, plus symm_value_heq, assignment_heq, zero_heq. B04.strict_symm and strict_trans require ALL StrictCoordinates; using them for an arbitrary theta at stages 0–5 would incorrectly add later preservation hypotheses. Do not do that. Use separate partial-stage transport lemmas; B06.stage_four_of_stages can derive StageFour after the first three conditions, but keep StageFour explicit in B05 definitions.

For k<=6, the inverse Comparison term map is the zero map W'->W (not the inverse of an arbitrary J); use ambient zero preservation to independently obtain pointed-zero preservation via symm_value_heq + zero_heq. StageZero inverse uses material bijection/record equality and anchor forward/reflect. StageOne–Three reverse direct iff using each Equiv.symm. StageFour via B06 with previous conditions (or direct psi iff and config surjectivity). StageFive inverse: use source/target kind, material, value bijections; E5 domain iff with kind and material surjectivity, E6 graph iff using assignment_heq, E7 presence iff and sizeForward recovered using target declaration, source existence, and fibre cast. StageSix reverse role iff. No reliance on any absent later condition. StageSeven is a separate k=7 case: B04.iso_iff_stage_seven, B04.iso_symm and actual E9 / J.symm.

Composition for early stages: Comparison carries rcomp f g, zero from componentwise pointed zero, term = g.term ∘ f.term. Each active stage condition composes by iff transitivity; class image equality via bijection/psi, E7 forward norm and threshold equations composed. Inactive coordinates impose no requirement. For strict conjugation, obtain endpoint witnesses of I7 using iso_iff_stage_seven and use B05.nested to restrict them at k, then compose at that k. At k=7 use B04.iso_trans; partial comparisons do not become strict implicitly.

## Required declarations / acceptance checks (names provisional)

- early_inverse_membership: each theta ∈ I_k, k<7, produces reverse Comparison with rinv and the zero term function, from only Requirements at k.
- early_comp_membership: two compatible comparisons at same k<7 compose without extra high-stage assumptions.
- stage_nonempty_symm: all k:Fin 8, individual stage nonempty equivalence including k=0, k=7.
- stage_nonempty_strict_invariant: strict endpoint changes both sides preserve nonemptiness at all k (four descriptors, potentially different carrier/kind/value/term types, common S, Sig and scalar field externally fixed).
- first_branch_symm and first_branch_strict_invariant: preserve FirstBranch k iff, hence simultaneous definedness and index equality by first_branch_exists_unique.
- Negative controls: VP06 branches 0–3,5–7, strict case demonstrate no inference from θ∈I_k to full StrictCoordinates for k<6; F3 arbitrary noninvertible earlier term function is permitted. The same term function must satisfy E9 at 7.
- Kernel gate: exact parent report prefix, new declaration registry, push and PR reports identical, no nonstandard axioms or new sorry/admit, strict warnings. Then Claude independent review.

Scope: same typed common-base/field fragment as B05/B04; full ZFC descriptor interpretation still unproven. Not a completed B05.2 proof. New witness in B03 is not already in V2.
