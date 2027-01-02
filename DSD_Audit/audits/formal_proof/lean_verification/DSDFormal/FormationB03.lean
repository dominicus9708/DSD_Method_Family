import DSDFormal.FormationB04

/- B03 (Claude draft): concrete and typed-record items of FAS V2.
   (a) Countermodel 4.9 (admission is not sufficient), with the identity
       restriction required by Axiom II and an actual closure expansion.
   (b) Prop 2.5 (formation-reduction laws) as coordinate erasure on typed
       ordered records, instantiated by the stage data of an actual
       FixedInput. The erasure lemmas are definitional.
   (c) Cor 7.4 (arbitrarily large finite formation types): for every n ≥ 1
       a formation-finite full model with |M| = n; models with different n
       are not strictly isomorphic (B04.StrictIso). Arbitrary seed data
       (Thm 7.3) is NOT claimed.
   (d) A full-model branching witness with b(L,M) = 7: identical through
       Stage 6, different only in the supplied terms (1,1) versus (1,2).
       Not part of V2; candidate witness only.
   Typed same-universe fragment; ZFC coding OPEN. -/
namespace DSDFormal.Formation.B03

noncomputable section
open L01 L02 B02 B023 B05 B04

/- ---------- (a) Countermodel 4.9 ---------- -/

def cmV : Empty → Type := fun k => Empty.elim k

def cmBase : Formation.Premodel Unit Empty Empty Empty Empty cmV where
  exprAdm := fun _ => True
  exprDes := fun _ => False
  restriction := fun x y => x = y
  realization := fun _ p => Empty.elim p
  cfgAdm := fun p => Empty.elim p
  coherent := fun p => Empty.elim p
  boundary := fun p => Empty.elim p
  active := fun p _ => Empty.elim p
  assignment := fun k => Empty.elim k
  role := fun p _ _ _ => Empty.elim p

def cmRecords : MaterialInterpretation emptySignature Empty where
  relation := fun r => nomatch r
  annotation := fun i => nomatch i

def cmAnchored : AnchoredPremodel Unit Empty Empty Empty Empty Unit cmV where
  base := cmBase
  signature := emptySignature
  records := cmRecords
  exprAnchor := fun _ a => Empty.elim a
  cfgAnchor := fun p _ => Empty.elim p
  active_exact := fun p _ => Empty.elim p
  zero := fun k => Empty.elim k

def cmInput : PrimitiveInput Unit Empty Empty Empty Empty Unit cmV where
  anchored := cmAnchored
  sizes := fun k => Empty.elim k

theorem cm_core : primitiveCore cmAnchored := by
  refine ⟨?_,⟨?_,?_,?_⟩,?_,?_⟩
  · intro _ h; exact False.elim h
  · intro _ _ _
    funext a
    exact Empty.elim a
  · intro _ _ _; trivial
  · intro _ _; rfl
  · intro _ p; exact Empty.elim p
  · intro k; exact Empty.elim k

/- Countermodel 4.9: Axiom I holds (indeed the whole primitive core, with the
   identity restriction Res(x,x)), a unique closure expansion exists, and
   AdmE(x) does not imply DesE(x). -/
theorem countermodel_4_9 {W : Type} [AddCommMonoid W]
    (T : Admitted cmAnchored.base → W) :
    primitiveCore cmAnchored ∧ Nonempty (FullExpansion cmInput T) ∧
      cmBase.restriction () () ∧ cmBase.exprAdm () ∧ ¬ cmBase.exprDes () ∧
      ¬ (∀ x, cmBase.exprAdm x → cmBase.exprDes x) :=
  ⟨cm_core,(primitive_reduct_exact cmInput T).mpr cm_core,rfl,trivial,id,
    fun h => h () trivial⟩

/- ---------- (b) Prop 2.5: typed ordered records and coordinate erasure ---------- -/

section Truncation

universe w
variable (D : ℕ → Type w)

/- A Stage-k record keeps the coordinates first recorded at stages 0..k. -/
def Rec (k : ℕ) : Type w := (n : Fin (k + 1)) → D n.val

/- π_{j,i}: erase the coordinates first recorded after stage i. -/
def reduce {i j : ℕ} (h : i ≤ j) (x : Rec D j) : Rec D i :=
  fun n => x (Fin.castLE (Nat.succ_le_succ h) n)

def truncate (full : (n : ℕ) → D n) (k : ℕ) : Rec D k := fun n => full n.val

theorem reduce_refl (k : ℕ) (x : Rec D k) : reduce D (le_refl k) x = x := rfl

