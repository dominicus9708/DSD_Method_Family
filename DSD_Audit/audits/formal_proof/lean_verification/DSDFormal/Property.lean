import Mathlib
import DSDFormal.Formation

/- PAS P53 §§2–4, 7: ONE active typed profile; ordered product and active-index
   construction from the full Stage-VI record are separate proof obligations.
   Applicability and prerequisite satisfaction are independent primitive data. -/
namespace DSDFormal.Property
universe u

structure Profile (X D Z : Type u) where
  applicable : X → Prop
  satisfied : D → X → Prop
  assignment : X → Option Z

variable {X D Z : Type u}

def defined (A : Profile X D Z) (x : X) : Prop :=
  ∃ z, A.assignment x = some z

def depSat (A : Profile X D Z) (x : X) : Prop :=
  ∀ d, A.satisfied d x

def applicationSound (A : Profile X D Z) : Prop :=
  ∀ x, defined A x → A.applicable x

def dependencySound (A : Profile X D Z) : Prop :=
  ∀ x, defined A x → depSat A x

structure Core (X D Z : Type u) where
  pre : Profile X D Z
  soundI : applicationSound pre
  soundII : dependencySound pre

theorem empty_prerequisites (A : Profile X D Z) (x : X) (h : D → False) :
    depSat A x := fun d => False.elim (h d)

theorem defined_implies_both (A : Core X D Z) (x : X) (h : defined A.pre x) :
    A.pre.applicable x ∧ depSat A.pre x :=
  ⟨A.soundI x h, A.soundII x h⟩

inductive InputStatus where
  | inapplicable | prerequisiteUnsatisfied | applicableUndefined
  | definedValue | definedZero | definedNonzero

/- Relational status formula for the six mutually exclusive cases on a core.
   'zero' is the signature-supplied optional distinguished value. -/
def statusCase (A : Profile X D Z) (zero : Option Z) (x : X) :
    InputStatus → Prop
  | .inapplicable => ¬ A.applicable x
  | .prerequisiteUnsatisfied => A.applicable x ∧ ¬ depSat A x
  | .applicableUndefined => A.applicable x ∧ depSat A x ∧ ¬ defined A x
  | .definedValue => defined A x ∧ zero = none
  | .definedZero => ∃ z, zero = some z ∧ A.assignment x = some z
  | .definedNonzero => ∃ z v, zero = some z ∧ A.assignment x = some v ∧ v ≠ z

structure Derived (X Z : Type u) where
  domain : X → Prop
  dependencyRegion : X → Prop
  records : X → Z → Prop
  statuses : X → InputStatus → Prop

def derive (A : Profile X D Z) (zero : Option Z) : Derived X Z :=
  ⟨defined A, depSat A, fun x z => A.assignment x = some z, statusCase A zero⟩

/- The completion stores independent coordinates and requires the defining equality.
   This is a reduced, one-active-profile version of C1, not a proof of the full descriptor. -/
structure Completed (X D Z : Type u) (zero : Option Z) where
  core : Core X D Z
  derived : Derived X Z
  exactDerived : derived = derive core.pre zero

def complete (A : Core X D Z) (zero : Option Z) : Completed X D Z zero :=
  ⟨A, derive A.pre zero, rfl⟩

def reduce {zero : Option Z} (A : Completed X D Z zero) : Core X D Z := A.core

theorem reduce_complete (A : Core X D Z) (zero : Option Z) :
    reduce (complete A zero) = A := rfl

theorem complete_reduce {zero : Option Z} (A : Completed X D Z zero) :
    complete (reduce A) zero = A := by
  cases A with
  | mk p d h =>
    subst d
    rfl

/- Same one-element input and prerequisite types, same value carrier, independent
   premodels (not full models); Nat represents an explicit 0/1 witness, not ℝ. -/
def failsI : Profile Unit Unit Nat :=
  ⟨fun _ => False, fun _ _ => True, fun _ => some 1⟩

def failsII : Profile Unit Unit Nat :=
  ⟨fun _ => True, fun _ _ => False, fun _ => some 1⟩

def noConverse : Profile Unit Unit Nat :=
  ⟨fun _ => True, fun _ _ => True, fun _ => none⟩

theorem independence_I_witness : ¬ applicationSound failsI ∧ dependencySound failsI := by
  constructor
  · intro h
    exact h () ⟨1, rfl⟩
  · intro x hx d
    trivial

theorem independence_II_witness : applicationSound failsII ∧ ¬ dependencySound failsII := by
  constructor
  · intro x hx
    trivial
  · intro h
    exact h () ⟨1, rfl⟩ ()

theorem no_converse_witness :
    applicationSound noConverse ∧ dependencySound noConverse ∧
    noConverse.applicable () ∧ depSat noConverse () ∧ ¬ defined noConverse () := by
  have hn : ∀ x : Unit, ¬ defined noConverse x := by
    intro x
    rintro ⟨z, hz⟩
    cases hz
  refine ⟨?_, ?_, trivial, ?_, hn ()⟩
  · intro x hx
    trivial
  · intro x hx d
    trivial
  · intro d
    trivial

/- Local transport lemma for P53's I4 → I5. An arbitrary map suffices for
   pointwise transport; global comparison requires product bijections and
   exact active index/availability preservation, not yet modeled. -/
theorem deps_transport {Y : Type u} (A : Profile X D Z) (B : Profile Y D Z)
    (f : X → Y) (x : X) (h : ∀ d, A.satisfied d x ↔ B.satisfied d (f x)) :
    depSat A x ↔ depSat B (f x) :=
  ⟨fun hA d => (h d).mp (hA d), fun hB d => (h d).mpr (hB d)⟩

theorem defined_transport {Y : Type u} (A : Profile X D Z) (B : Profile Y D Z)
    (f : X → Y) (x : X) (h : A.assignment x = B.assignment (f x)) :
    defined A x ↔ defined B (f x) := by
  simp only [defined, h]

theorem status_transport {Y : Type u} (A : Profile X D Z) (B : Profile Y D Z)
    (f : X → Y) (x : X) (zero : Option Z) (s : InputStatus)
    (ha : A.applicable x ↔ B.applicable (f x))
    (hd : ∀ d, A.satisfied d x ↔ B.satisfied d (f x))
    (hv : A.assignment x = B.assignment (f x)) :
    statusCase A zero x s ↔ statusCase B zero (f x) s := by
  have he := deps_transport A B f x hd
  have hf := defined_transport A B f x hv
  cases s <;> simp only [statusCase, ha, he, hf, hv]

theorem record_transport {Y : Type u} (A : Profile X D Z) (B : Profile Y D Z)
    (f : X → Y) (x : X) (z : Z) (zero : Option Z)
    (h : A.assignment x = B.assignment (f x)) :
    (derive A zero).records x z ↔ (derive B zero).records (f x) z := by
  simp only [derive, h]

end DSDFormal.Property
