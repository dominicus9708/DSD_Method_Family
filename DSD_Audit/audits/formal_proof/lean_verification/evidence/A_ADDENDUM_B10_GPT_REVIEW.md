# B10/B10D GPT independent source/grade review

Date 2026-12-29 KST. Tested commit `125f62ea93d912f6eb4a4c37d0ac9fcb9aa6a192` (Claude bundle 6 imported unchanged). Frozen V2 EN SHA256 `9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7`; KR `0d1e71bf16b16b71c0c78af10af11847733d4e68034e677c3e596b2009641da3`. Read both source statements and proof text, B10/B10D, B12 actual record representation, B02 FixedInput, L01 inherited records and prior grade definitions. This is typed-fragment source correspondence, not a ZFC-to-Lean equivalence.

## Kernel gate

Push 52524430281 (job 162501778114), PR 52524624483 (job 162502436784), both completed success. 27 strict modules, 518 registered reports, only Lean standard dependencies (no Lean warnings; GitHub Actions Node.js deprecation warning separately). Normalized exact 518-line dependency text extracted from both actual job logs, identical to each other and to Claude's submitted B10_518_audit.log. First 475 lines exactly equal the prior B13 report. SHA256 `46370028a62f9f6af30e105cc869a8155f234fdea0259e2041ee8671b717a262`. Report is derived from job log lines, not claimed to be a fresh local Lean run.

## Source correspondence

- **Thm 7.1:** complete typed singleton construction for arbitrary field and inhabited support type, zero vector space, exact one admitted channel, finite families and their zero composites, I/II/III/V and IV/VI/VII verified on actual full expansion. Base beyond its support, universe-level set codes and exact ZFC semantics remain outside the typed fragment. The existence theorem is F; concrete witness facts C and auxiliary lemmas H. Does not prove Cor 7.2.
- **Thm 7.3:** arbitrary finite material/quantity/role types, arbitrary anchored material record, pointed values (not required finite), partial assignment and typed role seed. Expressions/configurations are Set M (each carries its subset index); same global material interpretation yields induced L01.inducedRel/inducedAnn on subsets. The typed role seed is automatically finite given the finite key sorts; admitted-channel finiteness follows by injection into that key type, even if V and W are infinite. Exact channel condition on the actual standard model and Finsupp basis/sum match the proof. The existential wrapper does not itself explicitly state the basis equation or every finiteness conjunct, but its specified construction uses stdFixed and stdTerm and these claims are established separately for the same witness. F classification (not literal ZFC realization). Cor 7.4's final arbitrary finite assignment/role sentence is additionally linked to Thm 7.3, while its n and non-isomorphism claims are already linked to B03/B04. No extra locator count from this enrichment.
- **Thm 6.17(i):** direct determination of the newly added Stage 4/6 fields and Stage 7 term/family/composite fields, using canonical closure of actual full expansions. Earlier stage equality supplies the retained prefix, not independently asserted by the three new declarations. Stage 7 uses equal primitive base/common W and module and common candidate-level J; every T extends to a J using zero outside admitted channels (the displayed partial terms still use None, not zero). Under same primitive base and same T on admitted domain, common J is available. The extra Stage 5 result is about derived graphs, not about the supplied size data. General typed corresponding fragments, not unrestricted whole-record equality or arbitrary carrier reindex.
- **Def 6.1:** descriptor reuses B12 Stage-7 record. B12 contains the typed analogues of source fields (and redundant Psi, activeStar, local graphs); this is not a literal equality of set-coded tuples. Full candidate configuration carrier is retained, as expressly required. The `descriptor_components` theorem lists nine projections, not every source component. Its P grade refers solely to this declaration, not a finding that the descriptor definition omits those other fields. Earlier extraction theorems and definitions support those additional projections, and closure uniqueness gives the H descriptor_unique lemma. Where a literal descriptor projection/equivalence or complete record equality is required, keep a distinct proof obligation rather than redesigning the original axiom system.

