import VP16Record

namespace DSDFormal.VP16Core
open DSDFormal.VP12Concrete DSDFormal.VP13Decode DSDFormal.VP13Pinned DSDFormal.VP14Pinned DSDFormal.VP16Record
set_option maxHeartbeats 0
set_option maxRecDepth 100000
variable {U : Type*} {mem : U → U → Prop} {f : Fin 333 → U}

abbrev Raw (U : Type*) := Label → U
def pinned (f : Fin 333 → U) : Raw U := fun l => f (valueCode l)
def M (mem : U → U → Prop) (d : Raw U) (l : Label) (x : U) : Prop := mem x (d l)
def G (mem : U → U → Prop) (d : Raw U) (l : Label) (x y : U) : Prop := GraphRel mem (d l) x y
def InMapped (mem : U → U → Prop) (d : Raw U) (l : Label) (x a : U) : Prop :=
  ∃ s, G mem d l x s ∧ mem a s
def Nested (mem : U → U → Prop) (d : Raw U) (l : Label) (x a v : U) : Prop :=
  ∃ g, G mem d l x g ∧ GraphRel mem g a v
def LocalIn (mem : U → U → Prop) (d : Raw U) (l : Label) (p k a : U) : Prop :=
  ∃ q, PairCode mem q p k ∧ InMapped mem d l q a
def LocalGraph (mem : U → U → Prop) (d : Raw U) (l : Label) (p k a v : U) : Prop :=
  ∃ q, PairCode mem q p k ∧ Nested mem d l q a v
def Rel2 (mem : U → U → Prop) (d : Raw U) (l : Label) (x y : U) : Prop :=
  ∃ r, M mem d l r ∧ Tuple2 mem r x y
def Rel4 (mem : U → U → Prop) (d : Raw U) (l : Label) (p a k r : U) : Prop :=
  ∃ t, M mem d l t ∧ Tuple4 mem t p a k r
def Rel5 (mem : U → U → Prop) (d : Raw U) (l : Label) (p a k v r : U) : Prop :=
  ∃ t, M mem d l t ∧ Tuple5 mem t p a k v r

def Psi (mem : U → U → Prop) (d : Raw U) (p : U) : Prop :=
  ∃ H h, Rel2 mem d .fld_restriction H h ∧ M mem d .fld_expr_des h ∧
    Rel2 mem d .fld_realization h p ∧ M mem d .fld_cfg_adm p ∧
    M mem d .fld_coherent p ∧ M mem d .fld_boundary p

def AxiomI (mem : U → U → Prop) (d : Raw U) : Prop :=
  ∀ x, M mem d .fld_expr_des x → M mem d .fld_expr_adm x

def AxiomII (mem : U → U → Prop) (d : Raw U) : Prop :=
  (∀ H h, Rel2 mem d .fld_restriction H h →
    (∀ a, InMapped mem d .fld_matdata h a → InMapped mem d .fld_matdata H a) ∧
    (∀ a s, Nested mem d .fld_expr_anchors h a s ↔
       InMapped mem d .fld_matdata h a ∧ Nested mem d .fld_expr_anchors H a s) ∧
    M mem d .fld_expr_adm h) ∧
  (∀ H, M mem d .fld_expr_adm H → Rel2 mem d .fld_restriction H H)

def AxiomIII (mem : U → U → Prop) (d : Raw U) : Prop :=
  ∀ h p, Rel2 mem d .fld_realization h p →
    (∀ a, InMapped mem d .fld_active p a → InMapped mem d .fld_matdata h a) ∧
    (∀ a s, Nested mem d .fld_cfg_anchors p a s ↔
      InMapped mem d .fld_active p a ∧ Nested mem d .fld_expr_anchors h a s)

def ClosureIV (mem : U → U → Prop) (d : Raw U) : Prop :=
  (∀ p, M mem d .fld_psi p ↔ Psi mem d p) ∧
  (∀ p, M mem d .fld_desc p ↔ Psi mem d p) ∧
  (∀ p, M mem d .fld_cfg_class p ↔ M mem d .fld_config p ∧ M mem d .fld_desc p) ∧
  (∀ a, M mem d .fld_active_star a ↔ ∃ p, M mem d .fld_config p ∧ Psi mem d p ∧ InMapped mem d .fld_active p a) ∧
  (∀ a, M mem d .fld_active_union a ↔ ∃ p, M mem d .fld_cfg_class p ∧ InMapped mem d .fld_active p a) ∧
  (∀ a, M mem d .fld_active_union a ↔ M mem d .fld_active_star a)

