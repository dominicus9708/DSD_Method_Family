import DSDFormal.FormationB10D

/- B10.3: direct projection certificate for every typed field of
   V2 Def 6.1 in the actual B12 record. The fixed S, Sig, scalar field
   are parameters, not reconstructed ZFC sets. Redundant Stage 4/5 data
   remain in the record; no literal source tuple equality is asserted. -/
namespace DSDFormal.Formation.B103

universe u
noncomputable section
open Classical L01 L02 B02 B12 B10D

variable {E M P K R S : Type u} {V : K → Type u} {Sig : MaterialSignature.{u}}
variable {𝕜 : Type u} [Field 𝕜]
variable (A : FixedInput E M P K R S V Sig)
variable {W : Type u} [AddCommGroup W] [Module 𝕜 W]
variable {T : Admitted A.input.anchored.base → W}

/-- Direct projection of the header, primitive data, closure data,
    assignment and negligible data, role/channel fields, term-space
    structures, and partial maps. Also lists the additional cached closure
    fields Psi, activeStar and local domain/graph explicitly. -/
theorem descriptor_complete_projections (X : FullExpansion A.input T) :
    let d := descriptor (𝕜 := 𝕜) A X
    d.1.E = E ∧ d.1.M = M ∧ d.1.P = P ∧ d.1.K = K ∧ d.1.R = R ∧
    HEq d.1.V V ∧ d.1.records = A.records ∧
    d.1.matdata = (fun e => anchorDomain (A.input.anchored.exprAnchor e)) ∧
    d.1.active = (fun p => {a | A.input.anchored.base.active p a}) ∧
    d.1.exprAnchor = A.input.anchored.exprAnchor ∧
    d.1.cfgAnchor = A.input.anchored.cfgAnchor ∧
    HEq d.1.zero A.input.anchored.zero ∧
    (d.2 ⟨1, by decide⟩).down = (A.input.anchored.base.exprAdm, A.input.anchored.base.exprDes) ∧
    (d.2 ⟨2, by decide⟩).down = A.input.anchored.base.restriction ∧
    (d.2 ⟨3, by decide⟩).down = (A.input.anchored.base.realization,
      A.input.anchored.base.cfgAdm, A.input.anchored.base.coherent, A.input.anchored.base.boundary) ∧
    (d.2 ⟨4, by decide⟩).down.psi = X.derived.psiSet ∧
    (d.2 ⟨4, by decide⟩).down.activeStar = X.derived.activeStar ∧
    (d.2 ⟨4, by decide⟩).down.desc = X.derived.cfgDes ∧
    (d.2 ⟨4, by decide⟩).down.cfgClass = X.derived.cfgClass ∧
    (d.2 ⟨4, by decide⟩).down.activeUnion = X.derived.activeSet ∧
    (d.2 ⟨5, by decide⟩).down.enabled = {k | A.input.sizes k ≠ none} ∧
    (d.2 ⟨5, by decide⟩).down.domain = X.derived.domains ∧
    (d.2 ⟨5, by decide⟩).down.assignment = A.input.anchored.base.assignment ∧
    (d.2 ⟨5, by decide⟩).down.graph = X.derived.graphs ∧
    (d.2 ⟨5, by decide⟩).down.sizes = A.input.sizes ∧
    (d.2 ⟨5, by decide⟩).down.localDomains = X.derived.localDomains ∧
    (d.2 ⟨5, by decide⟩).down.localGraphs = X.derived.localGraphs ∧
    (d.2 ⟨6, by decide⟩).down.role = A.input.anchored.base.role ∧
    (d.2 ⟨6, by decide⟩).down.universeSet = X.derived.universeSet ∧
    (d.2 ⟨6, by decide⟩).down.channelPred = X.derived.channelPred ∧
    (d.2 ⟨6, by decide⟩).down.channels = X.derived.channels ∧
    (d.2 ⟨7, by decide⟩).W = W ∧
    HEq (d.2 ⟨7, by decide⟩).addW (inferInstance : AddCommGroup W) ∧
    HEq (d.2 ⟨7, by decide⟩).moduleW (inferInstance : Module 𝕜 W) ∧
    HEq (d.2 ⟨7, by decide⟩).term (partialTerm A T) ∧
    (d.2 ⟨7, by decide⟩).families = X.derived.families ∧
    HEq (d.2 ⟨7, by decide⟩).composite (partialComposite A X) := by
  dsimp only
  repeat' first | rfl | constructor

/-- The actual encoded term domain and family domain match the source
    domains: absent raw candidates/families have None, not a fabricated zero.
    For every admitted family the actual encoded composite is its sum. -/
theorem descriptor_term_domain_certificate (X : FullExpansion A.input T) :
    let d := descriptor (𝕜 := 𝕜) A X
    (∀ c : Admitted A.input.anchored.base,
      (d.2 ⟨7, by decide⟩).term c.val = some (T c)) ∧
    (∀ c : Formation.Channel P M K R V,
      ¬ Formation.admitted A.input.anchored.base c →
        (d.2 ⟨7, by decide⟩).term c = none) ∧
    (d.2 ⟨7, by decide⟩).families =
      {F | ∀ c ∈ F, c ∈ X.derived.channels} ∧
    (∀ G : Finset (Admitted A.input.anchored.base),
      (d.2 ⟨7, by decide⟩).composite (forgetFamily A.input.anchored.base G) = some (G.sum T)) ∧
    (∀ F : Finset (Formation.Channel P M K R V),
      (¬ ∀ c ∈ F, Formation.admitted A.input.anchored.base c) →
        (d.2 ⟨7, by decide⟩).composite F = none) := by
  exact ⟨partial_term_admitted (T := T) A, partial_term_absent (T := T) A, X.rules.families_eq,
    stage_seven_composite (𝕜 := 𝕜) A X, partial_composite_absent A X⟩

end
end DSDFormal.Formation.B103
