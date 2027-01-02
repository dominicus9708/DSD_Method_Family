import DSDFormal.FormationB052
import DSDFormal.FormationB03

/- B09a: V2 section 7.3 exact finite D2 typed grid control.
   Common material incidence/annotation and restricted anchors; distinct
   supplied boundary policies. Real value and term spaces. -/
namespace DSDFormal.Formation.B09D2
noncomputable section
open L01 L02 B02 B023 B05 B04
set_option maxHeartbeats 2000000

abbrev Site := Fin 3 × Fin 3
abbrev Edge := (Fin 3 × Fin 2) ⊕ (Fin 2 × Fin 3)
abbrev Slot := Site × Fin 4  -- N,E,S,W = 0,1,2,3
abbrev Material := Site ⊕ (Edge ⊕ Slot)
abbrev Support := Material
abbrev Expr := Bool  -- true H*, false h*
abbrev V : Unit → Type := fun _ => ℝ
def vertex (x : Site) : Material := Sum.inl x
def edge (e : Edge) : Material := Sum.inr (Sum.inl e)
def slot (s : Slot) : Material := Sum.inr (Sum.inr s)

def s0 : Site := (0,0)
def s1 : Site := (1,0)
def rStar : Edge := Sum.inr (0,0)
def selected : Finset Site := {s0,s1}
def exposed : Finset Slot := {(s0,0),(s0,1),(s0,3),(s1,1),(s1,2),(s1,3)}
def internalSlots : Finset Slot := {(s0,2),(s1,0)}
def retained : Finset Material :=
  {vertex s0,vertex s1,edge rStar,slot (s0,0),slot (s0,1),slot (s0,3),
    slot (s1,1),slot (s1,2),slot (s1,3)}

def fin2Lo (i : Fin 2) : Fin 3 := ⟨i.val,by omega⟩
def fin2Hi (i : Fin 2) : Fin 3 := ⟨i.val+1,by omega⟩
def endpoints : Edge → Site × Site
  | Sum.inl (r,c) => ((r,fin2Lo c),(r,fin2Hi c))
  | Sum.inr (r,c) => ((fin2Lo r,c),(fin2Hi r,c))

/- Incidence of vertices with an edge or its directional slot. -/
def incidence (x y : Material) : Prop :=
  match x,y with
  | Sum.inl a,Sum.inr (Sum.inl e) => a = (endpoints e).1 ∨ a = (endpoints e).2
  | Sum.inl a,Sum.inr (Sum.inr s) => a = s.1
  | _,_ => False

def sig : MaterialSignature :=
  { Rel := Unit, RelArgs := fun _ => Bool,
    Ann := Unit, AnnArgs := fun _ => Unit, AnnValue := fun _ => Bool }

/- Annotation is supplied on the full grid; false = transmissive. -/
def marked : Material → Bool
  | Sum.inr (Sum.inr s) => decide (s ∈ exposed)
  | _ => false

def records : MaterialInterpretation sig Material where
  relation := fun _ xs => incidence (xs false) (xs true)
  annotation := fun _ xs => marked (xs ())

theorem grid_cardinality :
    Fintype.card Site = 9 ∧ Fintype.card Edge = 12 ∧
      Fintype.card Slot = 36 ∧ Fintype.card Material = 57 := by
  constructor
  · decide
  constructor
  · decide
  constructor <;> decide

theorem edge_endpoints : endpoints rStar = (s0,s1) := rfl

theorem exposed_exact :
    exposed = (Finset.univ.filter (fun s : Slot => s.1 ∈ selected)) \ internalSlots := by
  decide

theorem local_cardinalities : selected.card = 2 ∧ exposed.card = 6 ∧ retained.card = 9 := by
  decide

theorem annotation_counts :
    (Finset.univ.filter (fun s : Slot => marked (slot s) = true)).card = 6 ∧
    (Finset.univ.filter (fun s : Slot => marked (slot s) = false)).card = 30 := by
  decide

theorem retained_exact :
    retained =
      (selected.map ⟨vertex,fun _ _ h => Sum.inl.inj h⟩) ∪
      {edge rStar} ∪
      (exposed.map ⟨slot,fun _ _ h => Sum.inr.inj (Sum.inr.inj h)⟩) := by
  decide

def smallAnchor (a : Material) : Option Support :=
  if a ∈ retained then some a else none
def exprAnchor (e : Expr) (a : Material) : Option Support :=
  if e then some a else smallAnchor a
def cfgAnchor (_ : Unit) (a : Material) : Option Support := smallAnchor a

def boundaryPolicy (plus : Bool) : Prop :=
  plus = true ∨ ∀ s ∈ exposed, records.annotation () (fun _ => slot s) = false

