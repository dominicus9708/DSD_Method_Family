import Mathlib

namespace DSDFormal.Formation.L03
universe u

/- Abstract comparison-set layer for P13 §6.4, not yet the full E1–E9 descriptor.
   Stage 0 is included. The Stage IV equality and transport hypotheses must
   separately be derived from concrete formation maps. -/
variable {T S : Type u}

theorem nested_step (I : Fin 8 → Set T)
    (h : ∀ i j, i ≤ j → I j ⊆ I i)
    (i j : Fin 8) (hij : i ≤ j) : I j ⊆ I i :=
  h i j hij

theorem first_obstruction_exists (I : Fin 8 → Set T)
    (h : I 7 = ∅) :
    ∃ k : Fin 8, I k = ∅ ∧ ∀ j : Fin 8, j < k → I j ≠ ∅ := by
  classical
  let P : Nat → Prop := fun n => ∃ k : Fin 8, k.val = n ∧ I k = ∅
  have hex : ∃ n, P n := ⟨7, ⟨7, rfl, h⟩⟩
  obtain ⟨k, hk, he⟩ := Nat.find_spec hex
  refine ⟨k, he, ?_⟩
  intro j hj hjempty
  have hjn : j.val < Nat.find hex := by
    rw [← hk]
    exact hj
  exact (Nat.find_min hex hjn) ⟨j, rfl, hjempty⟩

theorem first_obstruction_unique (I : Fin 8 → Set T)
    (k l : Fin 8)
    (hk : I k = ∅ ∧ ∀ j, j < k → I j ≠ ∅)
    (hl : I l = ∅ ∧ ∀ j, j < l → I j ≠ ∅) : k = l := by
  rcases lt_trichotomy k l with h | h | h
  · exact False.elim (hl.2 k h hk.1)
  · exact h
  · exact False.elim (hk.2 l h hl.1)

theorem no_stage_four_branch (I : Fin 8 → Set T)
    (h : I 4 = I 3) (k : Fin 8)
    (hk : I k = ∅ ∧ ∀ j, j < k → I j ≠ ∅) : k ≠ 4 := by
  intro he
  subst k
  exact hk.2 3 (by decide) (h.symm.trans hk.1)

theorem nonempty_transport (A : Set T) (B : Set S)
    (f : T → S) (g : S → T)
    (hf : ∀ x ∈ A, f x ∈ B)
    (hg : ∀ y ∈ B, g y ∈ A) : A.Nonempty ↔ B.Nonempty := by
  constructor
  · rintro ⟨x, hx⟩
    exact ⟨f x, hf x hx⟩
  · rintro ⟨y, hy⟩
    exact ⟨g y, hg y hy⟩

theorem branch_profile_transport (I : Fin 8 → Set T)
    (J : Fin 8 → Set S)
    (h : ∀ k, I k = ∅ ↔ J k = ∅)
    (k : Fin 8) :
    (I k = ∅ ∧ ∀ j, j < k → I j ≠ ∅) ↔
    (J k = ∅ ∧ ∀ j, j < k → J j ≠ ∅) := by
  constructor
  · intro hi
    exact ⟨(h k).mp hi.1, fun j hj he => hi.2 j hj ((h j).mpr he)⟩
  · intro hj
    exact ⟨(h k).mpr hj.1, fun j hjlt he => hj.2 j hjlt ((h j).mp he)⟩

end DSDFormal.Formation.L03
