import DSDFormal.FormationB052
import DSDFormal.FormationB07
import DSDFormal.FormationB03
import DSDFormal.FormationB06

/- B08 (Claude draft): V2 §6.4–6.5.
   * Thm 6.20 (static formation closure) (i), (ii), (iii)-partial, (iv), (v),
     assembled from the kernel-checked components; (iii) is the
     I₃ = I₄ / channel / composite part of Thm 6.17, whose item (i) is OPEN.
   * Def 6.21 and Prop 6.22: composite-level coincidence with a fixed J
     under strict non-equivalence, on full models (L: one channel with term
     0; M: two channels with terms 1 and −1; J = id_ℝ).
   * Thm 6.23: the nine conditions (E1)–(E9) as a family indexed by Fin 9 on
     candidate tuples (Reindex, J); all hold for some candidate iff strict
     isomorphism; hence the layerwise obstruction.
   * Cor 6.24 (assignment domains), Cor 6.25 (roles), Cor 6.26 (channel
     cardinality).
   Typed common-S/Sig fragment; 𝕜 ↔ 𝔽 identification and ZFC coding OPEN. -/
namespace DSDFormal.Formation.B08

universe u
noncomputable section
open L01 L02 B02 B023 B05 B04

section General

variable {E M P K R E' M' P' K' R' S : Type u}
variable {V : K → Type u} {V' : K' → Type u}
variable {Sig : MaterialSignature.{u}}
variable {A : FixedInput E M P K R S V Sig}
variable {B : FixedInput E' M' P' K' R' S V' Sig}
variable (𝕜 : Type u) [Field 𝕜] {W W' : Type u}
variable [AddCommGroup W] [Module 𝕜 W] [AddCommGroup W'] [Module 𝕜 W']

/- ---------- Thm 6.23: the nine conditions on a candidate tuple ---------- -/

/- Condition i ∈ {0,…,8} is (E(i+1)) of Def 6.10 for the candidate (f, J).
   Zero preservation of the pointed-space bijections is recorded with E6
   because Reindex stores plain equivalences. E9 is stated on admitted pairs,
   so it does not presuppose (E1)–(E8). -/
def Condition (A : FixedInput E M P K R S V Sig) (B : FixedInput E' M' P' K' R' S V' Sig)
    (T : Admitted A.input.anchored.base → W) (T' : Admitted B.input.anchored.base → W')
    (f : Reindex E M P K R E' M' P' K' R' V V') (J : W ≃ₗ[𝕜] W') : Fin 9 → Prop
  | 0 => (∀ r xs, A.records.relation r xs ↔ B.records.relation r (f.mat ∘ xs)) ∧
      (∀ i xs, B.records.annotation i (f.mat ∘ xs) = A.records.annotation i xs) ∧
      (∀ e, AnchorForward f.mat (A.input.anchored.exprAnchor e)
        (B.input.anchored.exprAnchor (f.expr e))) ∧
      (∀ e, AnchorReflect f.mat (A.input.anchored.exprAnchor e)
        (B.input.anchored.exprAnchor (f.expr e))) ∧
      (∀ p, AnchorForward f.mat (A.input.anchored.cfgAnchor p)
        (B.input.anchored.cfgAnchor (f.cfg p))) ∧
      (∀ p, AnchorReflect f.mat (A.input.anchored.cfgAnchor p)
        (B.input.anchored.cfgAnchor (f.cfg p)))
  | 1 => (∀ e, A.input.anchored.base.exprAdm e ↔ B.input.anchored.base.exprAdm (f.expr e)) ∧
      (∀ e, A.input.anchored.base.exprDes e ↔ B.input.anchored.base.exprDes (f.expr e))
  | 2 => (∀ e d, A.input.anchored.base.restriction e d ↔
        B.input.anchored.base.restriction (f.expr e) (f.expr d)) ∧
      (∀ e p, A.input.anchored.base.realization e p ↔
        B.input.anchored.base.realization (f.expr e) (f.cfg p))
  | 3 => (∀ p, A.input.anchored.base.cfgAdm p ↔ B.input.anchored.base.cfgAdm (f.cfg p)) ∧
      (∀ p, A.input.anchored.base.coherent p ↔ B.input.anchored.base.coherent (f.cfg p)) ∧
      (∀ p, A.input.anchored.base.boundary p ↔ B.input.anchored.base.boundary (f.cfg p))
  | 4 => ∀ k a, a ∈ assignmentDomain A.input.anchored.base k ↔
      f.mat a ∈ assignmentDomain B.input.anchored.base (f.kind k)
  | 5 => (∀ k a v, A.input.anchored.base.assignment k a = some v ↔
        B.input.anchored.base.assignment (f.kind k) (f.mat a) = some (f.value k v)) ∧
      (∀ k, f.value k (A.input.anchored.zero k) = B.input.anchored.zero (f.kind k))
  | 6 => (∀ k s, A.input.sizes k = some s →
        ∃ t, B.input.sizes (f.kind k) = some t ∧
          (∀ v, t.size (f.value k v) = s.size v) ∧ t.delta = s.delta) ∧
      (∀ k, B.input.sizes (f.kind k) ≠ none → A.input.sizes k ≠ none)
  | 7 => ∀ p a k r, A.input.anchored.base.role p a k r ↔
      B.input.anchored.base.role (f.cfg p) (f.mat a) (f.kind k) (f.roleMap r)
  | 8 => ∀ (c : Formation.Channel P M K R V) (hc : Formation.admitted A.input.anchored.base c)
      (hc' : Formation.admitted B.input.anchored.base (f.channel c)),
      J (T ⟨c,hc⟩) = T' ⟨f.channel c,hc'⟩

theorem coordinates_of_conditions {T : Admitted A.input.anchored.base → W}
    {T' : Admitted B.input.anchored.base → W'} {f : Reindex E M P K R E' M' P' K' R' V V'}
    {J : W ≃ₗ[𝕜] W'} (h : ∀ i, Condition 𝕜 A B T T' f J i) : StrictCoordinates A B f := by
  obtain ⟨h1,h2,h3,h4,h5,h6⟩ := h 0
  obtain ⟨h7,h8⟩ := h 1
  obtain ⟨h9,h10⟩ := h 2
  obtain ⟨h11,h12,h13⟩ := h 3
  obtain ⟨h14,h15⟩ := h 5
  obtain ⟨h16,h17⟩ := h 6
  exact ⟨h1,h2,h3,h4,h5,h6,h7,h8,h9,h10,h11,h12,h13,h14,h15,h16,h17,h 7⟩

/- Strict isomorphism holds exactly when some candidate satisfies all nine. -/
theorem strictIso_iff_all_conditions (T : Admitted A.input.anchored.base → W)
    (T' : Admitted B.input.anchored.base → W') :
    StrictIso 𝕜 A B T T' ↔
      ∃ f : Reindex E M P K R E' M' P' K' R' V V', ∃ J : W ≃ₗ[𝕜] W',
        ∀ i, Condition 𝕜 A B T T' f J i := by
  constructor
  · rintro ⟨f,h,J,hJ⟩
    refine ⟨f,J,?_⟩
    intro i
    fin_cases i
    · exact ⟨h.relation,h.annotation,h.exprAnchor,h.exprAnchorReflect,h.cfgAnchor,
        h.cfgAnchorReflect⟩
    · exact ⟨h.exprAdm,h.exprDes⟩
    · exact ⟨h.restriction,h.realization⟩
    · exact ⟨h.cfgAdm,h.coherent,h.boundary⟩
    · exact assignment_domain_iff h
    · exact ⟨h.graph,h.zero⟩
    · exact ⟨h.sizeForward,h.sizeReflect⟩
    · exact h.role
    · intro c hc hc'
      exact hJ ⟨c,hc⟩
  · rintro ⟨f,J,h⟩
    have hs := coordinates_of_conditions 𝕜 h
    refine ⟨f,hs,J,?_⟩
    intro c
    exact h 8 c.val c.prop _

/- Thm 6.23 (layerwise obstruction). -/
theorem layerwise_obstruction (T : Admitted A.input.anchored.base → W)
    (T' : Admitted B.input.anchored.base → W')
    (h : ∀ (f : Reindex E M P K R E' M' P' K' R' V V') (J : W ≃ₗ[𝕜] W'),
      ∃ i, ¬ Condition 𝕜 A B T T' f J i) :
    ¬ StrictIso 𝕜 A B T T' := by
  rw [strictIso_iff_all_conditions]
  rintro ⟨f,J,hall⟩
  obtain ⟨i,hi⟩ := h f J
  exact hi (hall i)

/- Cor 6.24 (assignment-domain obstruction). -/
theorem assignment_domain_obstruction (T : Admitted A.input.anchored.base → W)
    (T' : Admitted B.input.anchored.base → W')
    (h : ∀ f : Reindex E M P K R E' M' P' K' R' V V',
      ¬ ∀ k a, a ∈ assignmentDomain A.input.anchored.base k ↔
        f.mat a ∈ assignmentDomain B.input.anchored.base (f.kind k)) :
    ¬ StrictIso 𝕜 A B T T' := by
  rintro ⟨f,hs,_,_⟩
  exact h f (assignment_domain_iff hs)

/- Cor 6.25 (role obstruction). -/
theorem role_obstruction (T : Admitted A.input.anchored.base → W)
    (T' : Admitted B.input.anchored.base → W')
    (h : ∀ f : Reindex E M P K R E' M' P' K' R' V V',
      ¬ ∀ p a k r, A.input.anchored.base.role p a k r ↔
        B.input.anchored.base.role (f.cfg p) (f.mat a) (f.kind k) (f.roleMap r)) :
    ¬ StrictIso 𝕜 A B T T' := by
  rintro ⟨f,hs,_,_⟩
  exact h f hs.role

/- Cor 6.26 (channel-cardinality obstruction). -/
theorem channel_cardinality_obstruction (T : Admitted A.input.anchored.base → W)
    (T' : Admitted B.input.anchored.base → W')
    (h : Nat.card (Admitted A.input.anchored.base) ≠ Nat.card (Admitted B.input.anchored.base)) :
    ¬ StrictIso 𝕜 A B T T' := by
  rintro ⟨f,hs,_,_⟩
  exact h (Nat.card_congr (admittedEquiv hs))

/- ---------- Def 6.21 ---------- -/

def Coincident (J : W ≃ₗ[𝕜] W') (T : Admitted A.input.anchored.base → W)
    (T' : Admitted B.input.anchored.base → W')
    (FL : Finset (Admitted A.input.anchored.base))
    (FM : Finset (Admitted B.input.anchored.base)) : Prop :=
  FL.Nonempty ∧ FM.Nonempty ∧
    J (Formation.compose A.input.anchored.base T FL) =
      Formation.compose B.input.anchored.base T' FM

def CoincidenceUnderNonEquivalence (J : W ≃ₗ[𝕜] W') (T : Admitted A.input.anchored.base → W)
    (T' : Admitted B.input.anchored.base → W') : Prop :=
  ¬ StrictIso 𝕜 A B T T' ∧ ∃ FL FM, Coincident 𝕜 J T T' FL FM

end General

/- ---------- Thm 6.20 (static formation closure), assembled ---------- -/

section Closure

variable {E M P K R E' M' P' K' R' E'' M'' P'' K'' R'' S : Type u}
variable {V : K → Type u} {V' : K' → Type u} {V'' : K'' → Type u}
variable {Sig : MaterialSignature.{u}}

/- (i) unique full closure expansion of every primitive core. -/
theorem static_closure_i (A : PrimitiveInput E M P K R S V) {W : Type u} [AddCommMonoid W]
    (T : Admitted A.anchored.base → W) (hcore : primitiveCore A.anchored) :
    ∃ X : FullExpansion A T, ∀ Y : FullExpansion A T, Y = X :=
  ⟨expandCore A T hcore,fun Y => full_expansion_unique A T Y _⟩

/- (ii) coherent reduction chain and the trace criterion for admission. -/
theorem static_closure_ii (A : FixedInput E M P K R S V Sig) {W : Type u}
    (T : Admitted A.input.anchored.base → W) {i j k : ℕ} (hij : i ≤ j) (hjk : j ≤ k) :
    (∀ x : B03.Rec (B03.StageData E M P K R S V Sig W) k,
      B03.reduce _ hij (B03.reduce _ hjk x) = B03.reduce _ (hij.trans hjk) x) ∧
    B03.reduce _ hij (B03.truncate _ (B03.fullRecord A T) j) =
      B03.truncate _ (B03.fullRecord A T) i ∧
    ∀ c : Formation.Channel P M K R V,
      Formation.admitted A.input.anchored.base c ↔ ∃ H h, Formation.trace A.input.anchored.base c H h :=
  ⟨fun _ => rfl,rfl,Formation.channel_iff_trace _⟩

variable (𝕜 : Type u) [Field 𝕜] {W W' W'' : Type u}
variable [AddCommGroup W] [Module 𝕜 W] [AddCommGroup W'] [Module 𝕜 W']
variable [AddCommGroup W''] [Module 𝕜 W'']

/- (iii), the part available here: Stage 4 never branches (I₃ = I₄). -/
theorem static_closure_iii (A : FixedInput E M P K R S V Sig)
    (B : FixedInput E' M' P' K' R' S V' Sig)
    (T : Admitted A.input.anchored.base → W) (T' : Admitted B.input.anchored.base → W') :
    I 𝕜 T T' 3 = I 𝕜 T T' 4 :=
  B06.stage_three_eq_four 𝕜 T T'

/- (iv) identities, composition, bijective-embedding characterization and
   equivalence-relation laws. -/
theorem static_closure_iv (A : FixedInput E M P K R S V Sig)
    (B : FixedInput E' M' P' K' R' S V' Sig) (C : FixedInput E'' M'' P'' K'' R'' S V'' Sig)
    (T : Admitted A.input.anchored.base → W) (T' : Admitted B.input.anchored.base → W')
    (T'' : Admitted C.input.anchored.base → W'') :
    B07.ForwardCoordinates A A B07.DepMap.idMap ∧
    B07.EmbeddingCoordinates A A B07.DepMap.idMap ∧
    (∀ (f : B07.DepMap E M P K R E' M' P' K' R' V V')
        (g : B07.DepMap E' M' P' K' R' E'' M'' P'' K'' R'' V' V''),
      B07.EmbeddingCoordinates A B f → B07.EmbeddingCoordinates B C g →
        B07.EmbeddingCoordinates A C (f.comp g)) ∧
    (StrictIso 𝕜 A B T T' ↔
      ∃ g : B07.DepMap E M P K R E' M' P' K' R' V V', ∃ h : B07.EmbeddingCoordinates A B g,
        g.Bijective ∧ ∃ J : W →ₗ[𝕜] W', Function.Bijective J ∧
          B07.TermCompatible h.forward J T T') ∧
    StrictIso 𝕜 A A T T ∧
    (StrictIso 𝕜 A B T T' → StrictIso 𝕜 B A T' T) ∧
    (StrictIso 𝕜 A B T T' → StrictIso 𝕜 B C T' T'' → StrictIso 𝕜 A C T T'') :=
  ⟨B07.forward_id,B07.embedding_id,fun _ _ hf hg => B07.embedding_comp hf hg,
    B07.strictIso_iff_bijective_embedding 𝕜 T T',iso_refl 𝕜 T,iso_symm 𝕜,iso_trans 𝕜⟩

/- (v) for every strictly non-isomorphic pair: unique first branching index,
   not 4, symmetric, invariant under strict isomorphism of either argument. -/
theorem static_closure_v {A : FixedInput E M P K R S V Sig}
    {B : FixedInput E' M' P' K' R' S V' Sig}
    (T : Admitted A.input.anchored.base → W) (T' : Admitted B.input.anchored.base → W')
    (hn : ¬ StrictIso 𝕜 A B T T') :
    (∃! k : Fin 8, FirstBranch 𝕜 T T' k) ∧ ¬ FirstBranch 𝕜 T T' 4 ∧
      (∀ k, FirstBranch 𝕜 T T' k ↔ FirstBranch 𝕜 T' T k) ∧
      ∀ {E₁ M₁ P₁ K₁ R₁ E₂ M₂ P₂ K₂ R₂ : Type u} {V₁ : K₁ → Type u} {V₂ : K₂ → Type u}
        {A₁ : FixedInput E₁ M₁ P₁ K₁ R₁ S V₁ Sig} {B₁ : FixedInput E₂ M₂ P₂ K₂ R₂ S V₂ Sig}
        {W₁ W₂ : Type u} [AddCommGroup W₁] [Module 𝕜 W₁] [AddCommGroup W₂] [Module 𝕜 W₂]
        (T₁ : Admitted A₁.input.anchored.base → W₁) (T₂ : Admitted B₁.input.anchored.base → W₂),
        StrictIso 𝕜 A A₁ T T₁ → StrictIso 𝕜 B B₁ T' T₂ →
          ∀ k, FirstBranch 𝕜 T T' k ↔ FirstBranch 𝕜 T₁ T₂ k := by
  have h7 : I 𝕜 T T' 7 = ∅ := by
    rw [← Set.not_nonempty_iff_eq_empty,← iso_iff_stage_seven]
    exact hn
  refine ⟨first_branch_exists_unique 𝕜 T T' h7,B06.not_first_branch_four 𝕜 T T',
    B052.first_branch_symm 𝕜 T T',?_⟩
  intro _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ T₁ T₂ hL hR k
  exact B052.first_branch_strict_invariant 𝕜 T T₁ T' T₂ hL hR k

end Closure

/- ---------- Prop 6.22 witness on full models ---------- -/

def lBase : Formation.Premodel Unit Unit Unit Unit Unit B03.qV where
  exprAdm := fun _ => True
  exprDes := fun _ => True
  restriction := fun _ _ => True
  realization := fun _ _ => True
  cfgAdm := fun _ => True
  coherent := fun _ => True
  boundary := fun _ => True
  active := fun _ _ => True
  assignment := fun _ _ => some (1 : ℝ)
  role := fun _ _ _ _ => True

def lAnchored : AnchoredPremodel Unit Unit Unit Unit Unit Unit B03.qV where
  base := lBase
  signature := emptySignature
  records := B03.qRecords
  exprAnchor := fun _ _ => some ()
  cfgAnchor := fun _ _ => some ()
  active_exact := fun _ _ => ⟨fun _ => ⟨(),rfl⟩,fun _ => trivial⟩
  zero := fun _ => (0 : ℝ)

def lInput : FixedInput Unit Unit Unit Unit Unit Unit B03.qV emptySignature where
  input := { anchored := lAnchored, sizes := fun _ => none }
  signature_eq := rfl

theorem l_core : primitiveCore lAnchored :=
  ⟨fun _ _ => trivial,⟨fun _ _ _ => B03.const_preserves,fun _ _ _ => trivial,
    fun _ _ => trivial⟩,fun _ _ _ => B03.const_preserves,
    fun _ _ _ _ => ⟨(),⟨(),(),trivial,trivial,trivial,trivial,trivial,trivial⟩,trivial⟩⟩

def c0 : Admitted lInput.input.anchored.base :=
  ⟨⟨(),(),(),(1 : ℝ),()⟩,⟨⟨(),(),trivial,trivial,trivial,trivial,trivial,trivial⟩,trivial,rfl,
    trivial⟩⟩

theorem l_admitted_unique (c : Admitted lInput.input.anchored.base) : c = c0 := by
  rcases c with ⟨⟨p,a,k,v,r⟩,hc⟩
  cases p; cases a; cases k; cases r
  have hv : some (1 : ℝ) = some v := hc.2.2.1
  cases Option.some.inj hv
  rfl

def dM (b : Bool) : Admitted B03.qInput.input.anchored.base :=
  ⟨B03.chan b,B03.chan_admitted b⟩

def termL0 : Admitted lInput.input.anchored.base → ℝ := fun _ => 0
def termPM : Admitted B03.qInput.input.anchored.base → ℝ :=
  fun c => if c.val.role then 1 else -1

theorem l_full : Nonempty (FullExpansion lInput.input termL0) :=
  (primitive_reduct_exact lInput.input termL0).mpr l_core

theorem m_full : Nonempty (FullExpansion B03.qInput.input termPM) :=
  (primitive_reduct_exact B03.qInput.input termPM).mpr B03.q_core

theorem card_L : Nat.card (Admitted lInput.input.anchored.base) = 1 := by
  have e : Admitted lInput.input.anchored.base ≃ Unit :=
    ⟨fun _ => (),fun _ => c0,fun c => (l_admitted_unique c).symm,fun _ => rfl⟩
  rw [Nat.card_congr e]
  simp

theorem card_M : Nat.card (Admitted B03.qInput.input.anchored.base) = 2 := by
  have e := (Equiv.ofBijective _ B03.q_admitted_two).symm
  rw [Nat.card_congr e]
  simp

theorem dM_ne : dM true ≠ dM false := by
  intro h
  have := congrArg (fun c : Admitted B03.qInput.input.anchored.base => c.val.role) h
  simp [dM,B03.chan] at this

/- Prop 6.22: with the prescribed J = id_ℝ, Comp_L({c₀}) = 0 = Comp_M({d₊,d₋}),
   while |𝔠_L| = 1 ≠ 2 = |𝔠_M| excludes strict equivalence (Cor 6.26). -/
theorem prop_6_22 :
    CoincidenceUnderNonEquivalence ℝ (LinearEquiv.refl ℝ ℝ) termL0 termPM := by
  classical
  refine ⟨channel_cardinality_obstruction ℝ termL0 termPM (by rw [card_L,card_M]; decide),
    {c0},{dM true,dM false},Finset.singleton_nonempty _,Finset.insert_nonempty _ _,?_⟩
  change (LinearEquiv.refl ℝ ℝ) (({c0} : Finset _).sum termL0) =
    ({dM true,dM false} : Finset _).sum termPM
  rw [Finset.sum_singleton,Finset.sum_pair dM_ne]
  simp [termL0,termPM,dM,B03.chan]

end
end DSDFormal.Formation.B08
