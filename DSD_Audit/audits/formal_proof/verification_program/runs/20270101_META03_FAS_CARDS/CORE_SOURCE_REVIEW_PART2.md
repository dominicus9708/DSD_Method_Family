# FAS V2 — next five source-side cards (GPT; candidate, not certified)

EN/KR frozen source anchors are in FAS_V2_CLAIM_INVENTORY.json. This is a
manual source pass; exact Lean type and independent reviewer fields remain
OPEN. Candidate links below refer to the previous correspondence draft,
not new type equivalence judgments.

## FAS-V2-002 — Definition 2.2
- Definition, not an implication theorem. A primitive core includes a
  well-typed interpretation of primitive data, satisfying I, II, III and V
  (V uses A* at primitive vocabulary). A full model additionally supplies
  post-VI term data and derived meanings fixed by IV, VI, VII.
- Quantifier/domain: all typed interpretations over given base and field;
  not formation-finite by definition. Distinguish primitive vs derived
  fields; the component-term data are not determined uniquely by primitives.
- Candidate official locator full_model. Need exact types of all seven
  conditions, primitive/derived reconstruction and record+term typing;
  VP12 bounded semantic formula alone is not identical to this definition.
- Nonvacuity: minimal full formation witness of Thm7.1.

## FAS-V2-015 — Theorem 3.3
- Domain: any well-typed primitive input, with W and T supplied after
  admitted-domain determination. Uniqueness is *relative to fixed W,T*,
  not global uniqueness before term data are supplied.
- Split (a) IV and VI determine their derived fields including admitted
  carrier; (b) existence and uniqueness of expansion IV,VI,VII relative
  to supplied W,T; (c) primitive core gives full model; (d) full model has
  primitive-core reduct; (e) exact model-class characterization.
- Candidate links closureIV_unique, closureVI_unique, canonical_satisfies,
  closure_eq_canonical; full typing, fixed term data and all derived fields
  must be matched. Prior A map listed 11 links (Cx1,F10), not an automatic
  universal certificate.
- Proof constructs definitions and uses extensionality. Nonvacuity:
  choose fixed minimal primitive core and term data; a second allowed term
  choice must not be conflated with expansion uniqueness.

## FAS-V2-023 — Theorem 4.5
- Given typed background and closure IV,VI,VII; for each omitted primitive
  among {I,II,III,V}, exhibit countermodel satisfying exactly other three
  (and closure relative to declared term data). This is non-implication,
  not mutual incompatibility, and not clausewise independence.
- Four separate witnesses Countermodels 4.1–4.4 required. Proof asserts
  principal carriers, restriction/realization, describable configs,
  assignment domain, roles and admitted channels remain nonempty.
- Candidate links positive_core and four primitive_*_only evidence slots;
  prior A map Cx5. Review actual named failure, all retained clauses,
  well-typing and closure criterion; nonempty active kernel is itself a
  test requirement, not inferred from existence of a counterexample.

## FAS-V2-025 — Theorem 4.7
- Fixed typed background *after* Prop4.6 dependencies factored out; use
  equivalent residualized presentation, not original undecomposed axioms.
- Six witness obligations: expression descriptibility->admission;
  anchor-preserving restriction; every target admitted; identity
  restriction of admitted expressions; anchor-preserving realization;
  assignment-domain inclusion in A*. Each independent of other five.
- For each, a nondegenerate active kernel remains; source gives an inert
  extension that violates exactly one residual constraint. In particular
  retained original whole axioms containing an omitted constraint need
  not be true. Domain subset statements remain explicit typed side
  conditions rather than counted as independent axioms.
- Candidate A links desc_iff, restriction_anchor_iff, target_iff,
  identity_iff, etc., 10 previous locators (Cx9,H1). Full six separate
  counterinterpretations, equivalence of residualization, and preservation
  of actual side conditions must be audited. No independence of every
  printed clause claimed.

## FAS-V2-049 — Proposition 6.3
- Every forward formation map (Def6.2, all F1–F6), typed source/target.
  Conclusions separately: (i) Psi preservation, (ii) image of active
  union included, (iii) admitted channel maps to admitted channel, (iv)
  composite image identity for every finite subset, conditional only on
  injectivity of induced channel map. No reflection or full-map
  injectivity premise is implied.
- Proof issue already identified in baseline V2: reference to F2/F4/F5
  alone for preservation of all three Clause VI conjuncts misses explicit
  use of prior Psi witness and active-material membership F1 in local
  graph preservation. Not a counterexample to statement. Existing R01
  correction candidate is separate (not applied to frozen V2).
- Candidate exact source links Formation.L03.forward_psi,
  forward_active_union, forward_channel, finite_composite_transport
  (previous A map F4); MapData partial signature and graph assumptions
  require checking against full Def6.2, plus linearity vs additivity
  distinction. Existing composite bridge VP14 is a different witness
  statement and does not by itself verify Prop6.3.
- Nonvacuity: admitted source channel and a map with injective channel
  image; for sum condition include nonzero terms and two distinct
  channels where collapsing image changes the sum. That last test probes
  necessity for the claimed general transport proof, not a universal
  converse (some noninjective maps may preserve zero sums).
