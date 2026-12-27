# VP07 — finite transport checks for B05.2 (2026-12-28 KST)
Independent finite model, not a Lean proof or a general proof. Input Lean source pinned to candidate commit 698a56db20d4d175d88bca1abdb14e3df4d9ff93, SHA-256 863997c3c07e139bd5694e914d791a689eb98a0f76cf1c663ee2f2d8b86f8f54. The source is used only as a provenance hash, not executed by this Python checker.

From the verification-program checkout, with the separate Lean checkout at the pinned commit:
```bash
cd DSD_Audit/audits/formal_proof/verification_program/runs/20261228_VP07/
python3 -I verify_stage_transport.py --source /path/to/lean-checkout/DSD_Audit/audits/formal_proof/lean_verification/DSDFormal/FormationB052.lean --output VP07_REPLAY.json
cmp VP07_RESULT.json VP07_REPLAY.json
```
Replace /path/to/lean-checkout with the actual checkout directory. Output was produced twice with byte-identical results (SHA-256 dfe03349e1a208b8d15ff8e1deaf9da556000ccf9c8465f2602a98e6056eb370). Python checker SHA-256 42d1ec63d6e6ed69eed6fdd0824c2b80a6a12ae444abb4f2fe7c684a64ca51c1.
- 11 scenario pairs, 27 arbitrary F3 term maps, pointed fibres of cardinalities 2 and 3.
- Actual reverse witness membership 18,800 and actual strict-conjugate witness membership 18,800; all asserted, including both directions and every stage.
- First branch tested: 0,1,2,3,5,6,7, none. Stage 4 not targeted as an independent obstruction: class follows from the stage-3 transport conditions in the formal model.
- Finite toy scope only. No claim that those checks cover arbitrary types/fields or replace Lean; no raw witness equality claim before stage 7.
