import VP18BOption

/-! A projection of the raw descriptor onto the operational formation core.
    Uses the existing Formation.Premodel and L01.AnchoredPremodel unchanged.
    Material interpretation is supplied; raw signature/size/term transport
    and actual VP17 specialization remain separate obligations. -/
namespace DSDFormal.VP18BCore
open DSDFormal.VP13Decode DSDFormal.VP18BGraph DSDFormal.VP18BOption
open DSDFormal.Formation
open DSDFormal.Formation.L01
open DSDFormal.Formation.L02
universe u

variable {U : Type u} {mem : U → U → Prop}

/-- Field names match the primitive subset of VP16Record.Label. This is a
    projection, not an alternative full 55-field descriptor encoding. -/
structure CoreCodes (U : Type u) where
  expr : U
  material : U
  config : U
  kinds : U
  roles : U
  support : U
  expr_adm : U
  expr_des : U
  restriction : U
  realization : U
  cfg_adm : U
  coherent : U
  boundary : U
  matdata : U
  active : U
  expr_anchors : U
  cfg_anchors : U
  value_spaces : U
  value_zero : U
  assign_domains : U
  assign_maps : U
  role : U


def InMapped (mem : U → U → Prop) (g x a : U) : Prop :=
  ∃ S, GraphRel mem g x S ∧ mem a S

/-- Right-associated Kuratowski tuple, as in VP16Record.Tuple4. -/
def Tuple4 (mem : U → U → Prop) (r x0 x1 x2 x3 : U) : Prop :=
  ∃ t0 t1, PairCode mem r x0 t0 ∧ PairCode mem t0 x1 t1 ∧ PairCode mem t1 x2 x3

def Rel4 (mem : U → U → Prop) (g p a k r : U) : Prop :=
  ∃ t, mem t g ∧ Tuple4 mem t p a k r

