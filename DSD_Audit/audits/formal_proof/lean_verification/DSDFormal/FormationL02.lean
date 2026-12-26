import DSDFormal.FormationL01

/- FAS P13 §§3.2, 4.3, 5: relative closure, partial assignment status,
   finite admissible families, and explicit structural witnesses.
   A same-universe Lean representation, not a ZFC interpretation theorem. -/
namespace DSDFormal.Formation.L02
universe u
noncomputable section
open Classical
set_option maxHeartbeats 1000000

variable {E M P K R S : Type u} {V : K → Type u}
variable {W : Type u}

abbrev Candidate (P M K R : Type u) (V : K → Type u) := Formation.Channel P M K R V
abbrev Admitted (D : Formation.Premodel E M P K R V) :=
  {c : Candidate P M K R V // Formation.admitted D c}

def assignmentDomain (D : Formation.Premodel E M P K R V) (k : K) : Set M :=
  {a | ∃ v, D.assignment k a = some v}
def assignmentGraph (D : Formation.Premodel E M P K R V) (k : K) : Set (M × V k) :=
  {av | D.assignment k av.1 = some av.2}
def localDomain (D : Formation.Premodel E M P K R V) (p : P) (k : K) : Set M :=
  {a | D.active p a ∧ a ∈ assignmentDomain D k}
def localGraph (D : Formation.Premodel E M P K R V) (p : P) (k : K) : Set (M × V k) :=
  {av | D.active p av.1 ∧ av ∈ assignmentGraph D k}
theorem local_domain_exact (D : Formation.Premodel E M P K R V) (p : P) (k : K) (a : M) :
    a ∈ localDomain D p k ↔ ∃ v, (a,v) ∈ localGraph D p k := by
  constructor
  · rintro ⟨ha,v,hv⟩
    exact ⟨v,ha,hv⟩
  · rintro ⟨v,ha,hv⟩
    exact ⟨ha,v,hv⟩
theorem local_graph_single_valued (D : Formation.Premodel E M P K R V)
    (p q : P) (k : K) (a : M) (v w : V k)
    (hv : (a,v) ∈ localGraph D p k) (hw : (a,w) ∈ localGraph D q k) : v = w :=
  Formation.assignment_value_unique D hv.2 hw.2

/- Admitted finite subsets are represented by finite sets of the subtype.
   These maps prove exact correspondence to ambient finite families, rather
   than using an artificial zero-valued total term map. -/
def channelEmbedding (D : Formation.Premodel E M P K R V) :
    Admitted D ↪ Candidate P M K R V := ⟨Subtype.val, Subtype.val_injective⟩
def forgetFamily (D : Formation.Premodel E M P K R V) (G : Finset (Admitted D)) :
    Finset (Candidate P M K R V) := G.map (channelEmbedding D)
def liftEmbedding (D : Formation.Premodel E M P K R V) (F : Finset (Candidate P M K R V))
    (h : ∀ c ∈ F, Formation.admitted D c) : {c // c ∈ F} ↪ Admitted D :=
  ⟨fun c => ⟨c.val,h c.val c.property⟩,
    fun _ _ he => Subtype.ext (congrArg (fun d : Admitted D => d.val) he)⟩
def liftFamily (D : Formation.Premodel E M P K R V) (F : Finset (Candidate P M K R V))
    (h : ∀ c ∈ F, Formation.admitted D c) : Finset (Admitted D) :=
  F.attach.map (liftEmbedding D F h)

theorem forget_family_members_admitted (D : Formation.Premodel E M P K R V)
    (G : Finset (Admitted D)) (c : Candidate P M K R V) (hc : c ∈ forgetFamily D G) :
    Formation.admitted D c := by
  rcases Finset.mem_map.mp hc with ⟨d, hd, he⟩
  change d.val = c at he
  rw [← he]
  exact d.property
theorem forget_lift_family (D : Formation.Premodel E M P K R V)
    (F : Finset (Candidate P M K R V)) (h : ∀ c ∈ F, Formation.admitted D c) :
    forgetFamily D (liftFamily D F h) = F := by
  ext c
  constructor
  · intro hc
    rcases Finset.mem_map.mp hc with ⟨d, hd, he⟩
    change d ∈ F.attach.map (liftEmbedding D F h) at hd
    rcases Finset.mem_map.mp hd with ⟨b, _, hbEq⟩
    change d.val = c at he
    have hbVal : b.val = d.val := congrArg (fun d : Admitted D => d.val) hbEq
    exact (hbVal.trans he) ▸ b.property
  · intro hc
    apply Finset.mem_map.mpr
    refine ⟨⟨c,h c hc⟩, ?_, rfl⟩
    change (⟨c,h c hc⟩ : Admitted D) ∈ F.attach.map (liftEmbedding D F h)
    exact Finset.mem_map.mpr ⟨⟨c,hc⟩,Finset.mem_attach _ _,rfl⟩
theorem forget_family_injective (D : Formation.Premodel E M P K R V) :
    Function.Injective (forgetFamily D) := by
  intro G H he
  ext c
  constructor
  · intro hc
    have hm : c.val ∈ forgetFamily D G := Finset.mem_map.mpr ⟨c,hc,rfl⟩
    rw [he] at hm
    rcases Finset.mem_map.mp hm with ⟨d,hd,hde⟩
    have hdc : d = c := Subtype.ext hde
    exact hdc ▸ hd
  · intro hc
    have hm : c.val ∈ forgetFamily D H := Finset.mem_map.mpr ⟨c,hc,rfl⟩
    rw [← he] at hm
    rcases Finset.mem_map.mp hm with ⟨d,hd,hde⟩
    have hdc : d = c := Subtype.ext hde
    exact hdc ▸ hd
theorem lift_family_exact (D : Formation.Premodel E M P K R V)
    (F : Finset (Candidate P M K R V)) :
    (∀ c ∈ F, Formation.admitted D c) ↔ ∃! G : Finset (Admitted D), forgetFamily D G = F := by
  constructor
  · intro h
    refine ⟨liftFamily D F h, forget_lift_family D F h, ?_⟩
    intro G hG
    exact forget_family_injective D (hG.trans (forget_lift_family D F h).symm)
  · rintro ⟨G,hG,_⟩ c hc
    rw [← hG] at hc
    exact forget_family_members_admitted D G c hc

/- Supplied W and T are fixed relative inputs, not results of the primitive
   axioms. All redundant derived coordinates are independent record fields. -/
structure ClosureData (D : Formation.Premodel E M P K R V) (W : Type u) where
  psiSet : Set P
  activeStar : Set M
  cfgDes : Set P
  cfgClass : Set P
  activeSet : Set M
  domains : K → Set M
  graphs : (k : K) → Set (M × V k)
  localDomains : P → K → Set M
  localGraphs : P → (k : K) → Set (M × V k)
  universeSet : Set (Candidate P M K R V)
  channelPred : Set (Candidate P M K R V)
  channels : Set (Candidate P M K R V)
  families : Set (Finset (Candidate P M K R V))
  composite : Finset (Admitted D) → W

structure ClosureRules (D : Formation.Premodel E M P K R V) [AddCommMonoid W]
    (T : Admitted D → W) (X : ClosureData D W) : Prop where
  psi_eq : X.psiSet = {p | Formation.psi D p}
  star_eq : X.activeStar = {a | ∃ p ∈ X.psiSet, D.active p a}
  desc_eq : X.cfgDes = X.psiSet
  class_eq : X.cfgClass = X.cfgDes
  active_eq : X.activeSet = {a | ∃ p ∈ X.cfgClass, D.active p a}
  domain_eq : X.domains = assignmentDomain D
  graph_eq : X.graphs = assignmentGraph D
  local_domain_eq : X.localDomains = fun p k => {a | D.active p a ∧ a ∈ X.domains k}
  local_graph_eq : X.localGraphs = fun p k => {av | D.active p av.1 ∧ av ∈ X.graphs k}
  universe_eq : X.universeSet = Set.univ
  chan_eq : X.channelPred = {c | c.config ∈ X.cfgDes ∧
    (c.material,c.value) ∈ X.localGraphs c.config c.kind ∧
    D.role c.config c.material c.kind c.role}
  channels_eq : X.channels = X.channelPred
  families_eq : X.families = {F | ∀ c ∈ F, c ∈ X.channels}
  composite_eq : ∀ G, X.composite G = G.sum T

def canonicalClosure (D : Formation.Premodel E M P K R V) [AddCommMonoid W]
    (T : Admitted D → W) : ClosureData D W :=
  let ps : Set P := {p | Formation.psi D p}
  let act : Set M := {a | ∃ p ∈ ps, D.active p a}
  let ds := assignmentDomain D
  let gs := assignmentGraph D
  let ld := fun p k => {a | D.active p a ∧ a ∈ ds k}
  let lg := fun p k => {av | D.active p av.1 ∧ av ∈ gs k}
  let ch : Set (Candidate P M K R V) := {c | c.config ∈ ps ∧
    (c.material,c.value) ∈ lg c.config c.kind ∧ D.role c.config c.material c.kind c.role}
  ⟨ps,act,ps,ps,act,ds,gs,ld,lg,Set.univ,ch,ch,{F | ∀ c ∈ F, c ∈ ch},fun G => G.sum T⟩

theorem canonical_satisfies (D : Formation.Premodel E M P K R V) [AddCommMonoid W]
    (T : Admitted D → W) : ClosureRules D T (canonicalClosure D T) :=
  ⟨rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,fun _ => rfl⟩

theorem closure_eq_canonical (D : Formation.Premodel E M P K R V) [AddCommMonoid W]
    (T : Admitted D → W) (X : ClosureData D W) (h : ClosureRules D T X) :
    X = canonicalClosure D T := by
  rcases X with ⟨ps, ast, ds, ks, act, qd, qg, ld, lg, cu, cp, cs, fs, co⟩
  rcases h with ⟨hp, hs, hd, hk, ha, hqd, hqg, hld, hlg, hu, hcp, hcs, hfs, hco⟩
  dsimp at hp hs hd hk ha hqd hqg hld hlg hu hcp hcs hfs hco
  have hfun : co = fun G => G.sum T := funext hco
  simp only [canonicalClosure, hp, hs, hd, hk, ha, hqd, hqg, hld, hlg, hu, hcp, hcs, hfs, hfun]

theorem relative_closure_unique (D : Formation.Premodel E M P K R V) [AddCommMonoid W]
    (T : Admitted D → W) : ∃! X : ClosureData D W, ClosureRules D T X := by
  refine ⟨canonicalClosure D T,canonical_satisfies D T,?_⟩
  intro X hX
  exact closure_eq_canonical D T X hX

theorem canonical_channels_exact (D : Formation.Premodel E M P K R V) [AddCommMonoid W]
    (T : Admitted D → W) (c : Candidate P M K R V) :
    c ∈ (canonicalClosure D T).channels ↔ Formation.admitted D c := by
  simp [canonicalClosure, assignmentGraph, Formation.admitted, and_assoc]
theorem closure_families_exact (D : Formation.Premodel E M P K R V) [AddCommMonoid W]
    (T : Admitted D → W) (X : ClosureData D W) (h : ClosureRules D T X)
    (F : Finset (Candidate P M K R V)) :
    F ∈ X.families ↔ ∃! G : Finset (Admitted D), forgetFamily D G = F := by
  rw [closure_eq_canonical D T X h]
  rw [← lift_family_exact D F]
  constructor
  · intro hf c hc
    exact (canonical_channels_exact D T c).mp (hf c hc)
  · intro hf c hc
    exact (canonical_channels_exact D T c).mpr (hf c hc)
theorem closure_composite_single_valued (D : Formation.Premodel E M P K R V)
    [AddCommMonoid W] (X : ClosureData D W) (G H : Finset (Admitted D))
    (h : forgetFamily D G = forgetFamily D H) : X.composite G = X.composite H :=
  congrArg X.composite (forget_family_injective D h)

structure NegligibleSpec (Z : Type u) (zero : Z) where
  size : Z → ℝ
  delta : ℝ
  nonnegative : ∀ v, 0 ≤ size v
  size_zero_iff : ∀ v, size v = 0 ↔ v = zero
  delta_positive : 0 < delta

structure PrimitiveInput (E M P K R S : Type u) (V : K → Type u) where
  anchored : L01.AnchoredPremodel E M P K R S V
  sizes : (k : K) → Option (NegligibleSpec (V k) (anchored.zero k))

structure FullExpansion (A : PrimitiveInput E M P K R S V) [AddCommMonoid W]
    (T : Admitted A.anchored.base → W) where
  core : L01.primitiveCore A.anchored
  derived : ClosureData A.anchored.base W
  rules : ClosureRules A.anchored.base T derived

def expandCore (A : PrimitiveInput E M P K R S V) [AddCommMonoid W]
    (T : Admitted A.anchored.base → W) (h : L01.primitiveCore A.anchored) :
    FullExpansion A T := ⟨h,canonicalClosure A.anchored.base T,canonical_satisfies A.anchored.base T⟩
theorem primitive_reduct_exact (A : PrimitiveInput E M P K R S V) [AddCommMonoid W]
    (T : Admitted A.anchored.base → W) :
    Nonempty (FullExpansion A T) ↔ L01.primitiveCore A.anchored :=
  ⟨fun ⟨X⟩ => X.core,fun h => ⟨expandCore A T h⟩⟩
theorem full_expansion_unique (A : PrimitiveInput E M P K R S V) [AddCommMonoid W]
    (T : Admitted A.anchored.base → W) (X Y : FullExpansion A T) : X = Y := by
  have h := (closure_eq_canonical _ _ _ X.rules).trans (closure_eq_canonical _ _ _ Y.rules).symm
  rcases X with ⟨xc,xd,xr⟩
  rcases Y with ⟨yc,yd,yr⟩
  dsimp at h
  cases h
  rfl

/- A finite chain of restrictions is not the primitive restriction relation. -/
inductive RestrictionChain (rel : E → E → Prop) : E → E → Prop where
  | start (x : E) : RestrictionChain rel x x
  | extend {x y z : E} : RestrictionChain rel x y → rel y z → RestrictionChain rel x z
theorem finite_chain_anchor (A : L01.AnchoredPremodel E M P K R S V)
    (hII : L01.primitiveII A) {x y : E} (path : RestrictionChain A.base.restriction x y) :
    L01.AnchorPreserves (A.exprAnchor x) (A.exprAnchor y) := by
  induction path with
  | start => exact (L01.anchor_preserves_iff _ _).mpr (fun _ _ h => h)
  | extend path edge ih => exact L01.anchor_preserves_trans _ _ _ ih (hII.1 _ _ edge)
theorem finite_chain_domain (A : L01.AnchoredPremodel E M P K R S V)
    (hII : L01.primitiveII A) {x y : E} (path : RestrictionChain A.base.restriction x y) :
    L01.anchorDomain (A.exprAnchor y) ⊆ L01.anchorDomain (A.exprAnchor x) :=
  L01.anchor_identity_forces_domain _ _ (finite_chain_anchor A hII path)
theorem nonadmission_obstruction (D : Formation.Premodel E M P K R V)
    (hI : Formation.soundI D) (e : E) (ha : ¬ D.exprAdm e) : ¬ D.exprDes e :=
  fun hd => ha (hI e hd)
theorem configuration_obstruction (D : Formation.Premodel E M P K R V) (p : P)
    (h : ¬ (D.cfgAdm p ∧ D.coherent p ∧ D.boundary p)) : ¬ Formation.psi D p := by
  rintro ⟨H,e,hr,hd,hz,ha,hc,hb⟩
  exact h ⟨ha,hc,hb⟩
theorem configuration_trace_obstruction (D : Formation.Premodel E M P K R V) (p : P)
    (h : ¬ ∃ H e, D.restriction H e ∧ D.exprDes e ∧ D.realization e p) : ¬ Formation.psi D p := by
  rintro ⟨H,e,hr,hd,hz,_,_,_⟩
  exact h ⟨H,e,hr,hd,hz⟩
theorem channel_local_membership (D : Formation.Premodel E M P K R V)
    (c : Candidate P M K R V) (hc : Formation.admitted D c) :
    c.material ∈ localDomain D c.config c.kind ∧
    (c.material,c.value) ∈ localGraph D c.config c.kind ∧
    Formation.activeUnion D c.material := by
  exact ⟨⟨hc.2.1,c.value,hc.2.2.1⟩,⟨hc.2.1,hc.2.2.1⟩,⟨c.config,hc.1,hc.2.1⟩⟩
theorem channel_anchor_inheritance (A : L01.AnchoredPremodel E M P K R S V)
    (hII : L01.primitiveII A) (hIII : L01.primitiveIII A)
    (c : Candidate P M K R V) (hc : Formation.admitted A.base c) :
    ∃ H e, Formation.trace A.base c H e ∧ L01.AnchorPreserves (A.exprAnchor H) (A.cfgAnchor c.config) := by
  rcases (Formation.channel_iff_trace A.base c).mp hc with ⟨H,e,ht⟩
  exact ⟨H,e,ht,L01.restriction_then_realize A hII hIII ht.1 ht.2.2.1⟩

/- Assignment statuses are separate partial-map predicates. Negligibility
   exists only with explicitly supplied size metadata. -/
def undefinedStatus (D : Formation.Premodel E M P K R V) (p : P) (k : K) (a : M) : Prop :=
  D.active p a ∧ D.assignment k a = none
def zeroStatus (A : L01.AnchoredPremodel E M P K R S V) (p : P) (k : K) (a : M) : Prop :=
  A.base.active p a ∧ A.base.assignment k a = some (A.zero k)
def negligibleStatus (A : L01.AnchoredPremodel E M P K R S V) (p : P) (k : K)
    (spec : NegligibleSpec (V k) (A.zero k)) (a : M) : Prop :=
  A.base.active p a ∧ ∃ v, A.base.assignment k a = some v ∧ v ≠ A.zero k ∧ spec.size v ≤ spec.delta
def optionalNegligible (A : PrimitiveInput E M P K R S V) (p : P) (k : K) (a : M) : Prop :=
  ∃ spec, A.sizes k = some spec ∧ negligibleStatus A.anchored p k spec a
theorem undefined_local_domain (D : Formation.Premodel E M P K R V) (p : P) (k : K) (a : M) :
    undefinedStatus D p k a ↔ D.active p a ∧ a ∉ localDomain D p k := by
  constructor
  · rintro ⟨ha,hn⟩
    exact ⟨ha,fun ⟨_,v,hv⟩ => Formation.undefined_ne_defined D hn hv⟩
  · rintro ⟨ha,hn⟩
    refine ⟨ha,?_⟩
    cases he : D.assignment k a with
    | none => rfl
    | some v => exact False.elim (hn ⟨ha,v,he⟩)
theorem assignment_status_disjoint (A : L01.AnchoredPremodel E M P K R S V)
    (p : P) (k : K) (spec : NegligibleSpec (V k) (A.zero k)) (a : M) :
    (¬ (undefinedStatus A.base p k a ∧ zeroStatus A p k a)) ∧
    (¬ (undefinedStatus A.base p k a ∧ negligibleStatus A p k spec a)) ∧
    (¬ (zeroStatus A p k a ∧ negligibleStatus A p k spec a)) := by
  refine ⟨?_,?_,?_⟩
  · rintro ⟨hu,hz⟩
    exact Formation.undefined_ne_defined A.base hu.2 hz.2
  · rintro ⟨hu,_,v,hv,_,_⟩
    exact Formation.undefined_ne_defined A.base hu.2 hv
  · rintro ⟨hz,_,v,hv,hne,_⟩
    exact hne (Formation.assignment_value_unique A.base hv hz.2)
theorem disabled_negligible (A : PrimitiveInput E M P K R S V)
    (p : P) (k : K) (a : M) (h : A.sizes k = none) : ¬ optionalNegligible A p k a := by
  rintro ⟨spec,hs,_⟩
  rw [h] at hs
  cases hs
theorem size_positive_nonzero {Z : Type u} {z : Z} (spec : NegligibleSpec Z z)
    (v : Z) (hv : v ≠ z) : 0 < spec.size v := by
  exact lt_of_le_of_ne (spec.nonnegative v) (fun he => hv ((spec.size_zero_iff v).mp he.symm))
theorem assignment_zero_padding_loss (A : L01.AnchoredPremodel E M P K R S V)
    (k : K) (missing present : M) (hu : A.base.assignment k missing = none)
    (hz : A.base.assignment k present = some (A.zero k)) :
    (A.base.assignment k missing).getD (A.zero k) =
      (A.base.assignment k present).getD (A.zero k) ∧
    A.base.assignment k missing ≠ A.base.assignment k present := by
  rw [hu,hz]
  simp
theorem term_zero_extension_loss (D : Formation.Premodel E M P K R V)
    [AddCommMonoid W] (T : Admitted D → W) (external : Candidate P M K R V → W)
    (missing : Candidate P M K R V) (present : Admitted D)
    (hu : ¬ Formation.admitted D missing)
    (h0 : external missing = 0) (hp : external present.val = T present) (ht : T present = 0) :
    external missing = external present.val ∧ missing ≠ present.val := by
  refine ⟨h0.trans (hp.trans ht).symm,?_⟩
  intro he
  exact hu (he.symm ▸ present.property)

/- Concrete model builder with one expression/configuration/kind and a
   common support element. No constraints on the supplied partial assignment. -/
def oneModel (M0 R0 Z : Type) (q : M0 → Option Z) (z : Z) (rpred : R0 → Prop) :
    L01.AnchoredPremodel Unit M0 Unit Unit R0 Unit (fun _ => Z) where
  base := {
    exprAdm := fun _ => True
    exprDes := fun _ => True
    restriction := fun _ _ => True
    realization := fun _ _ => True
    cfgAdm := fun _ => True
    coherent := fun _ => True
    boundary := fun _ => True
    active := fun _ _ => True
    assignment := fun _ a => q a
    role := fun _ _ _ r => rpred r }
  signature := L01.emptySignature
  records := {
    relation := fun r => nomatch r
    annotation := fun i => nomatch i }
  exprAnchor := fun _ _ => some ()
  cfgAnchor := fun _ _ => some ()
  active_exact := by
    intro p a
    exact ⟨fun _ => ⟨(),rfl⟩,fun _ => True.intro⟩
  zero := fun _ => z
theorem one_model_describable (M0 R0 Z : Type) (q : M0 → Option Z) (z : Z) (rpred : R0 → Prop) :
    Formation.psi (oneModel M0 R0 Z q z rpred).base () :=
  ⟨(),(),True.intro,True.intro,True.intro,True.intro,True.intro,True.intro⟩
theorem one_model_core (M0 R0 Z : Type) (q : M0 → Option Z) (z : Z) (rpred : R0 → Prop) :
    L01.primitiveCore (oneModel M0 R0 Z q z rpred) := by
  refine ⟨?_,⟨?_,?_,?_⟩,?_,?_⟩
  · intro e he
    exact he
  · intro H e hr
    exact (L01.anchor_preserves_iff _ _).mpr (fun _ _ he => he)
  · intro H e hr
    trivial
  · intro H ha
    trivial
  · intro e p hr
    exact (L01.anchor_preserves_iff _ _).mpr (fun _ _ he => he)
  · intro k a v hv
    exact ⟨(),one_model_describable M0 R0 Z q z rpred,True.intro⟩

def emptyModel := oneModel Unit Unit Unit (fun _ => none) () (fun _ => True)
theorem empty_no_channels :
    L01.primitiveCore emptyModel ∧ Formation.psi emptyModel.base () ∧
    (∀ c : Candidate Unit Unit Unit Unit (fun _ => Unit), ¬ Formation.admitted emptyModel.base c) := by
  refine ⟨one_model_core _ _ _ _ _ _,one_model_describable _ _ _ _ _ _,?_⟩
  intro c hc
  have he : (none : Option Unit) = some c.value := hc.2.2.1
  cases he
theorem empty_not_universally_assigned :
    Formation.psi emptyModel.base () ∧ emptyModel.base.active () () ∧
    () ∉ localDomain emptyModel.base () () := by
  refine ⟨empty_no_channels.2.1,True.intro,?_⟩
  rintro ⟨_,v,hv⟩
  have he : (none : Option Unit) = some v := hv
  cases he
theorem no_channels_only_empty_family (D : Formation.Premodel E M P K R V)
    (h : ∀ c : Candidate P M K R V, ¬ Formation.admitted D c) :
    ∀ G : Finset (Admitted D), G = ∅ := by
  intro G
  ext c
  exact False.elim (h c.val c.property)
theorem empty_model_only_zero_composite {W0 : Type} [AddCommMonoid W0]
    (T : Admitted emptyModel.base → W0) (G : Finset (Admitted emptyModel.base)) :
    G = ∅ ∧ Formation.compose emptyModel.base T G = 0 := by
  have he := no_channels_only_empty_family emptyModel.base empty_no_channels.2.2 G
  exact ⟨he,by rw [he]; exact Formation.composite_empty emptyModel.base T⟩

def noRoleModel := oneModel Unit Unit Unit (fun _ => some ()) () (fun _ => False)
theorem defined_without_role :
    L01.primitiveCore noRoleModel ∧ Formation.psi noRoleModel.base () ∧
    () ∈ localDomain noRoleModel.base () () ∧
    (∀ c : Candidate Unit Unit Unit Unit (fun _ => Unit), ¬ Formation.admitted noRoleModel.base c) := by
  refine ⟨one_model_core _ _ _ _ _ _,one_model_describable _ _ _ _ _ _,⟨True.intro,(),rfl⟩,?_⟩
  intro c hc
  exact hc.2.2.2

def nontransRel (source target : L01.Expr) : Prop :=
  source = target ∨ (source = .g ∧ target = .x) ∨ (source = .x ∧ target = .y)
def nontransModel : L01.AnchoredPremodel L01.Expr Unit Unit Unit Unit Unit (fun _ => ℝ) where
  base := {
    exprAdm := fun _ => True
    exprDes := fun _ => True
    restriction := nontransRel
    realization := fun _ _ => True
    cfgAdm := fun _ => True
    coherent := fun _ => True
    boundary := fun _ => True
    active := fun _ _ => True
    assignment := fun _ _ => some 0
    role := fun _ _ _ _ => True }
  signature := L01.emptySignature
  records := {
    relation := fun r => nomatch r
    annotation := fun i => nomatch i }
  exprAnchor := fun _ _ => some ()
  cfgAnchor := fun _ _ => some ()
  active_exact := by
    intro p a
    exact ⟨fun _ => ⟨(),rfl⟩,fun _ => True.intro⟩
  zero := fun _ => 0
theorem nontransitive_witness :
    L01.primitiveCore nontransModel ∧ nontransModel.base.restriction .g .x ∧
    nontransModel.base.restriction .x .y ∧ ¬ nontransModel.base.restriction .g .y := by
  refine ⟨⟨?_,⟨?_,?_,?_⟩,?_,?_⟩,?_,?_,?_⟩
  · intro e he
    exact he
  · intro H e hr
    exact (L01.anchor_preserves_iff _ _).mpr (fun _ _ he => he)
  · intro H e hr
    trivial
  · intro H ha
    exact Or.inl rfl
  · intro e p hr
    exact (L01.anchor_preserves_iff _ _).mpr (fun _ _ he => he)
  · intro k a v hv
    exact ⟨(),⟨.g,.g,Or.inl rfl,True.intro,True.intro,True.intro,True.intro,True.intro⟩,True.intro⟩
  · exact Or.inr (Or.inl ⟨rfl,rfl⟩)
  · exact Or.inr (Or.inr ⟨rfl,rfl⟩)
  · simp [nontransModel, nontransRel]
theorem nontransitive_chain_witness :
    RestrictionChain nontransModel.base.restriction .g .y ∧ ¬ nontransModel.base.restriction .g .y :=
  ⟨RestrictionChain.extend (RestrictionChain.extend (RestrictionChain.start L01.Expr.g)
    nontransitive_witness.2.1) nontransitive_witness.2.2.1,
    nontransitive_witness.2.2.2⟩

inductive AssignmentItem where | missingItem | zeroItem | smallItem
def statusAssign : AssignmentItem → Option ℝ
  | .missingItem => none
  | .zeroItem => some 0
  | .smallItem => some (1/2)
def statusModel := oneModel AssignmentItem Unit ℝ statusAssign 0 (fun _ => True)
def realSpec : NegligibleSpec ℝ (0 : ℝ) where
  size := abs
  delta := 1
  nonnegative := abs_nonneg
  size_zero_iff := fun v => ⟨abs_eq_zero.mp,fun h => by rw [h,abs_zero]⟩
  delta_positive := by norm_num
theorem status_positive :
    L01.primitiveCore statusModel ∧
    undefinedStatus statusModel.base () () .missingItem ∧
    zeroStatus statusModel () () .zeroItem ∧
    negligibleStatus statusModel () () realSpec .smallItem := by
  refine ⟨one_model_core _ _ _ _ _ _,⟨True.intro,rfl⟩,⟨True.intro,rfl⟩,
    True.intro,1/2,rfl,?_,?_⟩
  · change (1/2 : ℝ) ≠ 0
    norm_num
  · change |(1/2 : ℝ)| ≤ 1
    rw [abs_of_nonneg (by norm_num : 0 ≤ (1/2 : ℝ))]
    norm_num

inductive ThreeRole where | plusRole | minusRole | zeroRole deriving DecidableEq
def threeRoleModel := oneModel Unit ThreeRole Unit (fun _ => some ()) () (fun _ => True)
def roleChan (r : ThreeRole) : Admitted threeRoleModel.base :=
  ⟨⟨(),(),(),(),r⟩,⟨one_model_describable _ _ _ _ _ _,True.intro,rfl,True.intro⟩⟩
def roleTerm (c : Admitted threeRoleModel.base) : ℝ :=
  match c.val.role with
  | .plusRole => 1
  | .minusRole => -1
  | .zeroRole => 0
def cancelFamily : Finset (Admitted threeRoleModel.base) := {roleChan .plusRole,roleChan .minusRole}
def zeroFamily : Finset (Admitted threeRoleModel.base) := {roleChan .zeroRole}
theorem role_channels_ne (r s : ThreeRole) (h : r ≠ s) : roleChan r ≠ roleChan s := by
  intro he
  exact h (congrArg (fun c : Admitted threeRoleModel.base => c.val.role) he)
theorem three_role_channels_exact (c : Admitted threeRoleModel.base) :
    c = roleChan c.val.role := by
  rcases c with ⟨⟨p,a,k,v,r⟩,hc⟩
  cases p
  cases a
  cases k
  cases v
  rfl
theorem noninjective_composition_witness :
    L01.primitiveCore threeRoleModel ∧ cancelFamily ≠ zeroFamily ∧
    Formation.compose threeRoleModel.base roleTerm cancelFamily = 0 ∧
    Formation.compose threeRoleModel.base roleTerm zeroFamily = 0 := by
  refine ⟨one_model_core _ _ _ _ _ _,?_,?_,?_⟩
  · intro he
    have hm : roleChan .plusRole ∈ cancelFamily := by simp [cancelFamily]
    rw [he] at hm
    exact role_channels_ne .plusRole .zeroRole (by decide) (Finset.mem_singleton.mp hm)
  · have hn : roleChan .plusRole ∉ ({roleChan .minusRole} : Finset (Admitted threeRoleModel.base)) :=
      fun h => role_channels_ne .plusRole .minusRole (by decide) (Finset.mem_singleton.mp h)
    change ({roleChan .plusRole,roleChan .minusRole} : Finset (Admitted threeRoleModel.base)).sum roleTerm = 0
    rw [Finset.sum_insert hn,Finset.sum_singleton]
    change (1 : ℝ) + (-1) = 0
    norm_num
  · exact Formation.composite_singleton _ _ _
theorem L01_fixture_closure (f : L01.Fault) :
    ∃! X : ClosureData (L01.fixture f).base ℝ,
      ClosureRules (L01.fixture f).base (L01.seedTerm f) X :=
  relative_closure_unique _ _

end
end DSDFormal.Formation.L02
