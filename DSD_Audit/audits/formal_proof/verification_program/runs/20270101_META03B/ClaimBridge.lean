import DSDFormal.Formation
import DSDFormal.Property

/- Separate diagnostic roots, not added to Audit.lean or the official 535.
   Explicit source-facing formulas for selected EN source claims. The typed
   premodel and one active property profile are narrower than full paper models. -/
namespace DSDMetaClaimBridge
open DSDFormal
universe u

section Formation
variable {E M P K R : Type u} {V : K → Type u}
variable (D : Formation.Premodel E M P K R V)

-- EN Clause VI: local graph membership = material active AND exact global assignment.
theorem fas_closure_vi (c : Formation.Channel P M K R V) :
    Formation.admitted D c ↔
      ((∃ H h : E, D.restriction H h ∧ D.exprDes h ∧ D.realization h c.config ∧
          D.cfgAdm c.config ∧ D.coherent c.config ∧ D.boundary c.config) ∧
        (D.active c.config c.material ∧ D.assignment c.kind c.material = some c.value) ∧
        D.role c.config c.material c.kind c.role) := by
  constructor
  · intro h
    exact ⟨h.1, ⟨h.2.1, h.2.2.1⟩, h.2.2.2⟩
  · rintro ⟨h, ⟨ha, hv⟩, hr⟩
    exact ⟨h, ha, hv, hr⟩

-- EN Theorem 3.6, membership part: witness-explicit rebracketing.
theorem fas_trace_membership (c : Formation.Channel P M K R V) :
    Formation.admitted D c ↔
      ∃ H h : E, D.restriction H h ∧ D.exprDes h ∧ D.realization h c.config ∧
        D.cfgAdm c.config ∧ D.coherent c.config ∧ D.boundary c.config ∧
        D.active c.config c.material ∧ D.assignment c.kind c.material = some c.value ∧
        D.role c.config c.material c.kind c.role := by
  constructor
  · rintro ⟨⟨H, h, hr, hd, hz, hc, hco, hb⟩, ha, hv, hrole⟩
    exact ⟨H, h, hr, hd, hz, hc, hco, hb, ha, hv, hrole⟩
  · rintro ⟨H, h, hr, hd, hz, hc, hco, hb, ha, hv, hrole⟩
    exact ⟨⟨H, h, hr, hd, hz, hc, hco, hb⟩, ha, hv, hrole⟩

end Formation

section Property
variable {X D Z : Type u}

-- EN PAS I and II: one active profile, no converse.
theorem pas_soundness_explicit (A : Property.Core X D Z) (x : X) (z : Z)
    (h : A.pre.assignment x = some z) :
    A.pre.applicable x ∧ ∀ d : D, A.pre.satisfied d x := by
  exact ⟨A.soundI x ⟨z, h⟩, A.soundII x ⟨z, h⟩⟩

-- EN PAS Prop 4.5: exhibited profile (not full descriptor assembly).
theorem pas_no_converse_explicit :
    ∃ A : Property.Core Unit Unit Nat,
      A.pre.applicable () ∧ (∀ d : Unit, A.pre.satisfied d ()) ∧
      (∀ z : Nat, A.pre.assignment () ≠ some z) := by
  let P : Property.Profile Unit Unit Nat := ⟨fun _ => True, fun _ _ => True, fun _ => none⟩
  let C : Property.Core Unit Unit Nat := ⟨P, by intro x h; trivial, by intro x h d; trivial⟩
  refine ⟨C, ?_, ?_, ?_⟩
  · trivial
  · intro d; trivial
  · intro z; simp [C, P]
end Property
end DSDMetaClaimBridge
#print axioms DSDMetaClaimBridge.fas_closure_vi
#print axioms DSDMetaClaimBridge.fas_trace_membership
#print axioms DSDMetaClaimBridge.pas_soundness_explicit
#print axioms DSDMetaClaimBridge.pas_no_converse_explicit
