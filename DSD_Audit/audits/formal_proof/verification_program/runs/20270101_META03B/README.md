# META03B: source-facing semantic checks and type snapshot candidate

Previous run 53014717463: recorded job PASS, pinned Lean build PASS, actual strict 535 + frozen source gate PASS. Plausible final true implication failed with `Gave up after failing to generate values that fulfill the preconditions 250 times`; the job failed. Preserve original run/file. No proof failed in the 535, no counterexample to the true formula was reported. V2 eliminates discarded conditional samples by total Boolean formulas, keeps false controls, repeats true control with two seeds and exhaustively counts the tiny antecedent. Still a diagnostic, not proof.

New type capture serializes elaborated kernel Expr tree (tag, bound index, binder name/info, universe, constant name, literals, projection, etc.; ignores mdata/cached let nonDep). No type pretty-print compression. Includes 535 registered theorem types + 15 selected core definition bodies to catch changes behind unchanged theorem names/types. The first snapshot is a review candidate, not automatically promoted: both current project source and frozen Audit inventory remain separately gated. It is not a normalized semantic equality or full dependency-body closure; equivalent syntax may differ, and unchanged types do not guarantee unchanged meaning after changes to other definitions. Never replace independent manifest review with candidate-derived baseline. No changes to official 535, 101 separate VP roots, official manuscripts, main or public release.

Local generate only (Lean absent); hosted shadow executes source snapshot twice, compares fingerprints, runs eight synthetic log controls, then separate claim bridge and Plausible diagnostics. All pending until actual CI. For independent replay from repo root:

```sh
p=DSD_Audit/audits/formal_proof/verification_program/runs/20270101_META03B
python3 -I "$p/type_snapshot.py" generate --repo . --out /tmp/DSDMetaTypeSnapshot.lean
(cd DSD_Audit/audits/formal_proof/lean_verification && lake env lean -DwarningAsError=true /tmp/DSDMetaTypeSnapshot.lean) > /tmp/dsd_types.log
python3 -I "$p/type_snapshot.py" capture --log /tmp/dsd_types.log --out /tmp/dsd_snapshot.json
python3 -I "$p/type_snapshot.py" controls --log /tmp/dsd_types.log --out /tmp/dsd_controls.json
```
