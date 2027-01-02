# VP11 — Exact pure-set existential sentence and derived proof replay

Date: 2026-12-29 (KST). Audit only; no editorial V2 edits, release, or claim of additional Lean declarations.

## Target and proof boundary

VP10 established a concrete finite HF witness and checked bounded formula satisfaction. VP11 fixes the syntax of a **specialized existential witness sentence**, not the syntax of an already-fixed sigma_DSD in the V2 prose. The exact sentence is the `sentence` field of `FORMULA.zlib.b64` (base64, zlib, canonical ASCII JSON). It uses variables, equality, membership, bottom, binary propositional connectives and first-order quantifiers. All 333 diagram names are existentially bound. Its matrix contains all complete node membership diagrams, 22 bounded source/type/algebra clauses, and the unbounded subset/family equivalence for the singleton channel set. Graph lookups are translated to membership formulas, not Python numerical functions. The singleton profile is a specialization, not a universal axiom of the formation system.

- V2 EN source SHA-256: `9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7`
- VP10 witness SHA-256: `e9c6a2836dd86a58499b874aed9ab7a2256f17a6a22fff0706cc3f5bd1754a1a`
- Contract SHA-256 (canonical decoded JSON): `a79a2949fffbbf01deb3411397eb72822799b286fa02b6266fc0b91d4c6d4d7f`
- Exact sentence AST SHA-256: `da4599635e1da1dfeb56df7d9f1ded59a22611ed0a50b148795014786ca97fa0`
- Encoded formula file: `4fa61e2e00f871b9ea2f58697cbaf03a0f5cc1ee0a33d5bd1956aa6f5be68232`
- Encoded certificate file: `412fa420b813e774ab1d8c89fb4313acbaa2279ef24ebc2334279f62625e1529`

## What is checked

1. A standalone project natural-deduction checker verifies a 76-rule derivation of generic adjunction from Pairing and Union. It checks the Empty Set instance as well. The adjunction statement is U a U b E c U x (x in c iff x in a or x=b).
2. The finite diagram checker checks each well-founded node introduction, starting with the empty set and repeatedly applying the checked adjunction macro to earlier names. All 55,278 pairs have a concrete symmetric-difference member; 2,017 adjunction applications at the macro level.
3. For each of the 22 bounded clauses the producer constructs a signed proof tree. The replay consumer independently checks rule shape/polarity, premises and membership bounds; it does not call the producer. 27,964 checked rule nodes include 58 field and 20 module ground equations.
4. A separate 74-rule ND derivation from three exact diagram hypotheses checks the *unbounded* singleton powerset characterization: every set S is a subset of the channel singleton iff it belongs to the two-member family consisting of the empty set and channel singleton. This avoids relying on finite enumeration of arbitrary ambient sets.
5. Replay pins the exact closed sentence and certificate target hashes and rejects 26 corruptions/negative controls. Two PYTHONHASHSEED values generate identical packet and report bytes.

## External soundness argument for the derived macros

For each HF node i, its children lie strictly before i. The Empty Set axiom and repeated adjunction, with first-order elimination/introduction, supply an existential name whose entire membership predicate is exactly the disjunction of equality to its children. Introducing all names sequentially supplies the nested existential prefix. For a pair i,j, the checked symmetric difference chooses a child whose membership differs. Earlier child names are already distinct by induction, so the complete diagram implies opposite membership facts; equality substitution rules out equality of i,j. This induction does not assume the ambient universe is HF.

For bounded atoms, the complete membership diagrams and distinction proofs provide either the atom or its negation. Signed conjunction/disjunction/implication/iff rules are propositional derived rules. For a universal bounded quantification, each listed member is a case; the complete diagram supplies exhaustive case elimination under the membership guard. For a negative existential, the same case split proves that no member satisfies its body. Positive existential and negative universal use an actual in-domain name with its membership proof. Empty domains have the corresponding vacuous cases. The final unbounded family clause follows from the checked singleton ND proof, with its three hypotheses matched explicitly against diagram formulas. Conjunction introduction and existential introduction close the sentence.

These macro steps are justified here at the metatheoretic level; they are **not** all expanded into an independently trusted proof assistant's kernel terms. The JSON verifier and its translation remain a bespoke trusted implementation; no general completeness claim is made. In particular, a checked certificate for this sentence is not an independently certified ZFC derivation of every V2 claim, not a proof of consistency of ZFC, not an assertion that the entire theory holds in the physical world, and not an identification of this specialized sentence with every possible reading of the source's informal sigma_DSD.

## Defect and recurrence control

During hardening, a negative bounded-domain integer could have selected a Python list element from the end if accepted as an arbitrary input. No such domain occurs in the pinned target. Reject negative and out-of-range references, unexpected atomic arguments, boolean aliases of integer node references, and invalid intermediate ND formula syntax. Added regression controls, in addition to missing/forged distinction, cyclic diagram, incomplete/duplicate quantifier instances, out-of-domain witness, invalid inference, capture/eigenvariable and changed source-clause controls. All rejected on replay.

## Remaining work / handoff

- Claude: independently audit the specialized sentence against V2, particularly the source coverage and graph typing of the 12 supplemental clauses. Independently review the finite-diagram/signed-rule soundness argument and replay the artifacts; do not infer a source-level equivalence solely from the program output.
- GPT: incorporate any confirmed translation/proof-checker defects, then consider kernel-level expansion or external proof-checker formalization after source correspondence is settled.
- Claude's existing B10 / Def. 6.1 / Thm. 6.17(i) handoff remains separate. No status change to its obligations. B13's registered Lean declaration count remains 475. No publication authorization follows from VP11.
