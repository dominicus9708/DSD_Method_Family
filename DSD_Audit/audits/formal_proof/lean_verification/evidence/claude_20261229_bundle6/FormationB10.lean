import DSDFormal.FormationB02

/- B10 — V2 §7.1 Thm 7.1 (existence of a full formation model) and
   §7.2 Thm 7.3 (standard finite-data realization), in the existing typed
   Lean interpretation (Premodel / PrimitiveInput / FullExpansion).
   Thm 7.1: arbitrary field 𝕜 and arbitrary support type S with an element;
   all formation sorts are singletons, V = {0}, Λ^δ = ∅, W = the zero
   𝕜-vector space and T = 0.
   Thm 7.3: arbitrary finite material type with arbitrary Sig-records,
   arbitrary anchor α, finite Λ and R, pointed V_λ, domains D_λ, maps q_λ,
   and a role seed R₀ satisfying the stated typing condition; expressions and
   configurations are indexed by Set M; W = 𝕜^(𝔠) (Finsupp) with T = basis.
   Not a ZFC set-code theorem (Cor 7.2 is handled separately, VP10/VP11). -/
namespace DSDFormal.Formation.B10

universe u
noncomputable section
open Classical L01 L02 B02

/-! ## Thm 7.1 -/
section Existence

/-- empty material-record signature in universe `u` -/
def emptySig : MaterialSignature.{u} where
  Rel := PEmpty
  RelArgs := fun r => PEmpty.elim r
  Ann := PEmpty
  AnnArgs := fun i => PEmpty.elim i
  AnnValue := fun i => PEmpty.elim i

def emptyRecords (M : Type u) : MaterialInterpretation emptySig.{u} M where
  relation := fun r => PEmpty.elim r
  annotation := fun i => PEmpty.elim i

abbrev One := PUnit.{u+1}

variable {S : Type u} (s : S)

/-- both anchors send the unique material item `a` to `s` -/
def oneAnchor : One.{u} → One.{u} → Option S := fun _ _ => some s

def oneBase : Formation.Premodel One.{u} One.{u} One.{u} One.{u} One.{u} (fun _ => One.{u}) where
  exprAdm := fun _ => True
  exprDes := fun _ => True
  restriction := fun _ _ => True
  realization := fun _ _ => True
  cfgAdm := fun _ => True
  coherent := fun _ => True
  boundary := fun _ => True
  active := fun p a => a ∈ anchorDomain (oneAnchor s p)
  assignment := fun _ _ => some PUnit.unit
  role := fun _ _ _ _ => True

def oneAnchored : AnchoredPremodel One.{u} One.{u} One.{u} One.{u} One.{u} S (fun _ => One.{u}) where
  base := oneBase s
  signature := emptySig
  records := emptyRecords One.{u}
  exprAnchor := oneAnchor s
  cfgAnchor := oneAnchor s
  active_exact := fun _ _ => Iff.rfl
  zero := fun _ => PUnit.unit

def oneInput : PrimitiveInput One.{u} One.{u} One.{u} One.{u} One.{u} S (fun _ => One.{u}) where
  anchored := oneAnchored s
  sizes := fun _ => none

def oneFixed : FixedInput One.{u} One.{u} One.{u} One.{u} One.{u} S (fun _ => One.{u}) emptySig where
  input := oneInput s
  signature_eq := rfl

theorem one_no_negligible (k : One.{u}) : (oneInput s).sizes k = none := rfl

theorem one_anchor_domain (x : One.{u}) : anchorDomain (oneAnchor s x) = Set.univ := by
  ext a
  exact ⟨fun _ => trivial, fun _ => ⟨s, rfl⟩⟩

theorem one_psi (p : One.{u}) : Formation.psi (oneBase s) p :=
  ⟨PUnit.unit, PUnit.unit, trivial, trivial, trivial, trivial, trivial, trivial⟩

theorem one_active_star (a : One.{u}) : Formation.activeUnion (oneBase s) a :=
  ⟨PUnit.unit, one_psi s _, ⟨s, rfl⟩⟩

theorem one_preserves (x y : One.{u}) : AnchorPreserves (oneAnchor s x) (oneAnchor s y) := by
  funext a
  rfl

