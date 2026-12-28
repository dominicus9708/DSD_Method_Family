import DSDFormal.FormationB08
import DSDFormal.FormationB052
import DSDFormal.FormationB03

/- B09b: V2 section 7.4 synthetic 512-index 3x3 typed models.
   True = G, false = H. Sites use row-major bit indices, roles H/V/D =
   0/1/2. The selected support labels distinguish sites, H, V and whole base.
   This is a synthetic finite witness, not a spatial dynamics assertion. -/
namespace DSDFormal.Formation.B09Grid
noncomputable section
open L01 L02 B02 B023 B05 B04
set_option maxHeartbeats 7000000
set_option maxRecDepth 4096

abbrev Site := Fin 9
abbrev Idx := Fin 512
abbrev Role := Fin 3
abbrev Pair := Idx × Role
abbrev Material := Site ⊕ Pair
abbrev Support := Site ⊕ Role
abbrev V : Unit → Type := fun _ => ℝ

def carrier (i : Idx) (r : Role) : Material := Sum.inr (i,r)
def siteMember (i : Idx) (s : Site) : Bool := i.val.testBit s.val

def allowed (g : Bool) (i : Idx) (r : Role) : Prop :=
  g = true ∨ i.val < 125 ∨
    (125 ≤ i.val ∧ i.val < 187 ∧ r = 1) ∨
    (187 ≤ i.val ∧ i.val < 506 ∧ r = 0) ∨
    (506 ≤ i.val ∧ r ≠ 2)
instance (g : Bool) (i : Idx) (r : Role) : Decidable (allowed g i r) := by
  unfold allowed
  infer_instance

def qVal (g : Bool) (i : Idx) (r : Role) : ℝ :=
  if g = true ∨ i.val < 125 then (if r = 2 then -2 else 1)
  else if i.val < 252 then 0 else 1

def assign (g : Bool) (_ : Unit) : Material → Option ℝ
  | Sum.inl _ => none
  | Sum.inr (i,r) => if allowed g i r then some (qVal g i r) else none

def anchor (i : Idx) : Material → Option Support
  | Sum.inl s => if siteMember i s then some (Sum.inl s) else none
  | Sum.inr (j,r) => if i = j then some (Sum.inr r) else none

def records : MaterialInterpretation emptySignature Material where
  relation := fun r => nomatch r
  annotation := fun i => nomatch i

def base (g : Bool) : Formation.Premodel Idx Material Idx Unit Role V where
  exprAdm := fun _ => True
  exprDes := fun _ => True
  restriction := Eq
  realization := Eq
  cfgAdm := fun _ => True
  coherent := fun _ => True
  boundary := fun _ => True
  active := fun p a => a ∈ anchorDomain (anchor p)
  assignment := assign g
  role := fun p a _ r => a = carrier p r

def anchored (g : Bool) : AnchoredPremodel Idx Material Idx Unit Role Support V where
  base := base g
  signature := emptySignature
  records := records
  exprAnchor := anchor
  cfgAnchor := anchor
  active_exact := fun _ _ => Iff.rfl
  zero := fun _ => 0

def input (g : Bool) : FixedInput Idx Material Idx Unit Role Support V emptySignature where
  input := {anchored := anchored g, sizes := fun _ => none}
  signature_eq := rfl

theorem carrier_counts : Fintype.card Site = 9 ∧ Fintype.card Idx = 512 ∧
    Fintype.card Role = 3 ∧ Fintype.card Material = 1545 := by
  simp [Site,Idx,Role,Material,Pair]

theorem active_site (g : Bool) (i : Idx) (s : Site) :
    (base g).active i (Sum.inl s) ↔ siteMember i s = true := by
  change (∃ t, anchor i (Sum.inl s) = some t) ↔ _
  cases h : siteMember i s <;> simp [anchor,h]

theorem active_carrier (g : Bool) (i j : Idx) (r : Role) :
    (base g).active i (carrier j r) ↔ i = j := by
  change (∃ t, anchor i (carrier j r) = some t) ↔ _
  by_cases h : i = j <;> simp [anchor,carrier,h]

