import DSDFormal.FormationB03

/- B12 — V2 Def 2.4 / Prop 2.5 and Thm 6.20(ii).
   All listed stage fields of the existing typed interpretation are stored,
   including actual redundant closure data from a FullExpansion. Stage 0
   stores the carrier types and active/expr domains; W and its module
   structure are introduced only in Stage 7. Partial terms and composites
   use Option (never artificial zero padding). The fixed base and scalar
   field are typed parameters. Not a ZFC set-code equivalence. -/
namespace DSDFormal.Formation.B12

universe u
noncomputable section
open L01 L02 B02

structure Core (S : Type u) (Sig : MaterialSignature.{u}) where
  E : Type u
  M : Type u
  P : Type u
  K : Type u
  R : Type u
  V : K → Type u
  records : MaterialInterpretation Sig M
  matdata : E → Set M
  active : P → Set M
  exprAnchor : E → M → Option S
  cfgAnchor : P → M → Option S
  zero : (k : K) → V k

variable {S : Type u} {Sig : MaterialSignature.{u}}
variable {𝕜 : Type u} [Field 𝕜]

abbrev Raw (C : Core S Sig) := Formation.Channel C.P C.M C.K C.R C.V

structure ConfigClosure (C : Core S Sig) where
  psi : Set C.P
  activeStar : Set C.M
  desc : Set C.P
  cfgClass : Set C.P
  activeUnion : Set C.M

structure AssignmentRecord (C : Core S Sig) where
  enabled : Set C.K
  domain : C.K → Set C.M
  assignment : (k : C.K) → C.M → Option (C.V k)
  graph : (k : C.K) → Set (C.M × C.V k)
  sizes : (k : C.K) → Option (NegligibleSpec (C.V k) (C.zero k))
  localDomains : C.P → C.K → Set C.M
  localGraphs : C.P → (k : C.K) → Set (C.M × C.V k)

structure ChannelRecord (C : Core S Sig) where
  role : C.P → C.M → C.K → C.R → Prop
  universeSet : Set (Raw C)
  channelPred : Set (Raw C)
  channels : Set (Raw C)

structure TermRecord (C : Core S Sig) (𝕜 : Type u) [Field 𝕜] where
  W : Type u
  [addW : AddCommGroup W]
  [moduleW : Module 𝕜 W]
  term : Raw C → Option W
  families : Set (Finset (Raw C))
  composite : Finset (Raw C) → Option W

/- The stage-0 header is the shared dependent first component of every
   record. Later fields do not occur in the header. -/
def Fields (C : Core S Sig) (𝕜 : Type u) [Field 𝕜] : ℕ → Type (u+1)
  | 0 => ULift.{u+1} Unit
  | 1 => ULift.{u+1} ((C.E → Prop) × (C.E → Prop))
  | 2 => ULift.{u+1} (C.E → C.E → Prop)
  | 3 => ULift.{u+1} ((C.E → C.P → Prop) × (C.P → Prop) × (C.P → Prop) × (C.P → Prop))
  | 4 => ULift.{u+1} (ConfigClosure C)
  | 5 => ULift.{u+1} (AssignmentRecord C)
  | 6 => ULift.{u+1} (ChannelRecord C)
  | 7 => TermRecord C 𝕜
  | _ + 8 => ULift.{u+1} Unit

def Record (S : Type u) (Sig : MaterialSignature.{u}) (𝕜 : Type u) [Field 𝕜]
    (k : ℕ) : Type (u+1) :=
  Σ C : Core S Sig, B03.Rec (Fields C 𝕜) k

def reduce {i j : ℕ} (h : i ≤ j) (x : Record S Sig 𝕜 j) : Record S Sig 𝕜 i :=
  ⟨x.1,B03.reduce _ h x.2⟩

theorem reduce_refl (k : ℕ) (x : Record S Sig 𝕜 k) : reduce (le_refl k) x = x := by
  cases x
  rfl

theorem reduce_comp {i j k : ℕ} (hij : i ≤ j) (hjk : j ≤ k) (x : Record S Sig 𝕜 k) :
    reduce hij (reduce hjk x) = reduce (hij.trans hjk) x := rfl

theorem reduce_header {i j : ℕ} (h : i ≤ j) (x : Record S Sig 𝕜 j) :
    (reduce h x).1 = x.1 := rfl

theorem reduce_field {i j : ℕ} (h : i ≤ j) (x : Record S Sig 𝕜 j)
    (n : Fin (i+1)) :
    (reduce h x).2 n = x.2 (Fin.castLE (Nat.succ_le_succ h) n) := rfl

section Extract
variable {E M P K R : Type u} {V : K → Type u}
variable (A : FixedInput E M P K R S V Sig)
variable {W : Type u} [AddCommGroup W] [Module 𝕜 W]
variable {T : Admitted A.input.anchored.base → W}

