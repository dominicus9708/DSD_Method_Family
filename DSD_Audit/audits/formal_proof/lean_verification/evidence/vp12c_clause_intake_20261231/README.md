# VP12c clause intake (independent translation gate)

The input is the canonical decoded VP11 FORMULA.zlib.b64 from the audited
VP11 run, and the exact VP10 WITNESS.json. The compiler does not import
VP10/VP11 producers, checkers, encoders, or proof trees.

It validates pinned canonical contract, sentence-AST, and witness hashes;
checks all 333 existential binders and exact node membership diagrams;
extracts the 22 balanced matrix clauses without flattening internal conjunctions;
accepts only exact bounded quantifier guards, known node references and
lexically bound variables; round-trips each transformed clause to the exact
pure AST; independently evaluates both truth values on the finite nodes.
The unbounded singleton-family clause is deliberately excluded.
The generated Lean expressions use the independent VP12Bounded syntax;
the generator uses explicit Fin bounds and records the exact generated file hash.

Actual execution: PYTHONHASHSEED 1 and 123 produce byte-identical 22-clause
Lean source and JSON report. Eight malformed syntax controls rejected and four
semantic controls passed. The 22 clauses evaluate true. This only establishes
a deterministic, independent translation/evaluation track; the generated
942678-byte Lean source is reconstructible and is not yet kernel checked.
Full Cor 7.2 / the semantic source-encoding bridge remain open.

From repository root, PowerShell (Bash: export PYTHONHASHSEED instead):
```powershell
$d = 'DSD_Audit/audits/formal_proof/lean_verification/evidence/vp12c_clause_intake_20261231'
$p = 'DSD_Audit/audits/formal_proof/verification_program/runs'
$env:PYTHONHASHSEED = '1'
python "$d/compile_pinned_clauses.py" "$p/20261229_VP11/FORMULA.zlib.b64" "$p/20261229_VP10/WITNESS.json" "$d/VP12Clauses.generated.lean" "$d/INTAKE_REPLAY.json"
Get-FileHash "$d/VP12Clauses.generated.lean","$d/INTAKE_REPLAY.json","$d/INTAKE_RESULT.json"
```

Next: prove reflection; connect Fin-indexed realization and exact-child
mapping; check the 22 concrete clauses in Lean; add the unbounded family
case, finite-set/finite-sum/source correspondence. Keep all separate from
the historical 535 dependency registry.

`VP12Bridge.lean` is a separate, uncompiled draft of the Pairing/Union →
adjunction semantic proof and the Nat-to-Fin exact membership/injectivity
bridge. Compile it only after the VP12Diagram module passes its strict gate.
