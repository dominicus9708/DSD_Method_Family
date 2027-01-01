/- VP17 candidate: same-witness semantic realization, strict kernel gate required. -/
import VP12SemanticSentence
import VP16TypedJoint

namespace DSDFormal.VP17Realization
open DSDFormal.VP12Bounded DSDFormal.VP12Concrete DSDFormal.VP13Decode DSDFormal.VP14Transport
open DSDFormal.VP15Omega DSDFormal.VP15Pinned DSDFormal.VP16Record DSDFormal.VP16Core DSDFormal.VP16Assembly
open DSDFormal.VP16Typing DSDFormal.VP16TypedJoint
set_option maxHeartbeats 0
set_option maxRecDepth 100000

/-- Both independently checked packages, on the same f and the unique omega. -/
def Realization {U : Type*} (mem : U → U → Prop) : Prop :=
    ∃ f : Fin 333 → U, Function.Injective f ∧ Exact mem fastKids f ∧
      (∀ p ∈ allClauses, holds mem f (f ∘ env0) p) ∧
      (∀ t : U, (∀ x, mem x t → mem x (f idx171)) ↔ mem t (f idx174)) ∧
      (∃! omega, LeastInductiveAt mem omega (f idx0) ∧
        (∀ l y, GraphRel mem (f idx332) (f (labelCode l)) y ↔ y = pinned f l) ∧
        TypedInterfaces mem (pinned f) ∧ AlgebraBridge mem (pinned f) (gfEncode f) (zeroEncode f) ∧
        AxiomI mem (pinned f) ∧ AxiomII mem (pinned f) ∧ AxiomIII mem (pinned f) ∧
        ClosureIV mem (pinned f) ∧ AxiomV mem (pinned f) ∧ ClosureVI mem (pinned f) ∧
        EmptyInterfaces mem (pinned f) ∧
        ClosureVII mem (pinned f) omega (fun _ => f idx163) (zeroEncode f))

/-- Semantic existence, with one f for the bounded source matrix and
    actual typed-stage relations. No first-order syntactic derivation. -/
theorem same_witness_semantic_realization {U : Type*} (mem : U → U → Prop)
    (empty : ∃ e : U, ∀ x : U, ¬ mem x e)
    (pair : ∀ a b : U, ∃ c : U, ∀ x : U, mem x c ↔ x = a ∨ x = b)
    (union : ∀ a : U, ∃ u : U, ∀ x : U, mem x u ↔ ∃ y : U, mem y a ∧ mem x y)
    (ext : ∀ a b : U, (∀ x : U, mem x a ↔ mem x b) → a = b)
    (infinity : ∀ z : U, EmptyCode mem z → ∃ I : U, InductiveAt mem I z)
    (separation : ∀ z I : U, ∃ w : U, ∀ x, mem x w ↔ mem x I ∧
      ∀ J, InductiveAt mem J z → mem x J) : Realization mem := by
  obtain ⟨f,hi,hd,hcl,hfamily⟩ := semantic_sentence mem empty pair union ext
  obtain ⟨I,hI⟩ := infinity (f idx0) (DSDFormal.VP14Pinned.pinned_empty hd)
  exact ⟨f,hi,hd,hcl,hfamily,joint_typed_stage_record hd hi ext pair hI (separation (f idx0) I)⟩

end DSDFormal.VP17Realization
#print axioms DSDFormal.VP17Realization.same_witness_semantic_realization
