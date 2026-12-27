import DSDFormal.FormationB05

/- B04 (Claude draft): V2 Thm 6.14 — strict base-fixed formation
   isomorphism is reflexive, symmetric and transitive — on the B023
   Reindex / StrictCoordinates interface, with an actual field-linear J
   and E9 term compatibility on admitted channels.
   The inverse value maps live over τ_Λ⁻¹ and are transported along
   τ_Λ(τ_Λ⁻¹ k') = k' by an explicit Equiv.cast; every dependent step is
   discharged by substitution lemmas, not by axioms.
   Typed same-universe fragment with common support/signature; the
   identification of 𝕜 with the base scalar field and ZFC coding are OPEN. -/
namespace DSDFormal.Formation.B04

universe u
noncomputable section
open L01 L02 B02 B023

section Reindexing

variable {E M P K R E' M' P' K' R' E'' M'' P'' K'' R'' : Type u}
variable {V : K → Type u} {V' : K' → Type u} {V'' : K'' → Type u}

def rid : Reindex E M P K R E M P K R V V where
  expr := Equiv.refl E
  mat := Equiv.refl M
  cfg := Equiv.refl P
  kind := Equiv.refl K
  roleMap := Equiv.refl R
  value := fun k => Equiv.refl (V k)

/- Inverse fibre map over τ_Λ⁻¹ k', transported along τ_Λ(τ_Λ⁻¹ k') = k'. -/
def rinv (f : Reindex E M P K R E' M' P' K' R' V V') :
    Reindex E' M' P' K' R' E M P K R V' V where
  expr := f.expr.symm
  mat := f.mat.symm
  cfg := f.cfg.symm
  kind := f.kind.symm
  roleMap := f.roleMap.symm
  value := fun k' => ((f.value (f.kind.symm k')).trans
    (Equiv.cast (congrArg V' (f.kind.apply_symm_apply k')))).symm

def rcomp (f : Reindex E M P K R E' M' P' K' R' V V')
    (g : Reindex E' M' P' K' R' E'' M'' P'' K'' R'' V' V'') :
    Reindex E M P K R E'' M'' P'' K'' R'' V V'' where
  expr := f.expr.trans g.expr
  mat := f.mat.trans g.mat
  cfg := f.cfg.trans g.cfg
  kind := f.kind.trans g.kind
  roleMap := f.roleMap.trans g.roleMap
  value := fun k => (f.value k).trans (g.value (f.kind k))

variable (f : Reindex E M P K R E' M' P' K' R' V V')

/- The basic dependent computation: the inverse fibre map undoes the
   forward one, up to the (propositional) kind equality τ⁻¹(τ k) = k. -/
theorem symm_value_heq (k : K) (v : V k) :
    HEq ((rinv f).value (f.kind k) (f.value k v)) v := by
  have key : ∀ (j : K) (hj : j = k) (h : V' (f.kind j) = V' (f.kind k)),
      HEq (((f.value j).trans (Equiv.cast h)).symm (f.value k v)) v := by
    intro j hj h
    subst hj
    simp
  exact key _ (f.kind.symm_apply_apply k) _

theorem channel_symm_channel (c : Formation.Channel P M K R V) :
    (rinv f).channel (f.channel c) = c := by
  rcases c with ⟨p,a,k,v,r⟩
  have key : ∀ (j : K) (hj : j = k) (w : V j), HEq w v →
      (⟨p,a,j,w,r⟩ : Formation.Channel P M K R V) = ⟨p,a,k,v,r⟩ := by
    intro j hj w hw
    subst hj
    cases hw
    rfl
  have h := key (f.kind.symm (f.kind k)) (f.kind.symm_apply_apply k)
    ((rinv f).value (f.kind k) (f.value k v)) (symm_value_heq f k v)
  simpa [Reindex.channel, rinv] using h

theorem channel_trans (g : Reindex E' M' P' K' R' E'' M'' P'' K'' R'' V' V'')
    (c : Formation.Channel P M K R V) :
    (rcomp f g).channel c = g.channel (f.channel c) := rfl

theorem channel_refl (c : Formation.Channel P M K R V) :
    (rid : Reindex E M P K R E M P K R V V).channel c = c := rfl

end Reindexing

section Strict

