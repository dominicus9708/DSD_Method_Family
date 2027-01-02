import DSDFormal.FormationB08
import DSDFormal.FormationB071

/- B081: full cardinal obstruction and term-aware closure laws.
   Same-universe common support, signature and field typed fragment. -/
namespace DSDFormal.Formation.B081

universe u
noncomputable section
open L01 L02 B02 B023 B05 B04 B07 B071

variable {E M P K R E' M' P' K' R' E'' M'' P'' K'' R'' S : Type u}
variable {V : K → Type u} {V' : K' → Type u} {V'' : K'' → Type u}
variable {Sig : MaterialSignature.{u}}
variable {A : FixedInput E M P K R S V Sig}
variable {B : FixedInput E' M' P' K' R' S V' Sig}
variable {C : FixedInput E'' M'' P'' K'' R'' S V'' Sig}
variable (𝕜 : Type u) [Field 𝕜]
variable {W W' W'' : Type u}
variable [AddCommGroup W] [Module 𝕜 W] [AddCommGroup W'] [Module 𝕜 W']
variable [AddCommGroup W''] [Module 𝕜 W'']

/- Cor 6.26: general cardinal, not Nat.card. -/
theorem channel_cardinal_eq {T : Admitted A.input.anchored.base → W}
    {T' : Admitted B.input.anchored.base → W'} (h : StrictIso 𝕜 A B T T') :
    Cardinal.mk (Admitted A.input.anchored.base) =
      Cardinal.mk (Admitted B.input.anchored.base) := by
  obtain ⟨_,hs,_,_⟩ := h
  exact Cardinal.mk_congr (admittedEquiv hs)

theorem channel_cardinal_obstruction (T : Admitted A.input.anchored.base → W)
    (T' : Admitted B.input.anchored.base → W')
    (h : Cardinal.mk (Admitted A.input.anchored.base) ≠
      Cardinal.mk (Admitted B.input.anchored.base)) :
    ¬ StrictIso 𝕜 A B T T' :=
  fun hi => h (channel_cardinal_eq 𝕜 hi)

/- Complete forward-map predicate including the actual term map. -/
def FullForward (A : FixedInput E M P K R S V Sig)
    (B : FixedInput E' M' P' K' R' S V' Sig)
    (T : Admitted A.input.anchored.base → W) (T' : Admitted B.input.anchored.base → W')
    (f : DepMap E M P K R E' M' P' K' R' V V') (J : W →ₗ[𝕜] W') : Prop :=
  ∃ h : ForwardCoordinates A B f, TermCompatible h J T T'

theorem full_forward_id (T : Admitted A.input.anchored.base → W) :
    FullForward 𝕜 A A T T DepMap.idMap LinearMap.id :=
  ⟨forward_id,term_id T⟩

theorem full_forward_comp {T : Admitted A.input.anchored.base → W}
    {T' : Admitted B.input.anchored.base → W'} {T'' : Admitted C.input.anchored.base → W''}
    {f : DepMap E M P K R E' M' P' K' R' V V'}
    {g : DepMap E' M' P' K' R' E'' M'' P'' K'' R'' V' V''}
    {J : W →ₗ[𝕜] W'} {J' : W' →ₗ[𝕜] W''}
    (h1 : FullForward 𝕜 A B T T' f J) (h2 : FullForward 𝕜 B C T' T'' g J') :
    FullForward 𝕜 A C T T'' (f.comp g) (J'.comp J) := by
  obtain ⟨hf,ht⟩ := h1
  obtain ⟨hg,ht'⟩ := h2
  exact ⟨forward_comp hf hg,term_comp ht ht'⟩

/- Thm 6.20(iv), term-aware source-level assembly. -/
theorem static_closure_iv_full (T : Admitted A.input.anchored.base → W)
    (T' : Admitted B.input.anchored.base → W')
    (T'' : Admitted C.input.anchored.base → W'') :
    FullForward 𝕜 A A T T DepMap.idMap LinearMap.id ∧
    FullEmbedding 𝕜 A A T T DepMap.idMap LinearMap.id ∧
    (∀ (f : DepMap E M P K R E' M' P' K' R' V V')
        (g : DepMap E' M' P' K' R' E'' M'' P'' K'' R'' V' V'')
        (J : W →ₗ[𝕜] W') (J' : W' →ₗ[𝕜] W''),
      FullForward 𝕜 A B T T' f J → FullForward 𝕜 B C T' T'' g J' →
        FullForward 𝕜 A C T T'' (f.comp g) (J'.comp J)) ∧
    (∀ (f : DepMap E M P K R E' M' P' K' R' V V')
        (g : DepMap E' M' P' K' R' E'' M'' P'' K'' R'' V' V'')
        (J : W →ₗ[𝕜] W') (J' : W' →ₗ[𝕜] W''),
      FullEmbedding 𝕜 A B T T' f J → FullEmbedding 𝕜 B C T' T'' g J' →
        FullEmbedding 𝕜 A C T T'' (f.comp g) (J'.comp J)) ∧
    (StrictIso 𝕜 A B T T' ↔
      ∃ f : DepMap E M P K R E' M' P' K' R' V V',
        ∃ J : W →ₗ[𝕜] W', f.Bijective ∧ Function.Bijective J ∧
          FullEmbedding 𝕜 A B T T' f J) ∧
    StrictIso 𝕜 A A T T ∧
    (StrictIso 𝕜 A B T T' → StrictIso 𝕜 B A T' T) ∧
    (StrictIso 𝕜 A B T T' → StrictIso 𝕜 B C T' T'' → StrictIso 𝕜 A C T T'') := by
  refine ⟨full_forward_id 𝕜 T,full_embedding_id 𝕜 T,?_,?_,?_,iso_refl 𝕜 T,
    iso_symm 𝕜,iso_trans 𝕜⟩
  · intro _ _ _ _ h h'
    exact full_forward_comp 𝕜 h h'
  · intro _ _ _ _ h h'
    exact full_embedding_comp 𝕜 h h'
  · rw [strictIso_iff_bijective_embedding]
    constructor
    · rintro ⟨f,h,hf,J,hJ,ht⟩
      exact ⟨f,J,hf,hJ,⟨h,hJ.1,ht⟩⟩
    · rintro ⟨f,J,hf,hJ,h⟩
      obtain ⟨hc,_,ht⟩ := h
      exact ⟨f,hc,hf,J,hJ,ht⟩

end
end DSDFormal.Formation.B081
