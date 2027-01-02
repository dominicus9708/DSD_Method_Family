# L00 proof-obligation ledger
Status: bootstrap/pre-registration; all listed kernel claims initially UNRUN. A source-faithful translation review and positive/negative controls are independent gates. Source = FAS P13 / PAS EN P53 (see README). IDs are stable; future patches append evidence rather than overwriting failures.

| ID | Manuscript target | Initial code or next operation | Scope |
|---|---|---|---|
| F01 | §2.2, Def 2.1–2.4; Axioms I–III,V | Premodel, soundI/V; encode material signatures, partial anchors, identity restrictions and complete realization inheritance | fragment / rest OPEN |
| F02 | Clause IV, Thm 3.3, 3.6 | closureIV_unique, channel_iff_trace | reduced predicates, source review needed |
| F03 | Axiom V, Prop 5.2–5.5 | undefined_ne_defined, assignment_value_unique; add pointed spaces + negligible threshold and padding-loss counterexample | fragment |
| F04 | Clause VI, Prop 5.6–5.12 | closureVI_unique, channel_defined_zero, role_obstruction, distinct_roles, absent_no_term_domain | fragment; zero supplied as value parameter |
| F05 | Clause VII, Thm 3.3/3.6 | composite_empty, composite_singleton; prove full expansion uniqueness, reduction and sum transport | finite additive fragment |
| F06 | §4.1 Thm 4.5, 4.7 and §4.2 | 4 active-kernel premodels, independent closure expansion, typing-induced dependencies and residual clause independence | OPEN |
| F07 | §6.2–6.20 | carrier/anchor/type preserving maps, identity/composition, embeddings, strict iso, I0… I7 and I3=I4; finite composite transport | OPEN |
| F08 | §7.1–7.4, 3×3/D2, App E | model existence, set-coded ZFC boundary, finite realization and reproducing old finite witnesses; keep optional infinite layer separate | OPEN |
| P01 | P53 §2.1–2.5 | full Stage-VI interface, shared signature, ordered finite dependent products, declared/available/active exact indices; no Stage VII inherited | OPEN; Profile only one active coordinate |
| P02 | P53 §3.1–3.3 PI/PII | empty_prerequisites, defined_implies_both; prove status exhaustivity/disjointness including optional zeros + kind status | fragment |
| P03 | P53 C1, thm:completion-inverse | reduce_complete, complete_reduce; expand from reduced Derived record to entire typed descriptor, exact status and record families | fragment |
| P04 | P53 §4 cm:pi, cm:pii, thm:independence | independence_I_witness, independence_II_witness, no_converse_witness | Unit input, Unit prerequisite, Nat values; lift to original real-valued witnesses and full premodel |
| P05 | P53 §5, §6 | active-index descriptors + optional representation; forward map category, embeddings, strict iso equivalence, inverses; no hidden totality | OPEN |
| P06 | P53 §7 I1–I5 | deps_transport, defined_transport, status_transport, record_transport; build full product bijections, kind status and derive I4=I5 without assuming it | local transport only |
| P07 | P53 §8–11 | trivial extension for every Stage-VI record, unique finite realization, branching/correlation witnesses, 11.1 closure theorem | OPEN |
| P08 | P53 source-translation and release | EN/KR semantic alignment, P53 CI 48318214481 comparison, S01–S04 proof risks; A-core vs B variants; cross-model quantifiers | OPEN |

## Gates / progression
1. L00 bootstrap: compile 22 named fragments, report kernel dependencies, no nonstandard assumptions. Archive actual manifest/log, failure output; no green status before execution.
2. L01 FAS signature exactness; material/anchor predicates and primitive I/II/III/V independently, all four nondegenerate countermodels; preserve original finite test fixtures.
3. L02 FAS IV/VI/VII closure, relative term-space/map uniqueness and primitive reduction including failure witness; status/absence/role identity.
4. L03 FAS maps and full stage comparison, existence, D2/3×3 regressions separately.
5. L04 PAS fixed FAS Stage-VI adapter and P53 A-core active indexing, including missing vs empty carrier and declared vs available. Formalize primitive premodels before core, retained domain semantics, not totalizing undefined to zero.
6. L05 PAS primitive independence including original real witnesses; all status cases, C1 exact primitive and full records and unique completion.
7. L06 PAS maps, strict iso, full staged comparison I4=I5 and branching symmetry, finite realization/correlation witnesses.
8. L07 full source/proof correspondence (including hypotheses, universe/size and ZFC interpretation), independent review, EN/KR and release decisions. No global FPA closure unless every applicable obligation is discharged and reviewed.

For each result record **statement translated → type checks → proof kernel checked → standard dependency audit → source correspondence reviewed → admitted in FPA**. A failure remains visible with the reason. A Lean proof of a narrower theorem never closes a broader manuscript obligation. Python/finite regressions remain separate evidence.

L03c: see L03c_PROOF_OBLIGATIONS.md for 17 independent Claude logical-fragment obligations and evidence/L03C_RESULT.json; 140 registered reports passed in both CI runs. Full source translation and full comparator/witness remain open.
