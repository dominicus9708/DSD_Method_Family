import DSDFormal.FormationL02
import DSDFormal.FormationL03cRestriction

/- FAS editorial V2 §7.5: exact finite formation carriers, real pointed
   value and term spaces, empty material signature, no negligible kinds.
   The field and support universe are fixed by the types. This is a concrete
   Lean interpretation, not a general ZFC coding/equivalence theorem. -/
namespace DSDFormal.Formation.B01
noncomputable section
open Classical
set_option maxHeartbeats 2000000

inductive Material where | itemA | itemB deriving DecidableEq, Fintype
inductive Support where | sa | sb deriving DecidableEq, Fintype
inductive Expr where | big | small deriving DecidableEq, Fintype

-- true = L, false = M; Unit represents each of the singleton sorts p, λ, ρ.
def res (left : Bool) (x y : Expr) : Prop :=
  x = y ∨ (left = true ∧ x = .big ∧ y = .small)
def commonAnchor : Material → Support
  | .itemA => .sa
  | .itemB => .sb
def eAnchor : Expr → Material → Option Support
  | .big, a => some (commonAnchor a)
  | .small, .itemA => some .sa
  | .small, .itemB => none
def cAnchor : Unit → Material → Option Support
  | (), .itemA => some .sa
  | (), .itemB => none
def assign : Unit → Material → Option ℝ
  | (), .itemA => some 1
  | (), .itemB => none
abbrev DType := Formation.Premodel Expr Material Unit Unit Unit (fun _ => ℝ)
abbrev AType := L01.AnchoredPremodel Expr Material Unit Unit Unit Support (fun _ => ℝ)
abbrev PType := L02.PrimitiveInput Expr Material Unit Unit Unit Support (fun _ => ℝ)
def base (left : Bool) : DType where
  exprAdm := fun _ => True
  exprDes := fun h => h = .small
  restriction := res left
  realization := fun h _ => h = .small
  cfgAdm := fun _ => True
  coherent := fun _ => True
  boundary := fun _ => True
  active := fun p a => a ∈ L01.anchorDomain (cAnchor p)
  assignment := assign
  role := fun _ a _ _ => a = .itemA
def records : L01.MaterialInterpretation L01.emptySignature Material where
  relation := fun r => nomatch r
  annotation := fun i => nomatch i
def anchored (left : Bool) : AType where
  base := base left
  signature := L01.emptySignature
  records := records
  exprAnchor := eAnchor
  cfgAnchor := cAnchor
  active_exact := fun _ _ => Iff.rfl
  zero := fun _ => 0
def input (left : Bool) : PType where
  anchored := anchored left
  sizes := fun _ => none

theorem common_anchor_exact (x : Expr) (a : Material) :
    eAnchor x a = if x = .big ∨ a = .itemA then some (commonAnchor a) else none := by
  cases x <;> cases a <;> simp [eAnchor, commonAnchor]
theorem material_domains_exact :
    L01.anchorDomain (eAnchor .big) = Set.univ ∧
    L01.anchorDomain (eAnchor .small) = ({Material.itemA} : Set Material) ∧
    L01.anchorDomain (cAnchor ()) = ({Material.itemA} : Set Material) := by
  refine ⟨?_, ?_, ?_⟩
  all_goals
    ext a
    cases a <;> simp [L01.anchorDomain, eAnchor, cAnchor, commonAnchor]
theorem empty_record_symbols :
    IsEmpty L01.emptySignature.Rel ∧ IsEmpty L01.emptySignature.Ann :=
  ⟨inferInstanceAs (IsEmpty Empty), inferInstanceAs (IsEmpty Empty)⟩
theorem no_negligible_kinds (left : Bool) (k : Unit) :
    (input left).sizes k = none := rfl

theorem psi_all (left : Bool) (p : Unit) : Formation.psi (base left) p :=
  ⟨.small, .small, Or.inl rfl, rfl, rfl, trivial, trivial, trivial⟩
