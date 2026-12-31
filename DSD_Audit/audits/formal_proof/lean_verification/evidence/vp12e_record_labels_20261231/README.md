# VP12e — exact record-label proof refinement (audit only)

VP12d run 52889344344 job 163737267307: strict source generation and
shared nodes pass, 19 clause root proofs pass (all propext), family
bridge fails at List.mem_cons elimination (remaining k = idx171 ∨ k∈[]).
Runner later receives shutdown signal and exits 143 during Clause00;
do not diagnose runner OOM solely from that log.
Claude independently compiles 21 root clauses (01–21); Clause00 and
Witness333 are memory-blocked in the 8 GB container.

The precise expensive leaf is not a universal conjunction: it is a
universal over the 55-child record node d332 with a 37,414-byte **disjunction**
body. Distributing a universal over a disjunction would be invalid.
Instead the script preserves the exact original AST, shares the original
55 disjunct leaves and 54 internal disjunction nodes, selects a true
disjunct separately for every child, and prints a kernel proof of each
chosen leaf (rfl). Valid disjunction introductions reconstruct the
original tree in the environment of each child. List.all_eq_true and
explicit 55-case exhaustive membership elimination rebuild the original
universal. No untrusted Boolean assertion is accepted as proof.
Other 21 module hashes are unchanged. Exact original pure AST roundtrip
and independent chosen path verification pass with hash seeds 1 and 123.

VP12FamilyBridge: small tactic correction with explicit List.mem_cons.mp
and List.mem_singleton.mp, not a math or statement change. Original
VP12d files retained. Actual Lean result of the new proof is pending.

Reproduce generation from the repository root:
```bash
l=DSD_Audit/audits/formal_proof/lean_verification
p=DSD_Audit/audits/formal_proof/verification_program/runs
e="$l/evidence/vp12e_record_labels_20261231"
d="$l/evidence/vp12d_concrete_20261231"
c="$l/evidence/vp12c_clause_intake_20261231"
PYTHONHASHSEED=1 python3 "$e/prepare_record_labels.py" \
  "$p/20261229_VP11/FORMULA.zlib.b64" "$p/20261229_VP10/WITNESS.json" "$c" "$d" /tmp/vp12e
cmp "$e/RECORD_LABELS_RESULT.json" /tmp/vp12e/RECORD_LABELS_RESULT.json
```
CI picks up the remaining Claude-only field/module root clauses first,
then the refined record-label proof, then all other clauses. It checks
the same permitted dependency list. Semantic sentence remains conditional
on the exact table, singleton family, all 22 clauses and combined gate.
Not a syntactic first-order ZFC proof or publication authorization.