theorem reduce_comp {i j k : ℕ} (hij : i ≤ j) (hjk : j ≤ k) (x : Rec D k) :
    reduce D hij (reduce D hjk x) = reduce D (hij.trans hjk) x := rfl

theorem reduce_truncate (full : (n : ℕ) → D n) {i j : ℕ} (h : i ≤ j) :
    reduce D h (truncate D full j) = truncate D full i := rfl

/- Erasure keeps exactly the earlier coordinates. -/
theorem reduce_apply {i j : ℕ} (h : i ≤ j) (x : Rec D j) (n : Fin (i + 1)) :
    reduce D h x n = x (Fin.castLE (Nat.succ_le_succ h) n) := rfl

end Truncation

section StageRecords

universe u
variable {E M P K R S : Type u} {V : K → Type u} {Sig : MaterialSignature.{u}}

/- The coordinate types of V2 Def 2.4 for a fixed typed carrier choice.
   Stage 0 stores records, anchors and the pointed zeros; Stage 5 stores the
   negligible-size data together with assignment; Stage 7 stores the supplied
   term function on candidates (undefined off the admitted channels). -/
def StageData (E M P K R S : Type u) (V : K → Type u) (Sig : MaterialSignature.{u})
    (W : Type u) : ℕ → Type u
  | 0 => MaterialInterpretation Sig M × (E → M → Option S) × (P → M → Option S) ×
      ((k : K) → V k)
  | 1 => (E → Prop) × (E → Prop)
  | 2 => E → E → Prop
  | 3 => (E → P → Prop) × (P → Prop) × (P → Prop) × (P → Prop)
  | 4 => (P → Prop) × (M → Prop) × (P → M → Prop)
  | 5 => ((k : K) → M → Option (V k)) × (K → Prop)
  | 6 => (P → M → K → R → Prop) × (Formation.Channel P M K R V → Prop)
  | 7 => Formation.Channel P M K R V → Option W
  | _ + 8 => PUnit

def fullRecord (A : FixedInput E M P K R S V Sig) {W : Type u}
    (T : Admitted A.input.anchored.base → W) :
    (n : ℕ) → StageData E M P K R S V Sig W n
  | 0 => (A.records,A.input.anchored.exprAnchor,A.input.anchored.cfgAnchor,
      A.input.anchored.zero)
  | 1 => (A.input.anchored.base.exprAdm,A.input.anchored.base.exprDes)
  | 2 => A.input.anchored.base.restriction
  | 3 => (A.input.anchored.base.realization,A.input.anchored.base.cfgAdm,
      A.input.anchored.base.coherent,A.input.anchored.base.boundary)
  | 4 => (Formation.psi A.input.anchored.base,Formation.activeUnion A.input.anchored.base,
      A.input.anchored.base.active)
  | 5 => (A.input.anchored.base.assignment,fun k => A.input.sizes k ≠ none)
  | 6 => (A.input.anchored.base.role,Formation.admitted A.input.anchored.base)
  | 7 => by
      classical
      exact fun c => if hc : Formation.admitted A.input.anchored.base c then some (T ⟨c,hc⟩)
        else none
  | _ + 8 => PUnit.unit

/- Prop 2.5 for the stage records of an actual FixedInput: for all
   i ≤ j ≤ 7, π_{j,i}(F^{≤j}) = F^{≤i}; π_{k,k} = id; π_{j,i} ∘ π_{k,j} = π_{k,i}. -/
theorem prop_2_5 (A : FixedInput E M P K R S V Sig) {W : Type u}
    (T : Admitted A.input.anchored.base → W) {i j k : ℕ}
    (hij : i ≤ j) (hjk : j ≤ k) :
    reduce (StageData E M P K R S V Sig W) (le_refl k)
        (truncate _ (fullRecord A T) k) = truncate _ (fullRecord A T) k ∧
      (∀ x : Rec (StageData E M P K R S V Sig W) k,
        reduce _ hij (reduce _ hjk x) = reduce _ (hij.trans hjk) x) ∧
      reduce _ hij (truncate _ (fullRecord A T) j) = truncate _ (fullRecord A T) i :=
  ⟨rfl,fun _ => rfl,rfl⟩

end StageRecords

/- ---------- (c) Cor 7.4 ---------- -/

def nV : Empty → Type := fun k => Empty.elim k

