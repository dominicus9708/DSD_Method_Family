import DSDFormal.FormationB10D

/- B10.2: total equality of the *actual B12 stage records* in Thm 6.17(i),
   not merely equality of the newly introduced closure fields. The earlier
   record equality supplies the entire retained prefix, including the
   dependent header. No cross-carrier relabelling or ZFC set-code claim. -/
namespace DSDFormal.Formation.B102

universe u v
noncomputable section
open Classical L01 L02 B02 B12 B10D

variable {S : Type u} {Sig : MaterialSignature.{u}}
variable {𝕜 : Type u} [Field 𝕜]

/-- Congruence for a projection whose result type depends on the record. -/
theorem record_congr_heq {k : ℕ} {β : Record S Sig 𝕜 k → Sort v}
    (f : (r : Record S Sig 𝕜 k) → β r)
    {x y : Record S Sig 𝕜 k} (h : x = y) :
    HEq (f x) (f y) := by
  cases h
  rfl

/-- Equality of the retained prefix and the last dependent field determines
    the whole successor record. -/
theorem record_succ_eq {k : ℕ} (x y : Record S Sig 𝕜 (k+1))
    (hpre : reduce (Nat.le_succ k) x = reduce (Nat.le_succ k) y)
    (hlast : HEq (x.2 (Fin.last (k+1))) (y.2 (Fin.last (k+1)))) :
    x = y := by
  rcases x with ⟨C, f⟩
  rcases y with ⟨D, g⟩
  have hc : C = D := congrArg (fun r : Record S Sig 𝕜 k => r.1) hpre
  subst D
  have hp : B03.reduce (Fields C 𝕜) (Nat.le_succ k) f =
      B03.reduce (Fields C 𝕜) (Nat.le_succ k) g :=
    eq_of_heq (record_congr_heq (fun r : Record S Sig 𝕜 k => r.2) hpre)
  have he : f = g := by
    funext i
    by_cases hi : i.val < k+1
    · let j : Fin (k+1) := ⟨i.val, hi⟩
      have hj := congrFun hp j
      exact hj
    · have hj : i = Fin.last (k+1) := Fin.ext (by
        change i.val = k+1
        omega)
      subst i
      exact eq_of_heq hlast
  subst g
  rfl

/-- The five Stage-4 fields suffice for heterogeneous equality of the last
    field when the two headers agree. -/
theorem config_field_heq {C D : Core S Sig} (hc : C = D)
    (x : ULift.{u+1} (ConfigClosure C)) (y : ULift.{u+1} (ConfigClosure D))
    (h1 : HEq x.down.psi y.down.psi)
    (h2 : HEq x.down.activeStar y.down.activeStar)
    (h3 : HEq x.down.desc y.down.desc)
    (h4 : HEq x.down.cfgClass y.down.cfgClass)
    (h5 : HEq x.down.activeUnion y.down.activeUnion) : HEq x y := by
  subst D
  rcases x with ⟨⟨p,a,d,c,m⟩⟩
  rcases y with ⟨⟨p',a',d',c',m'⟩⟩
  have e1 : p = p' := eq_of_heq h1
  have e2 : a = a' := eq_of_heq h2
  have e3 : d = d' := eq_of_heq h3
  have e4 : c = c' := eq_of_heq h4
  have e5 : m = m' := eq_of_heq h5
  subst p'
  subst a'
  subst d'
  subst c'
  subst m'
  rfl

/-- The Stage-6 role and three derived channel fields determine its last
    field with equal headers. -/
theorem channel_field_heq {C D : Core S Sig} (hc : C = D)
    (x : ULift.{u+1} (ChannelRecord C)) (y : ULift.{u+1} (ChannelRecord D))
    (h1 : HEq x.down.role y.down.role)
    (h2 : HEq x.down.universeSet y.down.universeSet)
    (h3 : HEq x.down.channelPred y.down.channelPred)
    (h4 : HEq x.down.channels y.down.channels) : HEq x y := by
  subst D
  rcases x with ⟨⟨r,s,p,c⟩⟩
  rcases y with ⟨⟨r',s',p',c'⟩⟩
  have e1 : r = r' := eq_of_heq h1
  have e2 : s = s' := eq_of_heq h2
  have e3 : p = p' := eq_of_heq h3
  have e4 : c = c' := eq_of_heq h4
  subst r'
  subst s'
  subst p'
  subst c'
  rfl

/-- For terms, equality of supplied W and its actual algebraic structures
    is essential, in addition to the partial maps and family domain. -/
