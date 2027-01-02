# FAS audit — 2026-12-31 KST: 535 declaration inventory and bilingual regression
Status: inventory/grade reconciliation and bounded structural regression PASS; new VP12 draft queued for independent Lean kernel check. No source adoption or publication.

## Results
- Exact 535-row GPT + Claude audit reports match byte-for-byte; B102 533-row prefix exact. A 208-row original name/order/dependency check and 20 proposed reverse links (48 representative references) replayed with prior tool. Cor 7.2 direct Lean link remains open. 535 declarations = 524 formation workstream (incl. L03c bridge) + 11 Property. Not 535 paper theorems.
- Reconstructed row-by-row ledger C153/Cx22/F226/P19/S27/H88 exactly equals prior GPT totals. 394 rows have explicit dependency codes in prior grade tables, cross-checked; all 535 dependency values come directly from the registered report. B11 and B13 original reviews stated aggregate grades only: 30 new provisional row assignments, preserving respective totals, not falsely attributed to old reviews or Claude. All 535 replay matched; grade approval status separately represented. Inferred assignment groups and exact evidence filename retained each row. Existing B08/B081–B13 reviews and 20 candidate source links await Claude; B10–B103 explicitly agreed. 79/80 is a reverse-link proposal count, not a proof-completion ratio.
- Compare frozen English/Korean V2 and exact Prop 6.3 candidate pair. 149 blocks, 76 numbered mathematical environments, 33 proofs, 14 labels, 3 citation calls and same environment sequence, refs and bibliography key sequence. Baseline 179 displayed/647 inline expressions per language; candidate 180/648; all 76 numbered statements match ordered display and within-statement inline math after bounded TeX token normalization; no unmatched mathematical expressions except two reviewed inline-prose differences outside individual statements (zero index written in Korean prose, basis vector name repeated in Korean in proof). Display punctuation (including last cell of aligned/cases) removed only as a sentence-final formatting convention. Does NOT prove full prose translation, parse general TeX, or compile. Hash pins and exact proof replacement separately enforce no other changes. Existing candidate PDFs/compiled logs independently obtained earlier; no manuscript files are posted to public repo.
- Two PYTHONHASHSEED runs (1, 123) produced identical registry and bilingual result bytes. 14 negative controls all rejected. During design, removing the explicitly repeated Korean basis-vector name initially evaded the inline multiset comparison (the two lists became equal); added a specific prose anchor check and reran. This is a checker coverage issue fixed by recurrence control, not a manuscript defect.
- VP12 draft: generic finite-list membership introduction, positive and negative bounded quantifier equivalences, membership distinction, singleton subset and family characterization using explicit empty/adjunction/extensionality hypotheses. The draft is isolated outside active DSDFormal.lean/Audit.lean and an independent workflow gates its eight report names. Not evidence of Cor 7.2 full FOL/ZFC source equivalence, HF diagram induction or expansion of 333-existential proof certificate; no increment to active 535 count. If CI passes, only those generic typed semantic lemmas count. Claude VP11 source/macro review is still independent.

## Reproduction
Run in DSD_Audit/audits/formal_proof/lean_verification/evidence/registry_reconciliation_20261231/ with Python 3, a Git clone containing the referenced commits, and private author-supplied TeX inputs. Historical originals pulled by exact commits. TEX_DIR is a folder containing FAS_{EN,KR}_EDITORIAL_V2.tex and FAS_{EN,KR}_R01_PROP63_CANDIDATE.tex. No need to post private manuscripts.

```sh
python3 prepare_inputs.py --repo /path/to/DSD_Method_Family --out ./inputs
PYTHONHASHSEED=1 python3 compile_registry.py --input ./inputs --out REGISTRY_535_REPLAY.json
cmp REGISTRY_535.json REGISTRY_535_REPLAY.json
DECISION=../registry_reconciliation_20261230/FAS_R01_EDITORIAL_CANDIDATES_CURRENT.md
TEX_DIR=/path/to/author-provided-tex
PYTHONHASHSEED=1 python3 check_bilingual.py --inputs "$TEX_DIR" --decision "$DECISION" --out BILINGUAL_REPLAY.json
cmp BILINGUAL_RESULT.json BILINGUAL_REPLAY.json
python3 run_negative_controls.py --registry ./inputs --inputs "$TEX_DIR" --decision "$DECISION" --out NEGATIVE_REPLAY.json
```

Frozen V2/main/public paper unchanged. Claude source and grade review and Cor 7.2 source correspondence remain open.