theorem boundary_iff (plus : Bool) : boundaryPolicy plus ↔ plus = true := by
  constructor
  · rintro (h | h)
    · exact h
    · have hx := h (s0,0) (by decide)
      have hb : records.annotation () (fun _ => slot (s0,0)) = true := by
        change marked (slot (s0,0)) = true
        decide
      rw [hb] at hx
      cases hx
  · exact Or.inl

def assign (plus : Bool) (_ : Unit) (a : Material) : Option ℝ :=
  if plus = true ∧ a = edge rStar then some 1 else none

def base (plus : Bool) : Formation.Premodel Expr Material Unit Unit Unit V where
  exprAdm := fun _ => True
  exprDes := fun e => e = false
  restriction := fun e h => e = h ∨ (e = true ∧ h = false)
  realization := fun e _ => e = false
  cfgAdm := fun _ => True
  coherent := fun _ => True
  boundary := fun _ => boundaryPolicy plus
  active := fun p a => a ∈ anchorDomain (cfgAnchor p)
  assignment := assign plus
  role := fun _ a _ _ => plus = true ∧ a = edge rStar

def anchored (plus : Bool) : AnchoredPremodel Expr Material Unit Unit Unit Support V where
  base := base plus
  signature := sig
  records := records
  exprAnchor := exprAnchor
  cfgAnchor := cfgAnchor
  active_exact := fun _ _ => Iff.rfl
  zero := fun _ => 0

def input (plus : Bool) : FixedInput Expr Material Unit Unit Unit Support V sig where
  input := {anchored := anchored plus, sizes := fun _ => none}
  signature_eq := rfl

theorem small_domain : anchorDomain (smallAnchor) = (retained : Set Material) := by
  ext a
  change (∃ s, smallAnchor a = some s) ↔ a ∈ retained
  by_cases ha : a ∈ retained <;> simp [smallAnchor,ha]

theorem full_domain : anchorDomain (exprAnchor true) = Set.univ := by
  ext a
  change (∃ s, some a = some s) ↔ True
  simp

theorem psi_iff (plus : Bool) (p : Unit) : Formation.psi (base plus) p ↔ plus = true := by
  constructor
  · rintro ⟨_,_,_,_,_,_,_,hb⟩
    exact (boundary_iff plus).mp hb
  · intro h
    exact ⟨false,false,Or.inl rfl,rfl,rfl,trivial,trivial,(boundary_iff plus).mpr h⟩

theorem assignment_exact (plus : Bool) (k : Unit) (a : Material) (v : ℝ) :
    assign plus k a = some v ↔ plus = true ∧ a = edge rStar ∧ v = 1 := by
  by_cases h : plus = true ∧ a = edge rStar
  · constructor
    · intro hv
      have hv' : (1 : ℝ) = v := by simpa [assign,h] using hv
      exact ⟨h.1,h.2,hv'.symm⟩
    · rintro ⟨_,_,rfl⟩
      simp [assign,h]
  · constructor
    · intro hv
      simp [assign,h] at hv
    · rintro ⟨hp,ha,_⟩
      exact False.elim (h ⟨hp,ha⟩)

theorem active_union_exact (plus : Bool) (a : Material) :
    Formation.activeUnion (base plus) a ↔ plus = true ∧ a ∈ retained := by
  constructor
  · rintro ⟨p,hp,ha⟩
    refine ⟨(psi_iff plus p).mp hp,?_⟩
    change a ∈ anchorDomain smallAnchor at ha
    rwa [small_domain] at ha
  · rintro ⟨hp,ha⟩
    refine ⟨(),(psi_iff plus ()).mpr hp,?_⟩
    change a ∈ anchorDomain smallAnchor
    rwa [small_domain]

theorem primitive_core (plus : Bool) : primitiveCore (anchored plus) := by
  refine ⟨fun _ _ => trivial,⟨?_,fun _ _ _ => trivial,fun _ _ => Or.inl rfl⟩,?_,?_⟩
  · intro e h hr
    change e = h ∨ (e = true ∧ h = false) at hr
    apply (anchor_preserves_iff _ _).mpr
    intro a s hs
    rcases hr with rfl | ⟨rfl,rfl⟩
    · exact hs
    · change smallAnchor a = some s at hs
      change some a = some s
      by_cases ha : a ∈ retained
      · simpa [smallAnchor,ha] using hs
      · simp [smallAnchor,ha] at hs
  · intro e p hr
    change e = false at hr
    subst e
    apply (anchor_preserves_iff _ _).mpr
    intro a s hs
    exact hs
  · intro k a v hv
    change assign plus k a = some v at hv
    obtain ⟨hp,ha,_⟩ := (assignment_exact plus k a v).mp hv
    apply (active_union_exact plus a).mpr
    refine ⟨hp,?_⟩
    rw [ha]
    decide