theorem one_primitive_core : primitiveCore (oneAnchored s) :=
  ⟨fun _ _ => trivial,
   ⟨fun H h _ => one_preserves s H h, fun _ _ _ => trivial, fun _ _ => trivial⟩,
   fun h p _ => one_preserves s h p,
   fun _ a _ _ => one_active_star s a⟩

abbrev OneAdmitted := Admitted (oneBase s)

/-- the single channel c = (p,a,λ,0,ρ) -/
def oneChannel : Formation.Channel One.{u} One.{u} One.{u} One.{u} (fun _ => One.{u}) :=
  ⟨PUnit.unit, PUnit.unit, PUnit.unit, PUnit.unit, PUnit.unit⟩

theorem one_admitted_exact (x : Formation.Channel One.{u} One.{u} One.{u} One.{u} (fun _ => One.{u})) :
    Formation.admitted (oneBase s) x ↔ x = oneChannel :=
  ⟨fun _ => rfl, fun h => h ▸ ⟨one_psi s _, ⟨s, rfl⟩, rfl, trivial⟩⟩

def oneSeed : OneAdmitted s := ⟨oneChannel, (one_admitted_exact s _).mpr rfl⟩

theorem one_admitted_unique (x : OneAdmitted s) : x = oneSeed s :=
  Subtype.ext ((one_admitted_exact s x.val).mp x.property)

/-- T(c) = 0 in the zero space -/
def oneTerm : OneAdmitted s → One.{u} := fun _ => 0

def oneExpansion : FullExpansion (oneInput s) (oneTerm s) :=
  expandCore (oneInput s) (oneTerm s) (one_primitive_core s)

theorem one_full_model :
    primitiveCore (oneInput s).anchored ∧
      ClosureRules (oneBase s) (oneTerm s) (oneExpansion s).derived :=
  ⟨(oneExpansion s).core, (oneExpansion s).rules⟩

theorem one_closure_exact :
    (oneExpansion s).derived.psiSet = Set.univ ∧
    (oneExpansion s).derived.cfgDes = Set.univ ∧
    (oneExpansion s).derived.activeStar = Set.univ ∧
    (oneExpansion s).derived.activeSet = Set.univ ∧
    (oneExpansion s).derived.channels = {oneChannel} := by
  have R := (oneExpansion s).rules
  have hpsi : (oneExpansion s).derived.psiSet = Set.univ := by
    rw [R.psi_eq]; ext p; exact ⟨fun _ => trivial, fun _ => one_psi s p⟩
  have hdes : (oneExpansion s).derived.cfgDes = Set.univ := R.desc_eq.trans hpsi
  refine ⟨hpsi, hdes, ?_, ?_, ?_⟩
  · rw [R.star_eq, hpsi]
    ext a; exact ⟨fun _ => trivial, fun _ => ⟨PUnit.unit, trivial, ⟨s, rfl⟩⟩⟩
  · rw [R.active_eq, R.class_eq, hdes]
    ext a; exact ⟨fun _ => trivial, fun _ => ⟨PUnit.unit, trivial, ⟨s, rfl⟩⟩⟩
  · ext x
    exact (canonical_channels_exact (oneBase s) (oneTerm s) x).trans (one_admitted_exact s x)

theorem one_families_exact (F : Finset (OneAdmitted s)) : F = ∅ ∨ F = {oneSeed s} := by
  by_cases h : oneSeed s ∈ F
  · right
    ext x
    rw [one_admitted_unique s x]
    simp [h]
  · left
    ext x
    rw [one_admitted_unique s x]
    simp [h]

theorem one_composites :
    (oneExpansion s).derived.composite ∅ = 0 ∧
    (oneExpansion s).derived.composite {oneSeed s} = 0 := by
  have R := (oneExpansion s).rules
  exact ⟨by rw [R.composite_eq], by rw [R.composite_eq]⟩

theorem one_formation_finite :
    Finite One.{u} ∧ Finite (OneAdmitted s) ∧ Finite (Finset (OneAdmitted s)) := by
  haveI : Finite (OneAdmitted s) := Finite.of_injective (fun _ : OneAdmitted s => PUnit.unit.{u+1})
    (fun x y _ => (one_admitted_unique s x).trans (one_admitted_unique s y).symm)
  haveI := Fintype.ofFinite (OneAdmitted s)
  exact ⟨inferInstance, inferInstance, inferInstance⟩

