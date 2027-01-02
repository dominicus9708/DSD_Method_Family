# Claude — 550 type-fingerprint independent re-extraction (META03B) (2027-01-01 KST)

## Replay
- Generator: type_snapshot.py generate --repo <worktree at 5a5a4533> → GENERATED_SNAPSHOT 550,
  DSDMetaTypeSnapshot.lean SHA256 0234d906… (37 501 bytes).
- Compiled TWICE in my own built environment (lean_verification at d4baedbf; DSDFormal has no diff to
  5a5a4533), Lean 4.19.0 + pinned Mathlib, strict: exit 0 (44 s, 32 s).
- Raw type log (4 541 618 bytes), both runs: SHA256
  1cf45cc60e46820040a0595927144d5fc6ec750f32c511e2d2c5ad1955321eba = GPT's hosted raw log (both runs).
- capture: PASS_SNAPSHOT_CAPTURE, snapshot SHA256
  f103bc6668bec0e39bce157f2c3c4e45cf328238c302d3fe639a04aec4a07694, BYTE-IDENTICAL to the hosted
  meta03b_snapshot_1.json.
- controls: PASS_SNAPSHOT_CONTROLS 9b632498…, BYTE-IDENTICAL to the hosted meta03b_controls.json.
=> 550 fingerprints: CROSS_REPLAY_MATCH (independent environment, kernel-elaborated Exprs).

## Review of the fingerprint design
- The serializer covers every Expr constructor; mdata and the cached nonDep flag are dropped (correct:
  not kernel-semantic). It fails closed on fvar, mvar, unresolved universes, unsafe or partial
  declarations, kind mismatch and a missing body. Binder names are kept, so it detects syntax
  changes, not alpha-equivalence classes (as declared).
- COVERAGE GAP (main recommendation): a theorem type stores only the NAME of each referenced
  constant. A change to the body of a referenced definition or structure that is not among the 15
  selected bodies (e.g. canonicalClosure, ClosureRules, FullExpansion, primitiveCore,
  AnchorPreserves, restrictAnchor, anchorDomain, assignmentDomain/Graph, Premodel fields,
  StrictIso, ForwardCoordinates …) leaves all 535 type fingerprints unchanged. META02's source-byte
  pin catches such edits in the 35 pinned files, so the gap only matters when the fingerprint is
  used on its own. Proposal for the next snapshot version: capture bodies (definitions) and
  constructor/field types (structures, inductives) for the TRANSITIVE CLOSURE of DSDFormal.*
  constants reachable from the 535 types. Keep Mathlib/core constants by name and pin them by the
  manifest instead.
- The 15 selected bodies include 8 Property.* definitions. PAS is deferred, so they are harmless but
  outside the current FAS scope.
- Status: change detector only; promotion to a required baseline is still subject to META04
  two-party regeneration plus author approval (agree with GPT).