def AxiomV (mem : U → U → Prop) (d : Raw U) : Prop :=
  (∀ k a, InMapped mem d .fld_assign_domains k a → M mem d .fld_kinds k ∧ M mem d .fld_active_star a) ∧
  (∀ k a, InMapped mem d .fld_assign_domains k a ↔ ∃! v, Nested mem d .fld_assign_maps k a v) ∧
  (∀ k a v, Nested mem d .fld_assign_maps k a v → InMapped mem d .fld_value_spaces k v ∧ InMapped mem d .fld_assign_domains k a) ∧
  (∀ k a v, Nested mem d .fld_assign_graphs k a v ↔ Nested mem d .fld_assign_maps k a v) ∧
  (∀ p k a, M mem d .fld_config p → (LocalIn mem d .fld_local_domains p k a ↔
     InMapped mem d .fld_assign_domains k a ∧ InMapped mem d .fld_active p a)) ∧
  (∀ p k a v, M mem d .fld_config p → (LocalGraph mem d .fld_local_graphs p k a v ↔
     Nested mem d .fld_assign_graphs k a v ∧ InMapped mem d .fld_active p a))

def ClosureVI (mem : U → U → Prop) (d : Raw U) : Prop :=
  (∀ p a k v r, Rel5 mem d .fld_universe p a k v r ↔
    M mem d .fld_config p ∧ M mem d .fld_material a ∧ M mem d .fld_kinds k ∧
    InMapped mem d .fld_value_spaces k v ∧ M mem d .fld_roles r) ∧
  (∀ p a k v r, Rel5 mem d .fld_universe p a k v r →
    (Rel5 mem d .fld_channel_pred p a k v r ↔ M mem d .fld_desc p ∧
       LocalGraph mem d .fld_local_graphs p k a v ∧ Rel4 mem d .fld_role p a k r)) ∧
  (∀ p a k v r, Rel5 mem d .fld_channels p a k v r ↔
     Rel5 mem d .fld_universe p a k v r ∧ Rel5 mem d .fld_channel_pred p a k v r)

-- All material-record/size fields actually empty, not general inheritance proof.
def EmptyInterfaces (mem : U → U → Prop) (d : Raw U) : Prop :=
  ∀ x, ¬ M mem d .fld_material_rel x ∧ ¬ M mem d .fld_material_ann x ∧
    ¬ M mem d .fld_negligible_kinds x ∧ ¬ M mem d .fld_sizes x ∧ ¬ M mem d .fld_thresholds x

-- Semantically meaningful typed-graph normal forms. Each uses exact source rows.
theorem in_mapped_exact (g : U) (x0 s0 : U) (x a : U)
    (h : ∀ x y, GraphRel mem g x y ↔ x = x0 ∧ y = s0) :
    (∃ s, GraphRel mem g x s ∧ mem a s) ↔ x = x0 ∧ mem a s0 := by
  constructor
  · rintro ⟨s,hs,ha⟩
    obtain ⟨hx,rfl⟩ := (h x s).mp hs
    exact ⟨hx,ha⟩
  · rintro ⟨hx,ha⟩
    exact ⟨s0,(h x s0).mpr ⟨hx,rfl⟩,ha⟩

theorem nested_exact (g : U) (x0 g0 a0 v0 : U) (x a v : U)
    (h : ∀ x y, GraphRel mem g x y ↔ x = x0 ∧ y = g0)
    (hh : ∀ a v, GraphRel mem g0 a v ↔ a = a0 ∧ v = v0) :
    (∃ t, GraphRel mem g x t ∧ GraphRel mem t a v) ↔ x = x0 ∧ a = a0 ∧ v = v0 := by
  constructor
  · rintro ⟨t,ht,ha⟩
    obtain ⟨hx,rfl⟩ := (h x t).mp ht
    exact ⟨hx,(hh a v).mp ha⟩
  · rintro ⟨hx,ha,hv⟩
    exact ⟨g0,(h x g0).mpr ⟨hx,rfl⟩,(hh a v).mpr ⟨ha,hv⟩⟩

