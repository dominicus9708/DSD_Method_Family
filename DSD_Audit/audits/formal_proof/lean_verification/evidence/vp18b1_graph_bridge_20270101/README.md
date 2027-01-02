# VP18B1 — General exact raw graph bridge (candidate)
Frozen V2 source hashes EN 9599def10… / KR 0d1e71bf…; §2.2, Definition 6.1,
Axioms II, III, V, and derived graph interfaces. No change to manuscript.
VP18A independent replay was reported by Claude in the Notion room. The bundle
has not been received here, so the receipt is only for evidence visible in Notion.

Use the original VP13Decode, not an alternate definition of Kuratowski pairs.
ExactGraph adds genuine row/no-junk checks, domain and dependent allowed-codomain
soundness and unique totality. Range need not equal the allowed codomain.
Decode into a dependent subtype function; prove full lookup iff, domain iff,
pair-object uniqueness under extensionality, raw row recovery, graph equality
under extensionality, and a converse conditional on pair availability and
an already-existing exact graph object. Nested graph output is a genuinely
well-typed inner exact graph, with each index's own domain and allowed range;
prove full nested lookup iff. Also set-valued map member lookup and support
extraction for the existing singleton-key base encoding convention.
No external comprehension of arbitrary Lean functions in arbitrary set models,
no global raw-to-typed descriptor theorem yet, no arbitrary-field existence,
no complete FOL syntax derivation. Base extraction is conditional, not a new
definition of a general base; actual VP17 pinned specialization remains open.
10 ordered kernel root candidates; do not count before successful strict gate.

Finite differential: 20,736 single graph comparisons, 64 dependent nested
comparisons, 10 explicitly invalid mutations rejected; empty domains and indices
included. Reproduced across seeds 1/123. Python is not a general proof.
Coverage review adds shape and degeneration tags to all exact 55 field labels;
manual, not additional proof obligations discharged or proof counts.

Replay from the evidence directory:
  python check_graph.py GRAPH_REPLAY.json
  python check_vp18b.py --selftest
  python refine_coverage.py ../vp18a_typed_interfaces_20270101/DESCRIPTOR_CORRESPONDENCE_AUDIT.json FIELD_SHAPE_REPLAY.json
  cmp GRAPH_REPLAY.json GRAPH_DIFFERENTIAL.json
  cmp FIELD_SHAPE_REPLAY.json FIELD_SHAPE_REVIEW.json
Lean: see isolated workflow dsd_lean_vp18b1.yml. Expected prior decoder SHA256
79a0e9c7884e5dd832a56da5af1b986929a16ce5a828bcbc54f2c338bf7f9dd8.

Remaining: full primitive/derived descriptor, complete exact raw record and
typed specialization (55 fields, base/signature/size/assignment/tuple/term
interfaces), dependent channel sums and finite composition, arbitrary-field
Theorem 7.1 / finite realization separately, FOL syntax. Official counts and
V2/main/public paper stay unchanged. VP17/18A need not be repeatedly rebuilt.
