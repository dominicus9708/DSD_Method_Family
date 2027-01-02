import DSDFormal.FormationB12

/- B10D — V2 Thm 6.17(i) (staged determinacy of the closure stages) and a
   Def 6.1 (full formation descriptor) correspondence, on the B12 typed
   record of an actual FullExpansion.
   Thm 6.17(i) is stated for two full models with the same typed carriers
   but possibly different primitive data, term spaces and term maps:
   * Stage 4 closure fields are equal whenever the Stage 0–3 data used by
     Ψ and the activity relation agree;
   * Stage 6 closure fields are equal whenever additionally the Stage 5
     assignment and the role relation agree;
   * Stage 7 fields (term, finite-family domain, composite) are equal
     whenever the full base data agree and both term maps are the
     restriction of one candidate-level map J to admitted channels
     (equivalently: the same T on the common admitted-channel set).
   Typed fragment; not a ZFC set-code theorem. -/
namespace DSDFormal.Formation.B10D

universe u
noncomputable section
open Classical L01 L02 B02 B12

variable {E M P K R S : Type u} {V : K → Type u} {Sig : MaterialSignature.{u}}
variable {𝕜 : Type u} [Field 𝕜]

/-- the Stage ≤ 3 data on which Ψ and activity depend -/
structure AgreeThree (D D' : Formation.Premodel E M P K R V) : Prop where
  exprDes : D.exprDes = D'.exprDes
  restriction : D.restriction = D'.restriction
  realization : D.realization = D'.realization
  cfgAdm : D.cfgAdm = D'.cfgAdm
  coherent : D.coherent = D'.coherent
  boundary : D.boundary = D'.boundary
  active : D.active = D'.active

theorem psi_congr {D D' : Formation.Premodel E M P K R V} (h : AgreeThree D D') :
    Formation.psi D = Formation.psi D' := by
  funext p
  simp only [Formation.psi, h.exprDes, h.restriction, h.realization, h.cfgAdm, h.coherent,
    h.boundary]

section Stages
variable (A B : FixedInput E M P K R S V Sig)
variable {W W' : Type u} [AddCommGroup W] [Module 𝕜 W] [AddCommGroup W'] [Module 𝕜 W']
variable {T : Admitted A.input.anchored.base → W} {T' : Admitted B.input.anchored.base → W'}

/-- Thm 6.17(i), first clause: the Stage 4 truncation field is determined by Stage 3. -/
theorem stage_four_determined (X : FullExpansion A.input T) (Y : FullExpansion B.input T')
    (h : AgreeThree A.input.anchored.base B.input.anchored.base) :
    (fullFields (𝕜 := 𝕜) A X 4).down.psi = (fullFields (𝕜 := 𝕜) B Y 4).down.psi ∧
    (fullFields (𝕜 := 𝕜) A X 4).down.activeStar = (fullFields (𝕜 := 𝕜) B Y 4).down.activeStar ∧
    (fullFields (𝕜 := 𝕜) A X 4).down.desc = (fullFields (𝕜 := 𝕜) B Y 4).down.desc ∧
    (fullFields (𝕜 := 𝕜) A X 4).down.cfgClass = (fullFields (𝕜 := 𝕜) B Y 4).down.cfgClass ∧
    (fullFields (𝕜 := 𝕜) A X 4).down.activeUnion =
      (fullFields (𝕜 := 𝕜) B Y 4).down.activeUnion := by
  have hx := closure_eq_canonical _ _ _ X.rules
  have hy := closure_eq_canonical _ _ _ Y.rules
  have hp := psi_congr h
  change X.derived.psiSet = Y.derived.psiSet ∧ X.derived.activeStar = Y.derived.activeStar ∧
    X.derived.cfgDes = Y.derived.cfgDes ∧ X.derived.cfgClass = Y.derived.cfgClass ∧
    X.derived.activeSet = Y.derived.activeSet
  rw [hx, hy]
  simp only [canonicalClosure, hp, h.active]
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  all_goals trivial

/-- the Stage 5 derived fields are determined by activity and the assignment -/
theorem stage_five_determined (X : FullExpansion A.input T) (Y : FullExpansion B.input T')
    (hact : A.input.anchored.base.active = B.input.anchored.base.active)
    (hq : A.input.anchored.base.assignment = B.input.anchored.base.assignment) :
    (fullFields (𝕜 := 𝕜) A X 5).down.domain = (fullFields (𝕜 := 𝕜) B Y 5).down.domain ∧
    (fullFields (𝕜 := 𝕜) A X 5).down.graph = (fullFields (𝕜 := 𝕜) B Y 5).down.graph ∧
    (fullFields (𝕜 := 𝕜) A X 5).down.localDomains =
      (fullFields (𝕜 := 𝕜) B Y 5).down.localDomains ∧
    (fullFields (𝕜 := 𝕜) A X 5).down.localGraphs =
      (fullFields (𝕜 := 𝕜) B Y 5).down.localGraphs := by
  have hx := closure_eq_canonical _ _ _ X.rules
  have hy := closure_eq_canonical _ _ _ Y.rules
  change X.derived.domains = Y.derived.domains ∧ X.derived.graphs = Y.derived.graphs ∧
    X.derived.localDomains = Y.derived.localDomains ∧
    X.derived.localGraphs = Y.derived.localGraphs
  rw [hx, hy]
  simp only [canonicalClosure, assignmentDomain, assignmentGraph, hact, hq]
  refine ⟨?_, ?_, ?_, ?_⟩
  all_goals
    first
    | (funext k; ext a; simp only [assignmentDomain, hq])
    | (funext k; ext a; simp only [assignmentGraph, hq])
    | trivial

/-- Thm 6.17(i), second clause: the Stage 6 truncation field is determined by
    Stage 5 together with the role relation. -/
theorem stage_six_determined (X : FullExpansion A.input T) (Y : FullExpansion B.input T')
    (h : AgreeThree A.input.anchored.base B.input.anchored.base)
    (hq : A.input.anchored.base.assignment = B.input.anchored.base.assignment)
    (hr : A.input.anchored.base.role = B.input.anchored.base.role) :
    (fullFields (𝕜 := 𝕜) A X 6).down.role = (fullFields (𝕜 := 𝕜) B Y 6).down.role ∧
    (fullFields (𝕜 := 𝕜) A X 6).down.universeSet = (fullFields (𝕜 := 𝕜) B Y 6).down.universeSet ∧
    (fullFields (𝕜 := 𝕜) A X 6).down.channelPred = (fullFields (𝕜 := 𝕜) B Y 6).down.channelPred ∧
    (fullFields (𝕜 := 𝕜) A X 6).down.channels = (fullFields (𝕜 := 𝕜) B Y 6).down.channels := by
  have hx := closure_eq_canonical _ _ _ X.rules
  have hy := closure_eq_canonical _ _ _ Y.rules
  have hp := psi_congr h
  change A.input.anchored.base.role = B.input.anchored.base.role ∧
    X.derived.universeSet = Y.derived.universeSet ∧
    X.derived.channelPred = Y.derived.channelPred ∧ X.derived.channels = Y.derived.channels
  rw [hx, hy]
  simp only [canonicalClosure, assignmentGraph, hp, h.active, hq, hr]
  refine ⟨?_, ?_, ?_, ?_⟩
  all_goals trivial

end Stages

section StageSeven
variable (A B : FixedInput E M P K R S V Sig)
variable {W : Type u} [AddCommGroup W] [Module 𝕜 W]

theorem lift_sum (D : Formation.Premodel E M P K R V) (J : Formation.Channel P M K R V → W)
    (F : Finset (Formation.Channel P M K R V)) (h : ∀ c ∈ F, Formation.admitted D c) :
    (liftFamily D F h).sum (fun c => J c.val) = F.sum J := by
  unfold liftFamily
  rw [Finset.sum_map]
  exact Finset.sum_attach F J

/-- Thm 6.17(i), third clause: the Stage 7 truncation field is determined by
    Stage 6 together with W and T. Both term maps are the restriction of one
    candidate-level J (i.e. the same T on the common admitted-channel set). -/
theorem stage_seven_determined (J : Formation.Channel P M K R V → W)
    (X : FullExpansion A.input (fun c => J c.val))
    (Y : FullExpansion B.input (fun c => J c.val))
    (hb : A.input.anchored.base = B.input.anchored.base) :
    (fullFields (𝕜 := 𝕜) A X 7).term = (fullFields (𝕜 := 𝕜) B Y 7).term ∧
    (fullFields (𝕜 := 𝕜) A X 7).families = (fullFields (𝕜 := 𝕜) B Y 7).families ∧
    (fullFields (𝕜 := 𝕜) A X 7).composite = (fullFields (𝕜 := 𝕜) B Y 7).composite := by
  have hx := closure_eq_canonical _ _ _ X.rules
  have hy := closure_eq_canonical _ _ _ Y.rules
  change partialTerm A (fun c => J c.val) = partialTerm B (fun c => J c.val) ∧
    X.derived.families = Y.derived.families ∧ partialComposite A X = partialComposite B Y
  refine ⟨?_, ?_, ?_⟩
  · funext c
    unfold partialTerm
    simp only [hb]
  · rw [hx, hy]
    simp only [canonicalClosure, assignmentGraph, hb]
  · funext F
    unfold partialComposite
    by_cases hF : ∀ c ∈ F, Formation.admitted A.input.anchored.base c
    · have hF' : ∀ c ∈ F, Formation.admitted B.input.anchored.base c := hb ▸ hF
      rw [dif_pos hF, dif_pos hF', X.rules.composite_eq, Y.rules.composite_eq,
        lift_sum, lift_sum]
    · have hF' : ¬ ∀ c ∈ F, Formation.admitted B.input.anchored.base c := hb ▸ hF
      rw [dif_neg hF, dif_neg hF']

/-- every term map on admitted channels is the restriction of a candidate-level map -/
theorem term_is_restriction (D : Formation.Premodel E M P K R V) (T : Admitted D → W) :
    ∃ J : Formation.Channel P M K R V → W, T = fun c => J c.val :=
  ⟨fun c => if h : Formation.admitted D c then T ⟨c, h⟩ else 0, by
    funext c
    simp [c.property]⟩

end StageSeven

/-! ## Def 6.1 — the full static formation descriptor Σ_L -/
section Descriptor
variable (A : FixedInput E M P K R S V Sig)
variable {W : Type u} [AddCommGroup W] [Module 𝕜 W] {T : Admitted A.input.anchored.base → W}

/-- Σ_L is the Stage-7 record of the actual full expansion (header = Stage 0). -/
def descriptor (X : FullExpansion A.input T) : Record S Sig 𝕜 7 :=
  truncation (𝕜 := 𝕜) A X 7

/-- Σ_L retains the full candidate configuration class 𝒫 (as the header carrier)
    and the full expression, material, kind and role carriers. -/
theorem descriptor_carriers (X : FullExpansion A.input T) :
    (descriptor (𝕜 := 𝕜) A X).1.P = P ∧ (descriptor (𝕜 := 𝕜) A X).1.E = E ∧
    (descriptor (𝕜 := 𝕜) A X).1.M = M ∧ (descriptor (𝕜 := 𝕜) A X).1.K = K ∧
    (descriptor (𝕜 := 𝕜) A X).1.R = R :=
  ⟨rfl, rfl, rfl, rfl, rfl⟩

/-- configurations that fail to be describable stay in Σ_L, marked by DesCfg -/
theorem descriptor_desc_iff (X : FullExpansion A.input T) (p : P) :
    p ∈ ((descriptor (𝕜 := 𝕜) A X).2 ⟨4, by omega⟩).down.desc ↔
      Formation.psi A.input.anchored.base p := by
  change p ∈ X.derived.cfgDes ↔ _
  rw [X.rules.desc_eq, X.rules.psi_eq]
  rfl

/-- the listed Σ_L components are the actual model data -/
theorem descriptor_components (X : FullExpansion A.input T) :
    ((descriptor (𝕜 := 𝕜) A X).2 ⟨1, by omega⟩).down =
      (A.input.anchored.base.exprAdm, A.input.anchored.base.exprDes) ∧
    ((descriptor (𝕜 := 𝕜) A X).2 ⟨2, by omega⟩).down = A.input.anchored.base.restriction ∧
    ((descriptor (𝕜 := 𝕜) A X).2 ⟨3, by omega⟩).down =
      (A.input.anchored.base.realization, A.input.anchored.base.cfgAdm,
        A.input.anchored.base.coherent, A.input.anchored.base.boundary) ∧
    ((descriptor (𝕜 := 𝕜) A X).2 ⟨5, by omega⟩).down.assignment =
      A.input.anchored.base.assignment ∧
    ((descriptor (𝕜 := 𝕜) A X).2 ⟨5, by omega⟩).down.sizes = A.input.sizes ∧
    ((descriptor (𝕜 := 𝕜) A X).2 ⟨6, by omega⟩).down.role = A.input.anchored.base.role ∧
    ((descriptor (𝕜 := 𝕜) A X).2 ⟨6, by omega⟩).down.channels = X.derived.channels ∧
    ((descriptor (𝕜 := 𝕜) A X).2 ⟨7, by omega⟩).W = W ∧
    ((descriptor (𝕜 := 𝕜) A X).2 ⟨7, by omega⟩).families = X.derived.families :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- Σ_L is a function of the primitive input and T (closure uniqueness). -/
theorem descriptor_unique (X Y : FullExpansion A.input T) :
    descriptor (𝕜 := 𝕜) A X = descriptor (𝕜 := 𝕜) A Y := by
  rw [full_expansion_unique A.input T X Y]

end Descriptor

end
end DSDFormal.Formation.B10D