theorem term_field_heq {C D : Core S Sig} (hc : C = D)
    (x : TermRecord C 𝕜) (y : TermRecord D 𝕜)
    (hW : x.W = y.W)
    (hadd : HEq x.addW y.addW) (hmod : HEq x.moduleW y.moduleW)
    (ht : HEq x.term y.term) (hf : HEq x.families y.families)
    (hs : HEq x.composite y.composite) : HEq x y := by
  subst D
  rcases x with @⟨W,a,m,t,f,s⟩
  rcases y with @⟨W',a',m',t',f',s'⟩
  change W = W' at hW
  subst W'
  have ea : a = a' := eq_of_heq hadd
  subst a'
  have em : m = m' := eq_of_heq hmod
  subst m'
  have et : t = t' := eq_of_heq ht
  have ef : f = f' := eq_of_heq hf
  have es : s = s' := eq_of_heq hs
  subst t'
  subst f'
  subst s'
  rfl

section Actual
variable {E M P K R : Type u} {V : K → Type u}
variable (A B : FixedInput E M P K R S V Sig)
variable {W W' : Type u} [AddCommGroup W] [Module 𝕜 W]
  [AddCommGroup W'] [Module 𝕜 W']
variable {T : Admitted A.input.anchored.base → W}
  {T' : Admitted B.input.anchored.base → W'}

/-- Recover the primitive premises used by the B10D Stage-4 proof from
    equality of the *actual* full-model Stage-3 records. Includes exprAdm
    for subsequent recovery of the complete premodel. -/
theorem stage_three_inputs (X : FullExpansion A.input T)
    (Y : FullExpansion B.input T')
    (h : truncation (𝕜 := 𝕜) A X 3 = truncation (𝕜 := 𝕜) B Y 3) :
    A.input.anchored.base.exprAdm = B.input.anchored.base.exprAdm ∧
      AgreeThree A.input.anchored.base B.input.anchored.base := by
  have ha : (A.input.anchored.base.exprAdm, A.input.anchored.base.exprDes) =
      (B.input.anchored.base.exprAdm, B.input.anchored.base.exprDes) :=
    eq_of_heq (record_congr_heq
      (fun r : Record S Sig 𝕜 3 => (r.2 ⟨1, by decide⟩).down) h)
  have hr : A.input.anchored.base.restriction = B.input.anchored.base.restriction :=
    eq_of_heq (record_congr_heq
      (fun r : Record S Sig 𝕜 3 => (r.2 ⟨2, by decide⟩).down) h)
  have h3 : (A.input.anchored.base.realization, A.input.anchored.base.cfgAdm,
      A.input.anchored.base.coherent, A.input.anchored.base.boundary) =
      (B.input.anchored.base.realization, B.input.anchored.base.cfgAdm,
      B.input.anchored.base.coherent, B.input.anchored.base.boundary) :=
    eq_of_heq (record_congr_heq
      (fun r : Record S Sig 𝕜 3 => (r.2 ⟨3, by decide⟩).down) h)
  have hact : A.input.anchored.base.active = B.input.anchored.base.active :=
    eq_of_heq (record_congr_heq (fun r : Record S Sig 𝕜 3 => r.1.active) h)
  exact ⟨congrArg Prod.fst ha, ⟨congrArg Prod.snd ha, hr,
    congrArg Prod.fst h3, congrArg (fun x => x.2.1) h3,
    congrArg (fun x => x.2.2.1) h3, congrArg (fun x => x.2.2.2) h3, hact⟩⟩

/-- First clause of Thm 6.17(i): no additional primitive assumptions. -/
theorem stage_four_record_eq (X : FullExpansion A.input T)
    (Y : FullExpansion B.input T')
    (h : truncation (𝕜 := 𝕜) A X 3 = truncation (𝕜 := 𝕜) B Y 3) :
    truncation (𝕜 := 𝕜) A X 4 = truncation (𝕜 := 𝕜) B Y 4 := by
  have hc : fullCore A = fullCore B :=
    congrArg (fun r : Record S Sig 𝕜 3 => r.1) h
  have hd := stage_four_determined (𝕜 := 𝕜) A B X Y (stage_three_inputs A B X Y h).2
  refine record_succ_eq (k := 3) (truncation (𝕜 := 𝕜) A X 4)
    (truncation (𝕜 := 𝕜) B Y 4) ?_ ?_
  · simpa only [full_reduce_truncation] using h
  · exact config_field_heq hc (fullFields (𝕜 := 𝕜) A X 4)
      (fullFields (𝕜 := 𝕜) B Y 4) (heq_of_eq hd.1) (heq_of_eq hd.2.1)
      (heq_of_eq hd.2.2.1) (heq_of_eq hd.2.2.2.1) (heq_of_eq hd.2.2.2.2)

/-- Recover the supplied assignment from equality of the full Stage-5 records. -/
theorem stage_five_assignment_eq (X : FullExpansion A.input T)
    (Y : FullExpansion B.input T')
    (h : truncation (𝕜 := 𝕜) A X 5 = truncation (𝕜 := 𝕜) B Y 5) :
    A.input.anchored.base.assignment = B.input.anchored.base.assignment :=
  eq_of_heq (record_congr_heq
    (fun r : Record S Sig 𝕜 5 => (r.2 ⟨5, by decide⟩).down.assignment) h)

/-- Second clause of Thm 6.17(i): prefix plus the supplied role relation. -/
theorem stage_six_record_eq (X : FullExpansion A.input T)
    (Y : FullExpansion B.input T')
    (h : truncation (𝕜 := 𝕜) A X 5 = truncation (𝕜 := 𝕜) B Y 5)
    (hr : A.input.anchored.base.role = B.input.anchored.base.role) :
    truncation (𝕜 := 𝕜) A X 6 = truncation (𝕜 := 𝕜) B Y 6 := by
  have hc : fullCore A = fullCore B :=
    congrArg (fun r : Record S Sig 𝕜 5 => r.1) h
  have h3 : truncation (𝕜 := 𝕜) A X 3 = truncation (𝕜 := 𝕜) B Y 3 :=
    congrArg (reduce (by decide : 3 ≤ 5)) h
  have hd := stage_six_determined (𝕜 := 𝕜) A B X Y (stage_three_inputs A B X Y h3).2
    (stage_five_assignment_eq A B X Y h) hr
  refine record_succ_eq (k := 5) (truncation (𝕜 := 𝕜) A X 6)
    (truncation (𝕜 := 𝕜) B Y 6) ?_ ?_
  · simpa only [full_reduce_truncation] using h
  · exact channel_field_heq hc (fullFields (𝕜 := 𝕜) A X 6)
      (fullFields (𝕜 := 𝕜) B Y 6) (heq_of_eq hd.1) (heq_of_eq hd.2.1)
      (heq_of_eq hd.2.2.1) (heq_of_eq hd.2.2.2)

end Actual

/-- All ten primitive premodel components determine the premodel itself. -/
theorem premodel_eq_of_inputs {E M P K R : Type u} {V : K → Type u}
    {D D' : Formation.Premodel E M P K R V}
    (ha : D.exprAdm = D'.exprAdm) (h : AgreeThree D D')
    (hq : D.assignment = D'.assignment) (hr : D.role = D'.role) : D = D' := by
  rcases D with ⟨a,d,r,z,p,c,b,m,q,e⟩
  rcases D' with ⟨a',d',r',z',p',c',b',m',q',e'⟩
  rcases h with ⟨hd,hh,hz,hp,hc,hb,hm⟩
  change a = a' at ha
  change d = d' at hd
  change r = r' at hh
  change z = z' at hz
  change p = p' at hp
  change c = c' at hc
  change b = b' at hb
  change m = m' at hm
  change q = q' at hq
  change e = e' at hr
  subst_vars
  all_goals rfl

section Final
variable {E M P K R : Type u} {V : K → Type u}
variable (A B : FixedInput E M P K R S V Sig)
variable {W : Type u} [AddCommGroup W] [Module 𝕜 W]

/-- Third clause of Thm 6.17(i): equal Stage 6, common W and module,
    and the common admitted-channel term implemented by restriction of J. -/
theorem stage_seven_record_eq (J : Formation.Channel P M K R V → W)
    (X : FullExpansion A.input (fun c => J c.val))
    (Y : FullExpansion B.input (fun c => J c.val))
    (h : truncation (𝕜 := 𝕜) A X 6 = truncation (𝕜 := 𝕜) B Y 6) :
    truncation (𝕜 := 𝕜) A X 7 = truncation (𝕜 := 𝕜) B Y 7 := by
  have hc : fullCore A = fullCore B :=
    congrArg (fun r : Record S Sig 𝕜 6 => r.1) h
  have h3 : truncation (𝕜 := 𝕜) A X 3 = truncation (𝕜 := 𝕜) B Y 3 :=
    congrArg (reduce (by decide : 3 ≤ 6)) h
  have h5 : truncation (𝕜 := 𝕜) A X 5 = truncation (𝕜 := 𝕜) B Y 5 :=
    congrArg (reduce (by decide : 5 ≤ 6)) h
  have hp := stage_three_inputs A B X Y h3
  have hr : A.input.anchored.base.role = B.input.anchored.base.role :=
    eq_of_heq (record_congr_heq
      (fun r : Record S Sig 𝕜 6 => (r.2 ⟨6, by decide⟩).down.role) h)
  have hb := premodel_eq_of_inputs hp.1 hp.2 (stage_five_assignment_eq A B X Y h5) hr
  have hd := stage_seven_determined (𝕜 := 𝕜) A B J X Y hb
  refine record_succ_eq (k := 6) (truncation (𝕜 := 𝕜) A X 7)
    (truncation (𝕜 := 𝕜) B Y 7) ?_ ?_
  · simpa only [full_reduce_truncation] using h
  · exact term_field_heq hc (fullFields (𝕜 := 𝕜) A X 7)
      (fullFields (𝕜 := 𝕜) B Y 7) rfl HEq.rfl HEq.rfl
      (heq_of_eq hd.1) (heq_of_eq hd.2.1) (heq_of_eq hd.2.2)

end Final
end
end DSDFormal.Formation.B102