## Independent grade ledger: 43 appended declarations

Grades follow A_CORRESPONDENCE_DRAFT (C concrete witness; F general typed fragment; P partial; H auxiliary). Dependence: — none, p propext, C Classical.choice, Q Quot.sound. All are allowed. Claude proposed C11/F19/H13; GPT C11/F18/P1/H13. This is a conservative declaration-level difference, not a kernel fault. Specific helper classifications are explicit below; splitting or combining lemmas cannot increase source locator coverage by itself.

| Declaration | V2 locator | GPT grade | Standard dependencies | Source assessment |
| --- | --- | --- | --- | --- |
| `B10.one_no_negligible` | Thm 7.1 | C | pCQ | Empty negligible-kind selection exactly as constructed. |
| `B10.one_anchor_domain` | Thm 7.1 | C | pQ | Unique material domain is the singleton. |
| `B10.one_psi` | Thm 7.1 | C | — | Actual identity restriction and realization witness. |
| `B10.one_active_star` | Thm 7.1 | C | — | Each material item belongs to the active union in the singleton witness. |
| `B10.one_preserves` | Thm 7.1 proof | H | Q | Anchor preservation lemma, used for II and III. |
| `B10.one_primitive_core` | Thm 7.1 | C | Q | All four primitive axioms of the chosen witness. |
| `B10.one_admitted_exact` | Thm 7.1 | C | — | Exact unique channel, no extra channels. |
| `B10.one_admitted_unique` | Thm 7.1 proof | H | — | Subtype equality corollary of the exact channel lemma. |
| `B10.one_full_model` | Thm 7.1 | C | pCQ | Actual primitive core and closure rules. |
| `B10.one_closure_exact` | Thm 7.1 | C | pCQ | Actual closure sets and singleton channel; no surrogate flags. |
| `B10.one_families_exact` | Thm 7.1 | C | pCQ | All finite families are empty or singleton. |
| `B10.one_composites` | Thm 7.1 | C | pCQ | Both actual composites zero. |
| `B10.one_formation_finite` | Def 2.3; Thm 7.1 proof | H | pCQ | Additional finite carrier check; not the main 7.1 existence assertion. |
| `B10.one_zero_space` | Thm 7.1 | C | pCQ | Zero vector space for arbitrary field; rank zero. |
| `B10.thm_7_1` | Thm 7.1 | F | pCQ | Arbitrary typed field and inhabited support; existential actual FullExpansion; set coding separate. |
| `B10.anch_domain` | Thm 7.3 | F | pCQ | Exact restricted material-domain equality, not merely preservation. |
| `B10.std_no_negligible` | Thm 7.3 | F | pCQ | All negligible sizes absent. |
| `B10.std_active` | Thm 7.3 | F | pCQ | Activity exactly subset membership. |
| `B10.anch_preserves` | Thm 7.3 proof | H | pCQ | Helper for primitive Axioms II/III. |
| `B10.std_psi` | Thm 7.3 | F | pCQ | Identity/self realization witnesses for every subset. |
| `B10.std_active_star` | Thm 7.3 proof | H | pCQ | Pointwise witness; whole activeStar equality in std_closure_exact. |
| `B10.std_assign_domain` | Thm 7.3 | F | pCQ | Exact supplied assignment domain via Option. |
| `B10.std_primitive_core` | Thm 7.3 | F | pCQ | All four primitive axioms, inherited record interpretation. |
| `B10.std_admitted_exact` | Thm 7.3 | F | pCQ | Exact admitted channel iff typed role seed and supplied value. |
| `B10.std_admitted_mk` | Thm 7.3 proof | H | pCQ | Construction direction of std_admitted_exact. |
| `B10.channelKey_injective` | Thm 7.3 proof | H | pCQ | Injection used for finite channel proof, even for infinite V. |
| `B10.std_formation_finite` | Thm 7.3; Def 2.3 | F | pCQ | All formation sorts required finite; neither V nor W assumed finite. |
| `B10.std_term_basis` | Thm 7.3 | F | pCQ | Actual Finsupp basis vector. |
| `B10.std_term_injective` | Thm 7.3 proof | H | pCQ | Derived injectivity, not a distinct source assertion. |
| `B10.std_composite` | Thm 7.3 | F | pCQ | Actual full expansion composite sum. |
| `B10.std_closure_exact` | Thm 7.3 | F | pCQ | Actual Psi/DesCfg/activeStar/assignment/channel records. |
| `B10.thm_7_3` | Thm 7.3; Cor 7.4 final sentence | F | pCQ | Arbitrary finite typed seed realization; existential T not explicitly tied to basis inside wrapper, separate stdTerm/std_term_basis/finite facts on same witness. |
| `B10D.psi_congr` | Thm 6.17(i) proof | H | pQ | Psi congruence helper. |
| `B10D.stage_four_determined` | Thm 6.17(i) | F | pCQ | All five newly added closure fields agree, common typed carriers, exact dependency assumptions; prefix equality not bundled. |
| `B10D.stage_five_determined` | Def 2.4; Thm 6.17(i) support | F | pCQ | All four assignment-derived fields; supplied sizes not concluded since source treats them as supplied. |
| `B10D.stage_six_determined` | Thm 6.17(i) | F | pCQ | Role and all three newly added closure fields agree; common typed carriers; prefix equality not bundled. |
| `B10D.lift_sum` | Thm 6.17(i) proof | H | pCQ | Transport sum between raw/admitted families. |
| `B10D.stage_seven_determined` | Thm 6.17(i) | F | pCQ | Actual term, family domain and partial composites agree; common term space/module and shared candidate-level J; preceding premodel equality. |
| `B10D.term_is_restriction` | Thm 6.17(i) proof | H | pCQ | Candidate map extension exists; no original separate assertion. |
| `B10D.descriptor_carriers` | Def 6.1 | F | pCQ | Full carrier retention, including non-describable configurations, explicitly five types. |
| `B10D.descriptor_desc_iff` | Def 6.1; Clause IV | H | pCQ | Supportive derived predicate fact; not a separate full descriptor assertion. |
| `B10D.descriptor_components` | Def 6.1 | P | pCQ | Nine projections only (including W and family domain); complete extraction is in B12 + descriptor definition, not this theorem alone. |
| `B10D.descriptor_unique` | Def 6.1; Thm 3.3 | H | pCQ | Function of input and T via earlier full-expansion uniqueness; not a new independent assertion of Def 6.1. |

