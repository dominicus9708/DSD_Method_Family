# VP11 reproduction

Python standard library only. Run on the audit branch with the exact frozen V2 EN .tex, and the committed sibling VP10 witness. Run from repository root in PowerShell (substitute the path to the exact V2 file, not a different edition); on Bash use export PYTHONHASHSEED in place of the PowerShell environment assignment.

```powershell
$run = 'DSD_Audit/audits/formal_proof/verification_program/runs/20261229_VP11'
$prev = 'DSD_Audit/audits/formal_proof/verification_program/runs/20261229_VP10'
$source = 'PATH_TO_FAS_EN_EDITORIAL_V2.tex'
$env:PYTHONHASHSEED = '1'
python "$run/run_vp11.py" check --source "$source" --witness "$prev/WITNESS.json" --formula "$run/FORMULA.zlib.b64" --certificate "$run/CERTIFICATE.zlib.b64" --output "$run/RECHECK.json"
python "$run/run_vp11.py" produce --source "$source" --witness "$prev/WITNESS.json" --formula "$run/FORMULA_REBUILT.zlib.b64" --certificate "$run/CERTIFICATE_REBUILT.zlib.b64"
$env:PYTHONHASHSEED = '123'
python "$run/run_vp11.py" check --source "$source" --witness "$prev/WITNESS.json" --formula "$run/FORMULA_REBUILT.zlib.b64" --certificate "$run/CERTIFICATE_REBUILT.zlib.b64" --output "$run/RECHECK2.json"
Get-FileHash "$run/FORMULA.zlib.b64","$run/FORMULA_REBUILT.zlib.b64","$run/CERTIFICATE.zlib.b64","$run/CERTIFICATE_REBUILT.zlib.b64","$run/VP11_RESULT.json","$run/RECHECK.json","$run/RECHECK2.json"
```

Actual execution: two independent producer / checker process pairs under PYTHONHASHSEED=1 and 123. Both formula packets, both proof packets, and both report files compared exactly by cmp. Identical replay packets are not duplicated in Git; both original result and replay report are retained. The source SHA is checked before any proof process. Verify report status `PROJECT_DERIVED_CALCULUS_REPLAY_PASS` and all 26 rejection controls. For interpretation and limitations see VP11_PROOF_SCOPE.md.

The compressed packets are ordinary ASCII text. To inspect decoded contents without executing proof logic:

```powershell
python -c "import sys,json,base64,zlib; from pathlib import Path; print(json.dumps(json.loads(zlib.decompress(base64.b64decode(Path(sys.argv[1]).read_text()))),indent=2))" "$run/FORMULA.zlib.b64"
```

No Lean source, CI declarations, manuscript, or release files are changed by this run.
