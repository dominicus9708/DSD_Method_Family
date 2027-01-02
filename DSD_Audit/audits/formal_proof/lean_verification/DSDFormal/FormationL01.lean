import DSDFormal.Formation

/- FAS P13 §§2.2, 3.1–3.2, 4.1–4.3.
Partial anchors encode exact domains; primitive restriction and realization
are independent data, not defined to satisfy soundness. -/
namespace DSDFormal.Formation.L01
universe u
noncomputable section
set_option maxHeartbeats 1000000

structure MaterialSignature where
  Rel : Type u
  RelArgs : Rel → Type u
  Ann : Type u
  AnnArgs : Ann → Type u
  AnnValue : Ann → Type u

structure MaterialInterpretation (Sig : MaterialSignature.{u}) (M : Type u) where
  relation : (r : Sig.Rel) → (Sig.RelArgs r → M) → Prop
  annotation : (i : Sig.Ann) → (Sig.AnnArgs i → M) → Sig.AnnValue i

variable {M S : Type u}
def anchorDomain (a : M → Option S) : Set M := {x | ∃ s, a x = some s}
def restrictAnchor (source target : M → Option S) : M → Option S :=
  fun a => match target a with
    | none => none
    | some _ => source a
def AnchorPreserves (source target : M → Option S) : Prop :=
  target = restrictAnchor source target

theorem anchor_preserves_iff (source target : M → Option S) :
    AnchorPreserves source target ↔
    ∀ a s, target a = some s → source a = some s := by
  constructor
  · intro h a s ht
    have hp := congrFun h a
    simp [restrictAnchor, ht] at hp
    exact hp.symm
  · intro h
    funext a
    cases ht : target a with
    | none => simp [restrictAnchor, ht]
    | some s => simp [restrictAnchor, ht, h a s ht]

theorem anchor_identity_forces_domain (source target : M → Option S)
    (h : AnchorPreserves source target) :
    anchorDomain target ⊆ anchorDomain source := by
  rintro a ⟨s, hs⟩
  exact ⟨s, (anchor_preserves_iff source target).mp h a s hs⟩

theorem anchor_preserves_trans (a b c : M → Option S)
    (hab : AnchorPreserves a b) (hbc : AnchorPreserves b c) :
    AnchorPreserves a c := by
  apply (anchor_preserves_iff a c).mpr
  intro x s hx
  exact (anchor_preserves_iff a b).mp hab x s ((anchor_preserves_iff b c).mp hbc x s hx)