def nBase (n : ℕ) : Formation.Premodel Unit (Fin n) Unit Empty Empty nV where
  exprAdm := fun _ => True
  exprDes := fun _ => True
  restriction := fun _ _ => True
  realization := fun _ _ => True
  cfgAdm := fun _ => True
  coherent := fun _ => True
  boundary := fun _ => True
  active := fun _ _ => True
  assignment := fun k => Empty.elim k
  role := fun _ _ k _ => Empty.elim k

def nRecords (n : ℕ) : MaterialInterpretation emptySignature (Fin n) where
  relation := fun r => nomatch r
  annotation := fun i => nomatch i

def nAnchored (n : ℕ) : AnchoredPremodel Unit (Fin n) Unit Empty Empty Unit nV where
  base := nBase n
  signature := emptySignature
  records := nRecords n
  exprAnchor := fun _ _ => some ()
  cfgAnchor := fun _ _ => some ()
  active_exact := fun _ _ => ⟨fun _ => ⟨(),rfl⟩,fun _ => trivial⟩
  zero := fun k => Empty.elim k

def nInput (n : ℕ) : FixedInput Unit (Fin n) Unit Empty Empty Unit nV emptySignature where
  input := { anchored := nAnchored n, sizes := fun k => Empty.elim k }
  signature_eq := rfl

theorem const_preserves {M0 : Type} : AnchorPreserves (fun _ : M0 => some ())
    (fun _ : M0 => some ()) := by
  funext a
  rfl

theorem n_core (n : ℕ) : primitiveCore (nAnchored n) :=
  ⟨fun _ _ => trivial,⟨fun _ _ _ => const_preserves,fun _ _ _ => trivial,
    fun _ _ => trivial⟩,fun _ _ _ => const_preserves,fun k => Empty.elim k⟩

/- Cor 7.4 (existence part): every n ≥ 1 has a formation-finite full model
   with exactly n material items. -/
theorem cor_7_4_exists (n : ℕ) (_hn : 1 ≤ n) {W : Type} [AddCommMonoid W]
    (T : Admitted (nAnchored n).base → W) :
    primitiveCore (nAnchored n) ∧ Nonempty (FullExpansion (nInput n).input T) ∧
      Fintype.card (Fin n) = n ∧ Finite Unit ∧ Finite (Admitted (nAnchored n).base) := by
  refine ⟨n_core n,(primitive_reduct_exact (nInput n).input T).mpr (n_core n),
    Fintype.card_fin n,inferInstance,?_⟩
  exact Finite.of_injective (fun c : Admitted (nAnchored n).base => c.val.kind)
    (fun c _ _ => Empty.elim c.val.kind)

/- Cor 7.4 (non-isomorphism part): different material cardinalities exclude
   any strict base-fixed formation isomorphism, for all term data. -/