def term (plus : Bool) : Admitted (input plus).input.anchored.base → ℝ := fun _ => 1

theorem full_models (plus : Bool) : Nonempty (FullExpansion (input plus).input (term plus)) :=
  (primitive_reduct_exact (input plus).input (term plus)).mpr (primitive_core plus)

def cStar : Formation.Channel Unit Material Unit Unit V := ⟨(),edge rStar,(),1,()⟩

theorem admitted_exact (plus : Bool) (c : Formation.Channel Unit Material Unit Unit V) :
    Formation.admitted (base plus) c ↔ plus = true ∧ c = cStar := by
  constructor
  · rintro ⟨hp,_,hv,_⟩
    rcases c with ⟨p,a,k,v,r⟩
    cases p; cases k; cases r
    obtain ⟨hb,ha,hv'⟩ := (assignment_exact plus () a v).mp hv
    subst a
    subst v
    exact ⟨hb,rfl⟩
  · rintro ⟨rfl,rfl⟩
    refine ⟨(psi_iff true ()).mpr rfl,?_,?_,⟨rfl,rfl⟩⟩
    · change edge rStar ∈ anchorDomain smallAnchor
      rw [small_domain]
      decide
    · exact (assignment_exact true () (edge rStar) 1).mpr ⟨rfl,rfl,rfl⟩

def cPlus : Admitted (input true).input.anchored.base :=
  ⟨cStar,(admitted_exact true cStar).mpr ⟨rfl,rfl⟩⟩

theorem positive_unique (c : Admitted (input true).input.anchored.base) : c = cPlus :=
  Subtype.ext ((admitted_exact true c.val).mp c.property).2

theorem negative_no_channel (c : Admitted (input false).input.anchored.base) : False := by
  have h := ((admitted_exact false c.val).mp c.property).1
  cases h

theorem channel_counts :
    Nat.card (Admitted (input true).input.anchored.base) = 1 ∧
    Nat.card (Admitted (input false).input.anchored.base) = 0 := by
  constructor
  · let e : Admitted (input true).input.anchored.base ≃ Unit :=
      ⟨fun _ => (),fun _ => cPlus,fun c => (positive_unique c).symm,fun u => by cases u; rfl⟩
    rw [Nat.card_congr e]
    simp
  · letI : IsEmpty (Admitted (input false).input.anchored.base) := ⟨negative_no_channel⟩
    simp

theorem composites :
    Formation.compose (base true) (term true) {cPlus} = 1 ∧
      Formation.compose (base false) (term false) ∅ = 0 := by
  classical
  simp [Formation.compose,term]

def idComparison : Comparison (input true) (input false) ℝ ℝ := ⟨rid,fun _ => rfl,id⟩

theorem identity_in_two : idComparison ∈ I ℝ (term true) (term false) 2 := by
  refine ⟨?_,?_,?_,fun h => absurd h (by decide),fun h => absurd h (by decide),
    fun h => absurd h (by decide),fun h => absurd h (by decide),fun h => absurd h (by decide)⟩
  · exact ⟨fun _ _ => Iff.rfl,fun _ _ => rfl,fun _ _ _ h => h,fun _ _ _ h => h,
      fun _ _ _ h => h,fun _ _ _ h => h⟩
  · exact fun _ => ⟨fun _ => Iff.rfl,fun _ => Iff.rfl⟩
  · exact fun _ _ _ => Iff.rfl

theorem three_empty : I ℝ (term true) (term false) 3 = ∅ := by
  ext θ
  constructor
  · intro h
    change Requirements ℝ (term true) (term false) θ 3 at h
    have hb := (h.three (by decide)).boundary ()
    have hf : boundaryPolicy false := hb.mp ((boundary_iff true).mpr rfl)
    have hh := (boundary_iff false).mp hf
    cases hh
  · intro h
    exact False.elim h

theorem first_branch_three : FirstBranch ℝ (term true) (term false) 3 := by
  refine ⟨three_empty,?_⟩
  intro j hj he
  have hj2 : j ≤ (2 : Fin 8) := by omega
  have hmem := nested ℝ (term true) (term false) j 2 hj2 identity_in_two
  rw [he] at hmem
  exact hmem

theorem not_strict : ¬ StrictIso ℝ (input true) (input false) (term true) (term false) := by
  rw [iso_iff_stage_seven]
  rintro ⟨θ,hθ⟩
  have h := nested ℝ (term true) (term false) 3 7 (by decide) hθ
  rw [three_empty] at h
  exact h

end
end DSDFormal.Formation.B09D2
