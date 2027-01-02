import VP14Transport

namespace DSDFormal.VP15Omega
open DSDFormal.VP13Decode DSDFormal.VP14Transport
variable {U : Type*} {mem : U → U → Prop}

def SubsetCode (mem : U → U → Prop) (A B : U) : Prop :=
  ∀ x, mem x A → mem x B

/-- The least inductive object, rather than an arbitrary inductive bound. -/
def LeastInductiveAt (mem : U → U → Prop) (omega z : U) : Prop :=
  InductiveAt mem omega z ∧
    ∀ I, InductiveAt mem I z → SubsetCode mem omega I

/-- Successor objects really exist under Pairing and Union. This rules out
    interpreting the universal successor-closure clause vacuously. -/
theorem successor_exists
    (pairing : ∀ a b : U, ∃ p, Double mem p a b)
    (union : ∀ p : U, ∃ t, ∀ x, mem x t ↔ ∃ y, mem y p ∧ mem x y)
    (n : U) : ∃ s, ∀ x, mem x s ↔ mem x n ∨ x = n := by
  obtain ⟨a,ha⟩ := pairing_singleton (mem := mem) pairing n
  obtain ⟨p,hp⟩ := pairing n a
  obtain ⟨s,hs⟩ := union p
  refine ⟨s,?_⟩
  intro x
  rw [hs x]
  constructor
  · rintro ⟨y,hy,hx⟩
    rcases (hp y).mp hy with rfl | rfl
    · exact Or.inl hx
    · exact Or.inr ((ha x).mp hx)
  · rintro (hx | hx)
    · exact ⟨n,(hp n).mpr (Or.inl rfl),hx⟩
    · exact ⟨a,(hp a).mpr (Or.inr rfl),(ha x).mpr hx⟩

/-- A single explicit Separation instance within an inductive set suffices.
    The predicate quantified over inductive objects is first-order in mem;
    this theorem is semantic, not a derivation in a formal ZFC calculus. -/
theorem least_inductive_from_separation {z I : U}
    (hI : InductiveAt mem I z)
    (sep : ∃ w : U, ∀ x, mem x w ↔ mem x I ∧
      ∀ J, InductiveAt mem J z → mem x J) :
    ∃ w, LeastInductiveAt mem w z := by
  obtain ⟨w,hw⟩ := sep
  refine ⟨w,⟨?_,?_⟩,?_⟩
  · exact (hw z).mpr ⟨hI.1, fun J hJ => hJ.1⟩
  · intro n hn s hs
    obtain ⟨hnI,hnAll⟩ := (hw n).mp hn
    exact (hw s).mpr ⟨hI.2 n hnI s hs,fun J hJ => hJ.2 n (hnAll J hJ) s hs⟩
  · intro J hJ x hx
    exact ((hw x).mp hx).2 J hJ

theorem least_inductive_unique
    (ext : ∀ a b : U, (∀ x, mem x a ↔ mem x b) → a = b)
    {z w v : U} (hw : LeastInductiveAt mem w z) (hv : LeastInductiveAt mem v z) :
    w = v := by
  apply ext
  intro x
  exact ⟨hw.2 v hv.1 x,hv.2 w hw.1 x⟩

theorem least_inductive_exists_unique
    (ext : ∀ a b : U, (∀ x, mem x a ↔ mem x b) → a = b)
    {z I : U} (hI : InductiveAt mem I z)
    (sep : ∃ w : U, ∀ x, mem x w ↔ mem x I ∧
      ∀ J, InductiveAt mem J z → mem x J) :
    ∃! w, LeastInductiveAt mem w z := by
  obtain ⟨w,hw⟩ := least_inductive_from_separation hI sep
  exact ⟨w,hw,fun v hv => least_inductive_unique ext hv hw⟩

/-- An arbitrary inductive superset is not interchangeable with the least one.
    Finiteness witnessed against the least object implies the relative
    condition against any inductive object, not conversely in general. -/
theorem least_finite_implies_relative {z w I S : U}
    (hw : LeastInductiveAt mem w z) (hI : InductiveAt mem I z)
    (hS : InternallyFinite mem w S) : InternallyFinite mem I S := by
  obtain ⟨n,hn,g,hg⟩ := hS
  exact ⟨n,hw.2 I hI n hn,g,hg⟩

end DSDFormal.VP15Omega
#print axioms DSDFormal.VP15Omega.successor_exists
#print axioms DSDFormal.VP15Omega.least_inductive_from_separation
#print axioms DSDFormal.VP15Omega.least_inductive_unique
#print axioms DSDFormal.VP15Omega.least_inductive_exists_unique
#print axioms DSDFormal.VP15Omega.least_finite_implies_relative
