# VP13 — Source decoding bridge (2027-01-01 KST)

The already passed VP12e semantic sentence supplies an exact 333-node
membership diagram and names injective in an arbitrary ambient U, under
explicit Empty/Pairing/Union/Extensionality assumptions. VP13 does not
change the pinned witness, AST, V2 manuscript or 535 registry.

## Frozen source correspondence

EN V2 SHA256 9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7;
KR V2 SHA256 0d1e71bf16b16b71c0c78af10af11847733d4e68034e677c3e596b2009641da3.
Actual source hashes rechecked. EN Def 2.2 lines 224–228, Clause VII
433–447, Theorem 7.1 1553–1580, Corollary 7.2 1582–1589.
VP11's bounded singleton/doubleton/pair/get syntax is supplied in VP10
verify_bounded_formula.py (pair/get lines 29–40); the new generic
Lean definitions explicitly translate the guards into exact ambient
membership. No identification of a finite enumeration with the ambient
universe is made.

- VP13Decode: singleton/doubleton guard equivalence, bounded pair and
  lookup equivalence, Kuratowski coordinate injectivity including
  diagonal case, diagram row decoding, exact graph relation, finite
  named members, every ambient subset of a singleton finite, finite
  family equivalence, subsingleton finite sums. 13 draft declarations.
- VP13PinnedDecode: independent membership-list parser reads all 55
  ordinal record labels and corresponding value nodes, 28 named/nested
  graph views and 99 distinct Kuratowski pair nodes. Emits an exact
  graph theorem for every view; generated row triples re-read from
  actual Lean source and compared to pinned rows. Selected tuple paths
  (restriction, realization, role, channels) inventoried, not yet
  general tuple-transport proofs. 31 draft root declarations.
- The Python replay verifies the exact GF(2) add/mul/neg/inv tables and
  singleton module add/neg/scalar tables from graph decoding; it is
  not a new Lean algebraic isomorphism theorem. Field/module typed
  carrier transport and full formation-data decoding remain follow-up.
- Clause VII: C=d171={d163}, W=d104={d83}, fam=d174={d0,d171},
  T=d186 and Comp=d189. Generic singleton-subset finite theorem and
  concrete finite-family equivalence turn the *ambient all subsets*
  assertion from VP12e into the finite-subset definition. Concrete
  composite graph is exactly family membership plus value d83.
  The finite-sum theorem is independent of enumeration because the
  term space is a subsingleton; the bridge is conditional on a singleton
  typed term space and a zero-code map, not an automatic full
  typed-field/module construction.
- Local generation and byte replay pass for hash seeds 1 and 123.
  Strict Lean kernel acceptance is pending; do not promote the
  declaration count before actual CI logs.

## Reproduction (repository root, Bash)

```bash
p=DSD_Audit/audits/formal_proof/verification_program/runs
e=DSD_Audit/audits/formal_proof/lean_verification/evidence/vp13_source_decode_20270101
PYTHONHASHSEED=1 python3 "$e/generate_source_decode.py" "$p/20261229_VP10/WITNESS.json" /tmp/vp13
cmp "$e/SOURCE_DECODE_RESULT.json" /tmp/vp13/SOURCE_DECODE_RESULT.json
```

The isolated workflow also generates and compares the exact VP12Nodes
source from VP12d. No native_decide, new axioms, unverified source edits,
or publication approval. The original syntactic ZFC derivability
question remains separate: a semantic certificate plus an *external*
first-order completeness theorem entails derivability for its fixed
sentence; a machine-checked syntactic derivation requires an explicit
formal proof-calculus bridge/expansion. The source prose does not fix
a unique literal AST for sigma_DSD. Do not confuse those claims.
