import DSDFormal.FormationB023

/- B05.1: actual staged comparison predicates, common ambient tuple.
   V2 Def 6.15 and Thm 6.16, typed-coordinate interpretation.
   No use of the inverse/compose interface being developed in B04.
   Stage 4 is an explicit condition, not identified with stage 3 here.
   Same base support/signature and common scalar field are fixed externally.
   Full ZFC descriptor encoding and B05.2 symmetry/invariance remain OPEN. -/
namespace DSDFormal.Formation.B05

universe u
noncomputable section
open L01 L02 B02 B023

variable {E M P K R E' M' P' K' R' S : Type u}
variable {V : K → Type u} {V' : K' → Type u}
variable {Sig : MaterialSignature.{u}}
variable {A : FixedInput E M P K R S V Sig}
variable {B : FixedInput E' M' P' K' R' S V' Sig}
variable {W W' : Type u}

/- All I_k use exactly this ambient type. Pointed zeros are preserved at
   the ambient level; the term function is wholly arbitrary here. -/
structure Comparison
    (A : FixedInput E M P K R S V Sig)
    (B : FixedInput E' M' P' K' R' S V' Sig)
    (W W' : Type u) where
  index : Reindex E M P K R E' M' P' K' R' V V'
  zero : ∀ k, index.value k (A.input.anchored.zero k) =
    B.input.anchored.zero (index.kind k)
  term : W → W'

def Comparison.withTerm (θ : Comparison A B W W') (g : W → W') :
    Comparison A B W W' := { θ with term := g }

/- S1 (I_0): anchored E1 coordinates, in the B023 representation.
   Material/active images are consequences of anchor forward/reflection
   and the material bijection, as established in B02/B023. -/
structure StageZero (θ : Comparison A B W W') : Prop where
  relation : ∀ r xs, A.records.relation r xs ↔ B.records.relation r (θ.index.mat ∘ xs)
  annotation : ∀ i xs, B.records.annotation i (θ.index.mat ∘ xs) = A.records.annotation i xs
  exprAnchor : ∀ e, AnchorForward θ.index.mat (A.input.anchored.exprAnchor e)
    (B.input.anchored.exprAnchor (θ.index.expr e))
  exprAnchorReflect : ∀ e, AnchorReflect θ.index.mat (A.input.anchored.exprAnchor e)
    (B.input.anchored.exprAnchor (θ.index.expr e))
  cfgAnchor : ∀ p, AnchorForward θ.index.mat (A.input.anchored.cfgAnchor p)
    (B.input.anchored.cfgAnchor (θ.index.cfg p))
  cfgAnchorReflect : ∀ p, AnchorReflect θ.index.mat (A.input.anchored.cfgAnchor p)
    (B.input.anchored.cfgAnchor (θ.index.cfg p))

structure StageOne (θ : Comparison A B W W') : Prop where
  exprAdm : ∀ e, A.input.anchored.base.exprAdm e ↔
    B.input.anchored.base.exprAdm (θ.index.expr e)
  exprDes : ∀ e, A.input.anchored.base.exprDes e ↔
    B.input.anchored.base.exprDes (θ.index.expr e)

def StageTwo (θ : Comparison A B W W') : Prop :=
  ∀ e d, A.input.anchored.base.restriction e d ↔
    B.input.anchored.base.restriction (θ.index.expr e) (θ.index.expr d)

structure StageThree (θ : Comparison A B W W') : Prop where
  realization : ∀ e p, A.input.anchored.base.realization e p ↔
    B.input.anchored.base.realization (θ.index.expr e) (θ.index.cfg p)
  cfgAdm : ∀ p, A.input.anchored.base.cfgAdm p ↔
    B.input.anchored.base.cfgAdm (θ.index.cfg p)
  coherent : ∀ p, A.input.anchored.base.coherent p ↔
    B.input.anchored.base.coherent (θ.index.cfg p)
  boundary : ∀ p, A.input.anchored.base.boundary p ↔
    B.input.anchored.base.boundary (θ.index.cfg p)

/- S5: actually record the derived describability and class condition.
   The equality I_3 = I_4 is a later proof obligation, not assumed here. -/
structure StageFour (θ : Comparison A B W W') : Prop where
  psi : ∀ p, Formation.psi A.input.anchored.base p ↔
    Formation.psi B.input.anchored.base (θ.index.cfg p)
  cfgClass : θ.index.cfg '' {p | Formation.psi A.input.anchored.base p} =
    {p | Formation.psi B.input.anchored.base p}

structure StageFive (θ : Comparison A B W W') : Prop where
  domain : ∀ k a, a ∈ assignmentDomain A.input.anchored.base k ↔
    θ.index.mat a ∈ assignmentDomain B.input.anchored.base (θ.index.kind k)
  graph : ∀ k a v, A.input.anchored.base.assignment k a = some v ↔
    B.input.anchored.base.assignment (θ.index.kind k) (θ.index.mat a) =
      some (θ.index.value k v)
  sizePresence : ∀ k, A.input.sizes k ≠ none ↔ B.input.sizes (θ.index.kind k) ≠ none
  sizeForward : ∀ k s, A.input.sizes k = some s →
    ∃ t, B.input.sizes (θ.index.kind k) = some t ∧
      (∀ v, t.size (θ.index.value k v) = s.size v) ∧ t.delta = s.delta

def StageSix (θ : Comparison A B W W') : Prop :=
  ∀ p a k r, A.input.anchored.base.role p a k r ↔
    B.input.anchored.base.role (θ.index.cfg p) (θ.index.mat a)
      (θ.index.kind k) (θ.index.roleMap r)

theorem stage_zero_of_strict {θ : Comparison A B W W'}
    (h : StrictCoordinates A B θ.index) : StageZero θ :=
  ⟨h.relation,h.annotation,h.exprAnchor,h.exprAnchorReflect,h.cfgAnchor,h.cfgAnchorReflect⟩

theorem stage_four_of_strict {θ : Comparison A B W W'}
    (h : StrictCoordinates A B θ.index) : StageFour θ := by
  refine ⟨B023.psi_iff h,?_⟩
  ext y
  constructor
  · rintro ⟨p,hp,rfl⟩
    exact (B023.psi_iff h p).mp hp
  · intro hy
    obtain ⟨p,rfl⟩ := θ.index.cfg.surjective y
    exact ⟨p,(B023.psi_iff h p).mpr hy,rfl⟩

theorem stage_five_of_strict {θ : Comparison A B W W'}
    (h : StrictCoordinates A B θ.index) : StageFive θ :=
  ⟨B023.assignment_domain_iff h,h.graph,B023.size_presence_iff h,h.sizeForward⟩

variable (𝕜 : Type u) [Field 𝕜]
variable [AddCommGroup W] [Module 𝕜 W] [AddCommGroup W'] [Module 𝕜 W']
variable (T : Admitted A.input.anchored.base → W)
variable (T' : Admitted B.input.anchored.base → W')

/- S8: the SAME term function must be represented by a linear equivalence.
   Existence of an admitted image is explicit, so compatibility is not
   vacuously true on an absent image. T and T' are admitted-only. -/
structure StageSeven (θ : Comparison A B W W') : Prop where
  linear : ∃ J : W ≃ₗ[𝕜] W', ∀ w, J w = θ.term w
  term : ∀ c : Admitted A.input.anchored.base,
    ∃ hc : Formation.admitted B.input.anchored.base (θ.index.channel c.val),
      θ.term (T c) = T' ⟨θ.index.channel c.val,hc⟩

structure Requirements (θ : Comparison A B W W') (k : Fin 8) : Prop where
  base : StageZero θ
  one : 1 ≤ k.val → StageOne θ
  two : 2 ≤ k.val → StageTwo θ
  three : 3 ≤ k.val → StageThree θ
  four : 4 ≤ k.val → StageFour θ
  five : 5 ≤ k.val → StageFive θ
  six : 6 ≤ k.val → StageSix θ
  seven : 7 ≤ k.val → StageSeven 𝕜 T T' θ

def I (k : Fin 8) : Set (Comparison A B W W') :=
  {θ | Requirements 𝕜 T T' θ k}

theorem stage_zero_iff (θ : Comparison A B W W') :
    θ ∈ I 𝕜 T T' 0 ↔ StageZero θ := by
  change Requirements 𝕜 T T' θ 0 ↔ StageZero θ
  constructor
  · intro h
    exact h.base
  · intro h
    refine ⟨h,?_,?_,?_,?_,?_,?_,?_⟩ <;> intro hn <;> omega

theorem nested (i j : Fin 8) (hij : i ≤ j) :
    I 𝕜 T T' j ⊆ I 𝕜 T T' i := by
  intro θ h
  change Requirements 𝕜 T T' θ j at h
  change Requirements 𝕜 T T' θ i
  have hk : i.val ≤ j.val := hij
  exact ⟨h.base,fun hi => h.one (Nat.le_trans hi hk),
    fun hi => h.two (Nat.le_trans hi hk),
    fun hi => h.three (Nat.le_trans hi hk),
    fun hi => h.four (Nat.le_trans hi hk),
    fun hi => h.five (Nat.le_trans hi hk),
    fun hi => h.six (Nat.le_trans hi hk),
    fun hi => h.seven (Nat.le_trans hi hk)⟩

/- Guard against accidentally constraining J before stage 7. -/
theorem early_term_irrelevant (θ : Comparison A B W W') (g : W → W')
    (k : Fin 8) (hk : k.val < 7) :
    θ ∈ I 𝕜 T T' k ↔ θ.withTerm g ∈ I 𝕜 T T' k := by
  change Requirements 𝕜 T T' θ k ↔ Requirements 𝕜 T T' (θ.withTerm g) k
  constructor
  · intro h
    exact ⟨⟨h.base.relation,h.base.annotation,h.base.exprAnchor,h.base.exprAnchorReflect,
        h.base.cfgAnchor,h.base.cfgAnchorReflect⟩,
      fun n => ⟨(h.one n).exprAdm,(h.one n).exprDes⟩,
      h.two,
      fun n => ⟨(h.three n).realization,(h.three n).cfgAdm,(h.three n).coherent,(h.three n).boundary⟩,
      fun n => ⟨(h.four n).psi,(h.four n).cfgClass⟩,
      fun n => ⟨(h.five n).domain,(h.five n).graph,(h.five n).sizePresence,(h.five n).sizeForward⟩,
      h.six,fun hn => False.elim (Nat.not_lt_of_ge hn hk)⟩
  · intro h
    exact ⟨⟨h.base.relation,h.base.annotation,h.base.exprAnchor,h.base.exprAnchorReflect,
        h.base.cfgAnchor,h.base.cfgAnchorReflect⟩,
      fun n => ⟨(h.one n).exprAdm,(h.one n).exprDes⟩,
      h.two,
      fun n => ⟨(h.three n).realization,(h.three n).cfgAdm,(h.three n).coherent,(h.three n).boundary⟩,
      fun n => ⟨(h.four n).psi,(h.four n).cfgClass⟩,
      fun n => ⟨(h.five n).domain,(h.five n).graph,(h.five n).sizePresence,(h.five n).sizeForward⟩,
      h.six,fun hn => False.elim (Nat.not_lt_of_ge hn hk)⟩

theorem coordinates_of_requirements {θ : Comparison A B W W'} {k : Fin 8}
    (h : Requirements 𝕜 T T' θ k) (hk : 6 ≤ k.val) :
    StrictCoordinates A B θ.index := by
  have h1 := h.one (Nat.le_trans (by decide : 1 ≤ 6) hk)
  have h2 := h.two (Nat.le_trans (by decide : 2 ≤ 6) hk)
  have h3 := h.three (Nat.le_trans (by decide : 3 ≤ 6) hk)
  have h5 := h.five (Nat.le_trans (by decide : 5 ≤ 6) hk)
  have h6 := h.six hk
  exact ⟨h.base.relation,h.base.annotation,h.base.exprAnchor,h.base.exprAnchorReflect,
    h.base.cfgAnchor,h.base.cfgAnchorReflect,h1.exprAdm,h1.exprDes,h2,h3.realization,
    h3.cfgAdm,h3.coherent,h3.boundary,h5.graph,θ.zero,h5.sizeForward,
    fun k => (h5.sizePresence k).mpr,h6⟩

/- StrictWitness is defined separately from I_7, via B023 coordinates
   and actual LinearEquiv + E9. B04 may use the same data. -/
def StrictWitness (θ : Comparison A B W W') : Prop :=
  ∃ h : StrictCoordinates A B θ.index, ∃ J : W ≃ₗ[𝕜] W',
    (∀ w, J w = θ.term w) ∧ ∀ c, J (T c) = T' (B023.admittedMap h c)

theorem stage_seven_iff_strict (θ : Comparison A B W W') :
    θ ∈ I 𝕜 T T' 7 ↔ StrictWitness 𝕜 T T' θ := by
  change Requirements 𝕜 T T' θ 7 ↔ StrictWitness 𝕜 T T' θ
  constructor
  · intro h
    have hs := coordinates_of_requirements 𝕜 T T' h (by decide)
    obtain ⟨J,hJ⟩ := (h.seven (by decide)).linear
    refine ⟨hs,J,hJ,?_⟩
    intro c
    obtain ⟨hc,ht⟩ := (h.seven (by decide)).term c
    rw [hJ]
    exact ht
  · rintro ⟨h,J,hJ,hterm⟩
    refine ⟨stage_zero_of_strict h,fun _ => ⟨h.exprAdm,h.exprDes⟩,
      fun _ => h.restriction,fun _ => ⟨h.realization,h.cfgAdm,h.coherent,h.boundary⟩,
      fun _ => stage_four_of_strict h,fun _ => stage_five_of_strict h,
      fun _ => h.role,fun _ => ⟨⟨J,hJ⟩,?_⟩⟩
    intro c
    refine ⟨(B023.admitted_iff h c.val).mp c.property,?_⟩
    rw [← hJ]
    exact hterm c

theorem strict_nonempty_iff :
    (I 𝕜 T T' 7).Nonempty ↔ ∃ θ : Comparison A B W W', StrictWitness 𝕜 T T' θ := by
  constructor
  · rintro ⟨θ,hθ⟩
    exact ⟨θ,(stage_seven_iff_strict 𝕜 T T' θ).mp hθ⟩
  · rintro ⟨θ,hθ⟩
    exact ⟨θ,(stage_seven_iff_strict 𝕜 T T' θ).mpr hθ⟩

theorem final_empty_iff_not_strict :
    I 𝕜 T T' 7 = ∅ ↔ ¬ ∃ θ : Comparison A B W W', StrictWitness 𝕜 T T' θ := by
  constructor
  · intro he hs
    obtain ⟨θ,hθ⟩ := (strict_nonempty_iff 𝕜 T T').mpr hs
    rw [he] at hθ
    exact hθ
  · intro hn
    ext θ
    constructor
    · intro hθ
      exact False.elim (hn ((strict_nonempty_iff 𝕜 T T').mp ⟨θ,hθ⟩))
    · intro hθ
      exact False.elim hθ

def FirstBranch (k : Fin 8) : Prop :=
  I 𝕜 T T' k = ∅ ∧ ∀ j : Fin 8, j < k → I 𝕜 T T' j ≠ ∅

theorem first_branch_exists_unique
    (h : I 𝕜 T T' 7 = ∅) :
    ∃! k : Fin 8, FirstBranch 𝕜 T T' k := by
  obtain ⟨k,hk,hm⟩ := L03.first_obstruction_exists (I 𝕜 T T') h
  refine ⟨k,⟨hk,hm⟩,?_⟩
  intro l hl
  exact L03.first_obstruction_unique (I 𝕜 T T') l k hl ⟨hk,hm⟩

theorem branch_excludes_strict {k : Fin 8} (h : FirstBranch 𝕜 T T' k) :
    ¬ ∃ θ : Comparison A B W W', StrictWitness 𝕜 T T' θ := by
  intro hs
  obtain ⟨θ,hθ⟩ := (strict_nonempty_iff 𝕜 T T').mpr hs
  have hk : k ≤ (7 : Fin 8) := by omega
  have hm := nested 𝕜 T T' k 7 hk hθ
  have he : I 𝕜 T T' k = ∅ := h.1
  rw [he] at hm
  exact hm

theorem branch_exists_iff_not_strict :
    (∃ k : Fin 8, FirstBranch 𝕜 T T' k) ↔
      ¬ ∃ θ : Comparison A B W W', StrictWitness 𝕜 T T' θ := by
  constructor
  · rintro ⟨k,hk⟩
    exact branch_excludes_strict 𝕜 T T' hk
  · intro hn
    obtain ⟨k,hk,_⟩ := first_branch_exists_unique 𝕜 T T'
      ((final_empty_iff_not_strict 𝕜 T T').mpr hn)
    exact ⟨k,hk⟩

theorem branch_zero_iff :
    FirstBranch 𝕜 T T' 0 ↔ I 𝕜 T T' 0 = ∅ := by
  constructor
  · exact fun h => h.1
  · intro h
    refine ⟨h,?_⟩
    intro j hj
    omega

end
end DSDFormal.Formation.B05