theorem active_exact (p : Unit) (a : Material) :
    (base true).active p a ↔ a = .itemA := by
  cases p
  cases a <;> simp [base, L01.anchorDomain, cAnchor]
theorem union_exact (left : Bool) (a : Material) :
    Formation.activeUnion (base left) a ↔ a = .itemA := by
  constructor
  · rintro ⟨p, _, ha⟩
    exact (active_exact p a).mp ha
  · intro h
    exact ⟨(), psi_all left (), (active_exact () a).mpr h⟩
theorem axiom_I (left : Bool) : Formation.soundI (base left) :=
  fun _ _ => trivial
theorem axiom_II (left : Bool) : L01.primitiveII (anchored left) := by
  refine ⟨?_, ?_, ?_⟩
  · intro H h hr
    apply (L01.anchor_preserves_iff _ _).mpr
    intro a s ha
    change res left H h at hr
    rcases hr with he | ⟨_, he, hh⟩
    · subst H
      exact ha
    · subst H
      subst h
      cases a with
      | itemA => exact ha
      | itemB => cases ha
  · intro _ _ _
    trivial
  · intro _ _
    exact Or.inl rfl
theorem axiom_III (left : Bool) : L01.primitiveIII (anchored left) := by
  intro h p hr
  change h = .small at hr
  subst h
  apply (L01.anchor_preserves_iff _ _).mpr
  intro a s ha
  cases p
  cases a <;> exact ha
theorem axiom_V (left : Bool) : Formation.soundV (base left) := by
  intro k a v hv
  apply (union_exact left a).mpr
  cases k
  cases a
  · rfl
  · change (none : Option ℝ) = some v at hv
    cases hv
theorem primitive_core (left : Bool) : L01.primitiveCore (anchored left) :=
  ⟨axiom_I left, axiom_II left, axiom_III left, axiom_V left⟩

abbrev Candidate := Formation.Channel Unit Material Unit Unit (fun _ => ℝ)
abbrev Admitted (left : Bool) := L02.Admitted (base left)
def c : Candidate := ⟨(), .itemA, (), 1, ()⟩
theorem admitted_exact (left : Bool) (x : Candidate) :
    Formation.admitted (base left) x ↔ x = c := by
  constructor
  · intro hx
    rcases x with ⟨p, a, k, v, r⟩
    cases p
    cases k
    cases r
    have ha : a = .itemA := hx.2.2.2
    subst a
    have hv : some (1 : ℝ) = some v := hx.2.2.1
    have he := Option.some.inj hv
    subst v
    rfl
  · intro hx
    subst x
    exact ⟨psi_all left (), (active_exact () .itemA).mpr rfl, rfl, rfl⟩
def seed (left : Bool) : Admitted left := ⟨c, (admitted_exact left c).mpr rfl⟩
def term (left : Bool) : Admitted left → ℝ := fun _ => 1
def expansion (left : Bool) : L02.FullExpansion (input left) (term left) :=
  L02.expandCore (input left) (term left) (primitive_core left)
def closure (left : Bool) : L02.ClosureData (base left) ℝ := (expansion left).derived

theorem full_model (left : Bool) :
    L01.primitiveCore (input left).anchored ∧ L02.ClosureRules (base left) (term left) (closure left) :=
  ⟨(expansion left).core, (expansion left).rules⟩
theorem closure_IV_exact (left : Bool) :
    (closure left).psiSet = Set.univ ∧
    (closure left).cfgDes = Set.univ ∧
    (closure left).cfgClass = Set.univ ∧
    (closure left).activeStar = ({Material.itemA} : Set Material) ∧
    (closure left).activeSet = ({Material.itemA} : Set Material) := by
  have hP : {p | Formation.psi (base left) p} = (Set.univ : Set Unit) := by
    ext p
    simp only [Set.mem_setOf_eq, Set.mem_univ, iff_true]
    exact psi_all left p
  have hA : {a | Formation.activeUnion (base left) a} = ({Material.itemA} : Set Material) := by
    ext a
    exact (union_exact left a).trans (by simp)
  exact ⟨hP, hP, hP, hA, hA⟩
