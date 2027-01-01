import Mathlib

/-!
VP18A: source-level typed restriction laws (V2 §2.2, Axioms II/III,
Proposition 4.6(b), restriction-chain inheritance). Independent of the
333-node witness. Finite arity may be zero; external codomain is unchanged.
-/
namespace DSDFormal.VP18Material

universe uM uR uA uV uS

structure MaterialSignature where
  RelSym : Type uR
  AnnSym : Type uA
  relArity : RelSym → ℕ
  annArity : AnnSym → ℕ
  codomain : AnnSym → Type uV

structure MaterialRecords (S : MaterialSignature.{uR,uA,uV}) (M : Type uM) where
  rel : (r : S.RelSym) → (Fin (S.relArity r) → M) → Prop
  ann : (a : S.AnnSym) → (Fin (S.annArity a) → M) → S.codomain a

variable {S : MaterialSignature.{uR,uA,uV}} {M : Type uM}

/-- Substructure on any retained set, not a subalgebra closure hypothesis.
    There are no operation symbols returning material elements. -/
def induced (D : MaterialRecords S M) (A : Set M) : MaterialRecords S A where
  rel r t := D.rel r (fun i => (t i).val)
  ann a t := D.ann a (fun i => (t i).val)

def liftTuple {A B : Set M} (h : B ⊆ A) {n : ℕ}
    (t : Fin n → B) : Fin n → A :=
  fun i => ⟨(t i).val, h (t i).property⟩

theorem induced_relation_iff (D : MaterialRecords S M) (A : Set M)
    (r : S.RelSym) (t : Fin (S.relArity r) → A) :
    (induced D A).rel r t ↔ D.rel r (fun i => (t i).val) := Iff.rfl

theorem induced_annotation_eq (D : MaterialRecords S M) (A : Set M)
    (a : S.AnnSym) (t : Fin (S.annArity a) → A) :
    (induced D A).ann a t = D.ann a (fun i => (t i).val) := rfl

theorem retained_relation_iff (D : MaterialRecords S M) {A B : Set M}
    (h : B ⊆ A) (r : S.RelSym) (t : Fin (S.relArity r) → B) :
    (induced D B).rel r t ↔ (induced D A).rel r (liftTuple h t) := Iff.rfl

theorem retained_annotation_eq (D : MaterialRecords S M) {A B : Set M}
    (h : B ⊆ A) (a : S.AnnSym) (t : Fin (S.annArity a) → B) :
    (induced D B).ann a t = (induced D A).ann a (liftTuple h t) := rfl

theorem lift_tuple_chain {A B C : Set M} (hBA : B ⊆ A) (hCB : C ⊆ B)
    {n : ℕ} (t : Fin n → C) :
    liftTuple hBA (liftTuple hCB t) = liftTuple (fun _ h => hBA (hCB h)) t := by
  funext i
  rfl

/-- Boundary attributes represented by fixed-external-codomain annotations
    obey the very same restriction identity, even for an arbitrary selected
    family of exposed symbols. BC is intentionally not identified with them. -/
theorem exposed_boundary_inherited (D : MaterialRecords S M) {A B : Set M}
    (h : B ⊆ A) (boundary : Set S.AnnSym) :
    ∀ a ∈ boundary, ∀ t : Fin (S.annArity a) → B,
      (induced D B).ann a t = (induced D A).ann a (liftTuple h t) := by
  intro a _ t
  exact retained_annotation_eq D h a t

theorem retained_relation_chain (D : MaterialRecords S M) {A B C : Set M}
    (hBA : B ⊆ A) (hCB : C ⊆ B) (r : S.RelSym)
    (t : Fin (S.relArity r) → C) :
    (induced D C).rel r t ↔
      (induced D A).rel r (liftTuple hBA (liftTuple hCB t)) := Iff.rfl

