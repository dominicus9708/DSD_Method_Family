# VP06 — independent finite staged comparison controls (B05.1)

2026-12-27 KST. CHECKED_FINITE_FRAGMENT / CLAUDE_REVIEW_PENDING.
Input author-supplied EN V2 SHA256 9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7 checked at runtime.
Source Def 6.15 (S1–S8), Thm 6.16, supporting controls for 6.17–6.19.
Python 3.12.16 standard library only; two isolated invocations byte-identical. Script SHA256 4031424b93c5404a798889757fa50e64454d01b5a52c365c8d55d93183b9f338; result SHA256 4d4ff1b588c2e749ccd86c6393716015560fd2c24edad92e11bb4219799954b8.

## Design and results
Shared base support {s0,s1}, empty material signature, singleton material/config/kind, one or two expressions, pointed V={0,1}, two role labels, no negligible-size declaration, term space F3. All controls check primitive coordinate I,II,III,V, derive psi and admitted five-coordinate channel sets (represented as value,role since config/material/kind are singleton), and require term domain exactly admitted channels. Enumerate all expression and role permutations, all 27 functions J:F3→F3 (including non-linear and non-bijective), explicitly check linearity and bijectivity at S8. Exactly two linear automorphisms. Pointed value maps and other carrier bijections uniquely identity for chosen carriers.
An I_k tuple is added only when all S1..S(k+1) passed on that same tuple. S4/S5 use actual computed data, not hardcoded stage counts. Source and target model primitives declared separately through the model constructor. Full ZFC encoding and general Lean result are not claimed.

| Case | |I0|,...,|I7| | first obstruction |
|---|---|---|
| anchor difference | 0,0,0,0,0,0,0,0 | 0 |
| expression-describability difference | 54,0,0,0,0,0,0,0 | 1 |
| restriction relation difference (2 expressions) | 108,108,0,0,0,0,0,0 | 2 |
| boundary predicate difference | 54,54,54,0,0,0,0,0 | 3 |
| assigned value 1 vs 0 | 54,54,54,54,54,0,0,0 | 5 |
| role difference | 54,54,54,54,54,54,0,0 | 6 |
| component terms (1,1) vs (1,2) | 54,54,54,54,54,54,54,0 | 7 |
| strict positive control | 54,54,54,54,54,54,54,2 | undefined |

Both directions checked for all eight pairs (16 comparisons). Exact nested sets, I3=I4, J-independence at all stages 0–6 verified; every earlier stage has either all 27 term functions for a given reindexing or none. For b=7, compare all role permutations and all term functions: source two equal terms, target distinct, no compatible isomorphism. This is a finite F3 analogue of Claude’s real-field B03 candidate, not a replacement or proof of the intended Lean b=7 witness. Symmetry and closure-stage exclusion are finite controls, not their general B05.2/B06 proofs.

## Reproduction
At repository root with exact author V2 TeX:
```sh
python3 -I DSD_Audit/audits/formal_proof/verification_program/runs/20261227_VP06/verify_stage_comparison.py --source /path/to/FAS_EN_EDITORIAL_V2.tex --output /tmp/VP06_RESULT.json
cmp /tmp/VP06_RESULT.json DSD_Audit/audits/formal_proof/verification_program/runs/20261227_VP06/VP06_RESULT.json
```
No PC runner needed. V2/main unchanged. B05.1 Lean candidate 6d19ca3be9967ad691b198eff4b99c1332d7f918 tracked separately.