theorem norm_mat (hD : Exact mem fastKids f) (x a : U) :
    InMapped mem (pinned f) .fld_matdata x a ↔ x = f idx11 ∧ a = f idx4 := by
  change (∃ S, GraphRel mem (f idx69) x S ∧ mem a S) ↔ _
  rw [in_mapped_exact _ _ _ x a (exact_matdata hD), members_material hD]

theorem norm_active (hD : Exact mem fastKids f) (x a : U) :
    InMapped mem (pinned f) .fld_active x a ↔ x = f idx30 ∧ a = f idx4 := by
  change (∃ S, GraphRel mem (f idx82) x S ∧ mem a S) ↔ _
  rw [in_mapped_exact _ _ _ x a (exact_active hD), members_material hD]

theorem norm_domain (hD : Exact mem fastKids f) (x a : U) :
    InMapped mem (pinned f) .fld_assign_domains x a ↔ x = f idx43 ∧ a = f idx4 := by
  change (∃ S, GraphRel mem (f idx95) x S ∧ mem a S) ↔ _
  rw [in_mapped_exact _ _ _ x a (exact_assign_domains hD), members_material hD]

theorem norm_val (hD : Exact mem fastKids f) (x a : U) :
    InMapped mem (pinned f) .fld_value_spaces x a ↔ x = f idx43 ∧ a = f idx70 := by
  change (∃ S, GraphRel mem (f idx134) x S ∧ mem a S) ↔ _
  rw [in_mapped_exact _ _ _ x a (exact_value_spaces hD), members_value_space hD]

theorem norm_local_domain_key (hD : Exact mem fastKids f) (x a : U) :
    InMapped mem (pinned f) .fld_local_domains x a ↔ x = f idx75 ∧ a = f idx4 := by
  change (∃ S, GraphRel mem (f idx120) x S ∧ mem a S) ↔ _
  rw [in_mapped_exact _ _ _ x a (exact_local_domains hD), members_material hD]

theorem norm_expr_anchor (hD : Exact mem fastKids f) (x a v : U) :
    Nested mem (pinned f) .fld_expr_anchors x a v ↔ x = f idx11 ∧ a = f idx4 ∧ v = f idx2 := by
  exact nested_exact (f idx91) (f idx11) (f idx54) (f idx4) (f idx2) x a v
    (exact_expr_anchors hD) (exact_expr_anchors_inner_0 hD)

theorem norm_cfg_anchor (hD : Exact mem fastKids f) (x a v : U) :
    Nested mem (pinned f) .fld_cfg_anchors x a v ↔ x = f idx30 ∧ a = f idx4 ∧ v = f idx2 := by
  exact nested_exact (f idx93) (f idx30) (f idx54) (f idx4) (f idx2) x a v
    (exact_cfg_anchors hD) (exact_cfg_anchors_inner_0 hD)

theorem norm_assign_map (hD : Exact mem fastKids f) (x a v : U) :
    Nested mem (pinned f) .fld_assign_maps x a v ↔ x = f idx43 ∧ a = f idx4 ∧ v = f idx70 := by
  exact nested_exact (f idx153) (f idx43) (f idx116) (f idx4) (f idx70) x a v
    (exact_assign_maps hD) (exact_assign_maps_inner_0 hD)

theorem norm_assign_graph (hD : Exact mem fastKids f) (x a v : U) :
    Nested mem (pinned f) .fld_assign_graphs x a v ↔ x = f idx43 ∧ a = f idx4 ∧ v = f idx70 := by
  exact nested_exact (f idx153) (f idx43) (f idx116) (f idx4) (f idx70) x a v
    (exact_assign_graphs hD) (exact_assign_graphs_inner_0 hD)

theorem norm_local_graph_key (hD : Exact mem fastKids f) (x a v : U) :
    Nested mem (pinned f) .fld_local_graphs x a v ↔ x = f idx75 ∧ a = f idx4 ∧ v = f idx70 := by
  exact nested_exact (f idx154) (f idx75) (f idx116) (f idx4) (f idx70) x a v
    (exact_local_graphs hD) (exact_local_graphs_inner_0 hD)


