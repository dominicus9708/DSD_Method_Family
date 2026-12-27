# VP08 — B071 R1 finite negative controls (2026-12-28 KST)
Independent exact enumeration; not a general proof or substitute for Lean. Controls for B071 reflect_of_image_eq / image_eq_iff_reflect, candidate 3e9a51d8adb11d35e9fe196a0c97d7403a9efade. Source SHA 0926b79391cc17992582d5ba3336d4cb267cbbf5aa53aefc662c495306f5266e. Python does not execute Lean.

Two source items, three target items, optional two labels (None or 0/1; label 0 is not absence). Exhaustively enumerate maps and anchors: 2,187 tuples, 450 satisfy injectivity and forward preservation; no equivalence failures. Removing either forward preservation or injectivity gives an explicit countermodel to reflection from image equality. These are local controls, not necessarily complete formation models.

From verification-program checkout:
```bash
cd DSD_Audit/audits/formal_proof/verification_program/runs/20261228_VP08
python3 -I verify_r1_controls.py --output R1_REPLAY.json
cmp R1_RESULT.json R1_REPLAY.json
```
Two independent runs byte-identical. Program SHA-256 de4f477137b033294d0bac9cb3c1d7e728b6f3802c232d1eec5e1c67e14423f4; result SHA-256 dcae769a1e7dc969c8e8d6fc41a039827632ee616951c18e9089f8c21b98bba3.