theorem assignment_domain_exact (left : Bool) (k : Unit) :
    L02.assignmentDomain (base left) k = ({Material.itemA} : Set Material) := by
  cases k
  ext a
  cases a <;> simp [L02.assignmentDomain, base, assign]
theorem assignment_graph_exact (left : Bool) (k : Unit) :
    L02.assignmentGraph (base left) k = ({(Material.itemA, (1 : ℝ))} : Set (Material × ℝ)) := by
  cases k
  ext x
  rcases x with ⟨a,v⟩
  cases a <;> simp [L02.assignmentGraph, base, assign, eq_comm]
theorem local_graph_exact (left : Bool) (p k : Unit) :
    L02.localGraph (base left) p k = ({(Material.itemA, (1 : ℝ))} : Set (Material × ℝ)) := by
  ext x
  rcases x with ⟨a,v⟩
  change ((base left).active p a ∧ (a,v) ∈ L02.assignmentGraph (base left) k) ↔
    (a,v) ∈ ({(Material.itemA, (1 : ℝ))} : Set (Material × ℝ))
  rw [assignment_graph_exact]
  constructor
  · exact And.right
  · intro h
    have hp : (a,v) = (Material.itemA, (1 : ℝ)) := h
    exact ⟨(active_exact p a).mpr (congrArg Prod.fst hp), h⟩
theorem closure_VI_exact (left : Bool) :
    (closure left).universeSet = Set.univ ∧ (closure left).channels = ({c} : Set Candidate) := by
  refine ⟨rfl, ?_⟩
  ext x
  exact (L02.canonical_channels_exact (base left) (term left) x).trans (admitted_exact left x)

theorem admitted_subtype_singleton (left : Bool) (x : Admitted left) : x = seed left :=
  Subtype.ext ((admitted_exact left x.val).mp x.property)
