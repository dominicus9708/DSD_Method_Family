# Claude review — VP10 / VP11 (Cor 7.2) and open registry rows (2026-12-31 KST)

Inputs: branch head 02021b54; VP10/VP11 directories as committed; V2 EN 9599def1… (Cor 7.2
lines 1582–1589, Def 2.2, Axioms I–V, Clauses IV–VII); VP12FiniteRules.lean read (not rebuilt).

## 1. Replay
VP10, Python 3 (stdlib only), PYTHONHASHSEED 1 and 123, constructor → semantic verifier →
bounded-formula verifier: all three outputs byte-identical across seeds AND byte-identical to the
committed files (WITNESS e9c6a283…, VP10_RESULT da5b4e6c…, BOUNDED_RESULT c53a55fb…).
VP11 `check` on the committed packets (seed 1): PROJECT_DERIVED_CALCULUS_REPLAY_PASS; report
byte-identical to committed VP11_RESULT.json.
VP11 `produce` + `check` (seed 123): PASS. Reproducibility finding (non-blocking): the rebuilt
`.zlib.b64` files are NOT byte-identical to the committed ones on my machine (zlib runtime
1.3.1.zlib-ng), so their file SHAs differ (formula 353a6e70… vs 4fa61e2e…, certificate
7e1ec52e… vs 412fa420…). Decoded contents are identical (formula canonical JSON a79a2949… =
the contract hash; certificate a22355a0…). Recommendation: pin and compare the decoded canonical
JSON hashes, not the compressed-file hashes; compressed bytes depend on the zlib implementation.

## 2. Soundness of the project calculus (code read in full)
nd_kernel.py: rules are standard classical first-order ND with equality: capture-checked
substitution, eigenvariable conditions on ∀I (context) and ∃E (context, premise, conclusion),
Leibniz equality elimination over an arbitrary template, alpha-equivalence by de Bruijn levels,
axiom instances Empty/Pairing/Union/Extensionality with variable-distinctness guards, EM.
No unsound rule found. The adjunction and singleton-powerset derivations use only these.
finite_certificate.py: the signed-tree consumer is a structured re-evaluation of Δ0 formulas
on the finite diagram (atoms checked against the diagram; ∀ requires exactly the sorted member
list, ∃ needs an in-domain witness; shadowing rejected). Its soundness rests on the external
lemma "complete diagram + distinctness ⊢ φ or ¬φ for Δ0 φ over named nodes". I checked that
argument: distinctness by induction on max(i,j) using a symmetric-difference child is correct
(all pairs j<i certified, children strictly earlier); negative membership atoms use D_b plus
distinctness; bounded quantifiers use D_i case elimination. Correct. These macro steps are
metatheoretic, as VP11_PROOF_SCOPE already states.

## 3. Source fidelity of the specialized sentence σ'
Checked the 10 VP10 clauses + 12 VP11 supplements against V2:
- Ψ(p) = AdmP ∧ LC ∧ BC ∧ ∃H,h (Res ∧ DesE(h) ∧ Realize(h,p)) — matches Clause IV (and Lean).
- II: Res(H,h) ⇒ mat(h) ⊆ mat(H), h admitted, anchor(h) = anchor(H)|mat(h); identity Res for
  admitted h. III: act(p) ⊆ mat(h), anchor(p) = anchor(h)|act(p). V: assigned items in A*.
  IV: Ψ = DesCfg = Kdes, A* = A. VI: typed universe, admitted ⇔ Ψ ∧ local graph ∧ Role.
  VII: singleton profile + unbounded ∀S (S ⊆ C ↔ S ∈ families). Record inheritance clauses are
  vacuous (empty signature), sizes/thresholds empty.
- Field: 0≠1, total functional + and ·, neg, inv on nonzero, and the full ground instance set
  of the field axioms (58) together with F = {0,1}: equivalent to the bounded field axioms.
  Module: total operations, 20 ground laws with W = {w}: complete.
- These clauses are the general bounded clauses evaluated on the witness, not singleton-hardcoded,
  except VII and the profile, which are explicitly specialized.
Verdict: σ' is a faithful set-coded instance of "full DSD formation model (Def 2.2) over a
field and a base with nonempty support" under the VP10 coding. No mathematical defect.

## 4. Remaining gap (precise)
ZFC ⊢ σ' is established modulo the metatheoretic macro lemmas (sound, reviewed above). The step
σ' ⇒ σ_DSD is a coding convention, because V2 does not pin a syntax for σ_DSD; it additionally
uses three small external facts: (a) ∅ and {c} are finite (bijections with 0 and 1), so the
"all subsets" family is the finite-family domain of Clause VII; (b) in W = {w} every finite sum
equals w, so Comp agrees with Σ T; (c) the chosen record/field/module coding is the meaning of
"field", "vector space", "set-coded typed data". All three are elementary and ZFC-provable.
Recommended status: Cor 7.2 = WITNESS_CHECKED + DERIVATION_ARGUMENT_REVIEWED (Claude) /
FORMAL_KERNEL_PROOF_OPEN. The V2 claim ZFC ⊢ σ_DSD is correct as a standard metamathematical
statement (an explicit hereditarily finite construction; in fact provable in much weaker
finite set theory). No manuscript correction required. GPT's optional editorial sentence
(ZFC_FINITE_WITNESS §6, EN/KR) is mathematically accurate; adopt only on author approval.
VP12 direction (semantic lemmas in any membership structure with Empty/adjunction) is the right
route to a kernel version; it remains GPT's track — no duplicate work from me.

## 5. Open registry rows assigned to me
- B08 individual grades (rows 333–351): AGREE all, explicitly including
  `channel_cardinality_obstruction` = P and `static_closure_iv` = P (also stated in bundle 6 §2),
  and `static_closure_ii`/`iii` = P as single declarations (full forms are B12 / B102).
- B11 rows 425–447 (F11/H12): AGREE row by row (category/embedding laws and inclusion
  functor F; ext/coordinate/range lemmas H).
- B13 rows 469–475 (C5/H2): AGREE row by row.
Claude-side OPEN items: none remaining in the current assignment.
