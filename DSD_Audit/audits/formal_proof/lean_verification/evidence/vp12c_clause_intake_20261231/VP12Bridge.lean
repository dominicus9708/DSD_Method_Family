import VP12Diagram

namespace DSDFormal.VP12Bridge
open DSDFormal.VP12Diagram

/-- Adjunction is obtained from the explicit pairing and union assumptions.
    These are semantic assumptions, not new Lean axioms. -/
theorem adjunction_of_pair_union {U : Type*} (mem : U → U → Prop)
    (pair : ∀ a b : U, ∃ c : U, ∀ x : U, mem x c ↔ x = a ∨ x = b)
    (union : ∀ a : U, ∃ u : U, ∀ x : U, mem x u ↔ ∃ y : U, mem y a ∧ mem x y) :
    ∀ a b : U, ∃ c : U, ∀ x : U, mem x c ↔ mem x a ∨ x = b := by
  intro a b
  obtain ⟨s, hs⟩ := pair b b
  obtain ⟨p, hp⟩ := pair a s
  obtain ⟨u, hu⟩ := union p
  refine ⟨u, ?_⟩
  intro x
  rw [hu x]
  constructor
  · rintro ⟨y, hy, hxy⟩
    rcases (hp y).mp hy with rfl | rfl
    · exact Or.inl hxy
    · exact Or.inr (((hs x).mp hxy).elim id id)
  · rintro (hx | rfl)
    · exact ⟨a, (hp a).mpr (Or.inl rfl), hx⟩
    · exact ⟨s, (hp s).mpr (Or.inr rfl), (hs b).mpr (Or.inl rfl)⟩

/-- Convert the Nat-index table to Fin indices. Modulo is only a total
    implementation detail: Earlier ensures no valid child is changed. -/
def finKids (kids : Nat → List Nat) (n : Nat) (i : Fin n) : List (Fin n) :=
  (kids i.val).map fun k => ⟨k % n, Nat.mod_lt _ (Nat.zero_lt_of_lt i.isLt)⟩

theorem finKids_mem {kids : Nat → List Nat} {n : Nat}
    (hE : Earlier kids n) (i k : Fin n) :
    k ∈ finKids kids n i ↔ k.val ∈ kids i.val := by
  unfold finKids
  rw [List.mem_map]
  constructor
  · rintro ⟨j, hj, he⟩
    have hjn : j < n := lt_trans (hE i.val i.isLt j hj) i.isLt
    have he' : j = k.val := by
      have h := congrArg Fin.val he
      simpa [Nat.mod_eq_of_lt hjn] using h
    simpa only [he'] using hj
  · intro hk
    refine ⟨k.val, hk, ?_⟩
    apply Fin.ext
    simp [Nat.mod_eq_of_lt k.isLt]

theorem fin_exact {U : Type*} (mem : U → U → Prop)
    {kids : Nat → List Nat} {n : Nat} {f : Nat → U}
    (hE : Earlier kids n) (hD : Exact mem kids n f) :
    ∀ (i : Fin n) x, mem x (f i.val) ↔
      ∃ k : Fin n, k ∈ finKids kids n i ∧ x = f k.val := by
  intro i x
  rw [hD i.val i.isLt x]
  constructor
  · rintro ⟨k, hk, hx⟩
    let j : Fin n := ⟨k, lt_trans (hE i.val i.isLt k hk) i.isLt⟩
    exact ⟨j, (finKids_mem hE i j).mpr hk, hx⟩
  · rintro ⟨k, hk, hx⟩
    exact ⟨k.val, (finKids_mem hE i k).mp hk, hx⟩

theorem fin_injective {U : Type*} {n : Nat} {f : Nat → U}
    (hI : InjectiveBelow n f) : Function.Injective (fun i : Fin n => f i.val) := by
  intro i j he
  exact Fin.ext (hI i.val j.val i.isLt j.isLt he)

theorem realize_fin_diagram {U : Type*} (mem : U → U → Prop)
    (empty : ∃ e : U, ∀ x : U, ¬ mem x e)
    (pair : ∀ a b : U, ∃ c : U, ∀ x : U, mem x c ↔ x = a ∨ x = b)
    (union : ∀ a : U, ∃ u : U, ∀ x : U, mem x u ↔ ∃ y : U, mem y a ∧ mem x y)
    (kids : Nat → List Nat) (n : Nat) (hE : Earlier kids n) (hS : Separate kids n) :
    ∃ f : Fin n → U, Function.Injective f ∧
      (∀ i x, mem x (f i) ↔ ∃ k, k ∈ finKids kids n i ∧ x = f k) := by
  obtain ⟨f,hD,hI⟩ := realize_diagram mem empty
    (adjunction_of_pair_union mem pair union) kids n hE hS
  exact ⟨fun i => f i.val, fin_injective hI, fin_exact mem hE hD⟩

end DSDFormal.VP12Bridge

#print axioms DSDFormal.VP12Bridge.adjunction_of_pair_union
#print axioms DSDFormal.VP12Bridge.finKids_mem
#print axioms DSDFormal.VP12Bridge.fin_exact
#print axioms DSDFormal.VP12Bridge.fin_injective
#print axioms DSDFormal.VP12Bridge.realize_fin_diagram