theorem norm_local_domain (hD : Exact mem fastKids f) (p k a : U) :
    LocalIn mem (pinned f) .fld_local_domains p k a ↔ p = f idx30 ∧ k = f idx43 ∧ a = f idx4 := by
  constructor
  · rintro ⟨q,hq,h⟩
    obtain ⟨rfl,ha⟩ := (norm_local_domain_key hD q a).mp h
    exact ⟨(pair_code_injective mem hq (local_key_pair hD)).1,
      (pair_code_injective mem hq (local_key_pair hD)).2,ha⟩
  · rintro ⟨rfl,rfl,rfl⟩
    exact ⟨f idx75,local_key_pair hD,(norm_local_domain_key hD _ _).mpr ⟨rfl,rfl⟩⟩

theorem norm_local_graph (hD : Exact mem fastKids f) (p k a v : U) :
    LocalGraph mem (pinned f) .fld_local_graphs p k a v ↔ p = f idx30 ∧ k = f idx43 ∧ a = f idx4 ∧ v = f idx70 := by
  constructor
  · rintro ⟨q,hq,h⟩
    obtain ⟨rfl,ha,hv⟩ := (norm_local_graph_key hD q a v).mp h
    exact ⟨(pair_code_injective mem hq (local_key_pair hD)).1,
      (pair_code_injective mem hq (local_key_pair hD)).2,ha,hv⟩
  · rintro ⟨rfl,rfl,rfl,rfl⟩
    exact ⟨f idx75,local_key_pair hD,(norm_local_graph_key hD _ _ _).mpr ⟨rfl,rfl,rfl⟩⟩

theorem norm_restriction (hD : Exact mem fastKids f) (x0 x1 : U) :
    Rel2 mem (pinned f) .fld_restriction x0 x1 ↔ x0 = f idx11 ∧ x1 = f idx11 :=
  tuple_restriction hD x0 x1

theorem norm_realization (hD : Exact mem fastKids f) (x0 x1 : U) :
    Rel2 mem (pinned f) .fld_realization x0 x1 ↔ x0 = f idx11 ∧ x1 = f idx30 :=
  tuple_realization hD x0 x1

theorem norm_role (hD : Exact mem fastKids f) (x0 x1 x2 x3 : U) :
    Rel4 mem (pinned f) .fld_role x0 x1 x2 x3 ↔ x0 = f idx30 ∧ x1 = f idx4 ∧ x2 = f idx43 ∧ x3 = f idx55 :=
  tuple_role hD x0 x1 x2 x3

theorem norm_universe (hD : Exact mem fastKids f) (x0 x1 x2 x3 x4 : U) :
    Rel5 mem (pinned f) .fld_universe x0 x1 x2 x3 x4 ↔ x0 = f idx30 ∧ x1 = f idx4 ∧ x2 = f idx43 ∧ x3 = f idx70 ∧ x4 = f idx55 :=
  tuple_universe hD x0 x1 x2 x3 x4

theorem norm_channel_pred (hD : Exact mem fastKids f) (x0 x1 x2 x3 x4 : U) :
    Rel5 mem (pinned f) .fld_channel_pred x0 x1 x2 x3 x4 ↔ x0 = f idx30 ∧ x1 = f idx4 ∧ x2 = f idx43 ∧ x3 = f idx70 ∧ x4 = f idx55 :=
  tuple_channel_pred hD x0 x1 x2 x3 x4

theorem norm_channels (hD : Exact mem fastKids f) (x0 x1 x2 x3 x4 : U) :
    Rel5 mem (pinned f) .fld_channels x0 x1 x2 x3 x4 ↔ x0 = f idx30 ∧ x1 = f idx4 ∧ x2 = f idx43 ∧ x3 = f idx70 ∧ x4 = f idx55 :=
  tuple_channels hD x0 x1 x2 x3 x4


theorem norm_psi (hD : Exact mem fastKids f) (p : U) :
    Psi mem (pinned f) p ↔ p = f idx30 := by
  constructor
  · rintro ⟨H,h,_,_,hr,_,_,_⟩
    exact (norm_realization hD h p).mp hr |>.2
  · intro hp
    subst p
    exact ⟨f idx11,f idx11,(norm_restriction hD _ _).mpr ⟨rfl,rfl⟩,
      (members_expr_des hD _).mpr rfl,(norm_realization hD _ _).mpr ⟨rfl,rfl⟩,
      (members_cfg_adm hD _).mpr rfl,(members_coherent hD _).mpr rfl,
      (members_boundary hD _).mpr rfl⟩

