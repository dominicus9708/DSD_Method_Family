import Mathlib

/- Independent kernel preparation for VP11's derived rules.
   No import of the DSD model or VP11 Python certificate. These are semantic
   lemmas in an arbitrary membership structure with explicit axioms.
   They do not establish source correspondence or a ZFC derivation of Cor 7.2. -/
namespace DSDFormal.VP12Draft

variable {U : Type*} (mem : U → U → Prop)

/-- Empty and adjunction suffice to realize every finite list of named objects
    as the full membership predicate of a set-like object. -/
theorem exists_exact_members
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

/-- Universal bounded quantification reduces to all members of an exact list. -/
theorem bounded_all_iff {d : U} {xs : List U}
    (h : ∀ x, mem x d ↔ x ∈ xs) (P : U → Prop) :
    (∀ x, mem x d → P x) ↔ (∀ x ∈ xs, P x) := by
  constructor
  · intro hp x hx
    exact hp x ((h x).mpr hx)
  · intro hp x hx
    exact hp x ((h x).mp hx)

/-- Existential bounded quantification reduces to an actual member witness. -/
theorem bounded_exists_iff {d : U} {xs : List U}
    (h : ∀ x, mem x d ↔ x ∈ xs) (P : U → Prop) :
    (∃ x, mem x d ∧ P x) ↔ (∃ x, x ∈ xs ∧ P x) := by
  constructor
  · rintro ⟨x, hx, hp⟩
    exact ⟨x, (h x).mp hx, hp⟩
  · rintro ⟨x, hx, hp⟩
    exact ⟨x, (h x).mpr hx, hp⟩

/-- Negative bounded existential checks every member, including empty lists. -/
theorem neg_bounded_exists_iff {d : U} {xs : List U}
    (h : ∀ x, mem x d ↔ x ∈ xs) (P : U → Prop) :
    (¬ ∃ x, mem x d ∧ P x) ↔ (∀ x ∈ xs, ¬ P x) := by
  constructor
  · intro hn x hx hp
    exact hn ⟨x, (h x).mpr hx, hp⟩
  · rintro hn ⟨x, hx, hp⟩
    exact hn x ((h x).mp hx) hp

/-- Negative bounded universal supplies a violating member (classical). -/
theorem neg_bounded_all_iff {d : U} {xs : List U}
    (h : ∀ x, mem x d ↔ x ∈ xs) (P : U → Prop) :
    (¬ ∀ x, mem x d → P x) ↔ (∃ x, x ∈ xs ∧ ¬ P x) := by
  classical
  constructor
  · intro hn
    by_contra hno
    apply hn
    intro x hx
    by_contra hnp
    exact hno ⟨x, (h x).mp hx, hnp⟩
  · rintro ⟨x, hx, hnp⟩ hp
    exact hnp (hp x ((h x).mpr hx))

/-- A symmetric-difference member distinguishes two names using equality substitution. -/
theorem distinct_of_membership {a b x : U}
    (ha : mem x a) (hb : ¬ mem x b) : a ≠ b := by
  intro he
  exact hb (he ▸ ha)

/-- In an extensional membership structure, every subset of a singleton
    is empty or the singleton. This quantifies over the entire ambient U. -/
theorem singleton_subset_cases
    (ext : ∀ a b : U, (∀ x : U, mem x a ↔ mem x b) → a = b)
    {e s a t : U} (he : ∀ x, ¬ mem x e) (hs : ∀ x, mem x s ↔ x = a) :
    (∀ x, mem x t → mem x s) ↔ t = e ∨ t = s := by
  classical
  constructor
  · intro ht
    by_cases ha : mem a t
    · right
      apply ext t s
      intro x
      constructor
      · exact ht x
      · intro hx
        have hxa : x = a := (hs x).mp hx
        subst x
        exact ha
    · left
      apply ext t e
      intro x
      constructor
      · intro hx
        have hxa : x = a := (hs x).mp (ht x hx)
        subst x
        exact (ha hx).elim
      · intro hx
        exact (he x hx).elim
  · rintro (rfl | rfl) x hx
    · exact (he x hx).elim
    · exact hx

/-- The exact two-element family represents every subset of a singleton,
    not merely all sets in a finite enumerated universe. -/
theorem singleton_family_exact
    (ext : ∀ a b : U, (∀ x : U, mem x a ↔ mem x b) → a = b)
    {e s a fam : U} (he : ∀ x, ¬ mem x e)
    (hs : ∀ x, mem x s ↔ x = a)
    (hf : ∀ x, mem x fam ↔ x = e ∨ x = s) :
    ∀ t : U, (∀ x, mem x t → mem x s) ↔ mem t fam := by
  intro t
  rw [hf t]
  exact singleton_subset_cases mem ext he hs

end DSDFormal.VP12Draft

#print axioms DSDFormal.VP12Draft.exists_exact_members
#print axioms DSDFormal.VP12Draft.bounded_all_iff
#print axioms DSDFormal.VP12Draft.bounded_exists_iff
#print axioms DSDFormal.VP12Draft.neg_bounded_exists_iff
#print axioms DSDFormal.VP12Draft.neg_bounded_all_iff
#print axioms DSDFormal.VP12Draft.distinct_of_membership
#print axioms DSDFormal.VP12Draft.singleton_subset_cases
#print axioms DSDFormal.VP12Draft.singleton_family_exact
