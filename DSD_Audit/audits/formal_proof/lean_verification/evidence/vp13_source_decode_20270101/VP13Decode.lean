import Mathlib

open scoped BigOperators

namespace DSDFormal.VP13Decode

def Single {U : Type*} (mem : U → U → Prop) (s a : U) : Prop :=
  ∀ x, mem x s ↔ x = a

def Double {U : Type*} (mem : U → U → Prop) (s a b : U) : Prop :=
  ∀ x, mem x s ↔ x = a ∨ x = b

def PairCode {U : Type*} (mem : U → U → Prop) (p a b : U) : Prop :=
  ∃ s t, Single mem s a ∧ Double mem t a b ∧ Double mem p s t

/-- Expanded bounded VP11 pair predicate after the singleton and
doubleton guards have been expressed by exact membership. -/
def BoundedPair {U : Type*} (mem : U → U → Prop) (p a b : U) : Prop :=
  (∃ s, mem s p ∧ Single mem s a) ∧
  (∃ t, mem t p ∧ Double mem t a b) ∧
  (∀ x, mem x p → Single mem x a ∨ Double mem x a b)

def GraphRel {U : Type*} (mem : U → U → Prop) (g a b : U) : Prop :=
  ∃ p, mem p g ∧ PairCode mem p a b

def Exact {n : Nat} {U : Type*} (mem : U → U → Prop)
    (kids : Fin n → List (Fin n)) (f : Fin n → U) : Prop :=
  ∀ i x, mem x (f i) ↔ ∃ k, k ∈ kids i ∧ x = f k

/-- Original VP11 bounded single/doubleton guards are exact membership. -/
theorem singleton_guard_iff {U : Type*} (mem : U → U → Prop) (s a : U) :
    (mem a s ∧ ∀ x, mem x s → x = a) ↔ Single mem s a := by
  constructor
  · rintro ⟨ha,h⟩ x
    constructor
    · exact h x
    · rintro rfl
      exact ha
  · intro hs
    exact ⟨(hs a).mpr rfl, fun x hx => (hs x).mp hx⟩

theorem doubleton_guard_iff {U : Type*} (mem : U → U → Prop) (s a b : U) :
    (mem a s ∧ mem b s ∧ ∀ x, mem x s → x = a ∨ x = b) ↔ Double mem s a b := by
  constructor
  · rintro ⟨ha,hb,h⟩ x
    constructor
    · exact h x
    · rintro (rfl | rfl)
      · exact ha
      · exact hb
  · intro hs
    exact ⟨(hs a).mpr (Or.inl rfl),(hs b).mpr (Or.inr rfl),fun x hx => (hs x).mp hx⟩

