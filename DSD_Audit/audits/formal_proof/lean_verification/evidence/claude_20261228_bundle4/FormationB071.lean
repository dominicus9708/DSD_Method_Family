import DSDFormal.FormationB07

/- B07.1a (Claude draft): two B07 follow-up obligations recorded by GPT.
   (1) Def 6.4 (R1) converse: the source image-equality form, together with
       forward anchors and injective f_M, gives the anchor-reflection field
       used by B07.EmbeddingCoordinates. With B07.embedding_expr_material this
       makes the two (R1) forms equivalent under (F1) + injectivity.
   (2) Full Def 6.4 embedding with term data: coordinates + an injective
       𝕜-linear J satisfying (F6); identity and composition (Thm 6.5).
       Without injectivity of J the identity coordinates with T = 0 and
       J = 0 satisfy (F6), so the hypothesis cannot be dropped.
   Typed common-S/Sig fragment. -/
namespace DSDFormal.Formation.B071

universe u
noncomputable section
open L01 L02 B02 B023 B07

section R1

variable {M M' S : Type u}

/- (R1) image-equality form ⇒ anchor reflection, given forward anchors and
   injectivity of the material map. -/
theorem reflect_of_image_eq (f : M → M') (hf : Function.Injective f)
    (a : M → Option S) (b : M' → Option S) (hfw : AnchorForward f a b)
    (himg : f '' anchorDomain a = anchorDomain b ∩ Set.range f) : AnchorReflect f a b := by
  intro x s hs
  have hmem : f x ∈ anchorDomain b ∩ Set.range f := ⟨⟨s,hs⟩,x,rfl⟩
  rw [← himg] at hmem
  obtain ⟨y,⟨t,ht⟩,hyx⟩ := hmem
  have hy : y = x := hf hyx
  subst hy
  have h2 := hfw y t ht
  rw [hs] at h2
  cases h2
  exact ht

/- The two forms of (R1) are equivalent under (F1) and injectivity. -/
theorem image_eq_iff_reflect (f : M → M') (hf : Function.Injective f)
    (a : M → Option S) (b : M' → Option S) (hfw : AnchorForward f a b) :
    f '' anchorDomain a = anchorDomain b ∩ Set.range f ↔ AnchorReflect f a b := by
  refine ⟨reflect_of_image_eq f hf a b hfw,?_⟩
  intro hr
  ext y
  constructor
  · rintro ⟨x,⟨s,hs⟩,rfl⟩
    exact ⟨⟨s,hfw x s hs⟩,x,rfl⟩
  · rintro ⟨⟨s,hs⟩,x,rfl⟩
    exact ⟨x,⟨s,hr x s hs⟩,rfl⟩

end R1

section Full

variable {E M P K R E' M' P' K' R' E'' M'' P'' K'' R'' S : Type u}
variable {V : K → Type u} {V' : K' → Type u} {V'' : K'' → Type u}
variable {Sig : MaterialSignature.{u}}
variable {A : FixedInput E M P K R S V Sig}
variable {B : FixedInput E' M' P' K' R' S V' Sig}
variable {C : FixedInput E'' M'' P'' K'' R'' S V'' Sig}
variable (𝕜 : Type u) [Field 𝕜] {W W' W'' : Type u}
variable [AddCommGroup W] [Module 𝕜 W] [AddCommGroup W'] [Module 𝕜 W']
variable [AddCommGroup W''] [Module 𝕜 W'']

/- Def 6.4 in full: coordinates, injective 𝕜-linear J and (F6). -/
def FullEmbedding (A : FixedInput E M P K R S V Sig) (B : FixedInput E' M' P' K' R' S V' Sig)
    (T : Admitted A.input.anchored.base → W) (T' : Admitted B.input.anchored.base → W')
    (f : DepMap E M P K R E' M' P' K' R' V V') (J : W →ₗ[𝕜] W') : Prop :=
  ∃ h : EmbeddingCoordinates A B f, Function.Injective J ∧ TermCompatible h.forward J T T'

theorem full_embedding_id (T : Admitted A.input.anchored.base → W) :
    FullEmbedding 𝕜 A A T T DepMap.idMap LinearMap.id :=
  ⟨embedding_id,Function.injective_id,term_id T⟩

theorem full_embedding_comp {T : Admitted A.input.anchored.base → W}
    {T' : Admitted B.input.anchored.base → W'} {T'' : Admitted C.input.anchored.base → W''}
    {f : DepMap E M P K R E' M' P' K' R' V V'}
    {g : DepMap E' M' P' K' R' E'' M'' P'' K'' R'' V' V''}
    {J : W →ₗ[𝕜] W'} {J' : W' →ₗ[𝕜] W''}
    (h1 : FullEmbedding 𝕜 A B T T' f J) (h2 : FullEmbedding 𝕜 B C T' T'' g J') :
    FullEmbedding 𝕜 A C T T'' (f.comp g) (J'.comp J) := by
  obtain ⟨hf,hJ,ht⟩ := h1
  obtain ⟨hg,hJ',ht'⟩ := h2
  exact ⟨embedding_comp hf hg,hJ'.comp hJ,term_comp ht ht'⟩

/- Thm 6.8 composite statement for a full embedding. -/
theorem full_embedding_composite {T : Admitted A.input.anchored.base → W}
    {T' : Admitted B.input.anchored.base → W'} {f : DepMap E M P K R E' M' P' K' R' V V'}
    {J : W →ₗ[𝕜] W'} (h : FullEmbedding 𝕜 A B T T' f J)
    (G : Finset (Admitted A.input.anchored.base)) :
    ∃ e : Admitted A.input.anchored.base ↪ Admitted B.input.anchored.base,
      J (Formation.compose A.input.anchored.base T G) =
        Formation.compose B.input.anchored.base T' (G.map e) := by
  obtain ⟨hc,_,ht⟩ := h
  exact ⟨_,embedding_composite hc J T T' ht G⟩

/- Why the injectivity of J is a genuine hypothesis of Def 6.4: with
   identity coordinates, zero terms and J = 0, (F6) holds although J is not
   injective as soon as W is nontrivial. -/
theorem zero_term_control [Nontrivial W] :
    TermCompatible (forward_id (A := A)) (0 : W →ₗ[𝕜] W) (fun _ => 0) (fun _ => 0) ∧
      ¬ Function.Injective (0 : W →ₗ[𝕜] W) := by
  refine ⟨fun _ => rfl,?_⟩
  intro hinj
  obtain ⟨x,y,hxy⟩ := exists_pair_ne W
  exact hxy (hinj (by simp))

end Full

end
end DSDFormal.Formation.B071