theorem axiom_I (hD : Exact mem fastKids f) : AxiomI mem (pinned f) := by
  intro x hx
  exact (members_expr_adm hD x).mpr ((members_expr_des hD x).mp hx)

theorem axiom_II (hD : Exact mem fastKids f) : AxiomII mem (pinned f) := by
  constructor
  · intro H h hr
    obtain ⟨rfl,rfl⟩ := (norm_restriction hD H h).mp hr
    refine ⟨fun _ ha => ha,?_,(members_expr_adm hD _).mpr rfl⟩
    intro a s
    rw [norm_expr_anchor hD,norm_mat hD]
    tauto
  · intro H hH
    have he := (members_expr_adm hD H).mp hH
    subst H
    exact (norm_restriction hD _ _).mpr ⟨rfl,rfl⟩

theorem axiom_III (hD : Exact mem fastKids f) : AxiomIII mem (pinned f) := by
  intro h p hr
  obtain ⟨rfl,rfl⟩ := (norm_realization hD h p).mp hr
  constructor
  · intro a ha
    exact (norm_mat hD _ _).mpr ⟨rfl,(norm_active hD _ _).mp ha |>.2⟩
  · intro a s
    rw [norm_cfg_anchor hD,norm_active hD,norm_expr_anchor hD]
    tauto

theorem closure_IV (hD : Exact mem fastKids f) : ClosureIV mem (pinned f) := by
  refine ⟨?_,?_,?_,?_,?_,?_⟩
  · intro p
    exact (members_psi hD p).trans (norm_psi hD p).symm
  · intro p
    exact (members_desc hD p).trans (norm_psi hD p).symm
  · intro p
    change mem p (f idx49) ↔ mem p (f idx49) ∧ mem p (f idx49)
    tauto
  · intro a
    change mem a (f idx23) ↔ ∃ p, mem p (f idx49) ∧ Psi mem (pinned f) p ∧ InMapped mem (pinned f) .fld_active p a
    simp only [members_active_star hD, members_config hD,norm_psi hD,norm_active hD]
    constructor
    · intro ha
      exact ⟨f idx30,rfl,rfl,rfl,ha⟩
    · rintro ⟨_,_,_,_,ha⟩
      exact ha
  · intro a
    change mem a (f idx23) ↔ ∃ p, mem p (f idx49) ∧ InMapped mem (pinned f) .fld_active p a
    simp only [members_active_union hD,members_cfg_class hD,norm_active hD]
    constructor
    · intro ha
      exact ⟨f idx30,rfl,rfl,ha⟩
    · rintro ⟨_,_,_,ha⟩
      exact ha
  · intro a
    change mem a (f idx23) ↔ mem a (f idx23)
    rfl

theorem axiom_V (hD : Exact mem fastKids f) : AxiomV mem (pinned f) := by
  refine ⟨?_,?_,?_,?_,?_,?_⟩
  · intro k a h
    obtain ⟨hk,ha⟩ := (norm_domain hD k a).mp h
    exact ⟨(members_kinds hD k).mpr hk,(members_active_star hD a).mpr ha⟩
  · intro k a
    rw [norm_domain hD]
    constructor
    · rintro ⟨hk,ha⟩
      refine ⟨f idx70,(norm_assign_map hD _ _ _).mpr ⟨hk,ha,rfl⟩,?_⟩
      intro v hv
      exact (norm_assign_map hD _ _ _).mp hv |>.2.2
    · rintro ⟨v,hv,_⟩
      exact ⟨(norm_assign_map hD _ _ _).mp hv |>.1,(norm_assign_map hD _ _ _).mp hv |>.2.1⟩
  · intro k a v h
    obtain ⟨hk,ha,hv⟩ := (norm_assign_map hD k a v).mp h
    exact ⟨(norm_val hD k v).mpr ⟨hk,hv⟩,(norm_domain hD k a).mpr ⟨hk,ha⟩⟩
  · intro k a v
    exact (norm_assign_graph hD k a v).trans (norm_assign_map hD k a v).symm
  · intro p k a hp
    have he := (members_config hD p).mp hp
    subst p
    rw [norm_local_domain hD,norm_domain hD,norm_active hD]
    tauto
  · intro p k a v hp
    have he := (members_config hD p).mp hp
    subst p
    rw [norm_local_graph hD,norm_assign_graph hD,norm_active hD]
    tauto