theorem psi_all (g : Bool) (p : Idx) : Formation.psi (base g) p :=
  ⟨p,p,rfl,trivial,rfl,trivial,trivial,trivial⟩

theorem assign_carrier_iff (g : Bool) (k : Unit) (i : Idx) (r : Role) (v : ℝ) :
    assign g k (carrier i r) = some v ↔ allowed g i r ∧ v = qVal g i r := by
  by_cases h : allowed g i r
  · constructor
    · intro hv
      have hv' : qVal g i r = v := by simpa [assign,carrier,h] using hv
      exact ⟨h,hv'.symm⟩
    · rintro ⟨_,rfl⟩
      simp [assign,carrier,h]
  · simp [assign,carrier,h]

theorem primitive_core (g : Bool) : primitiveCore (anchored g) := by
  refine ⟨fun _ _ => trivial,⟨?_,fun _ _ _ => trivial,fun _ _ => rfl⟩,?_,?_⟩
  · intro e h hr
    change e = h at hr
    subst h
    exact (anchor_preserves_iff _ _).mpr (fun _ _ he => he)
  · intro e p he
    change e = p at he
    subst p
    exact (anchor_preserves_iff _ _).mpr (fun _ _ ha => ha)
  · intro k a v hv
    cases a with
    | inl s =>
      change (none : Option ℝ) = some v at hv
      cases hv
    | inr ir =>
      exact ⟨ir.1,psi_all g ir.1,(active_carrier g ir.1 ir.1 ir.2).mpr rfl⟩

def term (g : Bool) (c : Admitted (input g).input.anchored.base) : ℝ := c.val.value

theorem full_models (g : Bool) : Nonempty (FullExpansion (input g).input (term g)) :=
  (primitive_reduct_exact (input g).input (term g)).mpr (primitive_core g)

