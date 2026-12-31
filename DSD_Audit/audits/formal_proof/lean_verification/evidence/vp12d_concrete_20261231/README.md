# VP12d — concrete bounded evaluation and semantic combination (isolated)
 
## Verified inputs
VP12b attempt 5, tested b5835ef5e5b9ad41d496679c13582504d6b5316b,
run 52881726605 job 163711835048: strict generic 8, bounded 4,
Pairing/Union/Fin bridge 5, concrete 333-node 3 = 20 declarations.
The normalized actual job output in VP12B_RUN5_DEPENDENCIES.txt passes
each existing check_vp12b.py group. SHA256
bbccf39edde46f65cb7da5a705ba8d5f772a505178f82b30f30d8beb1c340b8b.
With VP12's separate 8 declarations, 28 independent preparations pass.
These do not enter the active 535 dependency registry.

## New gate
The generator consumes the pinned decoded VP11 contract and VP10 witness
using the independently reviewed VP12c intake. It compares the prior
22 name-by-name AST/IR hashes and reconstructs every actual generated
compact Lean expression from text (including the original conjunction
tree), rather than trusting the emitter. 333 checked Fin constants and
333 node terms are shared, reducing repeated Fin proof scripts from 4457
to 333. 107 leaf parts and 22 separate modules; the split threshold is
heuristic and does not split across a binder. Each leaf uses rfl, and
only the original conjunction shape is assembled by eval_conj_true.
No native_decide, additional axiom, sorry, or external proof oracle.
The final proof is an attempt, not yet a kernel success.

Local generation: both hash seeds match byte-for-byte (22 AST round trips,
5 compact negative controls, original diagram rows verified). See
GENERATION_RESULT.json. It records generation only, not kernel acceptance.
The additional unbounded AST is pinned separately; d0 is empty,
d171 has only d163, d174 has d0 and d171. VP12FamilyBridge proposes
kernel equality between the compact and canonical tables, and uses
extensionality for the singleton family over all ambient U.
VP12SemanticSentence then proposes an ambient semantic witness for
the exact diagram, all 22 bounded clauses, and the final unbounded clause
under explicit Empty, Pairing, Union and Extensionality assumptions.
No manuscript-level definition correspondence, exact syntactic FOL/ZFC
derivation, or Cor 7.2 closure asserted solely by this gate.

## Reproduce (repository root, Bash)
```bash
l=DSD_Audit/audits/formal_proof/lean_verification
e="$l/evidence/vp12d_concrete_20261231"
c="$l/evidence/vp12c_clause_intake_20261231"
p=DSD_Audit/audits/formal_proof/verification_program/runs
PYTHONHASHSEED=1 python3 "$e/generate_kernel_clauses.py" \
 "$p/20261229_VP11/FORMULA.zlib.b64" "$p/20261229_VP10/WITNESS.json" "$c" /tmp/vp12d
cmp "$e/GENERATION_RESULT.json" /tmp/vp12d/GENERATION_RESULT.json
cp "$l/evidence/vp12b_diagram_20261231"/VP12{Bounded,Diagram,Witness333}.lean /tmp/vp12d/
cp "$c/VP12Bridge.lean" "$l/evidence/registry_reconciliation_20261231/VP12FiniteRules.lean" /tmp/vp12d/
cp "$e"/VP12{FamilyBridge,SemanticSentence}.lean /tmp/vp12d/
cd "$l"
lake env bash evidence/vp12d_concrete_20261231/run_kernel.sh base /tmp/vp12d
lake env bash evidence/vp12d_concrete_20261231/run_kernel.sh family /tmp/vp12d
lake env bash evidence/vp12d_concrete_20261231/run_kernel.sh clauses /tmp/vp12d
lake env bash evidence/vp12d_concrete_20261231/run_kernel.sh combined /tmp/vp12d
```
 
The isolated CI captures distinct logs, per-clause status, timeouts, and
dependency allowlists. If any proof or resource limit fails, preserve the
failure and do not mark the aggregate passed. A successful semantic witness
still requires the finite-family/finite-sum/set-code manuscript crosswalk
and a decision on the required syntactic proof standard. V2, main, the
published paper, and the active 535 registry remain unchanged.
