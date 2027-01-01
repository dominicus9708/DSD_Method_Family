import Mathlib

/-! Source-level typed size interface, not a metric or norm law.
    V2 §2.2 and §5.1 require nonnegativity, zero iff, positive threshold,
    and apply it only to kinds in the declared subset. -/
namespace DSDFormal.VP18Size

universe uV uK uM
structure SizedPointed (V : Type uV) (zero : V) where
  size : V → ℝ
  nonneg : ∀ v, 0 ≤ size v
  zero_iff : ∀ v, size v = 0 ↔ v = zero
  threshold : ℝ
  threshold_pos : 0 < threshold

structure KindSizes (K : Type uK) (V : K → Type uV) (zero : (k : K) → V k) where
  kinds : Set K
  data : (k : kinds) → SizedPointed (V k.val) (zero k.val)

variable {V : Type uV} {zero : V}
def Negligible (s : SizedPointed V zero) (v : V) : Prop :=
  v ≠ zero ∧ s.size v ≤ s.threshold

theorem size_positive_of_nonzero (s : SizedPointed V zero) {v : V} (hv : v ≠ zero) :
    0 < s.size v := by
  exact lt_of_le_of_ne (s.nonneg v) (Ne.symm fun e => hv ((s.zero_iff v).mp e))

theorem zero_not_negligible (s : SizedPointed V zero) : ¬ Negligible s zero :=
  fun h => h.1 rfl

theorem negligible_positive_and_bounded (s : SizedPointed V zero) {v : V}
    (h : Negligible s v) : 0 < s.size v ∧ s.size v ≤ s.threshold :=
  ⟨size_positive_of_nonzero s h.1,h.2⟩

/-- Undefined, zero and negligible are separate statuses of a domain-subtype map.
    No assignment value is consulted when the item is outside the domain. -/
def Undefined {M : Type uM} (D : Set M) (a : M) : Prop := a ∉ D
def DefinedZero {M : Type uM} {D : Set M} (q : D → V) (z : V) (a : M) : Prop :=
  ∃ h : a ∈ D, q ⟨a,h⟩ = z
def DefinedNegligible {M : Type uM} {D : Set M} (q : D → V)
    (s : SizedPointed V zero) (a : M) : Prop :=
  ∃ h : a ∈ D, Negligible s (q ⟨a,h⟩)

theorem statuses_disjoint {M : Type uM} {D : Set M} (q : D → V)
    (s : SizedPointed V zero) (a : M) :
    ¬ (Undefined D a ∧ DefinedZero q zero a) ∧
    ¬ (Undefined D a ∧ DefinedNegligible q s a) ∧
    ¬ (DefinedZero q zero a ∧ DefinedNegligible q s a) := by
  refine ⟨?_,?_,?_⟩
  · rintro ⟨hu,hz,_⟩
    exact hu hz
  · rintro ⟨hu,hn,_⟩
    exact hu hn
  · rintro ⟨⟨hz,hq⟩,⟨hn,hs⟩⟩
    exact hs.1 hq

end DSDFormal.VP18Size
#print axioms DSDFormal.VP18Size.size_positive_of_nonzero
#print axioms DSDFormal.VP18Size.zero_not_negligible
#print axioms DSDFormal.VP18Size.negligible_positive_and_bounded
#print axioms DSDFormal.VP18Size.statuses_disjoint
