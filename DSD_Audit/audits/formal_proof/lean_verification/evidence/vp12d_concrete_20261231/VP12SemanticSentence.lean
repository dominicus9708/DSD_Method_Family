import VP12AllClauses
import VP12FamilyBridge

namespace DSDFormal.VP12Concrete
open DSDFormal.VP12Bounded

/-- Semantic witness for the pinned matrix: exact membership, all 22 bounded
    clauses and the additional ambient (not finite-domain) singleton family.
    The explicit FOL syntax/proof and manuscript-level encoding remain separate. -/
theorem semantic_sentence {U : Type*} (mem : U → U → Prop)
    (empty : ∃ e : U, ∀ x : U, ¬ mem x e)
    (pair : ∀ a b : U, ∃ c : U, ∀ x : U, mem x c ↔ x = a ∨ x = b)
    (union : ∀ a : U, ∃ u : U, ∀ x : U, mem x u ↔ ∃ y : U, mem y a ∧ mem x y)
    (ext : ∀ a b : U, (∀ x : U, mem x a ↔ mem x b) → a = b) :
    ∃ f : Fin 333 → U,
      Function.Injective f ∧
      (∀ i x, mem x (f i) ↔ ∃ k, k ∈ fastKids i ∧ x = f k) ∧
      (∀ p ∈ allClauses, holds mem f (f ∘ env0) p) ∧
      (∀ t : U, (∀ x, mem x t → mem x (f idx171)) ↔ mem t (f idx174)) := by
  obtain ⟨f,hI,hD⟩ := realize_fast mem empty pair union
  exact ⟨f,hI,hD,all_holds mem f hI hD,singleton_family mem f ext hD⟩

end DSDFormal.VP12Concrete

#print axioms DSDFormal.VP12Concrete.semantic_sentence
