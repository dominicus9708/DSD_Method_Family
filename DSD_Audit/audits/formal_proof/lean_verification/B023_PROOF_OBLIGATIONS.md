# B02.2–B02.3 — cross-kind strict transport and linear terms

Status: CANDIDATE / KERNEL_RUN_PENDING / CLAUDE_REVIEW_PENDING.
Pinned EN V2 SHA256: 9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7.
Prior B02.1 evidence: b5b87b321789865de8f5f37ce44b5b472b8d0db8.

## Pre-registered obligations

| Declaration in Formation.B023 | Source V2 | Claim / restriction |
|---|---|---|
| candidate_injective | Def 6.10 | all five coordinates including dependent value; distinct kind/role carriers |
| candidate_surjective | Def 6.10 | use kind preimage before value preimage |
| candidate_bijective | Def 6.10 | candidate channel bijection |
| expr_material_image | E1 | derived from forward/reflecting anchors and surjective material map |
| active_iff | E1 | active membership follows from Option anchors and actual active_exact |
| active_material_image | E1 | image equality |
| psi_iff | E2–E4 | derive witness reflection using expression surjectivity |
| assignment_domain_iff | E5, E6, Prop 6.11 | E5 derived, not a field |
| size_presence_iff | E7 | optional-sizes iff; size and threshold equality retained in field |
| admitted_iff | Clause VI, E1–E8 | derive all four typed conjuncts |
| admitted_bijective | Cor 6.12 | admitted subtype bijection |
| finite_family_bijective | Cor 6.12 | generic Finset map along equivalence |
| admitted_family_bijective | Cor 6.12 | finite families of actual admitted channels |
| linear_composite_transport | E9, Cor 6.12 | explicit field-linear equivalence and term equation on admitted domain |
| graph_iff_without_surjectivity_not_domain | E5/E6, R4 | local Option negative control for dropping fibre surjectivity; not a full FAS model |

Reindex has genuine distinct K/K' and dependent V/V' families, with equivalences for expr, material, config, kind, role, and each value fibre. StrictCoordinates uses B02.FixedInput with common support and signature, actual L02 input, and E1–E8 primitive fields, NOT derived E5/psi/admitted conditions. E9 takes an actual Mathlib LinearEquiv over a shared Field. No inference of E9 from E1–E8. Candidate and admitted channel equivalence, finite map, sum transport targeted. Reuses L02 definition of finite families as admitted subtypes; no new closure rules assumed.

Negative control is a single assignment coordinate: source Unit, target Bool, zero-preserving injection sends () to false, source none, target some true. Source-indexed graph reflection remains true but definedness differs. This makes the use of surjective value map in E6→E5 explicit and does not show that all other full-model hypotheses can be dropped.

OPEN: arbitrary nonbijective forward maps/embedding with different K/V, identity and composition for the full generalized anchored maps, strict equivalence symmetry/transitivity, arbitrary stages 0–7, full descriptors and same-base object identity beyond shared support/signature, general §7 realizations, ZFC encoding / universe correspondence, independent source-fidelity review. No full Def 6.10 / Prop 6.11 certification on all full-model inputs yet. No changes to paper V2 or main.

Expected 193 old registrations + 15 new = 208. Actual success only after strict kernel and dependency gate. Preserve failures.

## Candidate attempt 1
Commit `230bf329d51eb30362d76b41a3fa42087466e582`, PR run 52066289242 job 160990531346: build FAIL, two rewrite errors in finite_family_bijective, lambda application not exposed as Finset.map. No mathematical changes, hypotheses or theorem statements changed; normalize the equality hypothesis before rewriting. See evidence/B023_attempt1_failure.txt. Push counterpart separately tracked. Attempt 2 remains KERNEL_RUN_PENDING.