abbrev Allowed (g : Bool) := {ir : Pair // allowed g ir.1 ir.2}

def candidate (g : Bool) (i : Idx) (r : Role) : Formation.Channel Idx Material Unit Role V :=
  ⟨i,carrier i r,(),qVal g i r,r⟩

theorem candidate_admitted (g : Bool) (i : Idx) (r : Role) (h : allowed g i r) :
    Formation.admitted (base g) (candidate g i r) :=
  ⟨psi_all g i,(active_carrier g i i r).mpr rfl,
    (assign_carrier_iff g () i r _).mpr ⟨h,rfl⟩,rfl⟩

def admittedMap (g : Bool) (ir : Allowed g) : Admitted (input g).input.anchored.base :=
  ⟨candidate g ir.val.1 ir.val.2,candidate_admitted g ir.val.1 ir.val.2 ir.property⟩

theorem admitted_bijective (g : Bool) : Function.Bijective (admittedMap g) := by
  constructor
  · intro x y h
    apply Subtype.ext
    exact Prod.ext
      (congrArg (fun c : Admitted (input g).input.anchored.base => c.val.config) h)
      (congrArg (fun c : Admitted (input g).input.anchored.base => c.val.role) h)
  · rintro ⟨⟨i,a,k,v,r⟩,hc⟩
    cases k
    have ha : a = carrier i r := hc.2.2.2
    subst a
    obtain ⟨hr,hv⟩ := (assign_carrier_iff g () i r v).mp hc.2.2.1
    subst v
    exact ⟨⟨(i,r),hr⟩,rfl⟩

def admittedEquiv (g : Bool) : Allowed g ≃ Admitted (input g).input.anchored.base :=
  Equiv.ofBijective _ (admitted_bijective g)

abbrev Dom (g : Bool) := {a : Material // a ∈ assignmentDomain (base g) ()}

def domainMap (g : Bool) (ir : Allowed g) : Dom g :=
  ⟨carrier ir.val.1 ir.val.2,⟨qVal g ir.val.1 ir.val.2,
     (assign_carrier_iff g () ir.val.1 ir.val.2 _).mpr ⟨ir.property,rfl⟩⟩⟩

theorem domain_bijective (g : Bool) : Function.Bijective (domainMap g) := by
  constructor
  · intro x y h
    apply Subtype.ext
    exact Sum.inr.inj (congrArg (fun a : Dom g => a.val) h)
  · rintro ⟨a,v,hv⟩
    cases a with
    | inl s =>
      change (none : Option ℝ) = some v at hv
      cases hv
    | inr ir =>
      have hr := ((assign_carrier_iff g () ir.1 ir.2 v).mp hv).1
      exact ⟨⟨ir,hr⟩,rfl⟩

def domainEquiv (g : Bool) : Allowed g ≃ Dom g :=
  Equiv.ofBijective _ (domain_bijective g)

/- Compute only the finite, decidable role/index selection; no Real
   equality/quantification or native_decide is used in this count. -/
theorem allowed_count_G : Fintype.card (Allowed true) = 1536 := by
  let e : Allowed true ≃ Pair :=
    ⟨Subtype.val,fun x => ⟨x,Or.inl rfl⟩,fun x => Subtype.ext rfl,fun _ => rfl⟩
  rw [Fintype.card_congr e]
  simp [Pair,Idx,Role]

theorem allowed_count_H : Fintype.card (Allowed false) = 768 := by
  let e : Allowed false ≃ (Σ r : Role, {i : Idx // allowed false i r}) :=
    ⟨fun x => ⟨x.val.2,⟨x.val.1,x.property⟩⟩,
      fun x => ⟨(x.2.val,x.1),x.2.property⟩,
      fun x => Subtype.ext rfl,fun x => by cases x; rfl⟩
  have h0 : Fintype.card {i : Idx // allowed false i (0 : Role)} = 450 := by decide
  have h1 : Fintype.card {i : Idx // allowed false i (1 : Role)} = 193 := by decide
  have h2 : Fintype.card {i : Idx // allowed false i (2 : Role)} = 125 := by decide
  rw [Fintype.card_congr e,Fintype.card_sigma,Fin.sum_univ_three,h0,h1,h2]

theorem domain_counts :
    Nat.card (Dom false) = 768 ∧ Nat.card (Dom true) = 1536 := by
  constructor
  · rw [← Nat.card_congr (domainEquiv false),Nat.card_eq_fintype_card]
    exact allowed_count_H
  · rw [← Nat.card_congr (domainEquiv true),Nat.card_eq_fintype_card]
    exact allowed_count_G

theorem admitted_counts :
    Nat.card (Admitted (input false).input.anchored.base) = 768 ∧
    Nat.card (Admitted (input true).input.anchored.base) = 1536 := by
  constructor
  · rw [← Nat.card_congr (admittedEquiv false),Nat.card_eq_fintype_card]
    exact allowed_count_H
  · rw [← Nat.card_congr (admittedEquiv true),Nat.card_eq_fintype_card]
    exact allowed_count_G

def idComparison : Comparison (input false) (input true) ℝ ℝ := ⟨rid,fun _ => rfl,id⟩

theorem identity_in_four : idComparison ∈ I ℝ (term false) (term true) 4 := by
  refine ⟨?_,?_,?_,?_,?_,fun h => absurd h (by decide),fun h => absurd h (by decide),
    fun h => absurd h (by decide)⟩
  · exact ⟨fun _ _ => Iff.rfl,fun _ _ => rfl,fun _ _ _ h => h,fun _ _ _ h => h,
      fun _ _ _ h => h,fun _ _ _ h => h⟩
  · exact fun _ => ⟨fun _ => Iff.rfl,fun _ => Iff.rfl⟩
  · exact fun _ _ _ => Iff.rfl
  · exact fun _ => ⟨fun _ _ => Iff.rfl,fun _ => Iff.rfl,fun _ => Iff.rfl,fun _ => Iff.rfl⟩
  · intro _
    apply B052.stage_four_of_psi
    intro p
    exact ⟨fun _ => psi_all true _,fun _ => psi_all false _⟩

/- StageFive.domain would induce an actual equivalence on assigned
   material subtypes; no restriction to the identity comparison. -/
theorem five_empty : I ℝ (term false) (term true) 5 = ∅ := by
  ext θ
  constructor
  · intro h
    change Requirements ℝ (term false) (term true) θ 5 at h
    have hk : θ.index.kind () = () := Subsingleton.elim _ _
    have hd (a : Material) : a ∈ assignmentDomain (base false) () ↔
        θ.index.mat a ∈ assignmentDomain (base true) () := by
      simpa only [hk] using (h.five (by decide)).domain () a
    let f : Dom false → Dom true := fun a => ⟨θ.index.mat a.val,(hd a.val).mp a.property⟩
    have hf : Function.Bijective f := by
      constructor
      · intro a b he
        exact Subtype.ext (θ.index.mat.injective (congrArg Subtype.val he))
      · intro b
        obtain ⟨a,ha⟩ := θ.index.mat.surjective b.val
        have hmem : a ∈ assignmentDomain (base false) () :=
          (hd a).mpr (ha.symm ▸ b.property)
        exact ⟨⟨a,hmem⟩,Subtype.ext ha⟩
    have hc := Nat.card_congr (Equiv.ofBijective f hf)
    rw [domain_counts.1,domain_counts.2] at hc
    norm_num at hc
  · intro h
    exact False.elim h

theorem first_branch_five : FirstBranch ℝ (term false) (term true) 5 := by
  refine ⟨five_empty,?_⟩
  intro j hj he
  have hj4 : j ≤ (4 : Fin 8) := by omega
  have hmem := nested ℝ (term false) (term true) j 4 hj4 identity_in_four
  rw [he] at hmem
  exact hmem

theorem not_strict : ¬ StrictIso ℝ (input false) (input true) (term false) (term true) := by
  apply B08.channel_cardinality_obstruction
  rw [admitted_counts.1,admitted_counts.2]
  decide


/- Actual indexed full family, from the admissible roles of the configuration. -/
def localRoles (g : Bool) (i : Idx) : Finset Role :=
  Finset.univ.filter (allowed g i)

def localEmbedding (g : Bool) (i : Idx) :
    {r // r ∈ localRoles g i} ↪ Admitted (input g).input.anchored.base where
  toFun r := admittedMap g ⟨(i,r.val),(Finset.mem_filter.mp r.property).2⟩
  inj' := by
    intro r s h
    exact Subtype.ext (congrArg (fun c : Admitted (input g).input.anchored.base => c.val.role) h)

def family (g : Bool) (i : Idx) : Finset (Admitted (input g).input.anchored.base) :=
  (localRoles g i).attach.map (localEmbedding g i)

theorem family_exact (g : Bool) (i : Idx) (c : Admitted (input g).input.anchored.base) :
    c ∈ family g i ↔ c.val.config = i := by
  constructor
  · intro h
    obtain ⟨r,_,hr⟩ := Finset.mem_map.mp h
    exact (congrArg (fun d : Admitted (input g).input.anchored.base => d.val.config) hr).symm
  · intro hc
    obtain ⟨ir,hir⟩ := (admitted_bijective g).2 c
    have hi : ir.val.1 = i :=
      (congrArg (fun d : Admitted (input g).input.anchored.base => d.val.config) hir).trans hc
    have ha : allowed g i ir.val.2 := hi ▸ ir.property
    let r : {r // r ∈ localRoles g i} := ⟨ir.val.2, Finset.mem_filter.mpr ⟨Finset.mem_univ _,ha⟩⟩
    refine Finset.mem_map.mpr ⟨r,Finset.mem_attach _ _,?_⟩
    rw [← hir]
    apply Subtype.ext
    change candidate g i ir.val.2 = candidate g ir.val.1 ir.val.2
    rw [hi]

theorem family_sum (g : Bool) (i : Idx) :
    Formation.compose (base g) (term g) (family g i) =
      (localRoles g i).sum (qVal g i) := by
  classical
  unfold Formation.compose family
  calc
    _ = (localRoles g i).attach.sum (fun r => term g (localEmbedding g i r)) := by
      first
      | exact Finset.sum_map _ _ _
      | exact Finset.sum_map _ _
      | simp only [Finset.sum_map]
    _ = _ := by
      change (localRoles g i).attach.sum (fun r => qVal g i r.val) =
        (localRoles g i).sum (qVal g i)
      first
      | exact Finset.sum_attach _ _
      | exact (Finset.sum_attach _ _).symm
      | rw [Finset.sum_attach]

theorem role_set_G (i : Idx) : localRoles true i = {0,1,2} := by
  ext r
  fin_cases r <;> simp [localRoles,allowed]

theorem role_set_H (i : Idx) :
    localRoles false i =
      if i.val < 125 then {0,1,2}
      else if i.val < 187 then {1}
      else if i.val < 506 then {0}
      else {0,1} := by
  by_cases h1 : i.val < 125
  · ext r
    fin_cases r <;> simp [localRoles,allowed,h1]
  · have h1' : 125 ≤ i.val := by omega
    by_cases h2 : i.val < 187
    · have hn3 : ¬ 187 ≤ i.val := by omega
      have hn4 : ¬ 506 ≤ i.val := by omega
      ext r
      fin_cases r <;> simp [localRoles,allowed,h1,h1',h2,hn3,hn4]
    · have h2' : 187 ≤ i.val := by omega
      by_cases h3 : i.val < 506
      · have hn4 : ¬ 506 ≤ i.val := by omega
        ext r
        fin_cases r <;> simp [localRoles,allowed,h1,h1',h2,h2',h3,hn4]
      · have h3' : 506 ≤ i.val := by omega
        ext r
        fin_cases r <;> simp [localRoles,allowed,h1,h1',h2,h2',h3,h3']

theorem three_role_sum :
    ({0,1,2} : Finset Role).sum (fun r => if r = 2 then (-2 : ℝ) else 1) = 0 := by
  have h0 : (0 : Role) ∉ ({1,2} : Finset Role) := by decide
  have h1 : (1 : Role) ∉ ({2} : Finset Role) := by decide
  rw [Finset.sum_insert h0,Finset.sum_insert h1,Finset.sum_singleton]
  have hn0 : (0 : Role) ≠ 2 := by decide
  have hn1 : (1 : Role) ≠ 2 := by decide
  norm_num [hn0,hn1]

theorem composite_G (i : Idx) : Formation.compose (base true) (term true) (family true i) = 0 := by
  rw [family_sum,role_set_G]
  simpa [qVal] using three_role_sum

theorem composite_H (i : Idx) : Formation.compose (base false) (term false) (family false i) =
    if i.val < 252 then 0 else if i.val < 506 then 1 else 2 := by
  rw [family_sum,role_set_H]
  by_cases h1 : i.val < 125
  · have h4 : i.val < 252 := by omega
    simpa [h1,h4,qVal] using three_role_sum
  · by_cases h2 : i.val < 187
    · have h4 : i.val < 252 := by omega
      norm_num [h1,h2,h4,qVal,Finset.sum_insert]
    · by_cases h3 : i.val < 506
      · by_cases h4 : i.val < 252 <;> norm_num [h1,h2,h3,h4,qVal,Finset.sum_insert]
      · have h4 : ¬ i.val < 252 := by omega
        norm_num [h1,h2,h3,h4,qVal,Finset.sum_insert]

theorem role_agree_iff (i : Idx) : localRoles false i = localRoles true i ↔ i.val < 125 := by
  rw [role_set_H,role_set_G]
  by_cases h1 : i.val < 125
  · simp [h1]
  · by_cases h2 : i.val < 187
    · simp only [h1,h2,if_false,if_true]
      constructor
      · intro h
        have hm : (2 : Role) ∈ ({0,1,2} : Finset Role) := by decide
        rw [← h] at hm
        exact False.elim ((by decide : (2 : Role) ∉ ({1} : Finset Role)) hm)
      · exact fun hn => False.elim hn
    · by_cases h3 : i.val < 506
      · simp only [h1,h2,h3,if_false,if_true]
        constructor
        · intro h
          have hm : (2 : Role) ∈ ({0,1,2} : Finset Role) := by decide
          rw [← h] at hm
          exact False.elim ((by decide : (2 : Role) ∉ ({0} : Finset Role)) hm)
        · exact fun hn => False.elim hn
      · simp only [h1,h2,h3,if_false]
        constructor
        · intro h
          have hm : (2 : Role) ∈ ({0,1,2} : Finset Role) := by decide
          rw [← h] at hm
          exact False.elim ((by decide : (2 : Role) ∉ ({0,1} : Finset Role)) hm)
        · exact fun hn => False.elim hn

theorem vertical_only_iff (i : Idx) : (1 : Role) ∈ localRoles false i ∧
    (0 : Role) ∉ localRoles false i ↔ 125 ≤ i.val ∧ i.val < 187 := by
  rw [role_set_H]
  by_cases h1 : i.val < 125
  · have h1' : ¬ 125 ≤ i.val := by omega
    simp [h1,h1']
  · have h1' : 125 ≤ i.val := by omega
    by_cases h2 : i.val < 187
    · simp [h1,h1',h2]
    · by_cases h3 : i.val < 506 <;> simp [h1,h1',h2,h3]

theorem mismatch_coincidence_iff (i : Idx) :
    (localRoles false i ≠ localRoles true i ∧
      Formation.compose (base false) (term false) (family false i) =
      Formation.compose (base true) (term true) (family true i)) ↔
    125 ≤ i.val ∧ i.val < 252 := by
  rw [ne_eq,role_agree_iff,composite_H,composite_G]
  by_cases h : i.val < 252
  · simp [h]
  · by_cases hj : i.val < 506 <;> norm_num [h,hj]

theorem card_of_iff (p q : Idx → Prop) [DecidablePred q] (h : ∀ i, p i ↔ q i) :
    Nat.card {i : Idx // p i} = Fintype.card {i : Idx // q i} := by
  let e : {i : Idx // p i} ≃ {i : Idx // q i} :=
    ⟨fun i => ⟨i.val,(h i.val).mp i.property⟩,
     fun i => ⟨i.val,(h i.val).mpr i.property⟩,
     fun _ => Subtype.ext rfl,fun _ => Subtype.ext rfl⟩
  rw [Nat.card_congr e,Nat.card_eq_fintype_card]

theorem mismatch_count : Nat.card {i : Idx // localRoles false i ≠ localRoles true i} = 387 := by
  calc
    Nat.card _ = Fintype.card {i : Idx // 125 ≤ i.val} := card_of_iff _ _ (fun i => by
      rw [ne_eq,role_agree_iff]; omega)
    _ = 387 := by decide

theorem vertical_only_count : Nat.card {i : Idx // (1 : Role) ∈ localRoles false i ∧
    (0 : Role) ∉ localRoles false i} = 62 := by
  calc
    Nat.card _ = Fintype.card {i : Idx // 125 ≤ i.val ∧ i.val < 187} :=
      card_of_iff _ _ vertical_only_iff
    _ = 62 := by decide

theorem mismatch_coincidence_count :
    Nat.card {i : Idx // localRoles false i ≠ localRoles true i ∧
      Formation.compose (base false) (term false) (family false i) =
      Formation.compose (base true) (term true) (family true i)} = 127 := by
  calc
    Nat.card _ = Fintype.card {i : Idx // 125 ≤ i.val ∧ i.val < 252} :=
      card_of_iff _ _ mismatch_coincidence_iff
    _ = 127 := by decide

end
end DSDFormal.Formation.B09Grid
