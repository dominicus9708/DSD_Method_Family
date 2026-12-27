# B05.2 candidate — Thm 6.19 actual stage comparison
2026-12-28 KST; KERNEL_PASS / CLAUDE_REVIEW_PENDING.
V2 source SHA256 9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7.
Previously verified 295 declarations (B07), prior evidence commit 79449ae8d6c47ab038bac9f96db5432e5436f78c.

## Source mapping
- reverse_zero: ambient pointed zero, independent of all stages.
- reverse_stage_zero through reverse_stage_six and comp_stage_zero through comp_stage_six: local conditions S1–S7 only; stage_four_of_psi reconstructs configuration class via bijection. StageFive uses domain, graph, sizePresence and sizeForward, not full StrictCoordinates. No strict_symm/trans used before stage 7.
- early_inverse_membership and early_comp_membership: stage k<7 with only Requirements at k. The reverse term is exactly zero, composition arbitrary.
- stage_nonempty_symm, stage_nonempty_comp, strict_at_stage, left/right and four-descriptor strict invariance: actual nonemptiness of I at all stages. Stage 7 by B04 iso laws and equivalence with I7.
- empty_iff_of_nonempty_iff: helper.
- first_branch_symm/strict_invariant + branch_defined/index consequences: Thm 6.19 actual FirstBranch, same definedness and same index.
- Type interpretation common S, Sig, scalar field externally fixed; whole ZFC/open full descriptor encoding still OPEN.
- Observed 295+31=326 in two independent CI runs; identical complete reports. No Lean warnings; GitHub Actions runner emitted Node deprecation warnings only. No V2/main modification.

## Preregistered declarations
- DSDFormal.Formation.B052.reverse_zero
- DSDFormal.Formation.B052.reverse_stage_zero
- DSDFormal.Formation.B052.reverse_stage_one
- DSDFormal.Formation.B052.reverse_stage_two
- DSDFormal.Formation.B052.reverse_stage_three
- DSDFormal.Formation.B052.stage_four_of_psi
- DSDFormal.Formation.B052.reverse_stage_four
- DSDFormal.Formation.B052.reverse_stage_five
- DSDFormal.Formation.B052.reverse_stage_six
- DSDFormal.Formation.B052.comp_stage_zero
- DSDFormal.Formation.B052.comp_stage_one
- DSDFormal.Formation.B052.comp_stage_two
- DSDFormal.Formation.B052.comp_stage_three
- DSDFormal.Formation.B052.comp_stage_four
- DSDFormal.Formation.B052.comp_stage_five
- DSDFormal.Formation.B052.comp_stage_six
- DSDFormal.Formation.B052.early_inverse_membership
- DSDFormal.Formation.B052.stage_nonempty_symm
- DSDFormal.Formation.B052.early_comp_membership
- DSDFormal.Formation.B052.stage_nonempty_comp
- DSDFormal.Formation.B052.strict_at_stage
- DSDFormal.Formation.B052.stage_nonempty_left_invariant
- DSDFormal.Formation.B052.stage_nonempty_right_invariant
- DSDFormal.Formation.B052.stage_nonempty_strict_invariant
- DSDFormal.Formation.B052.empty_iff_of_nonempty_iff
- DSDFormal.Formation.B052.first_branch_symm
- DSDFormal.Formation.B052.first_branch_strict_invariant
- DSDFormal.Formation.B052.branch_defined_symm
- DSDFormal.Formation.B052.branch_index_symm
- DSDFormal.Formation.B052.branch_defined_strict_invariant
- DSDFormal.Formation.B052.branch_index_strict_invariant