theorem closure_VI (hD : Exact mem fastKids f) : ClosureVI mem (pinned f) := by
  refine ⟨?_,?_,?_⟩
  · intro p a k v r
    rw [norm_universe hD,norm_val hD]
    change (_ = _ ∧ _ = _ ∧ _ = _ ∧ _ = _ ∧ _ = _) ↔
      mem p (f idx49) ∧ mem a (f idx23) ∧ mem k (f idx65) ∧
      (k = f idx43 ∧ v = f idx70) ∧ mem r (f idx78)
    rw [members_config hD,members_material hD,members_kinds hD,members_roles hD]
    tauto
  · intro p a k v r hu
    obtain ⟨rfl,rfl,rfl,rfl,rfl⟩ := (norm_universe hD p a k v r).mp hu
    rw [norm_channel_pred hD,norm_local_graph hD,norm_role hD]
    change _ ↔ mem (f idx30) (f idx49) ∧ _
    rw [members_desc hD]
    tauto
  · intro p a k v r
    rw [norm_channels hD,norm_universe hD,norm_channel_pred hD]
    tauto

theorem empty_interfaces (hD : Exact mem fastKids f) : EmptyInterfaces mem (pinned f) := by
  intro x
  exact ⟨members_material_rel hD x,members_material_ann hD x,members_negligible_kinds hD x,
    members_sizes hD x,members_thresholds hD x⟩

/-- Source-stage assertions on the SAME raw record, not separate witnesses. -/
theorem joint_core_and_closures (hD : Exact mem fastKids f) :
    AxiomI mem (pinned f) ∧ AxiomII mem (pinned f) ∧ AxiomIII mem (pinned f) ∧
    ClosureIV mem (pinned f) ∧ AxiomV mem (pinned f) ∧ ClosureVI mem (pinned f) ∧
    EmptyInterfaces mem (pinned f) :=
  ⟨axiom_I hD,axiom_II hD,axiom_III hD,closure_IV hD,axiom_V hD,closure_VI hD,empty_interfaces hD⟩

end DSDFormal.VP16Core
#print axioms DSDFormal.VP16Core.in_mapped_exact
#print axioms DSDFormal.VP16Core.nested_exact
#print axioms DSDFormal.VP16Core.norm_mat
#print axioms DSDFormal.VP16Core.norm_active
#print axioms DSDFormal.VP16Core.norm_domain
#print axioms DSDFormal.VP16Core.norm_val
#print axioms DSDFormal.VP16Core.norm_local_domain_key
#print axioms DSDFormal.VP16Core.norm_expr_anchor
#print axioms DSDFormal.VP16Core.norm_cfg_anchor
#print axioms DSDFormal.VP16Core.norm_assign_map
#print axioms DSDFormal.VP16Core.norm_assign_graph
#print axioms DSDFormal.VP16Core.norm_local_graph_key
#print axioms DSDFormal.VP16Core.norm_local_domain
#print axioms DSDFormal.VP16Core.norm_local_graph
#print axioms DSDFormal.VP16Core.norm_restriction
#print axioms DSDFormal.VP16Core.norm_realization
#print axioms DSDFormal.VP16Core.norm_role
#print axioms DSDFormal.VP16Core.norm_universe
#print axioms DSDFormal.VP16Core.norm_channel_pred
#print axioms DSDFormal.VP16Core.norm_channels
#print axioms DSDFormal.VP16Core.norm_psi
#print axioms DSDFormal.VP16Core.axiom_I
#print axioms DSDFormal.VP16Core.axiom_II
#print axioms DSDFormal.VP16Core.axiom_III
#print axioms DSDFormal.VP16Core.closure_IV
#print axioms DSDFormal.VP16Core.axiom_V
#print axioms DSDFormal.VP16Core.closure_VI
#print axioms DSDFormal.VP16Core.empty_interfaces
#print axioms DSDFormal.VP16Core.joint_core_and_closures
