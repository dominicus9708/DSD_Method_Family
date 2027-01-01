import VP18Material
import VP18Size

namespace DSDFormal.VP18Examples
open DSDFormal.VP18Material DSDFormal.VP18Size

/-- A nonempty relational signature AND nonempty external annotation family. -/
def sampleSignature : MaterialSignature.{0,0,0} where
  RelSym := Unit
  AnnSym := Unit
  relArity := fun _ => 2
  annArity := fun _ => 1
  codomain := fun _ => Bool

def sampleRecords : MaterialRecords sampleSignature Bool where
  rel _ t := by
    change Fin 2 → Bool at t
    exact t 0 = false ∧ t 1 = false
  ann _ t := by
    change Fin 1 → Bool at t
    change Bool
    exact t 0

def kept : Set Bool := {x | x = false}
def keptInAll : kept ⊆ (Set.univ : Set Bool) := Set.subset_univ _
def keptFalse : kept := ⟨false,rfl⟩
def allTrue : (Set.univ : Set Bool) := ⟨true,Set.mem_univ _⟩

/-- Both a true and a false relation tuple exist globally; the retained tuple
    still has its actual relation and annotation. Proper retention is nonempty. -/
theorem nonvacuous_material :
    (∃ x, x ∈ kept) ∧ (∃ x : Bool, x ∉ kept) ∧
    (induced sampleRecords kept).rel () (fun _ => keptFalse) ∧
    ¬ (induced sampleRecords (Set.univ : Set Bool)).rel () (fun _ => allTrue) ∧
    (induced sampleRecords kept).ann () (fun _ => keptFalse) = false ∧
    (induced sampleRecords (Set.univ : Set Bool)).ann () (fun _ => allTrue) = true := by
  refine ⟨⟨false,rfl⟩,⟨true,by change true ≠ false; decide⟩,⟨rfl,rfl⟩,?_,rfl,rfl⟩
  intro h
  exact (by decide : true ≠ false) h.1

theorem retained_annotation_mutation_detected :
    ¬ ((true : Bool) =
      (induced sampleRecords (Set.univ : Set Bool)).ann ()
        (liftTuple keptInAll (fun _ => keptFalse))) := by
  change true ≠ false
  decide

def boolSized : SizedPointed Bool false where
  size v := if v then 1 else 0
  nonneg := by intro v; cases v <;> norm_num
  zero_iff := by intro v; cases v <;> norm_num
  threshold := 1
  threshold_pos := by norm_num

def sampleDomain : Set (Fin 3) := {a | a ≠ 2}
def sampleQ (a : sampleDomain) : Bool := decide (a.val = 1)

theorem all_three_statuses_inhabited :
    Undefined sampleDomain (2 : Fin 3) ∧
    DefinedZero sampleQ false (0 : Fin 3) ∧
    DefinedNegligible sampleQ boolSized (1 : Fin 3) := by
  refine ⟨?_, ⟨by change (0 : Fin 3) ≠ 2; decide,rfl⟩, ⟨by change (1 : Fin 3) ≠ 2; decide,?_⟩⟩
  · intro h
    exact h rfl
  · change true ≠ false ∧ (1 : ℝ) ≤ 1
    exact ⟨by decide,le_rfl⟩

end DSDFormal.VP18Examples
#print axioms DSDFormal.VP18Examples.nonvacuous_material
#print axioms DSDFormal.VP18Examples.retained_annotation_mutation_detected
#print axioms DSDFormal.VP18Examples.all_three_statuses_inhabited