variable {Sig : MaterialSignature.{u}}
def inducedRel (I : MaterialInterpretation Sig M) (A : Set M)
    (r : Sig.Rel) (xs : Sig.RelArgs r → {a : M // a ∈ A}) : Prop :=
  I.relation r (fun j => (xs j).val)
def inducedAnn (I : MaterialInterpretation Sig M) (A : Set M)
    (i : Sig.Ann) (xs : Sig.AnnArgs i → {a : M // a ∈ A}) : Sig.AnnValue i :=
  I.annotation i (fun j => (xs j).val)
theorem induced_relation_inherits (I : MaterialInterpretation Sig M)
    (A B : Set M) (h : A ⊆ B) (r : Sig.Rel)
    (xs : Sig.RelArgs r → {a : M // a ∈ A}) :
    inducedRel I A r xs ↔ inducedRel I B r (fun j => ⟨(xs j).val, h (xs j).property⟩) :=
  Iff.rfl
theorem induced_annotation_inherits (I : MaterialInterpretation Sig M)
    (A B : Set M) (h : A ⊆ B) (i : Sig.Ann)
    (xs : Sig.AnnArgs i → {a : M // a ∈ A}) :
    inducedAnn I A i xs = inducedAnn I B i (fun j => ⟨(xs j).val, h (xs j).property⟩) := rfl

structure AnchoredPremodel (E M P K R S : Type u) (V : K → Type u) where
  base : Formation.Premodel E M P K R V
  signature : MaterialSignature.{u}
  records : MaterialInterpretation signature M
  exprAnchor : E → M → Option S
  cfgAnchor : P → M → Option S
  active_exact : ∀ p a, base.active p a ↔ a ∈ anchorDomain (cfgAnchor p)
  zero : (k : K) → V k

variable {E P K R : Type u} {V : K → Type u}
def restrictSound (A : AnchoredPremodel E M P K R S V) : Prop :=
  ∀ H h, A.base.restriction H h → AnchorPreserves (A.exprAnchor H) (A.exprAnchor h)
def restrictAdm (A : AnchoredPremodel E M P K R S V) : Prop :=
  ∀ H h, A.base.restriction H h → A.base.exprAdm h
def identitySound (A : AnchoredPremodel E M P K R S V) : Prop :=
  ∀ H, A.base.exprAdm H → A.base.restriction H H
def realizeSound (A : AnchoredPremodel E M P K R S V) : Prop :=
  ∀ h p, A.base.realization h p → AnchorPreserves (A.exprAnchor h) (A.cfgAnchor p)
def primitiveII (A : AnchoredPremodel E M P K R S V) : Prop :=
  restrictSound A ∧ restrictAdm A ∧ identitySound A
def primitiveIII (A : AnchoredPremodel E M P K R S V) : Prop := realizeSound A
def primitiveCore (A : AnchoredPremodel E M P K R S V) : Prop :=
  Formation.soundI A.base ∧ primitiveII A ∧ primitiveIII A ∧ Formation.soundV A.base

theorem restriction_domain_inherits (A : AnchoredPremodel E M P K R S V)
    (hs : primitiveII A) {H h : E} (hr : A.base.restriction H h) :
    anchorDomain (A.exprAnchor h) ⊆ anchorDomain (A.exprAnchor H) :=
  anchor_identity_forces_domain _ _ (hs.1 H h hr)
theorem realization_domain_inherits (A : AnchoredPremodel E M P K R S V)
    (hs : primitiveIII A) {h : E} {p : P} (hr : A.base.realization h p) :
    {a | A.base.active p a} ⊆ anchorDomain (A.exprAnchor h) := by
  intro a ha
  exact anchor_identity_forces_domain _ _ (hs h p hr) ((A.active_exact p a).mp ha)
theorem restriction_chain_two (A : AnchoredPremodel E M P K R S V)
    (hs : primitiveII A) {H h g : E} (hh : A.base.restriction H h) (hg : A.base.restriction h g) :
    AnchorPreserves (A.exprAnchor H) (A.exprAnchor g) :=
  anchor_preserves_trans _ _ _ (hs.1 H h hh) (hs.1 h g hg)
theorem restriction_then_realize (A : AnchoredPremodel E M P K R S V)
    (hII : primitiveII A) (hIII : primitiveIII A) {H h : E} {p : P}
    (hr : A.base.restriction H h) (hz : A.base.realization h p) :
    AnchorPreserves (A.exprAnchor H) (A.cfgAnchor p) :=
  anchor_preserves_trans _ _ _ (hII.1 H h hr) (hIII h p hz)

/- Common finite background extends the source witnesses with inert, unused
   candidates of empty material and false predicates. Values and terms are ℝ. -/
inductive Material where | itemA | itemB deriving DecidableEq
inductive Support where | s0 | s1 deriving DecidableEq
inductive Expr where | g | x | y deriving DecidableEq
inductive Config where | cfgP | bad deriving DecidableEq
inductive Fault where
  | clean | desc | restrictionAnchor | target | identity | realizationAnchor | assignment
  deriving DecidableEq

def exprAdm : Fault → Expr → Bool
  | _, .g => true
  | .restrictionAnchor, .x => true
  | .restrictionAnchor, .y => true
  | .target, .x => true
  | .identity, .x => true
  | .realizationAnchor, .x => true
  | _, _ => false
def exprDes : Fault → Expr → Bool
  | _, .g => true
  | .desc, .x => true
  | _, _ => false
def res : Fault → Expr → Expr → Bool
  | _, .g, .g => true
  | .restrictionAnchor, .x, .x => true
  | .restrictionAnchor, .y, .y => true
  | .restrictionAnchor, .x, .y => true
  | .target, .x, .x => true
  | .target, .x, .y => true
  | .realizationAnchor, .x, .x => true
  | _, _, _ => false
def realize : Fault → Expr → Config → Bool
  | _, .g, .cfgP => true
  | .realizationAnchor, .x, .bad => true
  | _, _, _ => false
def eAnchor : Fault → Expr → Material → Option Support
  | _, .g, .itemA => some .s0
  | .desc, .x, .itemB => some .s0
  | .restrictionAnchor, .x, .itemB => some .s0
  | .restrictionAnchor, .y, .itemB => some .s1
  | .target, .x, .itemB => some .s0
  | .target, .y, .itemB => some .s0
  | .identity, .x, .itemB => some .s0
  | .realizationAnchor, .x, .itemB => some .s0
  | _, _, _ => none
def cAnchor : Fault → Config → Material → Option Support
  | _, .cfgP, .itemA => some .s0
  | .realizationAnchor, .bad, .itemB => some .s1
  | _, _, _ => none
def assign : Fault → Material → Option ℝ
  | _, .itemA => some 1
  | .assignment, .itemB => some 1
  | _, .itemB => none
def mkBase (f : Fault) : Formation.Premodel Expr Material Config Unit Unit (fun _ => ℝ) where
  exprAdm := fun e => exprAdm f e = true
  exprDes := fun e => exprDes f e = true
  restriction := fun H h => res f H h = true
  realization := fun h p => realize f h p = true
  cfgAdm := fun p => p = .cfgP
  coherent := fun p => p = .cfgP
  boundary := fun p => p = .cfgP
  active := fun p a => a ∈ anchorDomain (cAnchor f p)
  assignment := fun _ a => assign f a
  role := fun p a _ _ => p = .cfgP ∧ a = .itemA
def emptySignature : MaterialSignature.{0} where
  Rel := Empty
  RelArgs := fun r => nomatch r
  Ann := Empty
  AnnArgs := fun i => nomatch i
  AnnValue := fun i => nomatch i
def emptyInterpretation : MaterialInterpretation emptySignature Material where
  relation := fun r => nomatch r
  annotation := fun i => nomatch i
def fixture (f : Fault) :
    AnchoredPremodel Expr Material Config Unit Unit Support (fun _ => ℝ) where
  base := mkBase f
  signature := emptySignature
  records := emptyInterpretation
  exprAnchor := eAnchor f
  cfgAnchor := cAnchor f
  active_exact := fun _ _ => Iff.rfl
  zero := fun _ => 0

theorem psi_exact (f : Fault) (p : Config) :
    Formation.psi (fixture f).base p ↔ p = .cfgP := by
  constructor
  · rintro ⟨H, h, hr, hd, hz, ha, hc, hb⟩
    exact ha
  · intro hp
    subst p
    cases f <;> exact ⟨.g, .g, rfl, rfl, rfl, rfl, rfl, rfl⟩

theorem active_union_exact (f : Fault) (a : Material) :
    Formation.activeUnion (fixture f).base a ↔ a = .itemA := by
  constructor
  · rintro ⟨p, hp, ha⟩
    have h := (psi_exact f p).mp hp
    subst p
    cases f <;> cases a <;> simp [fixture, mkBase, anchorDomain, cAnchor] at ha ⊢
  · intro ha
    subst a
    cases f <;> exact ⟨.cfgP, (psi_exact _ .cfgP).mpr rfl, ⟨.s0, rfl⟩⟩

def seedChannel : Formation.Channel Config Material Unit Unit (fun _ => ℝ) := ⟨.cfgP, .itemA, (), 1, ()⟩
theorem seed_admitted (f : Fault) : Formation.admitted (fixture f).base seedChannel := by
  cases f <;> exact ⟨(psi_exact _ .cfgP).mpr rfl, ⟨.s0, rfl⟩, rfl, ⟨rfl, rfl⟩⟩
theorem admitted_unique (f : Fault)
    (c : Formation.Channel Config Material Unit Unit (fun _ => ℝ))
    (hc : Formation.admitted (fixture f).base c) : c = seedChannel := by
  rcases c with ⟨p, a, k, v, r⟩
  cases k
  cases r
  have hr : p = .cfgP ∧ a = .itemA := hc.2.2.2
  rcases hr with ⟨hp, ha⟩
  subst p
  subst a
  have hv : some (1 : ℝ) = some v := by
    cases f <;> exact hc.2.2.1
  have h := Option.some.inj hv
  subst v
  rfl

def seedTerm (f : Fault) :
    {c : Formation.Channel Config Material Unit Unit (fun _ => ℝ) //
      Formation.admitted (fixture f).base c} → ℝ := fun _ => 1
theorem seed_composite (f : Fault) :
    Formation.compose (fixture f).base (seedTerm f) {⟨seedChannel, seed_admitted f⟩} = 1 :=
  Formation.composite_singleton _ _ _

theorem desc_iff (f : Fault) : Formation.soundI (fixture f).base ↔ f ≠ .desc := by
  constructor
  · intro h hf
    subst f
    have hn := h .x rfl
    cases hn
  · intro hf e he
    cases f <;> cases e <;> simp [fixture, mkBase, exprAdm, exprDes] at *

theorem restriction_anchor_iff (f : Fault) : restrictSound (fixture f) ↔ f ≠ .restrictionAnchor := by
  constructor
  · intro h hf
    subst f
    have hp := h .x .y rfl
    have hn := (anchor_preserves_iff _ _).mp hp .itemB .s1 rfl
    cases hn
  · intro hf H h hr
    apply (anchor_preserves_iff _ _).mpr
    intro a s ha
    cases f <;> cases H <;> cases h <;> cases a <;> cases s <;>
      simp [fixture, mkBase, res, eAnchor] at *

theorem target_iff (f : Fault) : restrictAdm (fixture f) ↔ f ≠ .target := by
  constructor
  · intro h hf
    subst f
    have hn := h .x .y rfl
    cases hn
  · intro hf H h hr
    cases f <;> cases H <;> cases h <;> simp [fixture, mkBase, res, exprAdm] at *

theorem identity_iff (f : Fault) : identitySound (fixture f) ↔ f ≠ .identity := by
  constructor
  · intro h hf
    subst f
    have hn := h .x rfl
    cases hn
  · intro hf H ha
    cases f <;> cases H <;> simp [fixture, mkBase, res, exprAdm] at *

theorem realization_iff (f : Fault) : realizeSound (fixture f) ↔ f ≠ .realizationAnchor := by
  constructor
  · intro h hf
    subst f
    have hp := h .x .bad rfl
    have hn := (anchor_preserves_iff _ _).mp hp .itemB .s1 rfl
    cases hn
  · intro hf h p hr
    apply (anchor_preserves_iff _ _).mpr
    intro a s ha
    cases f <;> cases h <;> cases p <;> cases a <;> cases s <;>
      simp [fixture, mkBase, realize, eAnchor, cAnchor] at *

theorem assignment_iff (f : Fault) : Formation.soundV (fixture f).base ↔ f ≠ .assignment := by
  constructor
  · intro h hf
    subst f
    have hp := h () .itemB 1 rfl
    have hn := (active_union_exact .assignment .itemB).mp hp
    cases hn
  · intro hf k a v hv
    apply (active_union_exact f a).mpr
    cases a with
    | itemA => rfl
    | itemB => cases f <;> simp [fixture, mkBase, assign] at *

inductive Residual where
  | desc | restrictionAnchor | target | identity | realizationAnchor | assignment
  deriving DecidableEq
def faultOf : Residual → Fault
  | .desc => .desc
  | .restrictionAnchor => .restrictionAnchor
  | .target => .target
  | .identity => .identity
  | .realizationAnchor => .realizationAnchor
  | .assignment => .assignment
def residualHolds (A : AnchoredPremodel E M P K R S V) : Residual → Prop
  | .desc => Formation.soundI A.base
  | .restrictionAnchor => restrictSound A
  | .target => restrictAdm A
  | .identity => identitySound A
  | .realizationAnchor => realizeSound A
  | .assignment => Formation.soundV A.base
theorem residual_truth_table (f : Fault) (r : Residual) :
    residualHolds (fixture f) r ↔ f ≠ faultOf r := by
  cases r
  · exact desc_iff f
  · exact restriction_anchor_iff f
  · exact target_iff f
  · exact identity_iff f
  · exact realization_iff f
  · exact assignment_iff f

theorem faultOf_injective : Function.Injective faultOf := by
  intro r s h
  cases r <;> cases s <;> simp [faultOf] at *

theorem six_residual_independent (r : Residual) :
    ¬ residualHolds (fixture (faultOf r)) r ∧
    (∀ q, q ≠ r → residualHolds (fixture (faultOf r)) q) ∧
    Formation.admitted (fixture (faultOf r)).base seedChannel := by
  refine ⟨?_, ?_, seed_admitted _⟩
  · intro h
    exact (residual_truth_table _ _).mp h rfl
  · intro q hq
    apply (residual_truth_table _ _).mpr
    intro he
    exact hq ((faultOf_injective he).symm)

theorem positive_core : primitiveCore (fixture .clean) ∧
    Formation.admitted (fixture .clean).base seedChannel := by
  refine ⟨?_, seed_admitted _⟩
  simp [primitiveCore, primitiveII, primitiveIII, desc_iff, restriction_anchor_iff,
    target_iff, identity_iff, realization_iff, assignment_iff]

theorem primitive_I_only :
    ¬ Formation.soundI (fixture .desc).base ∧ primitiveII (fixture .desc) ∧
    primitiveIII (fixture .desc) ∧ Formation.soundV (fixture .desc).base ∧
    Formation.admitted (fixture .desc).base seedChannel := by
  refine ⟨?_, ?_, ?_, ?_, seed_admitted _⟩ <;>
    simp [primitiveII, primitiveIII, desc_iff, restriction_anchor_iff,
      target_iff, identity_iff, realization_iff, assignment_iff]

theorem primitive_II_only :
    Formation.soundI (fixture .restrictionAnchor).base ∧
    ¬ primitiveII (fixture .restrictionAnchor) ∧ primitiveIII (fixture .restrictionAnchor) ∧
    Formation.soundV (fixture .restrictionAnchor).base ∧
    Formation.admitted (fixture .restrictionAnchor).base seedChannel := by
  refine ⟨?_, ?_, ?_, ?_, seed_admitted _⟩ <;>
    simp [primitiveII, primitiveIII, desc_iff, restriction_anchor_iff,
      target_iff, identity_iff, realization_iff, assignment_iff]

theorem primitive_III_only :
    Formation.soundI (fixture .realizationAnchor).base ∧
    primitiveII (fixture .realizationAnchor) ∧ ¬ primitiveIII (fixture .realizationAnchor) ∧
    Formation.soundV (fixture .realizationAnchor).base ∧
    Formation.admitted (fixture .realizationAnchor).base seedChannel := by
  refine ⟨?_, ?_, ?_, ?_, seed_admitted _⟩ <;>
    simp [primitiveII, primitiveIII, desc_iff, restriction_anchor_iff,
      target_iff, identity_iff, realization_iff, assignment_iff]

theorem primitive_V_only :
    Formation.soundI (fixture .assignment).base ∧ primitiveII (fixture .assignment) ∧
    primitiveIII (fixture .assignment) ∧ ¬ Formation.soundV (fixture .assignment).base ∧
    Formation.admitted (fixture .assignment).base seedChannel := by
  refine ⟨?_, ?_, ?_, ?_, seed_admitted _⟩ <;>
    simp [primitiveII, primitiveIII, desc_iff, restriction_anchor_iff,
      target_iff, identity_iff, realization_iff, assignment_iff]

end
end DSDFormal.Formation.L01
