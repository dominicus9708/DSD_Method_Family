# VP09: independent encoding replay (2026-12-29 KST)
Source V2 EN SHA-256 verified from actual file: 9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7.
Input: source-defined finite data encoded directly in `verify_b09_encoding.py`; no external astronomical/physical data. Exact independent enumeration of grid sites/subsets, actual assigned carrier items, roles and admitted channels, all index families and sums. Distinguish role declaration and assignment. D2 checks supplied annotation and actual unique configuration predicate. These checks do not prove arbitrary Lean declarations or general ZFC models.

From repository root (PowerShell):
```powershell
python .\DSD_Audit\audits\formal_proof\verification_program\runs\20261229_VP09\verify_b09_encoding.py --output .\DSD_Audit\audits\formal_proof\verification_program\runs\20261229_VP09\VP09_RESULT.json
python .\DSD_Audit\audits\formal_proof\verification_program\runs\20261229_VP09\verify_b09_encoding.py --output .\DSD_Audit\audits\formal_proof\verification_program\runs\20261229_VP09\VP09_REPLAY.json
Get-FileHash .\DSD_Audit\audits\formal_proof\verification_program\runs\20261229_VP09\VP09_RESULT.json -Algorithm SHA256
Get-FileHash .\DSD_Audit\audits\formal_proof\verification_program\runs\20261229_VP09\VP09_REPLAY.json -Algorithm SHA256
```
Actual two Python executions complete, outputs byte-identical, SHA-256 e55b06691156748c2927c6c7fcd673b25aa9e9c76758895a227480eb90443826. Script SHA-256 7f1704a680ef7a679eeb45e7e7da9e02cc346d550b66dfb7eb0853856a98fcac.
- All 512 subset masks, inverse mapping 512/512.
- D2 57/9/6/30, describable classes 1/0.
- 3x3 768/1536 assignment and admitted counts. H role breakdown 450/193/125; G 512 each. Mismatch/vertical-only/mismatch equality = 387/62/127, exact ranges confirmed.
- Candidate B09 CI run independently; Python pass is not a replacement for the kernel or source coverage.
