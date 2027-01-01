# VP18A independent cross-replay request
Test exactly commit 62313f53feb0f38ab968b1117a433b2c98eabe49, workflow dsd_lean_vp18a.yml; rerun all 3 strict modules, check all 19 root names and allowed dependencies, 27 checker mutations and compare exact logs against VP18A_RESULT.json. The first two failed attempts are separately preserved; do not count error/sorryAx outputs or rerun VP17 unnecessarily.
Review source correspondences in frozen V2 EN/KR and the 55-field audit (classification, not proof count). Specifically review:
- finite arity including zero, fixed external codomain; whether boundary attributes are induced without conflating BC;
- restriction of anchors on arbitrary sets, exact source assumptions and no accidental extra constraints;
- positive threshold, exact zero iff, domain subtype and the non-negligible fourth status not claimed exhaustive;
- actual nonempty material signature, proper nonempty retention, mutated annotation and all three statuses;
- raw graph gap preflight: individual weak predicates are insufficient, not a counterexample to the whole pinned VP17 conjunction. Check the 14 finite mutations and 4 raw-graph boundary controls separately.
Report actual source/log hashes and independent semantic review. No new manuscript edits or official root-count promotion until the next gate. PC runner only if local memory is insufficient.