variable {E M P K R E' M' P' K' R' E'' M'' P'' K'' R'' S : Type u}
variable {V : K → Type u} {V' : K' → Type u} {V'' : K'' → Type u}
variable {Sig : MaterialSignature.{u}}
variable {A : FixedInput E M P K R S V Sig}
variable {B : FixedInput E' M' P' K' R' S V' Sig}
variable {C : FixedInput E'' M'' P'' K'' R'' S V'' Sig}

/- Dependent transport lemmas used for the inverse. -/
theorem assignment_heq {D : Formation.Premodel E M P K R V} {j k : K} (hj : j = k)
    (a : M) (w : V j) (v : V k) (hw : HEq w v) :
    D.assignment j a = some w ↔ D.assignment k a = some v := by
  subst hj
  cases hw
  rfl

theorem zero_heq (z : (k : K) → V k) {j k : K} (hj : j = k) (w : V j)
    (hw : HEq w (z k)) : w = z j := by
  subst hj
  exact eq_of_heq hw

theorem strict_refl : StrictCoordinates A A rid := by
  refine ⟨fun _ _ => Iff.rfl,fun _ _ => rfl,?_,?_,?_,?_,fun _ => Iff.rfl,fun _ => Iff.rfl,
    fun _ _ => Iff.rfl,fun _ _ => Iff.rfl,fun _ => Iff.rfl,fun _ => Iff.rfl,fun _ => Iff.rfl,
    fun _ _ _ => Iff.rfl,fun _ => rfl,?_,fun _ h => h,fun _ _ _ _ => Iff.rfl⟩
  · intro e x s hs; exact hs
  · intro e x s hs; exact hs
  · intro p x s hs; exact hs
  · intro p x s hs; exact hs
  · intro k s hs
    exact ⟨s,hs,fun _ => rfl,rfl⟩

theorem strict_symm {f : Reindex E M P K R E' M' P' K' R' V V'}
    (h : StrictCoordinates A B f) : StrictCoordinates B A (rinv f) := by
  constructor
  · intro r ys
    have := h.relation r (f.mat.symm ∘ ys)
    have hc : f.mat ∘ (f.mat.symm ∘ ys) = ys := by
      funext x; simp
    rw [hc] at this
    exact this.symm
  · intro i ys
    have := h.annotation i (f.mat.symm ∘ ys)
    have hc : f.mat ∘ (f.mat.symm ∘ ys) = ys := by
      funext x; simp
    rw [hc] at this
    exact this.symm
  · intro e x s hs
    have := h.exprAnchorReflect (f.expr.symm e) (f.mat.symm x) s
    simpa [rinv] using this (by simpa using hs)
  · intro e x s hs
    have := h.exprAnchor (f.expr.symm e) (f.mat.symm x) s (by simpa [rinv] using hs)
    simpa using this
  · intro p x s hs
    have := h.cfgAnchorReflect (f.cfg.symm p) (f.mat.symm x) s
    simpa [rinv] using this (by simpa using hs)
  · intro p x s hs
    have := h.cfgAnchor (f.cfg.symm p) (f.mat.symm x) s (by simpa [rinv] using hs)
    simpa using this
  · intro e
    have := h.exprAdm (f.expr.symm e)
    simpa [rinv] using this.symm
  · intro e
    have := h.exprDes (f.expr.symm e)
    simpa [rinv] using this.symm
  · intro e d
    have := h.restriction (f.expr.symm e) (f.expr.symm d)
    simpa [rinv] using this.symm
  · intro e p
    have := h.realization (f.expr.symm e) (f.cfg.symm p)
    simpa [rinv] using this.symm
  · intro p
    have := h.cfgAdm (f.cfg.symm p)
    simpa [rinv] using this.symm
  · intro p
    have := h.coherent (f.cfg.symm p)
    simpa [rinv] using this.symm
  · intro p
    have := h.boundary (f.cfg.symm p)
    simpa [rinv] using this.symm
  · intro k' a' v'
    obtain ⟨k,rfl⟩ := f.kind.surjective k'
    obtain ⟨a,rfl⟩ := f.mat.surjective a'
    obtain ⟨v,rfl⟩ := (f.value k).surjective v'
    have hA := assignment_heq (D := A.input.anchored.base) (f.kind.symm_apply_apply k) a
      ((rinv f).value (f.kind k) (f.value k v)) v (symm_value_heq f k v)
    have hm : (rinv f).mat (f.mat a) = a := f.mat.symm_apply_apply a
    rw [hm]
    exact (h.graph k a v).symm.trans hA.symm
  · intro k'
    obtain ⟨k,rfl⟩ := f.kind.surjective k'
    have hz : B.input.anchored.zero (f.kind k) = f.value k (A.input.anchored.zero k) :=
      (h.zero k).symm
    rw [hz]
    exact zero_heq A.input.anchored.zero (f.kind.symm_apply_apply k) _
      (symm_value_heq f k (A.input.anchored.zero k))
  · intro k' t ht
    obtain ⟨k,rfl⟩ := f.kind.surjective k'
    have hne : A.input.sizes k ≠ none := h.sizeReflect k (by rw [ht]; simp)
    obtain ⟨s,hs⟩ := Option.ne_none_iff_exists'.mp hne
    obtain ⟨t0,ht0,hsz,hdel⟩ := h.sizeForward k s hs
    rw [ht] at ht0
    cases ht0
    have key : ∀ (j : K) (hj : j = k) (g : V' (f.kind k) → V j),
        (∀ v, HEq (g (f.value k v)) v) →
        ∃ s', A.input.sizes j = some s' ∧ (∀ v', s'.size (g v') = t.size v') ∧
          s'.delta = t.delta := by
      intro j hj g hg
      subst hj
      refine ⟨s,hs,?_,hdel.symm⟩
      intro v'
      obtain ⟨v,rfl⟩ := (f.value j).surjective v'
      rw [eq_of_heq (hg v)]
      exact (hsz v).symm
    exact key (f.kind.symm (f.kind k)) (f.kind.symm_apply_apply k)
      ((rinv f).value (f.kind k)) (symm_value_heq f k)
  · intro k' hk'
    obtain ⟨k,rfl⟩ := f.kind.surjective k'
    have : A.input.sizes k ≠ none := by
      have e : (rinv f).kind (f.kind k) = k := f.kind.symm_apply_apply k
      rw [e] at hk'
      exact hk'
    exact (size_presence_iff h k).mp this
  · intro p a k r
    have := h.role (f.cfg.symm p) (f.mat.symm a) (f.kind.symm k) (f.roleMap.symm r)
    simpa [rinv] using this.symm

theorem strict_trans {f : Reindex E M P K R E' M' P' K' R' V V'}
    {g : Reindex E' M' P' K' R' E'' M'' P'' K'' R'' V' V''}
    (hf : StrictCoordinates A B f) (hg : StrictCoordinates B C g) :
    StrictCoordinates A C (rcomp f g) := by
  constructor
  · intro r xs
    exact (hf.relation r xs).trans (hg.relation r (f.mat ∘ xs))
  · intro i xs
    exact (hg.annotation i (f.mat ∘ xs)).trans (hf.annotation i xs)
  · intro e x s hs
    exact hg.exprAnchor (f.expr e) (f.mat x) s (hf.exprAnchor e x s hs)
  · intro e x s hs
    exact hf.exprAnchorReflect e x s (hg.exprAnchorReflect (f.expr e) (f.mat x) s hs)
  · intro p x s hs
    exact hg.cfgAnchor (f.cfg p) (f.mat x) s (hf.cfgAnchor p x s hs)
  · intro p x s hs
    exact hf.cfgAnchorReflect p x s (hg.cfgAnchorReflect (f.cfg p) (f.mat x) s hs)
  · intro e; exact (hf.exprAdm e).trans (hg.exprAdm (f.expr e))
  · intro e; exact (hf.exprDes e).trans (hg.exprDes (f.expr e))
  · intro e d; exact (hf.restriction e d).trans (hg.restriction (f.expr e) (f.expr d))
  · intro e p; exact (hf.realization e p).trans (hg.realization (f.expr e) (f.cfg p))
  · intro p; exact (hf.cfgAdm p).trans (hg.cfgAdm (f.cfg p))
  · intro p; exact (hf.coherent p).trans (hg.coherent (f.cfg p))
  · intro p; exact (hf.boundary p).trans (hg.boundary (f.cfg p))
  · intro k a v
    exact (hf.graph k a v).trans (hg.graph (f.kind k) (f.mat a) (f.value k v))
  · intro k
    change g.value (f.kind k) (f.value k (A.input.anchored.zero k)) = _
    rw [hf.zero k,hg.zero (f.kind k)]
    rfl
  · intro k s hs
    obtain ⟨t,ht,hsz,hd⟩ := hf.sizeForward k s hs
    obtain ⟨u,hu,husz,hud⟩ := hg.sizeForward (f.kind k) t ht
    exact ⟨u,hu,fun v => (husz (f.value k v)).trans (hsz v),hud.trans hd⟩
  · intro k hk
    exact hf.sizeReflect k (hg.sizeReflect (f.kind k) hk)
  · intro p a k r
    exact (hf.role p a k r).trans (hg.role (f.cfg p) (f.mat a) (f.kind k) (f.roleMap r))

/- Strict base-fixed formation isomorphism with term data (Def 6.10 incl. E9). -/
def StrictIso (𝕜 : Type u) [Field 𝕜]
    (A : FixedInput E M P K R S V Sig) (B : FixedInput E' M' P' K' R' S V' Sig)
    {W W' : Type u} [AddCommGroup W] [Module 𝕜 W] [AddCommGroup W'] [Module 𝕜 W']
    (T : Admitted A.input.anchored.base → W) (T' : Admitted B.input.anchored.base → W') :
    Prop :=
  ∃ f : Reindex E M P K R E' M' P' K' R' V V', ∃ h : StrictCoordinates A B f,
    ∃ J : W ≃ₗ[𝕜] W', ∀ c, J (T c) = T' (admittedMap h c)

variable (𝕜 : Type u) [Field 𝕜]
variable {W W' W'' : Type u}
variable [AddCommGroup W] [Module 𝕜 W] [AddCommGroup W'] [Module 𝕜 W']
variable [AddCommGroup W''] [Module 𝕜 W'']

theorem iso_refl (T : Admitted A.input.anchored.base → W) : StrictIso 𝕜 A A T T := by
  refine ⟨rid,strict_refl,LinearEquiv.refl 𝕜 W,?_⟩
  intro c
  rfl

theorem iso_symm {T : Admitted A.input.anchored.base → W}
    {T' : Admitted B.input.anchored.base → W'} (h : StrictIso 𝕜 A B T T') :
    StrictIso 𝕜 B A T' T := by
  obtain ⟨f,hs,J,hJ⟩ := h
  refine ⟨(rinv f),strict_symm hs,J.symm,?_⟩
  intro c'
  obtain ⟨c,rfl⟩ := (admitted_bijective hs).2 c'
  have hc : admittedMap (strict_symm hs) (admittedMap hs c) = c :=
    Subtype.ext (channel_symm_channel f c.val)
  rw [hc,← hJ c]
  exact J.symm_apply_apply (T c)

theorem iso_trans {T : Admitted A.input.anchored.base → W}
    {T' : Admitted B.input.anchored.base → W'} {T'' : Admitted C.input.anchored.base → W''}
    (h1 : StrictIso 𝕜 A B T T') (h2 : StrictIso 𝕜 B C T' T'') :
    StrictIso 𝕜 A C T T'' := by
  obtain ⟨f,hf,J,hJ⟩ := h1
  obtain ⟨g,hg,K0,hK⟩ := h2
  refine ⟨rcomp f g,strict_trans hf hg,J.trans K0,?_⟩
  intro c
  have hc : admittedMap (strict_trans hf hg) c = admittedMap hg (admittedMap hf c) :=
    Subtype.ext rfl
  rw [hc,← hK,← hJ]
  rfl

/- Link to the B05.1 staged interface: StrictIso is exactly nonemptiness
   of the Stage-7 comparison set. -/
theorem iso_iff_stage_seven (T : Admitted A.input.anchored.base → W)
    (T' : Admitted B.input.anchored.base → W') :
    StrictIso 𝕜 A B T T' ↔ (B05.I 𝕜 T T' 7).Nonempty := by
  rw [B05.strict_nonempty_iff]
  constructor
  · rintro ⟨f,h,J,hJ⟩
    exact ⟨⟨f,h.zero,J⟩,h,J,fun _ => rfl,hJ⟩
  · rintro ⟨θ,h,J,_,hJ⟩
    exact ⟨θ.index,h,J,hJ⟩

end Strict

end
end DSDFormal.Formation.B04
