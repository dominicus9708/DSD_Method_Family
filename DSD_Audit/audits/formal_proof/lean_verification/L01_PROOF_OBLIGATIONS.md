# FPA-L01 — Formation primitive constraints and independence
Date 2026-12-25 KST. FAS P13 2026-11-09 project PDF SHA-256 ce7cf295a1581154a4d5d2d125affbd6ffc1041f34c9687711fcebd5b8240bec. Source §2.2 p.4–5, §3 p.7–8, §4.1–4.3 p.9–12. L00 preserved with exact manifest and dependency report.
Status at registration: 28 new theorem declarations; kernel run pending. Total registered 50; no claim of full FPA or source-equivalence.

| Source | Lean result / scope |
|---|---|
| §2.2 and Prop. 4.6(a) | AnchorPreserves defined as partial-map identity after restricting to target domain, not as a tautological inclusion. anchor_preserves_iff and anchor_identity_forces_domain prove exact pointwise inheritance and inclusion. Option anchor's domain is material, active_exact requires agreement with L00 active predicate. |
| Prop. 4.6(b) | MaterialSignature and one global interpretation with arbitrary typed index families of material arguments and fixed external codomains. induced_relation_inherits / induced_annotation_inherits prove retained records agree by construction. Not a set-theoretic universe interpretation. |
| Prop. 4.6(c) | L00 assignment_value_unique and regime-global partial map; no independent local assignment field. |
| Axioms I, II, III, V | I/V retained from L00; II independent restriction-anchor, target-admission and identity relations; III independent realization anchor, whose inclusion follows from domain exactness. All six residuals are evaluated on premodel, not restricted to primitiveCore. |
| Thm. 4.5, countermodels 4.1–4.4 | primitive_I_only, primitive_II_only, primitive_III_only, primitive_V_only check target false / other three true; seed admitted for all. |
| Thm. 4.7 | residual_truth_table and six_residual_independent, six witnesses with one residual false, other five true, seed admitted. positive_core establishes simultaneous satisfaction. |
| Lemmas 4.10, 4.13 | restriction_chain_two, restriction_then_realize, domain inheritance. Full finite-chain induction and nontransitivity witness §4.12 remain for L02 extension. |
| Nondegenerate kernel | psi_exact, active_union_exact, seed_admitted, admitted_unique, seed_composite; real assignment 1, term map 1. Exact active union {a}, unique operational channel for each scenario, finite singleton composite. |

The witnesses use common carrier Expr={g,x,y}, Config={p,bad}, Material={a,b}, Support={s0,s1}, Unit kind/role, REAL values and terms. Compared with paper's individually added carriers, unused candidates here are inert (empty material, false predicates); this is a deliberate uniform extension and not literal cardinality equality with each printed witness. No negligible-size metadata modeled yet (paper witnesses have empty negligible-kind set), no full reconstruction of base B, arbitrary scalar field, vector-space descriptor or closure expansion theorem yet; generic same-universe typed fragment. Do not call failed-axiom witness a full model. Derived psi/admitted/finite compose exist on all well-typed witnesses, conditional full closure proof L02 remains open. No claim of independence for *every* fixed background signature, no proof of consistency of ZFC.

Next: reconcile kernel outcome; report exact commit/run/theorem dependency counts; positive and negative controls kept. Then L02 full relative closure, finite chain and nontransitivity, pointed zero/negligible conditions, distinct latent primitive vs supplied term-space data.

## Execution result (2026-12-25 KST)
**PASS for this Lean representation** — 28 new + 22 regression theorems, total 50/50 in both push and PR CI. Initial build succeeded but strict naming-lint failed; rename-only correction accepted without lowering gates. See evidence/L01_RESULT.json and raw report. The four individual failures and six individual residual failures together with clean core / exact active union / singleton channel and composite are checked. This is not full paper or all fixed-signature independence; remaining full closure and source correspondence are explicit L02/L07 obligations. Next: complete L02 before advancing to full maps.
