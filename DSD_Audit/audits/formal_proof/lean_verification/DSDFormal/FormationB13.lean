import DSDFormal.FormationB01

/- B13 draft — V2 Remark 6.9. Restrict B01's expression carrier to
   the big expression, retaining all other carriers and all their data.
   The sole describable expression (small) is removed, but an assigned
   material remains. This is induced data, not a full submodel. -/
namespace DSDFormal.Formation.B13
noncomputable section

abbrev KeptExpr := {h : B01.Expr // h = .big}
abbrev ReducedBase := Formation.Premodel KeptExpr B01.Material Unit Unit Unit (fun _ => ℝ)

def reducedBase (left : Bool) : ReducedBase where
  exprAdm := fun h => (B01.base left).exprAdm h.val
  exprDes := fun h => (B01.base left).exprDes h.val
  restriction := fun H h => (B01.base left).restriction H.val h.val
  realization := fun h p => (B01.base left).realization h.val p
  cfgAdm := (B01.base left).cfgAdm
  coherent := (B01.base left).coherent
  boundary := (B01.base left).boundary
  active := (B01.base left).active
  assignment := (B01.base left).assignment
  role := (B01.base left).role

def reducedAnchored (left : Bool) : L01.AnchoredPremodel KeptExpr B01.Material Unit Unit Unit B01.Support (fun _ => ℝ) where
  base := reducedBase left
  signature := L01.emptySignature
  records := B01.records
  exprAnchor := fun h => B01.eAnchor h.val
  cfgAnchor := B01.cAnchor
  active_exact := fun _ _ => Iff.rfl
  zero := fun _ => 0

def reducedInput (left : Bool) : L02.PrimitiveInput KeptExpr B01.Material Unit Unit Unit B01.Support (fun _ => ℝ) where
  anchored := reducedAnchored left
  sizes := fun _ => none

theorem kept_expression_exists : Nonempty KeptExpr := ⟨⟨.big,rfl⟩⟩

theorem induced_predicates (left : Bool) (H h : KeptExpr) (p : Unit) :
    ((reducedBase left).exprAdm h ↔ (B01.base left).exprAdm h.val) ∧
    ((reducedBase left).exprDes h ↔ (B01.base left).exprDes h.val) ∧
    ((reducedBase left).restriction H h ↔ (B01.base left).restriction H.val h.val) ∧
    ((reducedBase left).realization h p ↔ (B01.base left).realization h.val p) :=
  ⟨Iff.rfl,Iff.rfl,Iff.rfl,Iff.rfl⟩

theorem reduced_psi_absent (left : Bool) (p : Unit) : ¬ Formation.psi (reducedBase left) p := by
  rintro ⟨_,h,_,hd,_,_,_,_⟩
  change h.val = B01.Expr.small at hd
  have he : B01.Expr.big = B01.Expr.small := h.property.symm.trans hd
  cases he

theorem induced_witness_lost (left : Bool) :
    Formation.psi (B01.base left) () ∧ ¬ Formation.psi (reducedBase left) () :=
  ⟨B01.psi_all left (),reduced_psi_absent left ()⟩

theorem assigned_item_outside_active_union (left : Bool) :
    (reducedBase left).assignment () B01.Material.itemA = some 1 ∧
    ¬ Formation.activeUnion (reducedBase left) B01.Material.itemA := by
  refine ⟨rfl,?_⟩
  rintro ⟨p,hp,_⟩
  exact reduced_psi_absent left p hp

theorem induced_soundV_fails (left : Bool) : ¬ Formation.soundV (reducedBase left) := by
  intro h
  obtain ⟨ha,hn⟩ := assigned_item_outside_active_union left
  exact hn (h () B01.Material.itemA 1 ha)

theorem induced_not_full (left : Bool) (T : L02.Admitted (reducedBase left) → ℝ) :
    ¬ Nonempty (L02.FullExpansion (reducedInput left) T) := by
  rintro ⟨X⟩
  exact induced_soundV_fails left X.core.2.2.2

end
end DSDFormal.Formation.B13