/-- W_L = {0} is the zero 𝕜-vector space -/
theorem one_zero_space (𝕜 : Type u) [Field 𝕜] :
    (∀ w : One.{u}, w = 0) ∧ Module.rank 𝕜 One.{u} = 0 :=
  ⟨fun _ => rfl, rank_subsingleton' 𝕜 One.{u}⟩

/-- Thm 7.1: for every field 𝕜 and support type with an element there is a
    full formation model whose term space is a 𝕜-vector space. -/
theorem thm_7_1 (𝕜 : Type u) [Field 𝕜] (S : Type u) [Nonempty S] :
    ∃ (W : Type u) (iW : AddCommGroup W) (_ : Module 𝕜 W)
      (A : FixedInput One.{u} One.{u} One.{u} One.{u} One.{u} S (fun _ => One.{u}) emptySig)
      (T : Admitted A.input.anchored.base → W),
      Nonempty (@FullExpansion _ _ _ _ _ _ _ W A.input iW.toAddCommMonoid T) := by
  obtain ⟨s⟩ := (inferInstance : Nonempty S)
  exact ⟨One.{u}, inferInstance, inferInstance, oneFixed s, oneTerm s, ⟨oneExpansion s⟩⟩

end Existence

/-! ## Thm 7.3 -/
section Realization

variable {S : Type u} {Sig : MaterialSignature.{u}} {M Λ R : Type u} {V : Λ → Type u}

/-- the finite data of Thm 7.3 -/
structure Seed (S : Type u) (Sig : MaterialSignature.{u}) (M Λ R : Type u) (V : Λ → Type u) where
  records : MaterialInterpretation Sig M
  alpha : M → S
  zero : (l : Λ) → V l
  dom : Λ → Set M
  q : (l : Λ) → dom l → V l
  roleSeed : Set (Set M × M × Λ × R)
  typed : ∀ A a l r, (A, a, l, r) ∈ roleSeed → a ∈ A ∧ a ∈ dom l

variable (X : Seed S Sig M Λ R V)

/-- anch_{e_A} = anch_{p_A} = α|_A -/
def anch (A : Set M) : M → Option S := fun a => if a ∈ A then some (X.alpha a) else none

theorem anch_domain (A : Set M) : anchorDomain (anch X A) = A := by
  ext a
  by_cases h : a ∈ A
  · exact ⟨fun _ => h, fun _ => ⟨X.alpha a, by simp [anch, h]⟩⟩
  · refine ⟨?_, fun h' => absurd h' h⟩
    rintro ⟨t, ht⟩
    simp [anch, h] at ht

def assignQ (l : Λ) (a : M) : Option (V l) :=
  if h : a ∈ X.dom l then some (X.q l ⟨a, h⟩) else none

def stdBase : Formation.Premodel (Set M) M (Set M) Λ R V where
  exprAdm := fun _ => True
  exprDes := fun _ => True
  restriction := fun A B => B ⊆ A
  realization := fun A B => B ⊆ A
  cfgAdm := fun _ => True
  coherent := fun _ => True
  boundary := fun _ => True
  active := fun p a => a ∈ anchorDomain (anch X p)
  assignment := assignQ X
  role := fun p a l r => (p, a, l, r) ∈ X.roleSeed

def stdAnchored : AnchoredPremodel (Set M) M (Set M) Λ R S V where
  base := stdBase X
  signature := Sig
  records := X.records
  exprAnchor := anch X
  cfgAnchor := anch X
  active_exact := fun _ _ => Iff.rfl
  zero := X.zero

def stdInput : PrimitiveInput (Set M) M (Set M) Λ R S V where
  anchored := stdAnchored X
  sizes := fun _ => none

def stdFixed : FixedInput (Set M) M (Set M) Λ R S V Sig where
  input := stdInput X
  signature_eq := rfl

theorem std_no_negligible (l : Λ) : (stdInput X).sizes l = none := rfl

theorem std_active (p : Set M) (a : M) : (stdBase X).active p a ↔ a ∈ p := by
  change a ∈ anchorDomain (anch X p) ↔ a ∈ p
  rw [anch_domain]

