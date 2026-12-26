# VP02 — P53 fixed Stage-VI binding / P23 finite adapter regression

Date 2026-12-27 KST. D-stage, B01 downstream negative-control preparation. P53 §2.1 fixes the complete Stage-VI formation record; post-VI W, T, finite families and Comp are not coordinates. FAS editorial V2 §2.3, §7.5: restriction record can differ while admitted output agrees. P23 original script is a restricted finite integer-valued constructor, not general ZFC or real-valued V2 full witness.

Inputs locked: P23 adapter Git blob b5143e4b08edc4820a494894a736fde6590b25ff, SHA-256 fc896591c59aedec42555e4f8eb113865d9eafc08b247e1be2f1c1edf8876582 at 8b38ff8720201b51b7e5ce63d87d09d0ce0d948c / 2f5520e3b325afea45d15295547c54ae3c42fe6b. Its existing result replayed on Python 3.12.16: 29 positives, 26 expected negatives; byte-equivalent repository Git blob c5b25de2c9f4047c2fa8ae8b6aafd761d29f0848 (SHA-256 a514c3a57bbc64fd18d02411abde3f88ee4d5a642582757322d523fef3504c).

Finding: legacy complete() binds fingerprint(s.primitive). The implementation's canonical() preserves tuple order even for tuple encodings of sets and maps. Reorder alone is accepted by build() and has identical set-valued mathematical coordinates, yet old bound property is rejected. This is a representation-dependent false negative if the intention is extensional Stage-VI identity, not a mathematical counterexample to P53. If order is an intentionally required serialization policy, explicitly declare that separate policy instead. The legacy original is preserved.

Candidate wrapper: validate raw derived record first; normalize only schema-known unordered material/expression/configuration/quantity carrier and anchor/assignment graph encodings; preserve ordered profile structure. Retain exact normalized primitive in binding, compare exact equality before invoking legacy complete with valid canonicalized record. SHA-256 remains an evidence/lookup field, not proof of logical equality. No silent rebinding of the wrong property input. Canonical source is unique relative to this limited grammar and deterministic build; not an arbitrary set or isomorphism decision procedure.

Results (actual run, deterministic byte-identical replay): 48 carrier/anchor enumeration cases, legacy incorrectly rejects 47, candidate accepts all 48; eight quantity/assignment-order cases all pass. Restriction-only change (same channels, inherited carriers, singleton term/composite, trace 2 vs 1) rejected by both. Derived tamper, duplicate map key, erroneous cross-bind rejected. Term-map change stays outside Stage VI. Ordered profile preserved. Full Stage-VI adapter for general real-valued V2 syntax and independent Claude review remain OPEN. No original script, source paper, or main modification.

Reproduce from repository root (Python 3.10+; tested 3.12.16):
```powershell
python DSD_Audit/audits/formal_proof/verification_program/runs/20261227_VP02/verify_p53_adapter_boundary.py --output DSD_Audit/audits/formal_proof/verification_program/runs/20261227_VP02/VP02_RESULT_REPLAY.json
```
Python result SHA-256 aa905f04c724e071c13d443401c223b0628d142428b7d7a185c089aa38432c8b; script SHA-256 a0303cbf997c67f93269b9826114d78869ec80818ed71a46c956a7a622b86603.

## VP02 revision 2 — exact runtime typing

A second falsification test exposed Python integer/boolean aliasing: the P23 build accepts a boolean-coded 0 in the integer carrier, assignment and distinguished zero; its primitive equality and channels compare equal to the genuine integer record, while the fingerprint differs. A forged derived channel containing False rather than 0 also passes legacy valid_stage because Python dataclass/tuple equality equates them. This is an implementation type-validation gap, not a paper theorem counterexample. The first wrapper did not explicitly type-check the record (although the subsequent old fingerprint gate rejects the changed primitive); do not rely on that gate for type correctness.

Revision 2 adds recursive exact runtime type validation for the declared P23 StageVI and nested FormationInput dataclass grammar before normalization/equality and derived closure validation. It rejects both primitive and derived bool-as-int cases; no runtime numeric coercion. Preserves all previous 48+8 cases and negative controls, and does not extend to general property runtime typing or arbitrary ℝ/ZFC. Two executions byte-identical. V2 script/result are new filenames; first run and legacy remain unchanged.

```powershell
python DSD_Audit/audits/formal_proof/verification_program/runs/20261227_VP02/verify_p53_adapter_boundary_v2.py --output DSD_Audit/audits/formal_proof/verification_program/runs/20261227_VP02/VP02_RESULT_V2_REPLAY.json
```
V2 result SHA-256 822f2a08ec8d950332a48410651b36f4e0e43cd7d93e514284347354a1f89754; script SHA-256 ffe166417d5d4afddf7c4a747aaed8a8a55a57516700a6aa2c61651773b1a9b4.

## Retained P53 A-core comparison replay

Ran original verify_p53_active_comparisons.py, Git blob d782a7510a61531398bb05c188cfc92e1f4167bd, against exact P53 A-working TeX blob e863eeced17c4a5a8a21f75432d5aedf51879ffd (both locally git-hash-object matched). Python 3.12.16. 36 models, 1,296 ordered pairs, 46,656 ordered triples; 66 strict, 1,092 Stage-3 branches, 138 Stage-4 branches. I4=I5, symmetry/transitivity, indexed-label negative control and zero-prerequisite guard pass; agrees with P53_INDEXED_COMPARISON_EVIDENCE_LEDGER.json blob 4605dbc73d1cf9651ae859e999b93d14b83838b9. P53_REPLAY_RESULT.json SHA-256 aefa705a68c6f25966890a85515fd358361345874317ff3965eac16e18445308. This is independent from the VP02 adapter regression and does not certify full P53 or the present property paper.
