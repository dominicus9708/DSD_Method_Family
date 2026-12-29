# VP10 — explicit finite pure-set witness and bounded-formula audit (2026-12-29 KST)

Purpose: Cor7.2 finite pure-set witness for the exact editorial V2; separate from Claude's B10 and from full machine formalization of ZFC. The source is the author-provided original `FAS_EN_EDITORIAL_V2.tex`, SHA256 `9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7`. Both executables that consume it check this hash. The original is not edited or copied over a repository edition; use its verified local path. No astronomy or external empirical inputs.

## Commands (PowerShell, repository root)

```powershell
$run = '.\DSD_Audit\audits\formal_proof\verification_program\runs\20261229_VP10'
# Set this to the location of the author's unchanged V2 file.
$source = Read-Host 'Path to FAS_EN_EDITORIAL_V2.tex'
$env:PYTHONHASHSEED = '1'
python "$run\construct_witness.py" --source "$source" --output "$run\WITNESS.json"
python "$run\verify_witness.py" --source "$source" --input "$run\WITNESS.json" --output "$run\VP10_RESULT.json"
python "$run\verify_bounded_formula.py" --source "$source" --input "$run\WITNESS.json" --output "$run\BOUNDED_RESULT.json"
$env:PYTHONHASHSEED = '123'
python "$run\construct_witness.py" --source "$source" --output "$run\WITNESS_REPLAY.json"
python "$run\verify_witness.py" --source "$source" --input "$run\WITNESS_REPLAY.json" --output "$run\VP10_REPLAY.json"
python "$run\verify_bounded_formula.py" --source "$source" --input "$run\WITNESS_REPLAY.json" --output "$run\BOUNDED_REPLAY.json"
Get-FileHash "$run\WITNESS.json", "$run\WITNESS_REPLAY.json", "$run\VP10_RESULT.json", "$run\VP10_REPLAY.json", "$run\BOUNDED_RESULT.json", "$run\BOUNDED_REPLAY.json" -Algorithm SHA256
```

Actual local execution used Python 3, two separate process sequences with `PYTHONHASHSEED=1` and `123`, and `cmp`; each of the three artifact pairs was byte-identical. The constructor and semantic decoder are separately implemented, not two independent human auditors. Bounded logic evaluator reuses only the DAG reader; all pair/tuple/lookup semantics are expanded into membership/equality formulas and all quantifiers range over supplied finite sets. See `ZFC_FINITE_WITNESS.md` for the finite-diagram logical argument and its limitations.

- Witness SHA256 `e9c6a2836dd86a58499b874aed9ab7a2256f17a6a22fff0706cc3f5bd1754a1a`, 333 pure-set nodes, 55 record fields, rank 57. Field size 2; singleton support, formation carriers, value spaces and zero term space. 1 candidate and admitted channel, 2 families, both zero composites.
- Semantic report SHA256 `da5b4e6c28f31beebff15782a918378814375edc8be7a996a3a061a96f870451`; 22 aggregate checks, 58 field and 20 module equations; 10 semantic + 5 malformed-DAG controls rejected at the expected checks.
- Bounded-formula report SHA256 `c53a55fb1a80278fe0bb84b8da15e979eea8fcadcca5df9689cd7eafe83d80c2`; 10 true bounded formula schemata, 3 false logic controls and mutations of all seven clauses rejected. No unbounded ZFC proof calculus or quantified universe of all models has been executed. Singleton-family completeness requires the separate derivation in the proof note.
- Script SHA256: constructor `a015b113e28c2561e65485a455bc623870537984446a74eeaebea98736fc7464`, semantic verifier `12f10217c78a0182fe833ff15947b28121bad3048d6d01d479b297057638f8b6`, bounded formula verifier `1156ab0ecc4367e2b2cf1a01adea7a716e620031132a26c365b0ae01e11848ec`.
- Evidence classification `FINITE_PURE_SET_WITNESS_CHECKED / BOUNDED_CLAUSES_EVALUATED / EXTERNAL_ZFC_DERIVATION_DRAFT`; independent source fidelity/derivation review and literal FOL proof checker remain OPEN. No increment to 475 Lean declarations, no manuscript/main/release changes.