theorem anch_preserves {A B : Set M} (h : B ⊆ A) : AnchorPreserves (anch X A) (anch X B) := by
  funext a
  unfold restrictAnchor anch
  by_cases hb : a ∈ B
  · simp [hb, h hb]
  · simp [hb]

/-- every configuration has the witness (e_A, e_A) -/
theorem std_psi (p : Set M) : Formation.psi (stdBase X) p :=
  ⟨p, p, subset_rfl, trivial, subset_rfl, trivial, trivial, trivial⟩

theorem std_active_star (a : M) : Formation.activeUnion (stdBase X) a :=
  ⟨Set.univ, std_psi X _, (std_active X _ _).mpr trivial⟩

theorem std_assign_domain (l : Λ) (a : M) :
    a ∈ assignmentDomain (stdBase X) l ↔ a ∈ X.dom l := by
  unfold assignmentDomain
  constructor
  · rintro ⟨v, hv⟩
    by_contra h
    change assignQ X l a = some v at hv
    simp [assignQ, h] at hv
  · intro h
    exact ⟨X.q l ⟨a, h⟩, by simp [stdBase, assignQ, h]⟩

theorem std_primitive_core : primitiveCore (stdAnchored X) :=
  ⟨fun _ _ => trivial,
   ⟨fun _ _ h => anch_preserves X h, fun _ _ _ => trivial, fun _ _ => subset_rfl⟩,
   fun _ _ h => anch_preserves X h,
   fun _ a _ _ => std_active_star X a⟩

abbrev StdChannel := Formation.Channel (Set M) M Λ R V
abbrev StdAdmitted := Admitted (stdBase X)

/-- Clause VI gives exactly {(p_A,a,λ,q_λ(a),ρ) : (A,a,λ,ρ) ∈ R₀} -/
theorem std_admitted_exact (c : StdChannel (M := M) (Λ := Λ) (R := R) (V := V)) :
    Formation.admitted (stdBase X) c ↔
      (c.config, c.material, c.kind, c.role) ∈ X.roleSeed ∧
      ∃ h : c.material ∈ X.dom c.kind, X.q c.kind ⟨c.material, h⟩ = c.value := by
  rcases c with ⟨A, a, l, v, r⟩
  constructor
  · rintro ⟨_, _, hv, hr⟩
    refine ⟨hr, ?_⟩
    have hd := (X.typed A a l r hr).2
    refine ⟨hd, ?_⟩
    change assignQ X l a = some v at hv
    simpa [assignQ, hd] using hv
  · rintro ⟨hr, hd, hq⟩
    refine ⟨std_psi X A, (std_active X A a).mpr (X.typed A a l r hr).1, ?_, hr⟩
    change assignQ X l a = some v
    simp [assignQ, hd, hq]

theorem std_admitted_mk (A : Set M) (a : M) (l : Λ) (r : R) (hr : (A, a, l, r) ∈ X.roleSeed) :
    Formation.admitted (stdBase X)
      (⟨A, a, l, X.q l ⟨a, (X.typed A a l r hr).2⟩, r⟩ : StdChannel) :=
  (std_admitted_exact X _).mpr ⟨hr, (X.typed A a l r hr).2, rfl⟩

def channelKey (c : StdAdmitted X) : Set M × M × Λ × R :=
  (c.val.config, c.val.material, c.val.kind, c.val.role)

