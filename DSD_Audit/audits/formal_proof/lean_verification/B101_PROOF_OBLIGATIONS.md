# B10.1 — exact standard witness and role-seed bijection

Candidate after B10 518-row kernel/replay match. No changes to existing B10 statements or V2.

1. `to_role_seed_bijective`: actual admitted-channel subtype maps bijectively to supplied typed role-seed subtype, via `channelKey`. Injectivity uses B10's exact assignment value; surjectivity constructs the channel for every supplied key by `std_admitted_mk`.
2. `admitted_role_card`: equality of natural cardinals under finite M/kind/role carriers. The finite assumptions ensure the intended finite interpretation, not an inference about infinite sets from Nat.card.
3. `assignment_exact`: actual supplied partial assignment (including absence outside D). Explicitly distinguish None from a defined zero.
4. `standard_witness_certificate`: same chosen `stdInput`, `stdTerm`, actual `FullExpansion` and standard basis, records, anchors, activity, assignment, role relation, negligible-data absence, all required formation-finite conjuncts, and actual finite composite. Addresses the difference between separated component lemmas and a single witness certificate. The typed role-seed is finite automatically under the given finite key sorts.

Source loci: V2 Thm 7.3 proof, Def 2.3, Cor 7.4 final sentence; all already linked candidates, no new reverse locator. Typed support/global material interpretation; no ZFC coding or unrestricted stage-record equality claimed. Planned F3/H1 (assignment_exact is supporting direct definitional helper) subject to validation/independent review. Expected 522 reports if strict CI passes; current confirmed 518. No manuscript or public change.
