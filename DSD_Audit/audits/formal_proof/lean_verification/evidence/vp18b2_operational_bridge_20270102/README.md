# VP18B2 — operational raw-to-typed bridge (candidate)

This isolated candidate imports VP18B1 and the unchanged Formation, FormationL01 and FormationL02 interfaces. It does not change manuscript text or the formal baseline. A hosted strict Lean run and independent cross-review are required before any proof-pass assertion.

* VP18BOption: six ordered roots, exact graph to dependent Option; none outside domain, some with exact value inside (including genuine zero), restriction identity and domain preservation.
* VP18BCore: seventeen ordered roots; exact pair and tuple relations, operational Premodel/AnchoredPremodel construction, psi/active/assignment/local graph/admission equivalences; raw laws iff existing primitiveCore and full expansion, plus II and III exact restriction/realization identities.
* CoreCodes projects 22 of 55 descriptor fields. Textual field and Tuple4 correspondence is checked against VP16Record and VP18A audit, not a kernel instantiation of VP16/17.
* The material signature, interpretation, size data, field algebra W, component T, derived raw graph/closure labels, finite family and term representation are not discharged as raw transport. Raw V is the primitive assignment-domain inclusion in expanded activeStar, not all derived VP16 AxiomV clauses.
* Finite model controls: 6,912 operational cases, 13,824 candidate channels, 2,304 undefined assignments and 2,304 actual zero assignments; 81 two-material restriction cases, six malformed role row controls. Two hash seeds match byte-for-byte. This is bounded differential evidence, not a general proof or realization of the actual VP17 descriptor.
* Root checker rejects 22 deliberately corrupted logs. Only propext, Classical.choice, Quot.sound are permitted. Original proof counts are unchanged; no promotion, manuscript edit, PAS reopening, or public release.

## Replay (repository root)

```bash
cd DSD_Audit/audits/formal_proof/lean_verification
e=evidence/vp18b2_operational_bridge_20270102
python3 "$e/check_vp18b2.py" --selftest
PYTHONHASHSEED=1 python3 "$e/check_core_bridge.py" /tmp/VP18B2_CORE.json
cmp /tmp/VP18B2_CORE.json "$e/CORE_DIFFERENTIAL.json"
python3 "$e/check_projection.py" "$e/VP18BCore.lean" evidence/vp16_record_20270101/VP16Record.lean evidence/vp18a_typed_interfaces_20270101/DESCRIPTOR_CORRESPONDENCE_AUDIT.json /tmp/VP18B2_PROJECTION.json
cmp /tmp/VP18B2_PROJECTION.json "$e/PROJECTION_AUDIT.json"
```

Hosted Lean replay: see .github/workflows/dsd_lean_vp18b2.yml for pinned dependency hashes, temporary build layout, and strict gates.