def fullCore : Core S Sig where
  E := E
  M := M
  P := P
  K := K
  R := R
  V := V
  records := A.records
  matdata := fun e => anchorDomain (A.input.anchored.exprAnchor e)
  active := fun p => {a | A.input.anchored.base.active p a}
  exprAnchor := A.input.anchored.exprAnchor
  cfgAnchor := A.input.anchored.cfgAnchor
  zero := A.input.anchored.zero

def partialTerm (T : Admitted A.input.anchored.base → W) :
    Formation.Channel P M K R V → Option W := by
  classical
  exact fun c => if hc : Formation.admitted A.input.anchored.base c then some (T ⟨c,hc⟩)
    else none

def partialComposite (X : FullExpansion A.input T) :
    Finset (Formation.Channel P M K R V) → Option W := by
  classical
  exact fun F => if h : ∀ c ∈ F, Formation.admitted A.input.anchored.base c then
    some (X.derived.composite (liftFamily A.input.anchored.base F h))
    else none

omit [AddCommGroup W] in
theorem partial_term_admitted (c : Admitted A.input.anchored.base) :
    partialTerm A T c.val = some (T c) := by
  classical
  simp [partialTerm,c.property]

omit [AddCommGroup W] in
theorem partial_term_absent (c : Formation.Channel P M K R V)
    (h : ¬ Formation.admitted A.input.anchored.base c) :
    partialTerm A T c = none := by
  classical
  simp [partialTerm,h]

theorem partial_composite_admitted (X : FullExpansion A.input T)
    (G : Finset (Admitted A.input.anchored.base)) :
    partialComposite A X (forgetFamily A.input.anchored.base G) = some (X.derived.composite G) := by
  classical
  have h : ∀ c ∈ forgetFamily A.input.anchored.base G,
      Formation.admitted A.input.anchored.base c :=
    forget_family_members_admitted A.input.anchored.base G
  unfold partialComposite
  rw [dif_pos h]
  have he : liftFamily A.input.anchored.base (forgetFamily A.input.anchored.base G) h = G :=
    forget_family_injective A.input.anchored.base (forget_lift_family _ _ h)
  rw [he]

theorem partial_composite_absent (X : FullExpansion A.input T)
    (F : Finset (Formation.Channel P M K R V))
    (h : ¬ ∀ c ∈ F, Formation.admitted A.input.anchored.base c) :
    partialComposite A X F = none := by
  classical
  simp [partialComposite,h]

def fullFields (X : FullExpansion A.input T) :
    (n : ℕ) → Fields (fullCore A) 𝕜 n
  | 0 => ⟨()⟩
  | 1 => ⟨⟨A.input.anchored.base.exprAdm,A.input.anchored.base.exprDes⟩⟩
  | 2 => ⟨A.input.anchored.base.restriction⟩
  | 3 => ⟨⟨A.input.anchored.base.realization,A.input.anchored.base.cfgAdm,
      A.input.anchored.base.coherent,A.input.anchored.base.boundary⟩⟩
  | 4 => ⟨⟨X.derived.psiSet,X.derived.activeStar,X.derived.cfgDes,
      X.derived.cfgClass,X.derived.activeSet⟩⟩
  | 5 => ⟨⟨{k | A.input.sizes k ≠ none},X.derived.domains,A.input.anchored.base.assignment,
      X.derived.graphs,A.input.sizes,X.derived.localDomains,X.derived.localGraphs⟩⟩
  | 6 => ⟨⟨A.input.anchored.base.role,X.derived.universeSet,
      X.derived.channelPred,X.derived.channels⟩⟩
  | 7 =>
    { W := W
      addW := inferInstance
      moduleW := inferInstance
      term := partialTerm A T
      families := X.derived.families
      composite := partialComposite A X }
  | _ + 8 => ⟨()⟩

def truncation (X : FullExpansion A.input T) (k : ℕ) : Record S Sig 𝕜 k :=
  ⟨fullCore A,B03.truncate _ (fullFields (𝕜 := 𝕜) A X) k⟩

theorem truncation_header (X : FullExpansion A.input T) (k : ℕ) :
    (truncation (𝕜 := 𝕜) A X k).1 = fullCore A := rfl

theorem truncation_field (X : FullExpansion A.input T) (k : ℕ) (n : Fin (k+1)) :
    (truncation (𝕜 := 𝕜) A X k).2 n = fullFields (𝕜 := 𝕜) A X n.val := rfl

theorem full_reduce_truncation (X : FullExpansion A.input T) {i j : ℕ} (h : i ≤ j) :
    reduce h (truncation (𝕜 := 𝕜) A X j) = truncation (𝕜 := 𝕜) A X i := rfl

