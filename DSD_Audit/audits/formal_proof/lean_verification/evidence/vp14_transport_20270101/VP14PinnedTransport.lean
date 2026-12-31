import VP13PinnedDecode
import VP14Transport

open scoped BigOperators
namespace DSDFormal.VP14Pinned
open DSDFormal.VP12Concrete DSDFormal.VP13Decode DSDFormal.VP13Pinned DSDFormal.VP14Transport
set_option maxRecDepth 100000
set_option maxHeartbeats 0
variable {U : Type*} {mem : U → U → Prop} {f : Fin 333 → U}

theorem pinned_empty (hD : Exact mem fastKids f) : EmptyCode mem (f idx0) := by
  intro x hx
  obtain ⟨k,hk,_⟩ := (hD idx0 x).mp hx
  change k ∈ ([] : List (Fin 333)) at hk
  simp at hk

theorem pinned_family_cases (hD : Exact mem fastKids f) (S : U)
    (hS : mem S (f idx174)) : EmptyCode mem S ∨ Single mem S (f idx163) := by
  rcases (doubleton_row hD idx174 idx0 idx171 rfl S).mp hS with rfl | rfl
  · exact Or.inl (pinned_empty hD)
  · exact Or.inr (singleton_row hD idx171 idx163 rfl)

/-- Internal finiteness, relative to an inductive omega object and Pairing.
    hf is the exact family/powerset specification, not derived here anew. -/
theorem pinned_internal_family_iff (hD : Exact mem fastKids f)
    (pairing : ∀ a b : U, ∃ p, Double mem p a b) {omega : U}
    (hω : InductiveAt mem omega (f idx0))
    (hf : ∀ t : U, (∀ x, mem x t → mem x (f idx171)) ↔ mem t (f idx174))
    (S : U) : mem S (f idx174) ↔
      ((∀ x, mem x S → mem x (f idx171)) ∧ InternallyFinite mem omega S) := by
  constructor
  · intro hS
    exact ⟨(hf S).mpr hS, empty_or_singleton_internal_finite pairing
      (pinned_empty hD) (singleton_row hD idx1 idx0 rfl) hω (pinned_family_cases hD S hS)⟩
  · intro hS
    exact (hf S).mp hS.1

def pinned_channel_carrier (hD : Exact mem fastKids f) : Unit ≃ {x : U // mem x (f idx171)} :=
  singleton_carrier_equiv (singleton_row hD idx171 idx163 rfl)

def pinned_term_carrier (hD : Exact mem fastKids f) : Unit ≃ {x : U // mem x (f idx104)} :=
  singleton_carrier_equiv (singleton_row hD idx104 idx83 rfl)

theorem pinned_family_enumeration (hD : Exact mem fastKids f) (S : U)
    (hS : mem S (f idx174)) : ∃! F : Finset Unit, ExactEnumeration mem S (fun _ => f idx163) F :=
  unit_family_enumeration (pinned_family_cases hD S hS)

theorem pinned_term_exact (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx186) x y ↔ x = f idx163 ∧ y = f idx83 := by
  rw [graph_term hD x y]
  constructor
  · rintro ⟨r,hr,hx,hy⟩
    change r ∈ [(idx179,idx163,idx83)] at hr
    have he := List.mem_singleton.mp hr
    subst r
    exact ⟨hx,hy⟩
  · rintro ⟨hx,hy⟩
    exact ⟨(idx179,idx163,idx83),by decide,hx,hy⟩

/-- Unlike VP13's subsingleton sum, this ties the actual family and actual
    term graph to the unique typed enumeration. The target monoid need not
    be a subsingleton; injective value encoding forces each term to zero. -/
theorem pinned_composite_transport {W : Type*} [AddCommMonoid W]
    (hD : Exact mem fastKids f) (encode : W → U) (hinj : Function.Injective encode)
    (hzero : encode 0 = f idx83) (T : Unit → W)
    (hT : ∀ c : Unit, GraphRel mem (f idx186) (f idx163) (encode (T c)))
    (S : U) (hS : mem S (f idx174)) :
    ∃! F : Finset Unit, ExactEnumeration mem S (fun _ => f idx163) F ∧
      (∀ y, GraphRel mem (f idx189) S y ↔ y = encode (∑ c ∈ F, T c)) := by
  obtain ⟨F,hF,huniq⟩ := pinned_family_enumeration hD S hS
  have hsum := sum_from_zero_encoded_terms encode hinj (f idx83) hzero T F
    (fun c _ => ((pinned_term_exact hD _ _).mp (hT c)).2)
  refine ⟨F,⟨hF,?_⟩,?_⟩
  · intro y
    rw [concrete_composite hD S y, hsum]
    exact ⟨fun h => h.2, fun h => ⟨hS,h⟩⟩
  · intro G hG
    exact huniq G hG.1

theorem pinned_zero_composite {W : Type*} [AddCommMonoid W]
    (hD : Exact mem fastKids f) (encode : W → U) (hinj : Function.Injective encode)
    (hzero : encode 0 = f idx83) (S : U) (hS : mem S (f idx174)) :
    ∃! F : Finset Unit, ExactEnumeration mem S (fun _ => f idx163) F ∧
      (∀ y, GraphRel mem (f idx189) S y ↔ y = encode (∑ c ∈ F, (fun _ : Unit => (0 : W)) c)) :=
  pinned_composite_transport hD encode hinj hzero (fun _ => 0)
    (fun _ => (pinned_term_exact hD _ _).mpr ⟨rfl,hzero⟩) S hS

end DSDFormal.VP14Pinned
#print axioms DSDFormal.VP14Pinned.pinned_empty
#print axioms DSDFormal.VP14Pinned.pinned_family_cases
#print axioms DSDFormal.VP14Pinned.pinned_internal_family_iff
#print axioms DSDFormal.VP14Pinned.pinned_channel_carrier
#print axioms DSDFormal.VP14Pinned.pinned_term_carrier
#print axioms DSDFormal.VP14Pinned.pinned_family_enumeration
#print axioms DSDFormal.VP14Pinned.pinned_term_exact
#print axioms DSDFormal.VP14Pinned.pinned_composite_transport
#print axioms DSDFormal.VP14Pinned.pinned_zero_composite
