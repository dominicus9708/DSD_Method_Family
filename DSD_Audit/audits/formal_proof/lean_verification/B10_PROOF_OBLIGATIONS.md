# B10 / B10D proof obligations (Claude, 2026-12-29)

Base commit: 8699be0b66b21105283bffb1356cddb9629a2a1c (B13 candidate, 475 reports).
New modules: DSDFormal/FormationB10.lean, DSDFormal/FormationB10D.lean (strict, no sorry,
no native_decide, standard axioms only). Registered reports: 475 -> 518 (+43); first 475
lines byte-identical to B13 report 06ca9c56….

## B10 — V2 §7.1 Thm 7.1 (15 declarations)
Typed witness for an arbitrary field 𝕜 and an arbitrary support type S with an element s:
singleton E, M, P, Λ, R (PUnit), V_λ = {0}, Λ^δ = ∅ (sizes = none), empty material
signature in universe u, anchors a ↦ s, all admission/describability/configuration
predicates true, Res(h,h), Realize(h,p), Role(p,a,λ,ρ), W = PUnit (zero 𝕜-space), T = 0.
`thm_7_1`: ∃ W (AddCommGroup, Module 𝕜) A T, Nonempty (FullExpansion A.input T).
Exactness: Ψ = univ, DesCfg = univ, A* = A = univ, channels = {c}, families ∅ / {c},
both composites 0, rank W = 0, finiteness of carriers / admitted channels / families.
Proposed: C11 / H3 / F1.
Not claimed: ZFC set coding (Cor 7.2 — VP10/VP11 track); the base is modelled only by its
support type, as in the whole typed fragment.

## B10 — V2 §7.2 Thm 7.3 (17 declarations)
`Seed`: arbitrary Sig-records on M, α : M → S, pointed V_λ, D_λ ⊆ M, q_λ : D_λ → V_λ,
R₀ ⊆ 𝒫(M)×M×Λ×R with (A,a,λ,ρ) ∈ R₀ → a ∈ A ∩ D_λ.
E = P = Set M, anch(A) = α|_A, Res(e_A,e_B) ⇔ B ⊆ A, Realize(e_A,p_B) ⇔ B ⊆ A,
Role(p_A,a,λ,ρ) ⇔ (A,a,λ,ρ) ∈ R₀, W = (admitted →₀ 𝕜), T(c) = basis vector.
`std_admitted_exact`: admitted c ⇔ key ∈ R₀ ∧ value = q_λ(a) (Clause VI exact set).
`std_formation_finite`: M, Set M, Λ, R, admitted channels, every D_λ finite
(Def 2.3 list: M, E, P, Λ, R, 𝔠, Q_λ).
`thm_7_3`: FixedInput + T + FullExpansion + records/anchors/activity/sizes/channel set exact.
Proposed: F12 / H5.
Scope note: Sig is arbitrary (relations and annotations), more general than "relational";
induced per-subset records are the existing L01.inducedRel of the global records (no
separate field in the typed fragment).

## B10D — V2 Thm 6.17(i) (7 declarations) and Def 6.1 (4 declarations)
Two full models with the same typed carriers, possibly different primitive data, W, T:
`stage_four_determined` (Stage ≤3 data used by Ψ and act agree ⇒ all five Stage-4 fields
equal), `stage_five_determined` (act + assignment ⇒ Stage-5 derived fields),
`stage_six_determined` (Stage ≤3 + assignment + Role ⇒ U, Chan, 𝔠 and Role equal),
`stage_seven_determined` (equal base data and T the restriction of one candidate-level J ⇒
partial term, family domain and every partial composite equal), `term_is_restriction`
(every T is such a restriction), helpers `psi_congr`, `lift_sum`.
Def 6.1: `descriptor` := Stage-7 record of the actual expansion; carriers retained
(full 𝒫 including non-describable configurations, `descriptor_desc_iff`),
`descriptor_components`, `descriptor_unique` (function of input and T).
Proposed: F6 / H5.

Totals proposed: C11 / F19 / H13 = 43.
