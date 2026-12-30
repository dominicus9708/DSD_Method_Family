import Mathlib

/- VP12b: independent generic finite membership diagram theorem.
   No DSD model, Python checker, finite ambient universe or foundation axiom.
   Empty, adjunction, earlier children, and symmetric differences are explicit. -/
namespace DSDFormal.VP12Diagram

variable {U : Type*} (mem : U → U → Prop)

def Exact (kids : Nat → List Nat) (n : Nat) (f : Nat → U) : Prop :=
  ∀ i, i < n → ∀ x, mem x (f i) ↔ ∃ k, k ∈ kids i ∧ x = f k

def InjectiveBelow (n : Nat) (f : Nat → U) : Prop :=
  ∀ i j, i < n → j < n → f i = f j → i = j

def Earlier (kids : Nat → List Nat) (n : Nat) : Prop :=
  ∀ i, i < n → ∀ k, k ∈ kids i → k < i

def Separate (kids : Nat → List Nat) (n : Nat) : Prop :=
  ∀ i j, i < j → j < n →
    ∃ k, (k ∈ kids i ∧ k ∉ kids j) ∨ (k ∈ kids j ∧ k ∉ kids i)

private theorem exact_members
    (empty : ∃ e : U, ∀ x : U, ¬ mem x e)
    (adjoin : ∀ a b : U, ∃ c : U, ∀ x : U, mem x c ↔ mem x a ∨ x = b)
    (xs : List U) : ∃ c : U, ∀ x : U, mem x c ↔ x ∈ xs := by
  induction xs with
  | nil =>
    obtain ⟨e, he⟩ := empty
    exact ⟨e, fun x => by simp [he x]⟩
  | cons a xs ih =>
    obtain ⟨b, hb⟩ := ih
    obtain ⟨c, hc⟩ := adjoin b a
    refine ⟨c, ?_⟩
    intro x
    rw [hc x, hb x, List.mem_cons]
    exact or_comm

/-- Positive and negative membership atoms are exactly the finite diagram. -/
theorem atom_iff {kids : Nat → List Nat} {n : Nat} {f : Nat → U}
    (hD : Exact mem kids n f) (hI : InjectiveBelow n f)
    (hE : Earlier kids n) {i k : Nat} (hi : i < n) (hk : k < n) :
    mem (f k) (f i) ↔ k ∈ kids i := by
  rw [hD i hi (f k)]
  constructor
  · rintro ⟨l, hl, he⟩
    have hln : l < n := lt_trans (hE i hi l hl) hi
    have hkl : k = l := hI k l hk hln he
    simpa only [hkl] using hl
  · intro hm
    exact ⟨k, hm, rfl⟩

/-- Extend an exact injective prefix by one node. Distinctness of old
    objects from the new one follows only from a symmetric-difference child. -/