## Reverse ledger and remaining work

- B10 adds link candidates for Def 6.1, Thm 7.1, Thm 7.3; Thm 6.17 was linked already and Cor 7.4 now has its third clause supported in the typed representation. Prior 4 remark candidate links remain subject to independent acceptance. Thus from prior 80 aggregate locators / 8 unlinked, accepting four remarks and three new B10 links yields 80/1 (Cor 7.2), not 79 fully proved theorems. Any B10 link is now GPT-reviewed on the typed-fragment level, but the joint ledger should reflect Claude's independent B081-B13 source/grade review separately.
- Provisional cumulative (prior GPT B13 classification): C153 / Cx22 / F219 / P19 / S27 / H78 = 518. Claude's grade proposal differs by one F/P (C153/Cx22/F220/P18/S27/H78).
- No new V2 logical counterexample found. Do not confuse formal correspondence or helper count with proof of every manuscript statement. Remaining: independent Claude coverage review B081-B13, VP10/VP11 replay and source/derived-rule soundness with Cor 7.2, exact ZFC encoding or independent proof-kernel derivation if demanded, outstanding author/editorial decisions. Record the already known Prop 6.3 source-proof clarification and other nonblocking editorial candidates separately; no manuscript edits by this run.

V2 EN/KR, main, and public edition unchanged.
