import DSDFormal.FormationB02

/- B02.2/3: strict cross-kind transport on anchored primitive inputs,
   followed by scalar-linear term and finite-family transport.
   Typed same-universe interpretation; base object/set coding OPEN. -/
namespace DSDFormal.Formation.B023

universe u
noncomputable section
open L01 L02 B02

variable {E M P K R E' M' P' K' R' S : Type u}
variable {V : K → Type u} {V' : K' → Type u}
variable {Sig : MaterialSignature.{u}}

structure Reindex (E M P K R E' M' P' K' R' : Type u)
    (V : K → Type u) (V' : K' → Type u) where
  expr : E ≃ E'
  mat : M ≃ M'
  cfg : P ≃ P'
  kind : K ≃ K'
  roleMap : R ≃ R'
  value : (k : K) → V k ≃ V' (kind k)

def Reindex.channel (f : Reindex E M P K R E' M' P' K' R' V V')
    (c : Formation.Channel P M K R V) : Formation.Channel P' M' K' R' V' :=
  ⟨f.cfg c.config, f.mat c.material, f.kind c.kind, f.value c.kind c.value, f.roleMap c.role⟩

variable {f : Reindex E M P K R E' M' P' K' R' V V'}

theorem candidate_injective : Function.Injective f.channel := by
  classical
  intro c d he
  rcases c with ⟨p,a,k,v,r⟩
  rcases d with ⟨q,b,l,w,s⟩
  have hk : k = l := f.kind.injective (congrArg Formation.Channel.kind he)
  subst l
  have hp : p = q := f.cfg.injective (congrArg Formation.Channel.config he)
  have hm : a = b := f.mat.injective (congrArg Formation.Channel.material he)
  have hr : r = s := f.roleMap.injective (congrArg Formation.Channel.role he)
  let get : Formation.Channel P' M' K' R' V' → Option (V' (f.kind k)) :=
    fun ch => if h : ch.kind = f.kind k then some (h ▸ ch.value) else none
  have hv0 : f.value k v = f.value k w := by
    simpa [get, Reindex.channel] using congrArg get he
  have hv : v = w := (f.value k).injective hv0
  subst q
  subst b
  subst s
  subst w
  rfl

theorem candidate_surjective : Function.Surjective f.channel := by
  rintro ⟨p,a,l,v,r⟩
  obtain ⟨p0,hp⟩ := f.cfg.surjective p
  obtain ⟨a0,ha⟩ := f.mat.surjective a
  obtain ⟨k,hk⟩ := f.kind.surjective l
  subst l
  obtain ⟨v0,hv⟩ := (f.value k).surjective v
  obtain ⟨r0,hr⟩ := f.roleMap.surjective r
  refine ⟨⟨p0,a0,k,v0,r0⟩,?_⟩
  simp only [Reindex.channel,hp,ha,hv,hr]

theorem candidate_bijective : Function.Bijective f.channel :=
  ⟨candidate_injective, candidate_surjective⟩

variable {A : FixedInput E M P K R S V Sig}
variable {B : FixedInput E' M' P' K' R' S V' Sig}

/- E1–E8 at the primitive-coordinate level. In particular, E5 and
   configuration describability are NOT fields; they must be derived.
   Support and material signature are fixed. No linear term map yet. -/
structure StrictCoordinates (A : FixedInput E M P K R S V Sig)
    (B : FixedInput E' M' P' K' R' S V' Sig)
    (f : Reindex E M P K R E' M' P' K' R' V V') : Prop where
  relation : ∀ r xs, A.records.relation r xs ↔ B.records.relation r (f.mat ∘ xs)
  annotation : ∀ i xs, B.records.annotation i (f.mat ∘ xs) = A.records.annotation i xs
  exprAnchor : ∀ e, AnchorForward f.mat (A.input.anchored.exprAnchor e)
    (B.input.anchored.exprAnchor (f.expr e))
  exprAnchorReflect : ∀ e, AnchorReflect f.mat (A.input.anchored.exprAnchor e)
    (B.input.anchored.exprAnchor (f.expr e))
  cfgAnchor : ∀ p, AnchorForward f.mat (A.input.anchored.cfgAnchor p)
    (B.input.anchored.cfgAnchor (f.cfg p))
  cfgAnchorReflect : ∀ p, AnchorReflect f.mat (A.input.anchored.cfgAnchor p)
    (B.input.anchored.cfgAnchor (f.cfg p))
  exprAdm : ∀ e, A.input.anchored.base.exprAdm e ↔ B.input.anchored.base.exprAdm (f.expr e)
  exprDes : ∀ e, A.input.anchored.base.exprDes e ↔ B.input.anchored.base.exprDes (f.expr e)
  restriction : ∀ e d, A.input.anchored.base.restriction e d ↔
    B.input.anchored.base.restriction (f.expr e) (f.expr d)
  realization : ∀ e p, A.input.anchored.base.realization e p ↔
    B.input.anchored.base.realization (f.expr e) (f.cfg p)
  cfgAdm : ∀ p, A.input.anchored.base.cfgAdm p ↔ B.input.anchored.base.cfgAdm (f.cfg p)
  coherent : ∀ p, A.input.anchored.base.coherent p ↔ B.input.anchored.base.coherent (f.cfg p)
  boundary : ∀ p, A.input.anchored.base.boundary p ↔ B.input.anchored.base.boundary (f.cfg p)
  graph : ∀ k a v, A.input.anchored.base.assignment k a = some v ↔
    B.input.anchored.base.assignment (f.kind k) (f.mat a) = some (f.value k v)
  zero : ∀ k, f.value k (A.input.anchored.zero k) = B.input.anchored.zero (f.kind k)
  sizeForward : ∀ k s, A.input.sizes k = some s →
    ∃ t, B.input.sizes (f.kind k) = some t ∧
      (∀ v, t.size (f.value k v) = s.size v) ∧ t.delta = s.delta
  sizeReflect : ∀ k, B.input.sizes (f.kind k) ≠ none → A.input.sizes k ≠ none
  role : ∀ p a k r, A.input.anchored.base.role p a k r ↔
    B.input.anchored.base.role (f.cfg p) (f.mat a) (f.kind k) (f.roleMap r)

theorem expr_material_image (h : StrictCoordinates A B f) (e : E) :
    f.mat '' anchorDomain (A.input.anchored.exprAnchor e) =
      anchorDomain (B.input.anchored.exprAnchor (f.expr e)) :=
  anchor_image_eq _ _ _ (h.exprAnchor e) (h.exprAnchorReflect e) f.mat.surjective

theorem active_iff (h : StrictCoordinates A B f) (p : P) (a : M) :
    A.input.anchored.base.active p a ↔ B.input.anchored.base.active (f.cfg p) (f.mat a) := by
  constructor
  · intro ha
    obtain ⟨s,hs⟩ := (A.input.anchored.active_exact p a).mp ha
    exact (B.input.anchored.active_exact (f.cfg p) (f.mat a)).mpr
      ⟨s,h.cfgAnchor p a s hs⟩
  · intro ha
    obtain ⟨s,hs⟩ := (B.input.anchored.active_exact (f.cfg p) (f.mat a)).mp ha
    exact (A.input.anchored.active_exact p a).mpr ⟨s,h.cfgAnchorReflect p a s hs⟩

theorem active_material_image (h : StrictCoordinates A B f) (p : P) :
    f.mat '' {a | A.input.anchored.base.active p a} =
      {a | B.input.anchored.base.active (f.cfg p) a} := by
  ext y
  constructor
  · rintro ⟨a,ha,rfl⟩
    exact (active_iff h p a).mp ha
  · intro hy
    obtain ⟨a,rfl⟩ := f.mat.surjective y
    exact ⟨a,(active_iff h p a).mpr hy,rfl⟩

theorem psi_iff (h : StrictCoordinates A B f) (p : P) :
    Formation.psi A.input.anchored.base p ↔ Formation.psi B.input.anchored.base (f.cfg p) := by
  constructor
  · rintro ⟨e,d,hr,hd,hz,ha,hc,hb⟩
    exact ⟨f.expr e,f.expr d,(h.restriction _ _).mp hr,(h.exprDes _).mp hd,
      (h.realization _ _).mp hz,(h.cfgAdm _).mp ha,(h.coherent _).mp hc,(h.boundary _).mp hb⟩
  · rintro ⟨e,d,hr,hd,hz,ha,hc,hb⟩
    obtain ⟨e0,he⟩ := f.expr.surjective e
    obtain ⟨d0,hde⟩ := f.expr.surjective d
    rw [← he,← hde] at hr
    rw [← hde] at hd hz
    exact ⟨e0,d0,(h.restriction _ _).mpr hr,(h.exprDes _).mpr hd,
      (h.realization _ _).mpr hz,(h.cfgAdm _).mpr ha,(h.coherent _).mpr hc,(h.boundary _).mpr hb⟩

theorem assignment_domain_iff (h : StrictCoordinates A B f) (k : K) (a : M) :
    a ∈ assignmentDomain A.input.anchored.base k ↔
      f.mat a ∈ assignmentDomain B.input.anchored.base (f.kind k) := by
  constructor
  · rintro ⟨v,hv⟩
    exact ⟨f.value k v,(h.graph k a v).mp hv⟩
  · rintro ⟨v,hv⟩
    obtain ⟨w,hw⟩ := (f.value k).surjective v
    rw [← hw] at hv
    exact ⟨w,(h.graph k a w).mpr hv⟩

theorem size_presence_iff (h : StrictCoordinates A B f) (k : K) :
    A.input.sizes k ≠ none ↔ B.input.sizes (f.kind k) ≠ none := by
  constructor
  · intro ha hb
    cases hs : A.input.sizes k with
    | none => exact ha hs
    | some s =>
      obtain ⟨t,ht,_⟩ := h.sizeForward k s hs
      rw [hb] at ht
      cases ht
  · exact h.sizeReflect k

theorem admitted_iff (h : StrictCoordinates A B f) (c : Formation.Channel P M K R V) :
    Formation.admitted A.input.anchored.base c ↔
      Formation.admitted B.input.anchored.base (f.channel c) := by
  rcases c with ⟨p,a,k,v,r⟩
  exact and_congr (psi_iff h p) (and_congr (active_iff h p a)
    (and_congr (h.graph k a v) (h.role p a k r)))

def admittedMap (h : StrictCoordinates A B f) :
    Admitted A.input.anchored.base → Admitted B.input.anchored.base :=
  fun c => ⟨f.channel c.val,(admitted_iff h c.val).mp c.property⟩

theorem admitted_bijective (h : StrictCoordinates A B f) :
    Function.Bijective (admittedMap h) := by
  constructor
  · intro c d he
    apply Subtype.ext
    exact candidate_injective (congrArg (fun x : Admitted B.input.anchored.base => x.val) he)
  · intro c
    obtain ⟨d,he⟩ := candidate_surjective (f := f) c.val
    have hd : Formation.admitted A.input.anchored.base d :=
      (admitted_iff h d).mpr (by rw [he]; exact c.property)
    exact ⟨⟨d,hd⟩,Subtype.ext he⟩

def admittedEquiv (h : StrictCoordinates A B f) :
    Admitted A.input.anchored.base ≃ Admitted B.input.anchored.base :=
  Equiv.ofBijective (admittedMap h) (admitted_bijective h)

theorem finite_family_bijective {X Y : Type u} (e : X ≃ Y) :
    Function.Bijective (fun G : Finset X => G.map e.toEmbedding) := by
  constructor
  · intro G H he
    change G.map e.toEmbedding = H.map e.toEmbedding at he
    ext c
    constructor
    · intro hc
      have hm : e c ∈ G.map e.toEmbedding := Finset.mem_map.mpr ⟨c,hc,rfl⟩
      rw [he] at hm
      obtain ⟨d,hd,hde⟩ := Finset.mem_map.mp hm
      have hdc : d = c := e.injective hde
      exact hdc ▸ hd
    · intro hc
      have hm : e c ∈ H.map e.toEmbedding := Finset.mem_map.mpr ⟨c,hc,rfl⟩
      rw [← he] at hm
      obtain ⟨d,hd,hde⟩ := Finset.mem_map.mp hm
      have hdc : d = c := e.injective hde
      exact hdc ▸ hd
  · intro H
    refine ⟨H.map e.symm.toEmbedding,?_⟩
    ext c
    constructor
    · intro hc
      obtain ⟨d,hd,hde⟩ := Finset.mem_map.mp hc
      obtain ⟨x,hx,hxd⟩ := Finset.mem_map.mp hd
      change e.symm x = d at hxd
      change e d = c at hde
      have heq : x = c := by rw [← hde,← hxd,e.apply_symm_apply]
      exact heq ▸ hx
    · intro hc
      exact Finset.mem_map.mpr ⟨e.symm c,Finset.mem_map.mpr ⟨c,hc,rfl⟩,e.apply_symm_apply c⟩

theorem admitted_family_bijective (h : StrictCoordinates A B f) :
    Function.Bijective (fun G : Finset (Admitted A.input.anchored.base) =>
      G.map (admittedEquiv h).toEmbedding) :=
  finite_family_bijective (admittedEquiv h)

/- E9 is an explicit hypothesis on an actual field-linear isomorphism,
   not inferred from E1–E8. T and T' are defined on admitted channels only. -/
theorem linear_composite_transport {𝕜 W W' : Type u} [Field 𝕜]
    [AddCommGroup W] [Module 𝕜 W] [AddCommGroup W'] [Module 𝕜 W']
    (h : StrictCoordinates A B f)
    (T : Admitted A.input.anchored.base → W)
    (T' : Admitted B.input.anchored.base → W')
    (J : W ≃ₗ[𝕜] W')
    (hterm : ∀ c, J (T c) = T' (admittedMap h c))
    (G : Finset (Admitted A.input.anchored.base)) :
    J (Formation.compose A.input.anchored.base T G) =
      Formation.compose B.input.anchored.base T' (G.map (admittedEquiv h).toEmbedding) := by
  change J (G.sum T) = (G.map (admittedEquiv h).toEmbedding).sum T'
  rw [map_sum,Finset.sum_map]
  apply Finset.sum_congr rfl
  intro c _
  exact hterm c

/- C-02 local negative control: zero-preserving injection Unit → Bool
   with image {false}, source undefined, target assigned true.
   Graph agreement for every source value does not recover the domain
   without the surjectivity used above. Not a full FAS countermodel. -/
theorem graph_iff_without_surjectivity_not_domain :
    (∀ v : Unit, (none : Option Unit) = some v ↔ (some true : Option Bool) = some false) ∧
    (¬ ∃ v : Unit, (none : Option Unit) = some v) ∧
    (∃ v : Bool, (some true : Option Bool) = some v) := by
  refine ⟨?_,?_,⟨true,rfl⟩⟩
  · intro v
    simp
  · rintro ⟨v,hv⟩
    cases hv

end
end DSDFormal.Formation.B023
