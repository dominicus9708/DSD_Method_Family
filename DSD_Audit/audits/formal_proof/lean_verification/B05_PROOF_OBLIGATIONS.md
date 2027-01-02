# B05.1 — actual staged-comparison interface and first-branching theorem

2026-12-27 KST. KERNEL_CHECKED_FRAGMENT / CLAUDE_REVIEW_PENDING.
Source EN V2 SHA256 9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7.
Prior kernel-tested B023 4b8248af050c545b6fccd3e59a54520e548f2c4e, 208 reports, independent Claude replay accepted. Source evidence 5ab42b335ffeb51ded4ba342195395ebe1dde890.

## Preregistration / source mapping

Def 6.15 (S1–S8) implemented: one Comparison A B W W' carries B023.Reindex, distinguished-zero preservation and a bare function W→W'. I_k is a subset of that single ambient type for Fin 8, with E1 coordinates at I0 and each additional requirement at its actual cutoff. Stage4 includes actual psi equivalence and describable-class image equality, not an assumed I3=I4. Stage5 explicitly includes E5, E6, E7, role at 6. Stage7 requires representation of the SAME J by a LinearEquiv plus admitted-only term equality including existence of the target image. StrictWitness separately has B023.StrictCoordinates and a genuine LinearEquiv + E9, not defined as I7 membership.

| Declaration (Formation.B05) | Source |
|---|---|
| stage_zero_iff | Def 6.15 S1 |
| nested | Thm 6.16 actual nested stages |
| early_term_irrelevant | Def 6.15 arbitrary J before 7; typed consequence |
| coordinates_of_requirements | E1–E8 at k≥6, connects B023 |
| stage_zero_of_strict | E1 projection |
| stage_four_of_strict | E4 consequences from strict coordinates only; not general I3=I4 |
| stage_five_of_strict | E5–E7 via B023 |
| stage_seven_iff_strict | Thm 6.16 final stage ↔ independent typed strict witness |
| strict_nonempty_iff | Thm 6.16 nonemptiness counterpart |
| final_empty_iff_not_strict | Thm 6.16 emptiness consequence |
| first_branch_exists_unique | Def 6.15 minimum via existing abstract proven L03 lemma applied to actual I |
| branch_excludes_strict | Thm 6.16 |
| branch_exists_iff_not_strict | Thm 6.16 actual comparison sets |
| branch_zero_iff | Def 6.15 Stage0 interpretation |

Actual push and PR CI both passed: 208 exact old prefix + 14 new = 222 registered reports. Both extracted dependency reports byte-identical; only standard dependencies. Warning-as-error for all 11 listed modules and audit. First attempt failed solely at dependent proof transport in early_term_irrelevant; fixed by reconstructing evidence fields, plus moved helper declarations to avoid unused variable warnings. No mathematical hypotheses changed. No new axioms/admit/sorry/native_decide. B04 is still assigned to Claude, no inverse/compose duplication; B05.2 symmetry and strict invariance depend on it. B06 I3=I4 / Thm 6.17 / Cor 6.18 assigned to Claude after interface stabilization, not asserted here. B03 b=7 candidate not silently incorporated; future bridge can prove I6 nonempty and I7 empty, then use FirstBranch. Further L02 full closure transport, whole base/field object and ZFC encoding open. Paper V2 unchanged. Counts not full paper theorem counts.


## Execution evidence

Tested commit 0ea39b905afc9e428f73714e0b0bf9e2a3834831; push run 52082662316 / job 161042849271; PR run 52082668248 / job 161042868190. Both success. Results in evidence/B05_RESULT.json; dependency report evidence/B05_0ea39b90_dependencies.txt SHA256 c9a93e34e2e13237a8551e738bcf3aa843588e5ae170e9e0ba8f7007fb724931. Failed-source excerpt preserved at evidence/B05_6d19ca3b_failure_excerpt.log.

Cross-review request: replay exact tested commit; check the Def 6.15 and Thm 6.16 mapping, in particular zero preservation built into the ambient comparison, all early J arbitrary, StageFour not tautologically collapsed, stage-five domain/graph/size, and StageSeven identical J + admitted image existence. Do not count helper declarations as separately completed paper theorem statements. B06 can develop general I3=I4 from StageThree and early data; B05.2 awaits B04 inverse/compose. VP06 finite controls are separately archived at 5c7607e0f34781c9617bb9dc7deeddb7ad69ba4b.
