# META03 pilot — bounded semantic differential and Plausible diagnostic

Status: Python projection pilot PASS; Plausible execution awaiting hosted CI. Not a paper correction, not a full formal model, not a new registered proof.

The predicates are based on the pinned public DSDFormal/Formation.lean (psi/admitted/soundV) and DSDFormal/Property.lean (defined/applicationSound/dependencySound). Two configurations and one candidate channel, one material/quantity/role, optional assignment and the two values 0,1 are enumerated under the projected soundV condition. Psi and active are atomic here, not full formation semantics. This distinction matters: with a one-configuration witness, dropping a local active/Psi conjunct can be masked by soundV; the second configuration supplies the required globally active configuration without requiring that the candidate's configuration be active. 120 bounded admissible projection cases, 8 admitted; 6 deliberately wrong predicates each have a concrete disagreement. The PAS projection checks 6 sound cases: defined implies both, converse fails, strengthened premise omits the valid defined-zero case, contradictory premise has no witnesses. No actual source theorem is contradicted. A true weaker theorem can miss a domain; record premise-coverage loss separately.

Two effective Python hash seeds 1/123 byte-identical. Plausible is already a pinned inherited dependency (77e08eddc486491d7b9e470926b3dbe50319451a). Inspected the exact pinned README, Testable.lean and upstream Tactic tests. The proof tactic may admit when no counterexample is found; the pilot uses only guarded diagnostic #eval commands, not that proof tactic. Explicit seed and 1024 examples; expected counterexample vs no counterexample distinguished. A failed search is not proof. No new dependency/version upgrade or private manuscript transmitted.

```sh
p=DSD_Audit/audits/formal_proof/verification_program/runs/20270101_META03_PILOT
python3 -I "$p/run_semantic_pilot.py" --repo . --out /tmp/meta03_pilot.json
cmp "$p/META03_PILOT_RESULT.json" /tmp/meta03_pilot.json
# Lean, only with the existing pinned Lake environment:
cd DSD_Audit/audits/formal_proof/lean_verification
lake env lean -DwarningAsError=true ../verification_program/runs/20270101_META03_PILOT/PlausiblePilot.lean
```