theorem extend_diagram
    (empty : ∃ e : U, ∀ x : U, ¬ mem x e)
    (adjoin : ∀ a b : U, ∃ c : U, ∀ x : U, mem x c ↔ mem x a ∨ x = b)
    {kids : Nat → List Nat} {n : Nat} {f : Nat → U}
    (hD : Exact mem kids n f) (hI : InjectiveBelow n f)
    (hE : Earlier kids (n+1)) (hS : Separate kids (n+1)) :
    ∃ g : Nat → U, Exact mem kids (n+1) g ∧ InjectiveBelow (n+1) g := by
  have hn : n < n + 1 := Nat.lt_succ_self n
  have hEold : Earlier kids n := fun i hi k hk => hE i (lt_trans hi hn) k hk
  obtain ⟨c, hc⟩ := exact_members mem empty adjoin ((kids n).map f)
  have hcn : ∀ k, k < n → (mem (f k) c ↔ k ∈ kids n) := by
    intro k hk
    rw [hc, List.mem_map]
    constructor
    · rintro ⟨l, hl, he⟩
      have hln : l < n := hE n hn l hl
      have hlk : l = k := hI l k hln hk he
      simpa only [hlk] using hl
    · intro hk'
      exact ⟨k, hk', rfl⟩
  have hd : ∀ i, i < n → f i ≠ c := by
    intro i hi he
    obtain ⟨k, hs⟩ := hS i n hi hn
    rcases hs with ⟨hki, hkn⟩ | ⟨hkn, hki⟩
    · have hk : k < n := lt_trans (hE i (lt_trans hi hn) k hki) hi
      have hm : mem (f k) (f i) := (atom_iff mem hD hI hEold hi hk).mpr hki
      have hmc : mem (f k) c := by
        rw [← he]
        exact hm
      exact hkn ((hcn k hk).mp hmc)
    · have hk : k < n := hE n hn k hkn
      have hmc : mem (f k) c := (hcn k hk).mpr hkn
      have hm : mem (f k) (f i) := by
        rw [he]
        exact hmc
      exact hki ((atom_iff mem hD hI hEold hi hk).mp hm)
  let g : Nat → U := fun i => if i = n then c else f i
  have hg : ∀ i, i < n → g i = f i := by
    intro i hi
    simp [g, Nat.ne_of_lt hi]
  have hgn : g n = c := by simp [g]
  refine ⟨g, ?_, ?_⟩
  · intro i hi x
    rcases lt_or_eq_of_le (Nat.lt_succ_iff.mp hi) with hi' | hi'
    · rw [hg i hi', hD i hi' x]
      constructor
      · rintro ⟨k, hk, hx⟩
        exact ⟨k, hk, hx.trans (hg k (lt_trans (hE i hi k hk) hi')).symm⟩
      · rintro ⟨k, hk, hx⟩
        exact ⟨k, hk, hx.trans (hg k (lt_trans (hE i hi k hk) hi'))⟩
    · subst i
      rw [hgn, hc, List.mem_map]
      constructor
      · rintro ⟨k, hk, hx⟩
        exact ⟨k, hk, hx.symm.trans (hg k (hE n hn k hk)).symm⟩
      · rintro ⟨k, hk, hx⟩
        exact ⟨k, hk, (hg k (hE n hn k hk)).symm.trans hx.symm⟩
  · intro i j hi hj he
    rcases lt_or_eq_of_le (Nat.lt_succ_iff.mp hi) with hi' | hi'
    · rcases lt_or_eq_of_le (Nat.lt_succ_iff.mp hj) with hj' | hj'
      · exact hI i j hi' hj' ((hg i hi').symm.trans (he.trans (hg j hj')))
      · subst j
        exact (hd i hi' ((hg i hi').symm.trans (he.trans hgn))).elim
    · subst i
      rcases lt_or_eq_of_le (Nat.lt_succ_iff.mp hj) with hj' | hj'
      · exact (hd j hj' ((hg j hj').symm.trans (he.symm.trans hgn))).elim
      · exact hj'.symm

/-- A complete finite well-founded extensional diagram is realizable in
    every membership structure with empty and adjunction. The ambient type
    need not be finite or extensional. -/
theorem realize_diagram
    (empty : ∃ e : U, ∀ x : U, ¬ mem x e)
    (adjoin : ∀ a b : U, ∃ c : U, ∀ x : U, mem x c ↔ mem x a ∨ x = b)
    (kids : Nat → List Nat) (n : Nat)
    (hE : Earlier kids n) (hS : Separate kids n) :
    ∃ f : Nat → U, Exact mem kids n f ∧ InjectiveBelow n f := by
  induction n with
  | zero =>
    obtain ⟨e, _⟩ := empty
    refine ⟨fun _ => e, ?_, ?_⟩
    · intro i hi
      exact (Nat.not_lt_zero i hi).elim
    · intro i j hi
      exact (Nat.not_lt_zero i hi).elim
  | succ n ih =>
    have hn : n < n + 1 := Nat.lt_succ_self n
    have hEold : Earlier kids n := fun i hi k hk => hE i (lt_trans hi hn) k hk
    have hSold : Separate kids n := fun i j hij hj => hS i j hij (lt_trans hj hn)
    obtain ⟨f, hD, hI⟩ := ih hEold hSold
    exact extend_diagram mem empty adjoin hD hI hE hS

