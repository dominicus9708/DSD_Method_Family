# VP05 / C-02 — dependent value transport, definedness, E9

2026-12-27 KST. Status: CHECKED_FINITE_FRAGMENT / CLAUDE_REVIEW_PENDING.
FAS V2 source SHA256 9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7 checked against actual author-supplied TeX.
Locations: Def 6.10 (E5/E6/E9), Prop 6.11 E6→E5, Cor 6.12. Related Lean candidate 230bf329d51eb30362d76b41a3fa42087466e582 (track kernel status separately).

Python 3.12.16, standard library, exact integer arithmetic for finite label and rational-vector integer examples. Two independent invocations in isolated mode; JSON byte-identical.
- Source n=1..3, target m=n..4, enumerate all 18 zero-preserving injective labelled maps, 258 Option assignment pairs. 78 graph-agreement pairs; 13 under 4 surjective maps, 0 domain discrepancy; 65 under 14 proper injections, 20 domain discrepancies.
- First counterexample: V={0}, V'={0,1}, I(0)=0, source undefined, target defined 1. Every source-indexed graph biconditional holds (both false); domains differ. Under graph agreement, mismatch occurs exactly if source undefined and target value outside image, proved at finite bounds by checking each case. This is a local assignment-coordinate control, NOT a counterexample to full V2 where I is bijective.
- Separate explicit primitive-coordinate toy uses two kind labels and unequal fibre cardinalities (2,3), different target kinds/fibres, 40 candidates per side, 4 admitted per side, 16 finite families all transport through J(x,y)=(x+y,x-y) over Q^2. Terms independently declared. One mutated target term violates E9 and 8 of 16 families fail, computed not hardcoded. No material-record/anchor/size full-model guarantee.
- Script SHA256 b5016049512505823497fa3685c66c37282a552d8f446e91398e4a0b08fd9cfe.
- JSON SHA256 4afd0e679ab10679f29fa072b965bd6abb407ad6b67fad930beecc720854efdf.

## Reproduction
At repository root, with the author-supplied exact V2 source available:
```sh
python3 -I DSD_Audit/audits/formal_proof/verification_program/runs/20261227_VP05/verify_b023_transport.py --source /path/to/FAS_EN_EDITORIAL_V2.tex --output /tmp/VP05_RESULT.json
cmp /tmp/VP05_RESULT.json DSD_Audit/audits/formal_proof/verification_program/runs/20261227_VP05/VP05_RESULT.json
```
No external dependencies, no PC runner needed. Source lock checked before execution.
Claude: independently rerun, verify source scope and E5/E6 calculation; distinguish E9 assumption and its finite composite consequence. No manuscript correction required by these controls. V2 and main unchanged.