theorem retained_annotation_chain (D : MaterialRecords S M) {A B C : Set M}
    (hBA : B ⊆ A) (hCB : C ⊆ B) (a : S.AnnSym)
    (t : Fin (S.annArity a) → C) :
    (induced D C).ann a t =
      (induced D A).ann a (liftTuple hBA (liftTuple hCB t)) := rfl

/-- The graph of a genuinely typed anchor; its domain is exactly A. -/
def anchorGraph {Support : Type uS} (A : Set M) (f : A → Support) :
    Set (M × Support) :=
  {q | ∃ a : A, q.1 = a.val ∧ q.2 = f a}

/-- Manuscript §2.1: restriction works even if B is not in the domain. -/
def restrictGraph {Support : Type uS} (g : Set (M × Support)) (B : Set M) :
    Set (M × Support) := {q | q ∈ g ∧ q.1 ∈ B}

theorem anchor_graph_domain {Support : Type uS} (A : Set M) (f : A → Support) (x : M) :
    (∃ s, (x,s) ∈ anchorGraph A f) ↔ x ∈ A := by
  constructor
  · rintro ⟨s,a,hx,_⟩
    change x = a.val at hx
    rw [hx]
    exact a.property
  · intro hx
    exact ⟨f ⟨x,hx⟩, ⟨⟨x,hx⟩,rfl,rfl⟩⟩

theorem anchor_restriction_forces_subset {Support : Type uS} {A B : Set M}
    (f : A → Support) (g : B → Support)
    (h : anchorGraph B g = restrictGraph (anchorGraph A f) B) : B ⊆ A := by
  intro x hx
  obtain ⟨s,hs⟩ := (anchor_graph_domain B g x).mpr hx
  rw [h] at hs
  exact (anchor_graph_domain A f x).mp ⟨s,hs.1⟩

theorem restrict_graph_chain {Support : Type uS} (g : Set (M × Support))
    {B C : Set M} (h : C ⊆ B) :
    restrictGraph (restrictGraph g B) C = restrictGraph g C := by
  ext q
  change ((q ∈ g ∧ q.1 ∈ B) ∧ q.1 ∈ C) ↔ (q ∈ g ∧ q.1 ∈ C)
  exact ⟨fun z => ⟨z.1.1,z.2⟩, fun z => ⟨⟨z.1,h z.2⟩,z.2⟩⟩

theorem anchor_restriction_chain {Support : Type uS} {A B C : Set M}
    (f : A → Support) (g : B → Support) (k : C → Support)
    (hBA : anchorGraph B g = restrictGraph (anchorGraph A f) B)
    (hCB : anchorGraph C k = restrictGraph (anchorGraph B g) C) :
    C ⊆ A ∧ anchorGraph C k = restrictGraph (anchorGraph A f) C := by
  have hb := anchor_restriction_forces_subset f g hBA
  have hc := anchor_restriction_forces_subset g k hCB
  refine ⟨fun _ hx => hb (hc hx), ?_⟩
  rw [hCB,hBA,restrict_graph_chain _ hc]

end DSDFormal.VP18Material
#print axioms DSDFormal.VP18Material.induced_relation_iff
#print axioms DSDFormal.VP18Material.induced_annotation_eq
#print axioms DSDFormal.VP18Material.retained_relation_iff
#print axioms DSDFormal.VP18Material.retained_annotation_eq
#print axioms DSDFormal.VP18Material.lift_tuple_chain
#print axioms DSDFormal.VP18Material.exposed_boundary_inherited
#print axioms DSDFormal.VP18Material.retained_relation_chain
#print axioms DSDFormal.VP18Material.retained_annotation_chain
#print axioms DSDFormal.VP18Material.anchor_graph_domain
#print axioms DSDFormal.VP18Material.anchor_restriction_forces_subset
#print axioms DSDFormal.VP18Material.restrict_graph_chain
#print axioms DSDFormal.VP18Material.anchor_restriction_chain