theorem cor_7_4_pairwise (𝕜 : Type) [Field 𝕜] {n m : ℕ} (hnm : n ≠ m)
    {W W' : Type} [AddCommGroup W] [Module 𝕜 W] [AddCommGroup W'] [Module 𝕜 W']
    (T : Admitted (nInput n).input.anchored.base → W)
    (T' : Admitted (nInput m).input.anchored.base → W') :
    ¬ StrictIso 𝕜 (nInput n) (nInput m) T T' := by
  rintro ⟨f,_,_,_⟩
  exact hnm (by simpa using Fintype.card_congr f.mat)

/- ---------- (d) b = 7 full-model witness ---------- -/

def qV : Unit → Type := fun _ => ℝ

def qBase : Formation.Premodel Unit Unit Unit Unit Bool qV where
  exprAdm := fun _ => True
  exprDes := fun _ => True
  restriction := fun _ _ => True
  realization := fun _ _ => True
  cfgAdm := fun _ => True
  coherent := fun _ => True
  boundary := fun _ => True
  active := fun _ _ => True
  assignment := fun _ _ => some (1 : ℝ)
  role := fun _ _ _ _ => True

def qRecords : MaterialInterpretation emptySignature Unit where
  relation := fun r => nomatch r
  annotation := fun i => nomatch i

def qAnchored : AnchoredPremodel Unit Unit Unit Unit Bool Unit qV where
  base := qBase
  signature := emptySignature
  records := qRecords
  exprAnchor := fun _ _ => some ()
  cfgAnchor := fun _ _ => some ()
  active_exact := fun _ _ => ⟨fun _ => ⟨(),rfl⟩,fun _ => trivial⟩
  zero := fun _ => (0 : ℝ)

def qInput : FixedInput Unit Unit Unit Unit Bool Unit qV emptySignature where
  input := { anchored := qAnchored, sizes := fun _ => none }
  signature_eq := rfl

theorem q_core : primitiveCore qAnchored :=
  ⟨fun _ _ => trivial,⟨fun _ _ _ => const_preserves,fun _ _ _ => trivial,
    fun _ _ => trivial⟩,fun _ _ _ => const_preserves,
    fun _ _ _ _ => ⟨(),⟨(),(),trivial,trivial,trivial,trivial,trivial,trivial⟩,trivial⟩⟩

def chan (r : Bool) : Formation.Channel Unit Unit Unit Bool qV := ⟨(),(),(),(1 : ℝ),r⟩

theorem chan_admitted (r : Bool) : Formation.admitted qBase (chan r) :=
  ⟨⟨(),(),trivial,trivial,trivial,trivial,trivial,trivial⟩,trivial,rfl,trivial⟩

theorem admitted_exact (c : Formation.Channel Unit Unit Unit Bool qV)
    (hc : Formation.admitted qBase c) : c = chan c.role := by
  rcases c with ⟨p,a,k,v,r⟩
  cases p; cases a; cases k
  have hv : some (1 : ℝ) = some v := hc.2.2.1
  cases Option.some.inj hv
  rfl

/- Term data: L has terms (1,1), M has terms (1,2) on the two channels. -/
def termL : Admitted qInput.input.anchored.base → ℝ := fun _ => 1
def termM : Admitted qInput.input.anchored.base → ℝ := fun c => if c.val.role then 2 else 1

theorem q_full_models :
    Nonempty (FullExpansion qInput.input termL) ∧ Nonempty (FullExpansion qInput.input termM) :=
  ⟨(primitive_reduct_exact qInput.input termL).mpr q_core,
    (primitive_reduct_exact qInput.input termM).mpr q_core⟩

theorem q_admitted_two :
    Function.Bijective (fun r : Bool =>
      (⟨chan r,chan_admitted r⟩ : Admitted qInput.input.anchored.base)) := by
  constructor
  · intro r s h
    have := congrArg (fun c : Admitted qInput.input.anchored.base => c.val.role) h
    simpa [chan] using this
  · rintro ⟨c,hc⟩
    exact ⟨c.role,Subtype.ext (admitted_exact c hc).symm⟩

def idComparison : Comparison qInput qInput ℝ ℝ := ⟨rid,fun _ => rfl,id⟩

theorem identity_in_six : idComparison ∈ I ℝ termL termM 6 := by
  have h : StrictCoordinates qInput qInput rid := strict_refl
  exact ⟨stage_zero_of_strict h,fun _ => ⟨h.exprAdm,h.exprDes⟩,fun _ => h.restriction,
    fun _ => ⟨h.realization,h.cfgAdm,h.coherent,h.boundary⟩,fun _ => stage_four_of_strict h,
    fun _ => stage_five_of_strict h,fun _ => h.role,fun hn => absurd hn (by decide)⟩

theorem seven_empty : I ℝ termL termM 7 = ∅ := by
  ext θ
  constructor
  · intro hθ
    obtain ⟨h,J,_,hterm⟩ := (stage_seven_iff_strict ℝ termL termM θ).mp hθ
    obtain ⟨c1,h1⟩ := (admitted_bijective h).2 ⟨chan true,chan_admitted true⟩
    obtain ⟨c2,h2⟩ := (admitted_bijective h).2 ⟨chan false,chan_admitted false⟩
    have e1 := hterm c1
    have e2 := hterm c2
    rw [h1] at e1
    rw [h2] at e2
    simp only [termL,termM,chan,if_true] at e1 e2
    have : (2 : ℝ) = 1 := e1.symm.trans e2
    norm_num at this
  · intro hθ
    exact False.elim hθ

/- b(L,M) = 7: every earlier comparison set is nonempty, the Stage-7 set is
   empty. The obstruction uses only single-valuedness of the term map. -/
theorem first_branch_seven : FirstBranch ℝ termL termM 7 := by
  refine ⟨seven_empty,?_⟩
  intro j hj he
  have hj6 : j ≤ (6 : Fin 8) := by omega
  have hmem := nested ℝ termL termM j 6 hj6 identity_in_six
  rw [he] at hmem
  exact hmem

theorem not_strict_seven : ¬ StrictIso ℝ qInput qInput termL termM := by
  rw [iso_iff_stage_seven,seven_empty]
  exact Set.not_nonempty_empty

end
end DSDFormal.Formation.B03
