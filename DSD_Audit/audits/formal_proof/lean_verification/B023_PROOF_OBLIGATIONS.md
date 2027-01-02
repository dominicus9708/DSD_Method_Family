# B02.2–B02.3 — cross-kind strict transport and linear terms

Status: KERNEL_CHECKED_FRAGMENT / CLAUDE_REVIEW_PENDING.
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
Commit `230bf329d51eb30362d76b41a3fa42087466e582`, PR run 52066289242 job 160990531346: build FAIL, two rewrite errors in finite_family_bijective, lambda application not exposed as Finset.map. No mathematical changes, hypotheses or theorem statements changed; normalize the equality hypothesis before rewriting. See evidence/B023_attempt1_failure.txt. Push counterpart separately tracked. Attempt 2 actual kernel PASS (see below).

## Actual executed results
Tested source commit 4b8248af050c545b6fccd3e59a54520e548f2c4e; module exact Git readback and source SHA256 0387edb0fefd387b702f71774529bc7b03fd4f7d591589b22c5d30c6c13dd2da.
- Push 52066530255/job 160991315040 SUCCESS; PR 52066536932/job 160991334303 SUCCESS. 10 strict modules, Audit.lean and check_axioms.py gate passed. Two actual direct job logs retrieved. 208 dependency lines byte-identical; prior 193 exact prefix, 15 new names in registration order. No nonstandard dependencies.
- Report SHA256 b8ca058f5aa09be4d319adf8c9e4638ff6f028afebefec23cfbc3b747464e46d. Counts total: none 69 / propext 11 / propext+Quot.sound 37 / standard three 91. New: none 0 / propext 1 / propext+Quot.sound 2 / standard three 12. Counts are registrations, not paper theorems.
- Both first runs failed with the same two rewrite errors; preserve PR and push excerpts. Artifact metadata obtained (two different ZIP digests); ZIP bytes not retrieved/compared. Direct report comparison, not artifact-level equality.
- Related independent finite controls VP05 commit 4d6e88a53eb5b5e13ce494e6d004aca7202792e7: first graph reflection counterexample when fibre surjectivity removed; 258 assignment pairs and 16 toy families (E9 mutation 8 failures).
- Source correspondence: A original 182-row snapshot remains immutable; B02.1 11 and B023 15 are supplemental. Cor 6.12 admitted and finite-family bijections plus linear sum equality are proved under explicit typed hypotheses. Def 6.10 E5–E8 derivation strengthened, Prop 6.11 only E5 recovery and strict fragment, not bidirectional full-equivalence theorem. No formerly zero-pointer row declared closed by these results; all 80 reverse records retain previous status pending integrated source review.
- Claude handoff: build/test exact commit 4b8248af050c545b6fccd3e59a54520e548f2c4e; reproduce 208-line report, review E1 active_exact/anchors, kind fibre dependent projection and E5 recovery, E7 exact status, E9 definition and finite-family map. Independently rerun VP05. Then propose proof obligations for Def 6.10/Prop 6.11 full equivalence, Thm 6.14, stages and §7; preserve any source mismatches. No V2 / main changes.