/-- Even the negative membership atoms follow from the complete diagram. -/
theorem not_atom_iff {kids : Nat → List Nat} {n : Nat} {f : Nat → U}
    (hD : Exact mem kids n f) (hI : InjectiveBelow n f)
    (hE : Earlier kids n) {i k : Nat} (hi : i < n) (hk : k < n) :
    (¬ mem (f k) (f i)) ↔ k ∉ kids i :=
  not_congr (atom_iff mem hD hI hE hi hk)

/-- Equality of any two bound names reduces to equality of node indices. -/
theorem eq_atom_iff {n : Nat} {f : Nat → U} (hI : InjectiveBelow n f)
    {i j : Nat} (hi : i < n) (hj : j < n) : f i = f j ↔ i = j :=
  ⟨hI i j hi hj, congrArg f⟩

/- Finite Boolean premise checks, with kernel-proved soundness. -/
def checkEarlier (kids : Nat → List Nat) (n : Nat) : Bool :=
  (List.range n).all fun i => (kids i).all fun k => decide (k < i)

def checkPair (a b : List Nat) : Bool :=
  a.any (fun k => decide (k ∉ b)) || b.any (fun k => decide (k ∉ a))

def checkSeparate (kids : Nat → List Nat) (n : Nat) : Bool :=
  (List.range n).all fun j => (List.range j).all fun i => checkPair (kids i) (kids j)

theorem earlier_of_check {kids : Nat → List Nat} {n : Nat}
    (h : checkEarlier kids n = true) : Earlier kids n := by
  intro i hi k hk
  have hrow : (kids i).all (fun k => decide (k < i)) = true :=
    (List.all_eq_true.mp h) i (List.mem_range.mpr hi)
  exact of_decide_eq_true ((List.all_eq_true.mp hrow) k hk)

theorem pair_of_check {a b : List Nat} (h : checkPair a b = true) :
    ∃ k, (k ∈ a ∧ k ∉ b) ∨ (k ∈ b ∧ k ∉ a) := by
  change (a.any (fun k => decide (k ∉ b)) ||
    b.any (fun k => decide (k ∉ a))) = true at h
  have hab : (a.any (fun k => decide (k ∉ b)) = true) ∨
      (b.any (fun k => decide (k ∉ a)) = true) := by
    cases ha : a.any (fun k => decide (k ∉ b)) <;>
      cases hb : b.any (fun k => decide (k ∉ a)) <;> simp_all
  rcases hab with ha | hb
  · obtain ⟨k, hk, hn⟩ := List.any_eq_true.mp ha
    exact ⟨k, Or.inl ⟨hk, of_decide_eq_true hn⟩⟩
  · obtain ⟨k, hk, hn⟩ := List.any_eq_true.mp hb
    exact ⟨k, Or.inr ⟨hk, of_decide_eq_true hn⟩⟩

theorem separate_of_check {kids : Nat → List Nat} {n : Nat}
    (h : checkSeparate kids n = true) : Separate kids n := by
  intro i j hij hj
  have hrow : (List.range j).all (fun i => checkPair (kids i) (kids j)) = true :=
    (List.all_eq_true.mp h) j (List.mem_range.mpr hj)
  exact pair_of_check ((List.all_eq_true.mp hrow) i (List.mem_range.mpr hij))

/- Small kernel regression controls: forward/self reference and duplicate
    rows must fail, while [], [0] is accepted. -/
example : checkEarlier (fun _ => [0]) 1 = false := by decide
example : checkSeparate (fun _ => []) 2 = false := by decide
example : checkEarlier (fun i => if i = 0 then [] else [0]) 2 = true := by decide
example : checkSeparate (fun i => if i = 0 then [] else [0]) 2 = true := by decide

end DSDFormal.VP12Diagram

#print axioms DSDFormal.VP12Diagram.atom_iff
#print axioms DSDFormal.VP12Diagram.extend_diagram
#print axioms DSDFormal.VP12Diagram.realize_diagram
#print axioms DSDFormal.VP12Diagram.not_atom_iff
#print axioms DSDFormal.VP12Diagram.eq_atom_iff

#print axioms DSDFormal.VP12Diagram.earlier_of_check
#print axioms DSDFormal.VP12Diagram.pair_of_check
#print axioms DSDFormal.VP12Diagram.separate_of_check
