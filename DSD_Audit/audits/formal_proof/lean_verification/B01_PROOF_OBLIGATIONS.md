# B01 — editorial V2 concrete restriction-branch witness

Status: IMPLEMENTATION CANDIDATE — no kernel PASS until hosted CI report is verified. Source locked: FAS_EN_EDITORIAL_V2.tex sha256 9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7; FAS_KR_EDITORIAL_V2.tex sha256 0d1e71bf16b16b71c0c78af10af11847733d4e68034e677c3e596b2009641da3. Candidate source at verification-program commit 2f5520e3b325afea45d15295547c54ae3c42fe6b, §7.5.

Reuse L01.AnchoredPremodel and L02.PrimitiveInput/FullExpansion, canonical closure and finite-family lift. Concrete material and support types each have two elements, expression exactly two, configuration/kind/role each Unit (three separate typed positions); value and term spaces ℝ, scalar field ℝ, empty signature, no negligible kinds, anchors are Option-valued exact partial maps. Field/support/base and fixed empty signature are represented by types and constant records; no arbitrary ZFC coding theorem. Full comparison tuple includes the separate equivalences and arbitrary early-stage J. E1 uses equality of Option anchors under carrier bijections (domains and values); empty-symbol preservation is vacuous. E2, Res, RealCfg, CfgClosure, assignment, roles and term requirements are separated. Remaining generic E1–E9 transport and set-coded ZFC correspondence remain open. ETerm uses admitted-pair conditions, not an independent general transport proof. Stage VII uses term/composite graphs over common ambient sorts. No change to existing manuscript or base 140 reports.

- **B01.1,2** (§2.2; Axioms I–III,V): common_anchor_exact, material_domains_exact, empty_record_symbols, no_negligible_kinds, active_exact, axiom_I, axiom_II, axiom_III, axiom_V, primitive_core
- **B01.3** (Def.2.1; IV,V,VI): psi_all, union_exact, admitted_exact, full_model, closure_IV_exact, assignment_domain_exact, assignment_graph_exact, local_graph_exact, closure_VI_exact, local_domain_exact
- **B01.4** (Def.2.3; VII; trace): admitted_subtype_singleton, formation_finite, families_exact, composite_exact, trace_exact, traces_L_exact, traces_M_exact, traces_differ, ambient_families_exact, comp_graph_exact, same_operational_outputs
- **B01.5** (Def.6.15; §7.5): identity_E1, identity_E2, I0_I1_nonempty, no_restriction_comparison, I2_empty, I_nested, first_branch_two
- **B01.6** (Def.2.4; §7.5; P53 gate): stage1_equal, stage2_diff, later_records_differ, P53_negative_input
- **B01.7** (Audit.lean + workflow): 42 new reports registered; 140 old retained; independent cross-review and actual kernel logs pending.

No claimed PASS for this commit until actual Lean run. All declarations under DSDFormal.Formation.B01. Run in lean_verification: lake build; lake env lean -DwarningAsError=true DSDFormal/FormationB01.lean; lake env lean -DwarningAsError=true Audit.lean | tee lean-audit.log; python3 check_axioms.py lean-audit.log.

## First execution (candidate 800f00bb)

[Hosted push run 51993523473](https://github.com/dominicus9708/DSD_Method_Family/actions/runs/51993523473) FAILED. Mathlib cache succeeded; kernel elaboration failed on two finite-index proof branches (Fin inequalities not closed by norm_num). Warnings: variable constructor name collision, unnecessary sequence, simpa lint. No logical countermodel; no success registered. Corrected the proofs by using explicit Fin.val bounds and omega, renamed constructors itemA/itemB, removed reported lint warnings. Original candidate and failure run retained; rerun required. No theorem statements weakened other than constructor renaming.

## Second execution (8df888e0)

[Hosted push 51993976398](https://github.com/dominicus9708/DSD_Method_Family/actions/runs/51993976398) FAILED solely on a redundant tactic after `simp [res] at hres` had already closed its goal (line 356, no goals to be solved). No earlier two Fin proof errors or lint warnings in this log. Removed the superfluous `exact hres` without touching any theorem statements. Rerun required; preserve both failed runs.

## Third execution — actual hosted kernel PASS

Tested commit 8012e3d5d7503ed8e5a77e8c48a1c37991c74967: [push 51994343299](https://github.com/dominicus9708/DSD_Method_Family/actions/runs/51994343299), [PR 51994353431](https://github.com/dominicus9708/DSD_Method_Family/actions/runs/51994353431) both SUCCESS. Full lake build, 8 independent warningAsError modules and 182 registered reports in both. Two job logs exact report match; prior 140 unchanged, new 42 exact names, no nonstandard axiom dependencies (new 1 none, 1 propext, 1 propext+Quot.sound, 39 all three allowed). Exact reports and result JSON in evidence. Artifact metadata/digests fetched; local ZIP access HTTP 503 so ZIP bytes not independently checked. Prior failures archived. Claude independent review remains pending; no general ZFC proof or full paper certification.