theorem channelKey_injective : Function.Injective (channelKey X) := by
  rintro ⟨⟨A, a, l, v, r⟩, hc⟩ ⟨⟨A', a', l', v', r'⟩, hc'⟩ h
  simp only [channelKey, Prod.mk.injEq] at h
  obtain ⟨rfl, rfl, rfl, rfl⟩ := h
  obtain ⟨h1, e1⟩ := ((std_admitted_exact X _).mp hc).2
  obtain ⟨h2, e2⟩ := ((std_admitted_exact X _).mp hc').2
  have : v = v' := e1.symm.trans e2
  subst this
  rfl

theorem std_formation_finite [Finite M] [Finite Λ] [Finite R] :
    Finite M ∧ Finite (Set M) ∧ Finite Λ ∧ Finite R ∧ Finite (StdAdmitted X) ∧
      ∀ l, Finite (X.dom l) :=
  ⟨inferInstance, inferInstance, inferInstance, inferInstance,
    Finite.of_injective _ (channelKey_injective X), fun _ => inferInstance⟩

/-- W_L = 𝕜^(𝔠_L) and T_L(c) = e_c -/
abbrev StdW (𝕜 : Type u) [Field 𝕜] := StdAdmitted X →₀ 𝕜

def stdTerm (𝕜 : Type u) [Field 𝕜] : StdAdmitted X → StdW X 𝕜 := fun c => Finsupp.single c 1

def stdExpansion (𝕜 : Type u) [Field 𝕜] : FullExpansion (stdInput X) (stdTerm X 𝕜) :=
  expandCore (stdInput X) (stdTerm X 𝕜) (std_primitive_core X)

theorem std_term_basis (𝕜 : Type u) [Field 𝕜] :
    ∀ c, stdTerm X 𝕜 c = (Finsupp.basisSingleOne : Basis (StdAdmitted X) 𝕜 (StdW X 𝕜)) c := by
  intro c
  simp [stdTerm]

theorem std_term_injective (𝕜 : Type u) [Field 𝕜] : Function.Injective (stdTerm X 𝕜) := by
  intro c d h
  by_contra hne
  have := congrArg (fun f => f c) h
  simp [stdTerm, Finsupp.single_apply, Ne.symm hne] at this

theorem std_composite (𝕜 : Type u) [Field 𝕜] (G : Finset (StdAdmitted X)) :
    (stdExpansion X 𝕜).derived.composite G = G.sum (stdTerm X 𝕜) :=
  (stdExpansion X 𝕜).rules.composite_eq G

theorem std_closure_exact (𝕜 : Type u) [Field 𝕜] :
    (stdExpansion X 𝕜).derived.psiSet = Set.univ ∧
    (stdExpansion X 𝕜).derived.cfgDes = Set.univ ∧
    (stdExpansion X 𝕜).derived.activeStar = Set.univ ∧
    (stdExpansion X 𝕜).derived.domains = X.dom ∧
    (stdExpansion X 𝕜).derived.channels = {c | Formation.admitted (stdBase X) c} := by
  have R := (stdExpansion X 𝕜).rules
  have hpsi : (stdExpansion X 𝕜).derived.psiSet = Set.univ := by
    rw [R.psi_eq]; ext p; exact ⟨fun _ => trivial, fun _ => std_psi X p⟩
  refine ⟨hpsi, R.desc_eq.trans hpsi, ?_, ?_, ?_⟩
  · rw [R.star_eq, hpsi]
    ext a; exact ⟨fun _ => trivial, fun _ => ⟨Set.univ, trivial, (std_active X _ _).mpr trivial⟩⟩
  · rw [R.domain_eq]
    funext l
    ext a
    exact std_assign_domain X l a
  · ext c
    exact canonical_channels_exact (stdBase X) (stdTerm X 𝕜) c

/-- Thm 7.3: the data have a standard formation-finite realization. -/
theorem thm_7_3 (𝕜 : Type u) [Field 𝕜] [Finite M] [Finite Λ] [Finite R] :
    ∃ (A : FixedInput (Set M) M (Set M) Λ R S V Sig)
      (T : Admitted A.input.anchored.base → StdW X 𝕜),
      Nonempty (FullExpansion A.input T) ∧
      A.records = X.records ∧
      (∀ e, A.input.anchored.exprAnchor e = anch X e) ∧
      (∀ p a, A.input.anchored.base.active p a ↔ a ∈ p) ∧
      (∀ l, A.input.sizes l = none) ∧
      (∀ c, Formation.admitted A.input.anchored.base c ↔
        (c.config, c.material, c.kind, c.role) ∈ X.roleSeed ∧
        ∃ h : c.material ∈ X.dom c.kind, X.q c.kind ⟨c.material, h⟩ = c.value) ∧
      Finite (Admitted A.input.anchored.base) :=
  ⟨stdFixed X, stdTerm X 𝕜, ⟨stdExpansion X 𝕜⟩, rfl, fun _ => rfl, std_active X,
    fun _ => rfl, std_admitted_exact X, (std_formation_finite X).2.2.2.2.1⟩

end Realization

end
end DSDFormal.Formation.B10
