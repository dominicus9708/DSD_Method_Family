import VP16Core

open scoped BigOperators
namespace DSDFormal.VP16Assembly
open DSDFormal.VP12Concrete DSDFormal.VP13Decode DSDFormal.VP13Pinned DSDFormal.VP14Transport DSDFormal.VP14Pinned
open DSDFormal.VP15Omega DSDFormal.VP15Pinned DSDFormal.VP16Record DSDFormal.VP16Core
set_option maxHeartbeats 0
set_option maxRecDepth 100000
variable {U : Type*} {mem : U → U → Prop} {f : Fin 333 → U}

/-- Unlike the previous VP14/15 lemma, exact powerset membership is
    derived from extensionality and the exact singleton diagram. -/
theorem pinned_powerset_iff (hD : Exact mem fastKids f)
    (ext : ∀ a b : U, (∀ x, mem x a ↔ mem x b) → a = b) (S : U) :
    (∀ x, mem x S → mem x (f idx171)) ↔ mem S (f idx174) := by
  classical
  constructor
  · intro hS
    by_cases hc : mem (f idx163) S
    · have he : S = f idx171 := by
        apply ext
        intro x
        constructor
        · exact hS x
        · intro hx
          have hx' := (members_channels hD x).mp hx
          subst x
          exact hc
      exact (doubleton_row hD idx174 idx0 idx171 rfl S).mpr (Or.inr he)
    · have he : S = f idx0 := by
        apply ext
        intro x
        constructor
        · intro hx
          have hx' := (members_channels hD x).mp (hS x hx)
          subst x
          exact (hc hx).elim
        · intro hx
          exact (pinned_empty hD x hx).elim
      exact (doubleton_row hD idx174 idx0 idx171 rfl S).mpr (Or.inl he)
  · intro hS x hx
    rcases (doubleton_row hD idx174 idx0 idx171 rfl S).mp hS with rfl | rfl
    · exact (pinned_empty hD x hx).elim
    · exact hx

def ClosureVII (mem : U → U → Prop) (d : Raw U) (omega : U)
    (channelCode : Unit → U) (termCode : ZeroSpace → U) : Prop :=
  (∀ S, M mem d .fld_families S ↔
    ((∀ x, mem x S → M mem d .fld_channels x) ∧ InternallyFinite mem omega S)) ∧
  (∀ x y, G mem d .fld_term x y ↔ ∃ c : Unit, x = channelCode c ∧ y = termCode 0) ∧
  (∀ S y, G mem d .fld_composite S y ↔ M mem d .fld_families S ∧ y = termCode 0) ∧
  (∀ S, M mem d .fld_families S → ∃! F : Finset Unit,
    ExactEnumeration mem S channelCode F ∧
    (∀ y, G mem d .fld_composite S y ↔
      y = termCode (∑ c ∈ F, (fun _ : Unit => (0 : ZeroSpace)) c)))

theorem closure_VII (hD : Exact mem fastKids f)
    (ext : ∀ a b : U, (∀ x, mem x a ↔ mem x b) → a = b)
    (pairing : ∀ a b : U, ∃ p, Double mem p a b)
    {omega : U} (hw : LeastInductiveAt mem omega (f idx0)) :
    ClosureVII mem (pinned f) omega (fun _ => f idx163) (zeroEncode f) := by
  refine ⟨?_,?_,?_,?_⟩
  · intro S
    exact pinned_least_family_iff hD pairing hw (pinned_powerset_iff hD ext) S
  · intro x y
    change GraphRel mem (f idx186) x y ↔ _
    rw [pinned_zero_term hD]
    constructor
    · rintro ⟨hx,hy⟩
      exact ⟨(),hx,hy⟩
    · rintro ⟨_,hx,hy⟩
      exact ⟨hx,hy⟩
  · intro S y
    exact concrete_composite hD S y
  · intro S hS
    exact pinned_module_composite hD S hS

/-- One joint semantic witness for the raw record. It does not claim
    syntactic ZFC derivability or a general typed-descriptor equivalence. -/
theorem joint_record_and_all_stages (hD : Exact mem fastKids f)
    (hi : Function.Injective f)
    (ext : ∀ a b : U, (∀ x, mem x a ↔ mem x b) → a = b)
    (pairing : ∀ a b : U, ∃ p, Double mem p a b)
    {I : U} (hI : InductiveAt mem I (f idx0))
    (sep : ∃ w : U, ∀ x, mem x w ↔ mem x I ∧
      ∀ J, InductiveAt mem J (f idx0) → mem x J) :
    ∃! omega, LeastInductiveAt mem omega (f idx0) ∧
      (∀ l y, GraphRel mem (f idx332) (f (labelCode l)) y ↔ y = pinned f l) ∧
      AxiomI mem (pinned f) ∧ AxiomII mem (pinned f) ∧ AxiomIII mem (pinned f) ∧
      ClosureIV mem (pinned f) ∧ AxiomV mem (pinned f) ∧ ClosureVI mem (pinned f) ∧
      EmptyInterfaces mem (pinned f) ∧
      ClosureVII mem (pinned f) omega (fun _ => f idx163) (zeroEncode f) := by
  obtain ⟨w,hw,hu⟩ := least_inductive_exists_unique ext hI sep
  obtain ⟨h1,h2,h3,h4,h5,h6,he⟩ := joint_core_and_closures hD
  refine ⟨w,⟨hw,fun l y => record_label_value hD hi l y,h1,h2,h3,h4,h5,h6,he,
    closure_VII hD ext pairing hw⟩,?_⟩
  intro y hy
  exact hu y hy.1

end DSDFormal.VP16Assembly
#print axioms DSDFormal.VP16Assembly.pinned_powerset_iff
#print axioms DSDFormal.VP16Assembly.closure_VII
#print axioms DSDFormal.VP16Assembly.joint_record_and_all_stages
