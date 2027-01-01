import VP16Assembly
import VP16Typing

namespace DSDFormal.VP16TypedJoint
open DSDFormal.VP12Concrete DSDFormal.VP13Decode DSDFormal.VP14Transport
open DSDFormal.VP15Omega DSDFormal.VP15Pinned DSDFormal.VP16Record DSDFormal.VP16Core DSDFormal.VP16Assembly DSDFormal.VP16Typing
set_option maxHeartbeats 0
set_option maxRecDepth 100000
local instance : Fact (Nat.Prime 2) := ⟨by decide⟩
variable {U : Type*} {mem : U → U → Prop} {f : Fin 333 → U}

def AlgebraBridge (mem : U → U → Prop) (d : Raw U) (e : ZMod 2 → U) (w : ZeroSpace → U) : Prop :=
  Function.Injective e ∧ Function.Injective w ∧
  (∀ x, M mem d .fld_field x ↔ ∃ a, x = e a) ∧
  (∀ x, M mem d .fld_W x ↔ ∃ a, x = w a) ∧
  e 0 = d .fld_zero ∧ e 1 = d .fld_one ∧ w 0 = d .fld_W_zero ∧
  (∀ k y, G mem d .fld_add k y ↔ ∃ a b, PairCode mem k (e a) (e b) ∧ y = e (a+b)) ∧
  (∀ k y, G mem d .fld_mul k y ↔ ∃ a b, PairCode mem k (e a) (e b) ∧ y = e (a*b)) ∧
  (∀ x y, G mem d .fld_neg x y ↔ ∃ a, True ∧ x = e a ∧ y = e (-a)) ∧
  (∀ x y, G mem d .fld_inv x y ↔ ∃ a, a ≠ 0 ∧ x = e a ∧ y = e a⁻¹) ∧
  (∀ k y, G mem d .fld_W_add k y ↔ ∃ a b, PairCode mem k (w a) (w b) ∧ y = w (a+b)) ∧
  (∀ x y, G mem d .fld_W_neg x y ↔ ∃ a, True ∧ x = w a ∧ y = w (-a)) ∧
  (∀ k y, G mem d .fld_scalar k y ↔ ∃ a b, PairCode mem k (e a) (w b) ∧ y = w (a • b))

theorem pinned_algebra_bridge (hD : Exact mem fastKids f) (hi : Function.Injective f)
    (ext : ∀ a b : U, (∀ x, mem x a ↔ mem x b) → a = b) :
    AlgebraBridge mem (pinned f) (gfEncode f) (zeroEncode f) :=
  ⟨gf_injective hi,zero_injective f,gf_carrier_exact hD,zero_carrier_exact hD,
    gf_zero f,gf_one f,rfl,pinned_gf_add hD ext,pinned_gf_mul hD ext,
    pinned_gf_neg hD,pinned_gf_inv hD,pinned_zero_add hD ext,pinned_zero_neg hD,
    pinned_zero_scalar hD ext⟩

theorem joint_typed_stage_record (hD : Exact mem fastKids f)
    (hi : Function.Injective f)
    (ext : ∀ a b : U, (∀ x, mem x a ↔ mem x b) → a = b)
    (pairing : ∀ a b : U, ∃ p, Double mem p a b)
    {I : U} (hI : InductiveAt mem I (f idx0))
    (sep : ∃ w : U, ∀ x, mem x w ↔ mem x I ∧
      ∀ J, InductiveAt mem J (f idx0) → mem x J) :
    ∃! omega, LeastInductiveAt mem omega (f idx0) ∧
      (∀ l y, GraphRel mem (f idx332) (f (labelCode l)) y ↔ y = pinned f l) ∧
      TypedInterfaces mem (pinned f) ∧ AlgebraBridge mem (pinned f) (gfEncode f) (zeroEncode f) ∧
      AxiomI mem (pinned f) ∧ AxiomII mem (pinned f) ∧ AxiomIII mem (pinned f) ∧
      ClosureIV mem (pinned f) ∧ AxiomV mem (pinned f) ∧ ClosureVI mem (pinned f) ∧
      EmptyInterfaces mem (pinned f) ∧
      ClosureVII mem (pinned f) omega (fun _ => f idx163) (zeroEncode f) := by
  obtain ⟨w,hw,hu⟩ := least_inductive_exists_unique ext hI sep
  obtain ⟨h1,h2,h3,h4,h5,h6,he⟩ := joint_core_and_closures hD
  refine ⟨w,⟨hw,fun l y => record_label_value hD hi l y,pinned_typed_interfaces hD,
    pinned_algebra_bridge hD hi ext,h1,h2,h3,h4,h5,h6,he,closure_VII hD ext pairing hw⟩,?_⟩
  intro y hy
  exact hu y hy.1

end DSDFormal.VP16TypedJoint
#print axioms DSDFormal.VP16TypedJoint.pinned_algebra_bridge
#print axioms DSDFormal.VP16TypedJoint.joint_typed_stage_record