theorem bounded_pair_iff {U : Type*} (mem : U → U → Prop)
    (ext : ∀ a b : U, (∀ x, mem x a ↔ mem x b) → a = b)
    (p a b : U) : BoundedPair mem p a b ↔ PairCode mem p a b := by
  constructor
  · rintro ⟨⟨s, hsp, hs⟩, ⟨t, htp, ht⟩, hall⟩
    refine ⟨s,t,hs,ht,?_⟩
    intro x
    constructor
    · intro hx
      rcases hall x hx with hx' | hx'
      · exact Or.inl (ext x s (fun y => (hx' y).trans (hs y).symm))
      · exact Or.inr (ext x t (fun y => (hx' y).trans (ht y).symm))
    · rintro (rfl | rfl)
      · exact hsp
      · exact htp
  · rintro ⟨s,t,hs,ht,hp⟩
    refine ⟨⟨s,(hp s).mpr (Or.inl rfl),hs⟩, ⟨t,(hp t).mpr (Or.inr rfl),ht⟩,?_⟩
    intro x hx
    rcases (hp x).mp hx with rfl | rfl
    · exact Or.inl hs
    · exact Or.inr ht

/-- The actual nested bounded graph lookup has no hidden domain restriction:
the value of a Kuratowski pair is a member of its doubleton component. -/
theorem bounded_lookup_iff {U : Type*} (mem : U → U → Prop)
    (ext : ∀ a b : U, (∀ x, mem x a ↔ mem x b) → a = b)
    (g k : U) (P : U → Prop) :
    (∃ row, mem row g ∧ ∃ u, mem u row ∧ ∃ v, mem v u ∧ BoundedPair mem row k v ∧ P v) ↔
      ∃ v, GraphRel mem g k v ∧ P v := by
  constructor
  · rintro ⟨row,hr,u,_,v,_,hp,hv⟩
    exact ⟨v,⟨row,hr,(bounded_pair_iff mem ext row k v).mp hp⟩,hv⟩
  · rintro ⟨v,⟨row,hr,hp⟩,hv⟩
    rcases hp with ⟨s,t,hs,ht,hr'⟩
    exact ⟨row,hr,t,(hr' t).mpr (Or.inr rfl),v,(ht v).mpr (Or.inr rfl),
      (bounded_pair_iff mem ext row k v).mpr ⟨s,t,hs,ht,hr'⟩,hv⟩

/-- Kuratowski coordinates are unique, even for a diagonal pair. -/
theorem pair_code_injective {U : Type*} (mem : U → U → Prop)
    {p a b c d : U} (h : PairCode mem p a b) (h' : PairCode mem p c d) :
    a = c ∧ b = d := by
  rcases h with ⟨s,t,hs,ht,hp⟩
  rcases h' with ⟨s',t',hs',ht',hp'⟩
  have ha : ∀ x, mem x p → mem a x := by
    intro x hx
    rcases (hp x).mp hx with rfl | rfl
    · exact (hs a).mpr rfl
    · exact (ht a).mpr (Or.inl rfl)
  have hac : a = c := (hs' a).mp (ha s' ((hp' s').mpr (Or.inl rfl)))
  subst c
  have hb : mem b t := (ht b).mpr (Or.inr rfl)
  have hd : mem d t' := (ht' d).mpr (Or.inr rfl)
  have hbt : b = a ∨ b = d := by
    rcases (hp' t).mp ((hp t).mpr (Or.inr rfl)) with he | he
    · exact Or.inl ((hs' b).mp (he ▸ hb))
    · exact (ht' b).mp (he ▸ hb)
  have hdt : d = a ∨ d = b := by
    rcases (hp t').mp ((hp' t').mpr (Or.inr rfl)) with he | he
    · exact Or.inl ((hs d).mp (he ▸ hd))
    · exact (ht d).mp (he ▸ hd)
  rcases hbt with hba | hbd
  · rcases hdt with hda | hdb
    · exact ⟨rfl,hba.trans hda.symm⟩
    · exact ⟨rfl,hdb.symm⟩
  · exact ⟨rfl,hbd⟩

theorem singleton_row {n : Nat} {U : Type*} {mem : U → U → Prop}
    {kids : Fin n → List (Fin n)} {f : Fin n → U}
    (hD : Exact mem kids f) (i a : Fin n) (hr : kids i = [a]) :
    Single mem (f i) (f a) := by
  intro x
  rw [hD i x, hr]
  constructor
  · rintro ⟨k,hk,hx⟩
    have h : k = a := List.mem_singleton.mp hk
    subst k
    exact hx
  · intro hx
    exact ⟨a, by simp, hx⟩

theorem doubleton_row {n : Nat} {U : Type*} {mem : U → U → Prop}
    {kids : Fin n → List (Fin n)} {f : Fin n → U}
    (hD : Exact mem kids f) (i a b : Fin n) (hr : kids i = [a,b]) :
    Double mem (f i) (f a) (f b) := by
  intro x
  rw [hD i x, hr]
  constructor
  · rintro ⟨k,hk,hx⟩
    rcases List.mem_cons.mp hk with h | hk
    · subst k
      exact Or.inl hx
    · have h : k = b := List.mem_singleton.mp hk
      subst k
      exact Or.inr hx
  · rintro (hx | hx)
    · exact ⟨a, by simp, hx⟩
    · exact ⟨b, by simp, hx⟩

theorem diagonal_row {n : Nat} {U : Type*} {mem : U → U → Prop}
    {kids : Fin n → List (Fin n)} {f : Fin n → U}
    (hD : Exact mem kids f) (i a : Fin n) (hr : kids i = [a]) :
    Double mem (f i) (f a) (f a) := by
  intro x
  exact (singleton_row hD i a hr x).trans ⟨Or.inl, fun h => h.elim id id⟩

/-- Decode a graph by every actual row, not merely values supplied
as inputs to the relation. Both coordinates range over the ambient U. -/
theorem graph_exact {n : Nat} {U : Type*} {mem : U → U → Prop}
    {kids : Fin n → List (Fin n)} {f : Fin n → U}
    (hD : Exact mem kids f) (g : Fin n)
    (rows : List (Fin n × Fin n × Fin n))
    (hr : kids g = rows.map (fun r => r.1))
    (hp : ∀ r ∈ rows, PairCode mem (f r.1) (f r.2.1) (f r.2.2)) :
    ∀ x y, GraphRel mem (f g) x y ↔
      ∃ r ∈ rows, x = f r.2.1 ∧ y = f r.2.2 := by
  intro x y
  constructor
  · rintro ⟨p,hpg,hpair⟩
    obtain ⟨k,hk,rfl⟩ := (hD g p).mp hpg
    rw [hr] at hk
    obtain ⟨r,hr',he⟩ := List.mem_map.mp hk
    subst k
    have hh := pair_code_injective mem hpair (hp r hr')
    exact ⟨r,hr',hh⟩
  · rintro ⟨r,hr',rfl,rfl⟩
    refine ⟨f r.1,(hD g (f r.1)).mpr ⟨r.1,?_,rfl⟩, hp r hr'⟩
    rw [hr]
    exact List.mem_map.mpr ⟨r,hr',rfl⟩

theorem finite_named_members {n : Nat} {U : Type*} {mem : U → U → Prop}
    {kids : Fin n → List (Fin n)} {f : Fin n → U}
    (hD : Exact mem kids f) (i : Fin n) :
    Set.Finite {x : U | mem x (f i)} := by
  apply (Set.finite_range f).subset
  intro x hx
  obtain ⟨k,_,rfl⟩ := (hD i x).mp hx
  exact ⟨k,rfl⟩

/-- Every ambient subset of a singleton is finite, not just listed subsets. -/
theorem singleton_subset_finite {U : Type*} {mem : U → U → Prop}
    {s a t : U} (hs : Single mem s a)
    (h : ∀ x, mem x t → mem x s) :
    Set.Finite {x : U | mem x t} := by
  apply (Set.finite_singleton a).subset
  intro x hx
  exact Set.mem_singleton_iff.mpr ((hs x).mp (h x hx))

theorem family_finite_iff {U : Type*} {mem : U → U → Prop}
    {s a fam : U} (hs : Single mem s a)
    (hf : ∀ t, (∀ x, mem x t → mem x s) ↔ mem t fam) (t : U) :
    mem t fam ↔ ((∀ x, mem x t → mem x s) ∧ Set.Finite {x : U | mem x t}) := by
  constructor
  · intro hm
    have h := (hf t).mpr hm
    exact ⟨h,singleton_subset_finite hs h⟩
  · rintro ⟨h,_⟩
    exact (hf t).mp h

/-- Over a singleton term space, the finite sum is the unique element,
independently of order, cardinality, or the term map. -/
theorem subsingleton_sum {C W : Type*} [AddCommMonoid W] [Subsingleton W]
    (F : Finset C) (T : C → W) :
    (∑ c ∈ F, T c) = 0 := Subsingleton.elim _ _

end DSDFormal.VP13Decode

#print axioms DSDFormal.VP13Decode.singleton_guard_iff
#print axioms DSDFormal.VP13Decode.doubleton_guard_iff
#print axioms DSDFormal.VP13Decode.bounded_pair_iff
#print axioms DSDFormal.VP13Decode.bounded_lookup_iff
#print axioms DSDFormal.VP13Decode.pair_code_injective
#print axioms DSDFormal.VP13Decode.singleton_row
#print axioms DSDFormal.VP13Decode.doubleton_row
#print axioms DSDFormal.VP13Decode.diagonal_row
#print axioms DSDFormal.VP13Decode.graph_exact
#print axioms DSDFormal.VP13Decode.finite_named_members
#print axioms DSDFormal.VP13Decode.singleton_subset_finite
#print axioms DSDFormal.VP13Decode.family_finite_iff
#print axioms DSDFormal.VP13Decode.subsingleton_sum
