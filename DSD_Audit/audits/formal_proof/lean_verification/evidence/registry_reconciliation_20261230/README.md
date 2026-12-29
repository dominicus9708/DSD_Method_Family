# A registry reconciliation — 2026-12-30 KST

Status: **PASS_INVENTORY_ONLY / PROVISIONAL_SOURCE_CORRESPONDENCE / independent Claude review OPEN**.

The 533-row B102 strict dual-CI dependency report is the immutable input. There are 533 unique registered declaration names: 522 formation-workstream entries (including L03c and the cross-paper P53 bridge), and 11 specifically in the Property namespace. This is a distinction by registered name, not a claim that all 522 are distinct FAS paper theorems. C/F/H and other grades describe statement correspondence, not proof of ZFC set-code equivalence.

Three early A records were readable at the exact historical refs in A_REVERSE_DELTA.json, but not at the latest audit branch ref (404 also at B13 and VP11 before B102/B103). The copies here preserve the already existing historical content; original pinned refs are retained. No old commit/history is rewritten. A_CORRESPONDENCE_DRAFT.md matches the originally reported c23dde74… hash; A_SOURCE_LEAN_CORRESPONDENCE.md is the distinct Notion snapshot, 6f5a6443…; A_ADDENDUM_B02_B023.md is the exact archived 26-row draft. Hashes in delta file and result.

Mechanical reconciliation:
- exact name, order, and standard-axiom dependency match for the first 182+26=208 historical declaration rows;
- 80 historical reverse locators, 59 initially linked, 21 initially unlinked; 20 proposed additional locator links now point to 48 resolved, registered representative declaration references;
- Corollary 7.2 remains direct Lean-locator OPEN (VP10/VP11 are separate, derived ZFC-calculus work; source fidelity and independent kernel formalization are unresolved);
- 79/80 candidate linked, conditional on source-review acceptance. The 59 historical links and later source grades are not re-adjudicated by a name checker. A source link can be partial or explanatory. No claim of 79 full theorem proofs.
- positive baseline passes, seven negative controls rejected, two ordinary Python processes with PYTHONHASHSEED=1 and 123 produce byte-identical result. The actual proof checker remains Lean CI; this program is inventory bookkeeping.

## Run from lean_verification

```bash
PYTHONHASHSEED=1 python3 evidence/registry_reconciliation_20261230/reconcile_registry.py
PYTHONHASHSEED=123 python3 evidence/registry_reconciliation_20261230/reconcile_registry.py --out /tmp/dsd-registry-replay.json
cmp evidence/registry_reconciliation_20261230/A_REGISTRY_RECONCILIATION_RESULT.json /tmp/dsd-registry-replay.json
python3 -I evidence/registry_reconciliation_20261230/test_reconcile_registry.py
```

Input defaults: ../B102_c8572eb9_dependencies.txt relative to this directory; archived A_CORRESPONDENCE_DRAFT.md, A_ADDENDUM_B02_B023.md and A_REVERSE_DELTA.json in this directory. Output defaults: A_REGISTRY_RECONCILIATION_RESULT.json and A_REGISTRY_NEGATIVE_CONTROLS.json in this directory. Override with --report, --base, --addendum, --delta, --out where applicable. This package deliberately freezes B102 rather than treating a later report as the same input.

V2 EN/KR, main and public edition unchanged. No change to any original theorem, no upgrade of independent source/grade status. Claude can review the 20 explicitly listed reverse locator proposals and the remaining scope qualifications.