theorem tuple4_coords {t p a k r P A K R : U}
    (h : Tuple4 mem t p a k r) (h' : Tuple4 mem t P A K R) :
    p = P ∧ a = A ∧ k = K ∧ r = R := by
  obtain ⟨t0,t1,h0,h1,h2⟩ := h
  obtain ⟨s0,s1,j0,j1,j2⟩ := h'
  obtain ⟨e0,e⟩ := pair_code_injective mem h0 j0
  subst s0
  obtain ⟨e1,e⟩ := pair_code_injective mem h1 j1
  subst s1
  obtain ⟨e2,e3⟩ := pair_code_injective mem h2 j2
  exact ⟨e0,e1,e2,e3⟩

/-- For a relation, require every actual row to encode a tuple of its declared
    sorts; mere well-typed lookups would miss non-tuple junk rows. -/
def ExactRel2 (mem : U → U → Prop) (g : U) (A B : U → Prop) : Prop :=
  ∀ t, mem t g → ∃ a b, A a ∧ B b ∧ PairCode mem t a b

def ExactRel4 (mem : U → U → Prop) (g : U) (A B C D : U → Prop) : Prop :=
  ∀ t, mem t g → ∃ a b c d, A a ∧ B b ∧ C c ∧ D d ∧ Tuple4 mem t a b c d

theorem rel2_sound {g : U} {A B : U → Prop} (h : ExactRel2 mem g A B)
    {a b : U} (hab : GraphRel mem g a b) : A a ∧ B b := by
  obtain ⟨t,ht,hp⟩ := hab
  obtain ⟨a',b',ha,hb,hp'⟩ := h t ht
  obtain ⟨rfl,rfl⟩ := pair_code_injective mem hp hp'
  exact ⟨ha,hb⟩

theorem rel4_sound {g : U} {A B C D : U → Prop} (h : ExactRel4 mem g A B C D)
    {a b c d : U} (hab : Rel4 mem g a b c d) : A a ∧ B b ∧ C c ∧ D d := by
  obtain ⟨t,ht,hp⟩ := hab
  obtain ⟨a',b',c',d',ha,hb,hc,hd,hp'⟩ := h t ht
  obtain ⟨rfl,rfl,rfl,rfl⟩ := tuple4_coords hp hp'
  exact ⟨ha,hb,hc,hd⟩

/-- All primitive operational map fields are exact, including outer graph
    rows, set-valued ranges, dependent value spaces and inner map domains. -/
structure WellTyped (mem : U → U → Prop) (d : CoreCodes U) : Prop where
  matdata_exact : ExactGraph mem d.matdata (fun e => mem e d.expr)
    (fun _ S => ∀ a, mem a S → mem a d.material)
  active_exact : ExactGraph mem d.active (fun p => mem p d.config)
    (fun _ S => ∀ a, mem a S → mem a d.material)
  expr_anchors_exact : ExactNested mem d.expr_anchors (fun e => mem e d.expr)
    (InMapped mem d.matdata) (fun _ _ s => mem s d.support)
  cfg_anchors_exact : ExactNested mem d.cfg_anchors (fun p => mem p d.config)
    (InMapped mem d.active) (fun _ _ s => mem s d.support)
  value_spaces_exact : ExactGraph mem d.value_spaces (fun k => mem k d.kinds)
    (fun _ _ => True)
  value_zero_exact : ExactGraph mem d.value_zero (fun k => mem k d.kinds)
    (InMapped mem d.value_spaces)
  assign_domains_exact : ExactGraph mem d.assign_domains (fun k => mem k d.kinds)
    (fun _ S => ∀ a, mem a S → mem a d.material)
  assign_maps_exact : ExactNested mem d.assign_maps (fun k => mem k d.kinds)
    (InMapped mem d.assign_domains) (fun k _ v => InMapped mem d.value_spaces k v)
  restriction_exact : ExactRel2 mem d.restriction (fun x => mem x d.expr) (fun x => mem x d.expr)
  realization_exact : ExactRel2 mem d.realization (fun x => mem x d.expr) (fun x => mem x d.config)
  role_exact : ExactRel4 mem d.role (fun x => mem x d.config) (fun x => mem x d.material)
    (fun x => mem x d.kinds) (fun x => mem x d.roles)
  expr_adm_typed : ∀ x, mem x d.expr_adm → mem x d.expr
  expr_des_typed : ∀ x, mem x d.expr_des → mem x d.expr
  cfg_adm_typed : ∀ x, mem x d.cfg_adm → mem x d.config
  coherent_typed : ∀ x, mem x d.coherent → mem x d.config
  boundary_typed : ∀ x, mem x d.boundary → mem x d.config

abbrev Carrier (mem : U → U → Prop) (S : U) := {x // mem x S}
abbrev Values (mem : U → U → Prop) (d : CoreCodes U) (k : Carrier mem d.kinds) :=
  {v // InMapped mem d.value_spaces k.val v}

theorem mapped_typed {g : U} {I C : U → Prop}
    (h : ExactGraph mem g I (fun _ S => ∀ a, mem a S → C a))
    {i a : U} (hm : InMapped mem g i a) : I i ∧ C a := by
  obtain ⟨S,hs,ha⟩ := hm
  exact ⟨(h.sound _ _ hs).1,(h.sound _ _ hs).2 a ha⟩

noncomputable def toPremodel {d : CoreCodes U} (h : WellTyped mem d) :
    Formation.Premodel (Carrier mem d.expr) (Carrier mem d.material)
    (Carrier mem d.config) (Carrier mem d.kinds) (Carrier mem d.roles) (Values mem d) where
  exprAdm e := mem e.val d.expr_adm
  exprDes e := mem e.val d.expr_des
  restriction H e := GraphRel mem d.restriction H.val e.val
  realization e p := GraphRel mem d.realization e.val p.val
  cfgAdm p := mem p.val d.cfg_adm
  coherent p := mem p.val d.coherent
  boundary p := mem p.val d.boundary
  active p a := InMapped mem d.active p.val a.val
  assignment k a := optionOfNested h.assign_maps_exact k a.val
  role p a k r := Rel4 mem d.role p.val a.val k.val r.val

noncomputable def exprAnchor {d : CoreCodes U} (h : WellTyped mem d)
    (e : Carrier mem d.expr) (a : Carrier mem d.material) :
    Option (Carrier mem d.support) :=
  optionOfNested h.expr_anchors_exact e a.val

noncomputable def cfgAnchor {d : CoreCodes U} (h : WellTyped mem d)
    (p : Carrier mem d.config) (a : Carrier mem d.material) :
    Option (Carrier mem d.support) :=
  optionOfNested h.cfg_anchors_exact p a.val

theorem expr_material_iff {d : CoreCodes U} (h : WellTyped mem d)
    (e : Carrier mem d.expr) (a : Carrier mem d.material) :
    a ∈ anchorDomain (exprAnchor h e) ↔ InMapped mem d.matdata e.val a.val :=
  option_domain_iff h.expr_anchors_exact e a.val

noncomputable def toAnchored {d : CoreCodes U} (h : WellTyped mem d)
    (Sig : MaterialSignature.{u}) (records : MaterialInterpretation Sig (Carrier mem d.material)) :
    AnchoredPremodel (Carrier mem d.expr) (Carrier mem d.material)
    (Carrier mem d.config) (Carrier mem d.kinds) (Carrier mem d.roles)
    (Carrier mem d.support) (Values mem d) where
  base := toPremodel h
  signature := Sig
  records := records
  exprAnchor := exprAnchor h
  cfgAnchor := cfgAnchor h
  active_exact := fun p a => (option_domain_iff h.cfg_anchors_exact p a.val).symm
  zero := fun k => decode h.value_zero_exact k

def RawPsi (mem : U → U → Prop) (d : CoreCodes U) (p : U) : Prop :=
  ∃ H e, GraphRel mem d.restriction H e ∧ mem e d.expr_des ∧
    GraphRel mem d.realization e p ∧ mem p d.cfg_adm ∧ mem p d.coherent ∧ mem p d.boundary

theorem psi_iff {d : CoreCodes U} (h : WellTyped mem d) (p : Carrier mem d.config) :
    Formation.psi (toPremodel h) p ↔ RawPsi mem d p.val := by
  constructor
  · rintro ⟨H,e,hr,hd,hz,ha,hc,hb⟩
    exact ⟨H.val,e.val,hr,hd,hz,ha,hc,hb⟩
  · rintro ⟨H,e,hr,hd,hz,ha,hc,hb⟩
    obtain ⟨hH,he⟩ := rel2_sound h.restriction_exact hr
    exact ⟨⟨H,hH⟩,⟨e,he⟩,hr,hd,hz,ha,hc,hb⟩

def RawActiveStar (mem : U → U → Prop) (d : CoreCodes U) (a : U) : Prop :=
  ∃ p, mem p d.config ∧ RawPsi mem d p ∧ InMapped mem d.active p a

theorem active_union_iff {d : CoreCodes U} (h : WellTyped mem d) (a : Carrier mem d.material) :
    Formation.activeUnion (toPremodel h) a ↔ RawActiveStar mem d a.val := by
  constructor
  · rintro ⟨p,hp,ha⟩
    exact ⟨p.val,p.property,(psi_iff h p).mp hp,ha⟩
  · rintro ⟨p,hp,hs,ha⟩
    exact ⟨⟨p,hp⟩,(psi_iff h ⟨p,hp⟩).mpr hs,ha⟩

theorem assignment_domain_iff {d : CoreCodes U} (h : WellTyped mem d)
    (k : Carrier mem d.kinds) (a : Carrier mem d.material) :
    a ∈ assignmentDomain (toPremodel h) k ↔ InMapped mem d.assign_domains k.val a.val :=
  option_domain_iff h.assign_maps_exact k a.val

theorem assignment_graph_iff {d : CoreCodes U} (h : WellTyped mem d)
    (k : Carrier mem d.kinds) (a : Carrier mem d.material) (v : Values mem d k) :
    (a,v) ∈ assignmentGraph (toPremodel h) k ↔ NestedLookup mem d.assign_maps k.val a.val v.val :=
  option_some_iff h.assign_maps_exact k a.val v

theorem local_graph_iff {d : CoreCodes U} (h : WellTyped mem d)
    (p : Carrier mem d.config) (k : Carrier mem d.kinds) (a : Carrier mem d.material) (v : Values mem d k) :
    (a,v) ∈ localGraph (toPremodel h) p k ↔
      InMapped mem d.active p.val a.val ∧ NestedLookup mem d.assign_maps k.val a.val v.val := by
  exact and_congr Iff.rfl (assignment_graph_iff h k a v)

theorem admitted_iff {d : CoreCodes U} (h : WellTyped mem d)
    (c : Channel (Carrier mem d.config) (Carrier mem d.material) (Carrier mem d.kinds)
      (Carrier mem d.roles) (Values mem d)) :
    Formation.admitted (toPremodel h) c ↔
      RawPsi mem d c.config.val ∧ InMapped mem d.active c.config.val c.material.val ∧
       NestedLookup mem d.assign_maps c.kind.val c.material.val c.value.val ∧
       Rel4 mem d.role c.config.val c.material.val c.kind.val c.role.val := by
  exact and_congr (psi_iff h c.config)
    (and_congr Iff.rfl (and_congr (option_some_iff h.assign_maps_exact c.kind c.material.val c.value) Iff.rfl))

/-- Raw operational clauses. V uses expanded activeStar, not an assumed
    arbitrary independent label. Restriction/realization preservation is
    directional; the opposite direction restricted to the target domain
    follows using totality and uniqueness (a separate lemma below). -/
structure RawCoreLaws (mem : U → U → Prop) (d : CoreCodes U) : Prop where
  I : ∀ e, mem e d.expr_des → mem e d.expr_adm
  II_pres : ∀ H e a s, GraphRel mem d.restriction H e →
    NestedLookup mem d.expr_anchors e a s → NestedLookup mem d.expr_anchors H a s
  II_adm : ∀ H e, GraphRel mem d.restriction H e → mem e d.expr_adm
  II_id : ∀ H, mem H d.expr_adm → GraphRel mem d.restriction H H
  III : ∀ e p a s, GraphRel mem d.realization e p →
    NestedLookup mem d.cfg_anchors p a s → NestedLookup mem d.expr_anchors e a s
  V : ∀ k a, InMapped mem d.assign_domains k a → RawActiveStar mem d a

theorem raw_core_to_typed {d : CoreCodes U} (h : WellTyped mem d)
    (Sig : MaterialSignature.{u}) (records : MaterialInterpretation Sig (Carrier mem d.material))
    (laws : RawCoreLaws mem d) : primitiveCore (toAnchored h Sig records) := by
  refine ⟨?_,⟨?_,?_,?_⟩,?_,?_⟩
  · exact fun e he => laws.I e.val he
  · intro H e hr
    apply (anchor_preserves_iff _ _).mpr
    intro a s ha
    have raw := (option_some_iff h.expr_anchors_exact e a.val s).mp ha
    exact (option_some_iff h.expr_anchors_exact H a.val s).mpr (laws.II_pres _ _ _ _ hr raw)
  · exact fun H e hr => laws.II_adm H.val e.val hr
  · exact fun H ha => laws.II_id H.val ha
  · intro e p hr
    apply (anchor_preserves_iff _ _).mpr
    intro a s ha
    have raw := (option_some_iff h.cfg_anchors_exact p a.val s).mp ha
    exact (option_some_iff h.expr_anchors_exact e a.val s).mpr (laws.III _ _ _ _ hr raw)
  · intro k a v hv
    apply (active_union_iff h a).mpr
    apply laws.V k.val a.val
    exact (assignment_domain_iff h k a).mp ⟨v,hv⟩

theorem typed_core_to_raw {d : CoreCodes U} (h : WellTyped mem d)
    (Sig : MaterialSignature.{u}) (records : MaterialInterpretation Sig (Carrier mem d.material))
    (laws : primitiveCore (toAnchored h Sig records)) : RawCoreLaws mem d := by
  rcases laws with ⟨hI,⟨hII,hadm,hid⟩,hIII,hV⟩
  refine ⟨?_,?_,?_,?_,?_,?_⟩
  · intro e he
    exact hI ⟨e,h.expr_des_typed _ he⟩ he
  · intro H e a s hr ha
    obtain ⟨hH,he⟩ := rel2_sound h.restriction_exact hr
    obtain ⟨_,hs,hopt⟩ := (nested_ambient_iff h.expr_anchors_exact e a s).mp ha
    have hmat := (mapped_typed h.matdata_exact
      ((option_domain_iff h.expr_anchors_exact ⟨e,he⟩ a).mp ⟨⟨s,hs⟩,hopt⟩)).2
    have hp := (anchor_preserves_iff (exprAnchor h ⟨H,hH⟩) (exprAnchor h ⟨e,he⟩)).mp
      (hII ⟨H,hH⟩ ⟨e,he⟩ hr) ⟨a,hmat⟩ ⟨s,hs⟩ hopt
    exact (option_some_iff h.expr_anchors_exact ⟨H,hH⟩ a ⟨s,hs⟩).mp hp
  · intro H e hr
    obtain ⟨hH,he⟩ := rel2_sound h.restriction_exact hr
    exact hadm ⟨H,hH⟩ ⟨e,he⟩ hr
  · intro H hH
    exact hid ⟨H,h.expr_adm_typed _ hH⟩ hH
  · intro e p a s hr ha
    obtain ⟨he,hp⟩ := rel2_sound h.realization_exact hr
    obtain ⟨_,hs,hopt⟩ := (nested_ambient_iff h.cfg_anchors_exact p a s).mp ha
    have hmat := (mapped_typed h.active_exact
      ((option_domain_iff h.cfg_anchors_exact ⟨p,hp⟩ a).mp ⟨⟨s,hs⟩,hopt⟩)).2
    have hpr := (anchor_preserves_iff (exprAnchor h ⟨e,he⟩) (cfgAnchor h ⟨p,hp⟩)).mp
      (hIII ⟨e,he⟩ ⟨p,hp⟩ hr) ⟨a,hmat⟩ ⟨s,hs⟩ hopt
    exact (option_some_iff h.expr_anchors_exact ⟨e,he⟩ a ⟨s,hs⟩).mp hpr
  · intro k a ha
    obtain ⟨hk,hm⟩ := mapped_typed h.assign_domains_exact ha
    obtain ⟨v,hv⟩ := (assignment_domain_iff h ⟨k,hk⟩ ⟨a,hm⟩).mpr ha
    exact (active_union_iff h ⟨a,hm⟩).mp (hV ⟨k,hk⟩ ⟨a,hm⟩ v hv)

theorem raw_core_iff_typed {d : CoreCodes U} (h : WellTyped mem d)
    (Sig : MaterialSignature.{u}) (records : MaterialInterpretation Sig (Carrier mem d.material)) :
    RawCoreLaws mem d ↔ primitiveCore (toAnchored h Sig records) :=
  ⟨raw_core_to_typed h Sig records,typed_core_to_raw h Sig records⟩

/-- Recover the full raw inclusion and restriction equations of VP16's II.
    The no-junk and exact map assumptions are explicit. -/
theorem raw_II_restriction {d : CoreCodes U} (h : WellTyped mem d)
    (laws : RawCoreLaws mem d) {H e : U} (hr : GraphRel mem d.restriction H e) :
    (∀ a, InMapped mem d.matdata e a → InMapped mem d.matdata H a) ∧
    (∀ a s, NestedLookup mem d.expr_anchors e a s ↔
       InMapped mem d.matdata e a ∧ NestedLookup mem d.expr_anchors H a s) ∧
    mem e d.expr_adm := by
  have he := (rel2_sound h.restriction_exact hr).2
  exact ⟨fun a ha => nested_preservation_domain h.expr_anchors_exact h.expr_anchors_exact
    he (fun a s hs => laws.II_pres H e a s hr hs) a ha,
    fun a s => nested_restriction_iff h.expr_anchors_exact h.expr_anchors_exact
      he (fun a s hs => laws.II_pres H e a s hr hs) a s,
    laws.II_adm H e hr⟩

theorem raw_III_realization {d : CoreCodes U} (h : WellTyped mem d)
    (laws : RawCoreLaws mem d) {e p : U} (hr : GraphRel mem d.realization e p) :
    (∀ a, InMapped mem d.active p a → InMapped mem d.matdata e a) ∧
    (∀ a s, NestedLookup mem d.cfg_anchors p a s ↔
       InMapped mem d.active p a ∧ NestedLookup mem d.expr_anchors e a s) := by
  have hp := (rel2_sound h.realization_exact hr).2
  exact ⟨fun a ha => nested_preservation_domain h.expr_anchors_exact h.cfg_anchors_exact
    hp (fun a s hs => laws.III e p a s hr hs) a ha,
    fun a s => nested_restriction_iff h.expr_anchors_exact h.cfg_anchors_exact
      hp (fun a s hs => laws.III e p a s hr hs) a s⟩

/-- Reuse the audited closure expansion instead of rebuilding it. Material
    interpretation and size metadata are supplied separately; term space
    and term map have the actual admitted-channel domain. -/
noncomputable def toInput {d : CoreCodes U} (h : WellTyped mem d)
    (Sig : MaterialSignature.{u}) (records : MaterialInterpretation Sig (Carrier mem d.material))
    (sizes : (k : Carrier mem d.kinds) → Option (NegligibleSpec (Values mem d k)
      ((toAnchored h Sig records).zero k))) :
    PrimitiveInput (Carrier mem d.expr) (Carrier mem d.material)
      (Carrier mem d.config) (Carrier mem d.kinds) (Carrier mem d.roles)
      (Carrier mem d.support) (Values mem d) :=
  ⟨toAnchored h Sig records,sizes⟩

theorem raw_core_full_expansion {d : CoreCodes U} (h : WellTyped mem d)
    (Sig : MaterialSignature.{u}) (records : MaterialInterpretation Sig (Carrier mem d.material))
    (sizes : (k : Carrier mem d.kinds) → Option (NegligibleSpec (Values mem d k)
      ((toAnchored h Sig records).zero k)))
    {W : Type u} [AddCommMonoid W] (T : Admitted (toPremodel h) → W) :
    RawCoreLaws mem d ↔ Nonempty (FullExpansion (toInput h Sig records sizes) T) := by
  exact (raw_core_iff_typed h Sig records).trans
    (primitive_reduct_exact (toInput h Sig records sizes) T).symm

end DSDFormal.VP18BCore
#print axioms DSDFormal.VP18BCore.tuple4_coords
#print axioms DSDFormal.VP18BCore.rel2_sound
#print axioms DSDFormal.VP18BCore.rel4_sound
#print axioms DSDFormal.VP18BCore.mapped_typed
#print axioms DSDFormal.VP18BCore.expr_material_iff
#print axioms DSDFormal.VP18BCore.psi_iff
#print axioms DSDFormal.VP18BCore.active_union_iff
#print axioms DSDFormal.VP18BCore.assignment_domain_iff
#print axioms DSDFormal.VP18BCore.assignment_graph_iff
#print axioms DSDFormal.VP18BCore.local_graph_iff
#print axioms DSDFormal.VP18BCore.admitted_iff
#print axioms DSDFormal.VP18BCore.raw_core_to_typed
#print axioms DSDFormal.VP18BCore.typed_core_to_raw
#print axioms DSDFormal.VP18BCore.raw_core_iff_typed
#print axioms DSDFormal.VP18BCore.raw_core_full_expansion
#print axioms DSDFormal.VP18BCore.raw_II_restriction
#print axioms DSDFormal.VP18BCore.raw_III_realization