theorem formation_finite (left : Bool) :
    Finite Material ∧ Finite Expr ∧ Finite Unit ∧
    Finite (Admitted left) ∧ Finite {a // a ∈ L02.assignmentDomain (base left) ()} := by
  refine ⟨inferInstance, inferInstance, inferInstance, ?_, inferInstance⟩
  exact Finite.of_injective (fun _ : Admitted left => ())
    (fun x y _ => (admitted_subtype_singleton left x).trans (admitted_subtype_singleton left y).symm)

theorem families_exact (left : Bool) (F : Finset (Admitted left)) :
    F = ∅ ∨ F = {seed left} := by
  by_cases h : seed left ∈ F
  · right
    ext x
    have he := admitted_subtype_singleton left x
    subst x
    simp [h]
  · left
    ext x
    have he := admitted_subtype_singleton left x
    subst x
    simp [h]
theorem composite_exact (left : Bool) :
    (closure left).composite ∅ = 0 ∧ (closure left).composite {seed left} = 1 :=
  ⟨Formation.composite_empty (base left) (term left),
    Formation.composite_singleton (base left) (term left) (seed left)⟩

-- Full trace data (H,h, p,a,λ,v,ρ); channel is the existing five-field record.
abbrev TraceTuple := Expr × Expr × Candidate
def traces (left : Bool) (x : Candidate) : Set TraceTuple :=
  {t | t.2.2 = x ∧ Formation.trace (base left) t.2.2 t.1 t.2.1}
theorem trace_exact (left : Bool) (H h : Expr) (x : Candidate) :
    Formation.trace (base left) x H h ↔
      x = c ∧ h = .small ∧ (H = .small ∨ left = true ∧ H = .big) := by
  constructor
  · intro ht
    have hc := (Formation.channel_iff_trace (base left) x).mpr ⟨H,h,ht⟩
    have he := (admitted_exact left x).mp hc
    have hd : h = .small := ht.2.1
    subst h
    have hr : res left H .small := ht.1
    exact ⟨he,rfl,by simpa [res, and_assoc] using hr⟩
  · rintro ⟨hx, hh, hr⟩
    subst x
    subst h
    have hr' : res left H .small := by simpa [res, and_assoc] using hr
    exact ⟨hr',rfl,rfl,trivial,trivial,trivial,(active_exact () .itemA).mpr rfl,rfl,rfl⟩
theorem traces_L_exact :
    traces true c = ({(.big,.small,c),(.small,.small,c)} : Set TraceTuple) := by
  ext t
  rcases t with ⟨H,h,x⟩
  cases H <;> cases h <;> simp [traces, trace_exact]
theorem traces_M_exact :
    traces false c = ({(.small,.small,c)} : Set TraceTuple) := by
  ext t
  rcases t with ⟨H,h,x⟩
  cases H <;> cases h <;> simp [traces, trace_exact]
theorem traces_differ : traces true c ≠ traces false c := by
  intro he
  have h : (.big,.small,c) ∈ traces true c := by rw [traces_L_exact]; simp
  rw [he, traces_M_exact] at h
  simp at h

-- Complete comparison tuple for these common carriers; J is arbitrary at Stage 0.
structure Comparison where
  mat : Material ≃ Material
  expr : Expr ≃ Expr
  cfg : Unit ≃ Unit
  kind : Unit ≃ Unit
  role : Unit ≃ Unit
  value : Unit → (ℝ ≃ ℝ)
  zero : ∀ k, value k 0 = 0
  J : ℝ → ℝ
def idTuple : Comparison where
  mat := Equiv.refl _
  expr := Equiv.refl _
  cfg := Equiv.refl _
  kind := Equiv.refl _
  role := Equiv.refl _
  value := fun _ => Equiv.refl _
  zero := fun _ => rfl
  J := id

-- E1 (fixed empty material signature): exact anchor domains and values
-- under the carrier bijections, with the support carrier fixed.
def E1 (t : Comparison) : Prop :=
  (∀ x a, eAnchor (t.expr x) (t.mat a) = eAnchor x a) ∧
  (∀ p a, cAnchor (t.cfg p) (t.mat a) = cAnchor p a)
def E2 (t : Comparison) : Prop :=
  ∀ x, ((base true).exprAdm x ↔ (base false).exprAdm (t.expr x)) ∧
    ((base true).exprDes x ↔ (base false).exprDes (t.expr x))
def ERes (t : Comparison) : Prop :=
  ∀ H h, res true H h ↔ res false (t.expr H) (t.expr h)
def ERealCfg (t : Comparison) : Prop :=
  (∀ h p, (base true).realization h p ↔ (base false).realization (t.expr h) (t.cfg p)) ∧
  (∀ p, ((base true).cfgAdm p ↔ (base false).cfgAdm (t.cfg p)) ∧
    ((base true).coherent p ↔ (base false).coherent (t.cfg p)) ∧
    ((base true).boundary p ↔ (base false).boundary (t.cfg p)))
def ECfgClosure (t : Comparison) : Prop :=
  ∀ p, Formation.psi (base true) p ↔ Formation.psi (base false) (t.cfg p)
def EAssign (t : Comparison) : Prop :=
  (∀ k a, a ∈ L02.assignmentDomain (base true) k ↔
    t.mat a ∈ L02.assignmentDomain (base false) (t.kind k)) ∧
  (∀ k a v, (a,v) ∈ L02.assignmentGraph (base true) k ↔
    (t.mat a,t.value k v) ∈ L02.assignmentGraph (base false) (t.kind k)) ∧
  (∀ k, (input true).sizes k = none ↔ (input false).sizes (t.kind k) = none)
def ERole (t : Comparison) : Prop :=
  ∀ p a k r, (base true).role p a k r ↔ (base false).role (t.cfg p) (t.mat a) (t.kind k) (t.role r)
def mapChannel (t : Comparison) (x : Candidate) : Candidate :=
  ⟨t.cfg x.config, t.mat x.material, t.kind x.kind, t.value x.kind x.value, t.role x.role⟩
def ETerm (t : Comparison) : Prop :=
  (∃ j : ℝ ≃ₗ[ℝ] ℝ, ∀ v, j v = t.J v) ∧
  (∀ (x : Candidate) (hx : Formation.admitted (base true) x)
      (hy : Formation.admitted (base false) (mapChannel t x)),
    t.J (term true ⟨x,hx⟩) = term false ⟨mapChannel t x,hy⟩)

def requirement (t : Comparison) : Nat → Prop
  | 0 => E1 t
  | 1 => E2 t
  | 2 => ERes t
  | 3 => ERealCfg t
  | 4 => ECfgClosure t
  | 5 => EAssign t
  | 6 => ERole t
  | _ => ETerm t
def I (k : Fin 8) : Set Comparison := {t | ∀ j : Fin 8, j ≤ k → requirement t j.val}
theorem identity_E1 : E1 idTuple :=
  ⟨fun _ _ => rfl, fun _ _ => rfl⟩
theorem identity_E2 : E2 idTuple :=
  fun _ => ⟨Iff.rfl,Iff.rfl⟩
theorem I0_I1_nonempty : (I 0).Nonempty ∧ (I 1).Nonempty := by
  refine ⟨⟨idTuple, ?_⟩, ⟨idTuple, ?_⟩⟩
  · intro j hj
    have hv : j.val ≤ 0 := hj
    have he : j = 0 := Fin.ext (by omega)
    subst j
    exact identity_E1
  · intro j hj
    have hv : j.val ≤ 1 := hj
    have hc : j.val = 0 ∨ j.val = 1 := by omega
    rcases hc with h | h
    · have he : j = 0 := Fin.ext h
      subst j
      exact identity_E1
    · have he : j = 1 := Fin.ext h
      subst j
      exact identity_E2
theorem no_restriction_comparison (t : Comparison) : ¬ ERes t := by
  intro h
  have he : t.expr Expr.big = t.expr Expr.small := by
    have hres : res false (t.expr Expr.big) (t.expr Expr.small) :=
      (h .big .small).mp (Or.inr ⟨rfl,rfl,rfl⟩)
    simp [res] at hres
    exact hres
  have hh := t.expr.injective he
  cases hh
theorem I2_empty : I 2 = ∅ := by
  ext t
  constructor
  · intro h
    exact False.elim (no_restriction_comparison t (h 2 (by decide)))
  · intro h
    exact False.elim h
theorem I_nested (j k : Fin 8) (h : j ≤ k) : I k ⊆ I j :=
  fun _ ht i hi => ht i (hi.trans h)
theorem first_branch_two :
    I 7 = ∅ ∧ I 2 = ∅ ∧ ∀ j : Fin 8, j < 2 → I j ≠ ∅ := by
  refine ⟨?_, I2_empty, ?_⟩
  · ext t
    constructor
    · intro ht
      have h := I_nested 2 7 (by decide) ht
      rw [I2_empty] at h
      exact h
    · intro ht
      exact False.elim ht
  · intro j hj
    have hv : j.val < 2 := hj
    have hc : j.val = 0 ∨ j.val = 1 := by omega
    rcases hc with h | h
    · have he : j = 0 := Fin.ext h
      subst j
      exact I0_I1_nonempty.1.ne_empty
    · have he : j = 1 := Fin.ext h
      subst j
      exact I0_I1_nonempty.2.ne_empty

theorem local_domain_exact (left : Bool) (p k : Unit) :
    L02.localDomain (base left) p k = ({Material.itemA} : Set Material) := by
  ext a
  change ((base left).active p a ∧ a ∈ L02.assignmentDomain (base left) k) ↔
    a ∈ ({Material.itemA} : Set Material)
  rw [assignment_domain_exact]
  constructor
  · exact And.right
  · intro ha
    exact ⟨(active_exact p a).mpr ha,ha⟩

-- Compare composable families in the shared ambient candidate universe,
-- not by equating proof-dependent subtypes across regimes.
def compGraph (left : Bool) : Set (Finset Candidate × ℝ) :=
  {fv | ∃ G : Finset (Admitted left), L02.forgetFamily (base left) G = fv.1 ∧
    (closure left).composite G = fv.2}
def termGraph (left : Bool) : Set (Candidate × ℝ) :=
  {cv | ∃ x : Admitted left, x.val = cv.1 ∧ term left x = cv.2}
theorem ambient_families_exact (left : Bool) (F : Finset Candidate) :
    F ∈ (closure left).families ↔ F = ∅ ∨ F = {c} := by
  have h := L02.closure_families_exact (base left) (term left)
    (closure left) (full_model left).2 F
  constructor
  · intro hf
    obtain ⟨G,hG,_⟩ := h.mp hf
    rcases families_exact left G with h0 | h1
    · left
      rw [h0] at hG
      simpa [L02.forgetFamily] using hG.symm
    · right
      rw [h1] at hG
      simpa [L02.forgetFamily, L02.channelEmbedding, seed] using hG.symm
  · intro hf
    apply h.mpr
    rcases hf with h0 | h1
    · refine ⟨∅,?_,?_⟩
      · simp [h0,L02.forgetFamily]
      · intro G hG
        apply L02.forget_family_injective (base left)
        simpa [h0,L02.forgetFamily] using hG
    · refine ⟨{seed left},?_,?_⟩
      · simp [h1,L02.forgetFamily,L02.channelEmbedding,seed]
      · intro G hG
        apply L02.forget_family_injective (base left)
        simpa [h1,L02.forgetFamily,L02.channelEmbedding,seed] using hG
theorem comp_graph_exact (left : Bool) (F : Finset Candidate) (v : ℝ) :
    (F,v) ∈ compGraph left ↔ (F = ∅ ∧ v = 0) ∨ (F = {c} ∧ v = 1) := by
  constructor
  · rintro ⟨G,hG,hv⟩
    rcases families_exact left G with h0 | h1
    · left
      rw [h0] at hG hv
      exact ⟨by simpa [L02.forgetFamily] using hG.symm, hv.symm.trans (composite_exact left).1⟩
    · right
      rw [h1] at hG hv
      exact ⟨by simpa [L02.forgetFamily,L02.channelEmbedding,seed] using hG.symm,
        hv.symm.trans (composite_exact left).2⟩
  · rintro (⟨hF,hv⟩ | ⟨hF,hv⟩)
    · exact ⟨∅,by simp [hF,L02.forgetFamily],(composite_exact left).1.trans hv.symm⟩
    · exact ⟨{seed left},by simp [hF,L02.forgetFamily,L02.channelEmbedding,seed],
        (composite_exact left).2.trans hv.symm⟩
theorem same_operational_outputs :
    (closure true).channels = (closure false).channels ∧
    (closure true).families = (closure false).families ∧
    compGraph true = compGraph false := by
  refine ⟨(closure_VI_exact true).2.trans (closure_VI_exact false).2.symm,?_,?_⟩
  · ext F
    exact (ambient_families_exact true F).trans (ambient_families_exact false F).symm
  · ext fv
    rcases fv with ⟨F,v⟩
    exact (comp_graph_exact true F v).trans (comp_graph_exact false F v).symm

-- Concrete ordered truncations (fixed base, real field/spaces, empty signature
-- and singleton kind/role carriers are fixed in the type). Functions/relations
-- remain data, not truth flags. Stage VII represents terms and composition
-- by their graphs on the shared ambient channel/family sorts.
abbrev S0 := L01.MaterialInterpretation L01.emptySignature Material ×
  (Expr → Material → Option Support) × (Unit → Material → Option Support) × (Unit → ℝ)
abbrev S1 := S0 × (Expr → Prop) × (Expr → Prop)
abbrev S2 := S1 × (Expr → Expr → Prop)
abbrev S3 := S2 × (Expr → Unit → Prop) × (Unit → Prop) × (Unit → Prop) × (Unit → Prop)
abbrev S4 := S3 × Set Unit × Set Material × Set Unit × Set Unit × Set Material
abbrev S5 := S4 × (Unit → Option (L02.NegligibleSpec ℝ 0)) ×
  (Unit → Set Material) × (Unit → Material → Option ℝ) × (Unit → Set (Material × ℝ))
abbrev S6 := S5 × (Unit → Material → Unit → Unit → Prop) ×
  Set Candidate × Set Candidate × Set Candidate
abbrev S7 := S6 × Set (Candidate × ℝ) × Set (Finset Candidate) × Set (Finset Candidate × ℝ)
def stage0 : S0 := ⟨records,eAnchor,cAnchor,fun _ => 0⟩
def stage1 (left : Bool) : S1 := ⟨stage0,(base left).exprAdm,(base left).exprDes⟩
def stage2 (left : Bool) : S2 := ⟨stage1 left,(base left).restriction⟩
def stage3 (left : Bool) : S3 :=
  ⟨stage2 left,(base left).realization,(base left).cfgAdm,(base left).coherent,(base left).boundary⟩
def stage4 (left : Bool) : S4 :=
  ⟨stage3 left,(closure left).psiSet,(closure left).activeStar,(closure left).cfgDes,
    (closure left).cfgClass,(closure left).activeSet⟩
def stage5 (left : Bool) : S5 :=
  ⟨stage4 left,(input left).sizes,(closure left).domains,(base left).assignment,(closure left).graphs⟩
def stage6 (left : Bool) : S6 :=
  ⟨stage5 left,(base left).role,(closure left).universeSet,(closure left).channelPred,(closure left).channels⟩
def stage7 (left : Bool) : S7 :=
  ⟨stage6 left,termGraph left,(closure left).families,compGraph left⟩

theorem stage1_equal : stage1 true = stage1 false := rfl
theorem stage2_diff : stage2 true ≠ stage2 false := by
  intro h
  have he := congrArg (fun x : S2 => x.2 Expr.big Expr.small) h
  change res true Expr.big Expr.small = res false Expr.big Expr.small at he
  have ht : res true Expr.big Expr.small := Or.inr ⟨rfl,rfl,rfl⟩
  rw [he] at ht
  simp [res] at ht
theorem later_records_differ :
    stage3 true ≠ stage3 false ∧ stage4 true ≠ stage4 false ∧
    stage5 true ≠ stage5 false ∧ stage6 true ≠ stage6 false ∧ stage7 true ≠ stage7 false := by
  have h3 : stage3 true ≠ stage3 false := fun h => stage2_diff (congrArg Prod.fst h)
  have h4 : stage4 true ≠ stage4 false := fun h => h3 (congrArg Prod.fst h)
  have h5 : stage5 true ≠ stage5 false := fun h => h4 (congrArg Prod.fst h)
  have h6 : stage6 true ≠ stage6 false := fun h => h5 (congrArg Prod.fst h)
  exact ⟨h3,h4,h5,h6,fun h => h6 (congrArg Prod.fst h)⟩
theorem P53_negative_input :
    (closure true).channels = (closure false).channels ∧
    compGraph true = compGraph false ∧ stage6 true ≠ stage6 false :=
  ⟨same_operational_outputs.1,same_operational_outputs.2.2,later_records_differ.2.2.2.1⟩

end
end DSDFormal.Formation.B01