theorem stage_zero_domains :
    (fullCore A).matdata = (fun e => anchorDomain (A.input.anchored.exprAnchor e)) ∧
    (fullCore A).active = (fun p => {a | A.input.anchored.base.active p a}) :=
  ⟨rfl,rfl⟩

theorem stage_four_actual (X : FullExpansion A.input T) :
    (fullFields (𝕜 := 𝕜) A X 4).down.psi = X.derived.psiSet ∧
    (fullFields (𝕜 := 𝕜) A X 4).down.activeStar = X.derived.activeStar ∧
    (fullFields (𝕜 := 𝕜) A X 4).down.desc = X.derived.cfgDes ∧
    (fullFields (𝕜 := 𝕜) A X 4).down.cfgClass = X.derived.cfgClass ∧
    (fullFields (𝕜 := 𝕜) A X 4).down.activeUnion = X.derived.activeSet :=
  ⟨rfl,rfl,rfl,rfl,rfl⟩

theorem stage_five_actual (X : FullExpansion A.input T) :
    (fullFields (𝕜 := 𝕜) A X 5).down.domain = X.derived.domains ∧
    (fullFields (𝕜 := 𝕜) A X 5).down.graph = X.derived.graphs ∧
    (fullFields (𝕜 := 𝕜) A X 5).down.localDomains = X.derived.localDomains ∧
    (fullFields (𝕜 := 𝕜) A X 5).down.localGraphs = X.derived.localGraphs :=
  ⟨rfl,rfl,rfl,rfl⟩

theorem stage_six_actual (X : FullExpansion A.input T) :
    (fullFields (𝕜 := 𝕜) A X 6).down.role = A.input.anchored.base.role ∧
    (fullFields (𝕜 := 𝕜) A X 6).down.universeSet = X.derived.universeSet ∧
    (fullFields (𝕜 := 𝕜) A X 6).down.channelPred = X.derived.channelPred ∧
    (fullFields (𝕜 := 𝕜) A X 6).down.channels = X.derived.channels :=
  ⟨rfl,rfl,rfl,rfl⟩

theorem stage_seven_term (X : FullExpansion A.input T)
    (c : Admitted A.input.anchored.base) :
    (fullFields (𝕜 := 𝕜) A X 7).term c.val = some (T c) :=
  partial_term_admitted (T := T) A c

theorem stage_five_sizes (X : FullExpansion A.input T) :
    (fullFields (𝕜 := 𝕜) A X 5).down.sizes = A.input.sizes := rfl

theorem stage_seven_domain (X : FullExpansion A.input T) :
    (fullFields (𝕜 := 𝕜) A X 7).families = X.derived.families := rfl

theorem stage_seven_composite (X : FullExpansion A.input T)
    (G : Finset (Admitted A.input.anchored.base)) :
    (fullFields (𝕜 := 𝕜) A X 7).composite (forgetFamily A.input.anchored.base G) = some (G.sum T) := by
  change partialComposite A X (forgetFamily A.input.anchored.base G) = some (G.sum T)
  rw [partial_composite_admitted A X G,X.rules.composite_eq]

/- Prop 2.5: identity and composition on every well-typed record, plus
   coherence of the actual full-model truncations. -/
theorem prop_2_5_full (X : FullExpansion A.input T) {i j k : ℕ} (hij : i ≤ j) (hjk : j ≤ k) :
    (∀ x : Record S Sig 𝕜 k, reduce (le_refl k) x = x) ∧
    (∀ x : Record S Sig 𝕜 k, reduce hij (reduce hjk x) = reduce (hij.trans hjk) x) ∧
    reduce hij (truncation (𝕜 := 𝕜) A X j) = truncation (𝕜 := 𝕜) A X i :=
  ⟨reduce_refl k,reduce_comp hij hjk,full_reduce_truncation (𝕜 := 𝕜) A X hij⟩

theorem static_closure_ii_full (X : FullExpansion A.input T) {i j k : ℕ}
    (hij : i ≤ j) (hjk : j ≤ k) :
    (∀ x : Record S Sig 𝕜 k, reduce hij (reduce hjk x) = reduce (hij.trans hjk) x) ∧
    reduce hij (truncation (𝕜 := 𝕜) A X j) = truncation (𝕜 := 𝕜) A X i ∧
    (∀ c : Formation.Channel P M K R V,
      Formation.admitted A.input.anchored.base c ↔ ∃ H h, Formation.trace A.input.anchored.base c H h) :=
  ⟨reduce_comp hij hjk,full_reduce_truncation (𝕜 := 𝕜) A X hij,Formation.channel_iff_trace _⟩

end Extract

end
end DSDFormal.Formation.B12
