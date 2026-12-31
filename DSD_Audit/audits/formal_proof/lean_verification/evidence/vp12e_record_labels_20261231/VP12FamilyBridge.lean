import VP12Nodes
import VP12Witness333
import VP12Bridge
import VP12FiniteRules

namespace DSDFormal.VP12Concrete
open DSDFormal.VP12Bounded
set_option maxRecDepth 100000
set_option maxHeartbeats 0

/-- The faster table is exactly the already checked canonical Fin diagram.
    This equality is checked by the Lean kernel, not only by the generator. -/
theorem fastKids_eq : ∀ i : Fin 333,
    fastKids i = DSDFormal.VP12Bridge.finKids DSDFormal.VP12Witness333.kids 333 i := by
  decide

theorem singleton_family {U : Type*} (mem : U → U → Prop) (f : Fin 333 → U)
    (ext : ∀ a b : U, (∀ x : U, mem x a ↔ mem x b) → a = b)
    (hD : ∀ i x, mem x (f i) ↔ ∃ k, k ∈ fastKids i ∧ x = f k) :
    ∀ t : U, (∀ x, mem x t → mem x (f idx171)) ↔ mem t (f idx174) := by
  have h0 : fastKids idx0 = [] := rfl
  have h171 : fastKids idx171 = [idx163] := rfl
  have h174 : fastKids idx174 = [idx0, idx171] := rfl
  have he : ∀ x, ¬ mem x (f idx0) := by
    intro x hx
    obtain ⟨k,hk,_⟩ := (hD idx0 x).mp hx
    rw [h0] at hk
    simp at hk
  have hs : ∀ x, mem x (f idx171) ↔ x = f idx163 := by
    intro x
    rw [hD idx171 x, h171]
    constructor
    · rintro ⟨k,hk,hx⟩
      have hk' : k = idx163 := List.mem_singleton.mp hk
      subst k
      exact hx
    · intro hx
      exact ⟨idx163, by simp, hx⟩
  have hf : ∀ x, mem x (f idx174) ↔ x = f idx0 ∨ x = f idx171 := by
    intro x
    rw [hD idx174 x, h174]
    constructor
    · rintro ⟨k,hk,hx⟩
      rcases List.mem_cons.mp hk with h | hk
      · subst k
        exact Or.inl hx
      · have h : k = idx171 := List.mem_singleton.mp hk
        subst k
        exact Or.inr hx
    · rintro (hx | hx)
      · exact ⟨idx0, by simp, hx⟩
      · exact ⟨idx171, by simp, hx⟩
  exact DSDFormal.VP12Draft.singleton_family_exact mem ext he hs hf

/-- Realize the exact concrete diagram in an arbitrary membership structure.
    Empty, Pairing and Union are assumptions, not new Lean axioms. -/
theorem realize_fast {U : Type*} (mem : U → U → Prop)
    (empty : ∃ e : U, ∀ x : U, ¬ mem x e)
    (pair : ∀ a b : U, ∃ c : U, ∀ x : U, mem x c ↔ x = a ∨ x = b)
    (union : ∀ a : U, ∃ u : U, ∀ x : U, mem x u ↔ ∃ y : U, mem y a ∧ mem x y) :
    ∃ f : Fin 333 → U, Function.Injective f ∧
      (∀ i x, mem x (f i) ↔ ∃ k, k ∈ fastKids i ∧ x = f k) := by
  obtain ⟨f,hI,hD⟩ := DSDFormal.VP12Bridge.realize_fin_diagram mem empty pair union
    DSDFormal.VP12Witness333.kids 333
    DSDFormal.VP12Witness333.earlier333 DSDFormal.VP12Witness333.separate333
  refine ⟨f,hI,?_⟩
  intro i x
  rw [fastKids_eq i]
  exact hD i x

end DSDFormal.VP12Concrete

#print axioms DSDFormal.VP12Concrete.fastKids_eq
#print axioms DSDFormal.VP12Concrete.singleton_family
#print axioms DSDFormal.VP12Concrete.realize_fast
