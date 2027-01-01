import VP15PinnedAlgebra

namespace DSDFormal.VP16Record
open DSDFormal.VP12Concrete DSDFormal.VP13Decode DSDFormal.VP13Pinned DSDFormal.VP14Pinned
set_option maxHeartbeats 0
set_option maxRecDepth 100000
variable {U : Type*} {mem : U → U → Prop} {f : Fin 333 → U}

inductive Label where
  | fld_zero
  | fld_field
  | fld_one
  | fld_neg
  | fld_add
  | fld_mul
  | fld_inv
  | fld_base
  | fld_support
  | fld_sig
  | fld_material
  | fld_material_rel
  | fld_material_ann
  | fld_expr
  | fld_config
  | fld_kinds
  | fld_roles
  | fld_value_spaces
  | fld_value_zero
  | fld_negligible_kinds
  | fld_sizes
  | fld_thresholds
  | fld_matdata
  | fld_active
  | fld_expr_anchors
  | fld_cfg_anchors
  | fld_expr_adm
  | fld_expr_des
  | fld_restriction
  | fld_realization
  | fld_cfg_adm
  | fld_coherent
  | fld_boundary
  | fld_assign_domains
  | fld_assign_maps
  | fld_role
  | fld_psi
  | fld_active_star
  | fld_desc
  | fld_cfg_class
  | fld_active_union
  | fld_assign_graphs
  | fld_local_domains
  | fld_local_graphs
  | fld_universe
  | fld_channel_pred
  | fld_channels
  | fld_W
  | fld_W_zero
  | fld_W_add
  | fld_W_neg
  | fld_scalar
  | fld_term
  | fld_families
  | fld_composite
  deriving DecidableEq

def labelCode : Label → Fin 333
  | .fld_zero => idx1
  | .fld_field => idx0
  | .fld_one => idx2
  | .fld_neg => idx30
  | .fld_add => idx4
  | .fld_mul => idx11
  | .fld_inv => idx43
  | .fld_base => idx55
  | .fld_support => idx70
  | .fld_sig => idx83
  | .fld_material => idx96
  | .fld_material_rel => idx108
  | .fld_material_ann => idx121
  | .fld_expr => idx136
  | .fld_config => idx147
  | .fld_kinds => idx157
  | .fld_roles => idx162
  | .fld_value_spaces => idx167
  | .fld_value_zero => idx173
  | .fld_negligible_kinds => idx181
  | .fld_sizes => idx187
  | .fld_thresholds => idx192
  | .fld_matdata => idx196
  | .fld_active => idx200
  | .fld_expr_anchors => idx204
  | .fld_cfg_anchors => idx208
  | .fld_expr_adm => idx212
  | .fld_expr_des => idx216
  | .fld_restriction => idx220
  | .fld_realization => idx224
  | .fld_cfg_adm => idx228
  | .fld_coherent => idx232
  | .fld_boundary => idx236
  | .fld_assign_domains => idx240
  | .fld_assign_maps => idx244
  | .fld_role => idx248
  | .fld_psi => idx252
  | .fld_active_star => idx256
  | .fld_desc => idx260
  | .fld_cfg_class => idx264
  | .fld_active_union => idx268
  | .fld_assign_graphs => idx272
  | .fld_local_domains => idx276
  | .fld_local_graphs => idx280
  | .fld_universe => idx284
  | .fld_channel_pred => idx288
  | .fld_channels => idx292
  | .fld_W => idx296
  | .fld_W_zero => idx300
  | .fld_W_add => idx304
  | .fld_W_neg => idx308
  | .fld_scalar => idx312
  | .fld_term => idx316
  | .fld_families => idx320
  | .fld_composite => idx324

def valueCode : Label → Fin 333
  | .fld_zero => idx0
  | .fld_field => idx2
  | .fld_one => idx1
  | .fld_neg => idx22
  | .fld_add => idx48
  | .fld_mul => idx47
  | .fld_inv => idx29
  | .fld_base => idx51
  | .fld_support => idx8
  | .fld_sig => idx56
  | .fld_material => idx23
  | .fld_material_rel => idx0
  | .fld_material_ann => idx0
  | .fld_expr => idx33
  | .fld_config => idx49
  | .fld_kinds => idx65
  | .fld_roles => idx78
  | .fld_value_spaces => idx134
  | .fld_value_zero => idx118
  | .fld_negligible_kinds => idx0
  | .fld_sizes => idx0
  | .fld_thresholds => idx0
  | .fld_matdata => idx69
  | .fld_active => idx82
  | .fld_expr_anchors => idx91
  | .fld_cfg_anchors => idx93
  | .fld_expr_adm => idx33
  | .fld_expr_des => idx33
  | .fld_restriction => idx68
  | .fld_realization => idx81
  | .fld_cfg_adm => idx49
  | .fld_coherent => idx49
  | .fld_boundary => idx49
  | .fld_assign_domains => idx95
  | .fld_assign_maps => idx153
  | .fld_role => idx152
  | .fld_psi => idx49
  | .fld_active_star => idx23
  | .fld_desc => idx49
  | .fld_cfg_class => idx49
  | .fld_active_union => idx23
  | .fld_assign_graphs => idx153
  | .fld_local_domains => idx120
  | .fld_local_graphs => idx154
  | .fld_universe => idx171
  | .fld_channel_pred => idx171
  | .fld_channels => idx171
  | .fld_W => idx104
  | .fld_W_zero => idx83
  | .fld_W_add => idx156
  | .fld_W_neg => idx135
  | .fld_scalar => idx155
  | .fld_term => idx186
  | .fld_families => idx174
  | .fld_composite => idx189

def rowCode : Label → Fin 333
  | .fld_zero => idx9
  | .fld_field => idx17
  | .fld_one => idx27
  | .fld_neg => idx66
  | .fld_add => idx71
  | .fld_mul => idx72
  | .fld_inv => idx80
  | .fld_base => idx94
  | .fld_support => idx105
  | .fld_sig => idx117
  | .fld_material => idx133
  | .fld_material_rel => idx143
  | .fld_material_ann => idx151
  | .fld_expr => idx161
  | .fld_config => idx166
  | .fld_kinds => idx172
  | .fld_roles => idx178
  | .fld_value_spaces => idx185
  | .fld_value_zero => idx191
  | .fld_negligible_kinds => idx195
  | .fld_sizes => idx199
  | .fld_thresholds => idx203
  | .fld_matdata => idx207
  | .fld_active => idx211
  | .fld_expr_anchors => idx215
  | .fld_cfg_anchors => idx219
  | .fld_expr_adm => idx223
  | .fld_expr_des => idx227
  | .fld_restriction => idx231
  | .fld_realization => idx235
  | .fld_cfg_adm => idx239
  | .fld_coherent => idx243
  | .fld_boundary => idx247
  | .fld_assign_domains => idx251
  | .fld_assign_maps => idx255
  | .fld_role => idx259
  | .fld_psi => idx263
  | .fld_active_star => idx267
  | .fld_desc => idx271
  | .fld_cfg_class => idx275
  | .fld_active_union => idx279
  | .fld_assign_graphs => idx283
  | .fld_local_domains => idx287
  | .fld_local_graphs => idx291
  | .fld_universe => idx295
  | .fld_channel_pred => idx299
  | .fld_channels => idx303
  | .fld_W => idx307
  | .fld_W_zero => idx311
  | .fld_W_add => idx315
  | .fld_W_neg => idx319
  | .fld_scalar => idx323
  | .fld_term => idx327
  | .fld_families => idx330
  | .fld_composite => idx331

def everyLabel : List Label := [.fld_zero, .fld_field, .fld_one, .fld_neg, .fld_add, .fld_mul, .fld_inv, .fld_base, .fld_support, .fld_sig, .fld_material, .fld_material_rel, .fld_material_ann, .fld_expr, .fld_config, .fld_kinds, .fld_roles, .fld_value_spaces, .fld_value_zero, .fld_negligible_kinds, .fld_sizes, .fld_thresholds, .fld_matdata, .fld_active, .fld_expr_anchors, .fld_cfg_anchors, .fld_expr_adm, .fld_expr_des, .fld_restriction, .fld_realization, .fld_cfg_adm, .fld_coherent, .fld_boundary, .fld_assign_domains, .fld_assign_maps, .fld_role, .fld_psi, .fld_active_star, .fld_desc, .fld_cfg_class, .fld_active_union, .fld_assign_graphs, .fld_local_domains, .fld_local_graphs, .fld_universe, .fld_channel_pred, .fld_channels, .fld_W, .fld_W_zero, .fld_W_add, .fld_W_neg, .fld_scalar, .fld_term, .fld_families, .fld_composite]

theorem every_label (l : Label) : l ∈ everyLabel := by
  cases l <;> decide

def inverseLabel (i : Fin 333) : Label := match i.val with
  | 1 => .fld_zero
  | 0 => .fld_field
  | 2 => .fld_one
  | 30 => .fld_neg
  | 4 => .fld_add
  | 11 => .fld_mul
  | 43 => .fld_inv
  | 55 => .fld_base
  | 70 => .fld_support
  | 83 => .fld_sig
  | 96 => .fld_material
  | 108 => .fld_material_rel
  | 121 => .fld_material_ann
  | 136 => .fld_expr
  | 147 => .fld_config
  | 157 => .fld_kinds
  | 162 => .fld_roles
  | 167 => .fld_value_spaces
  | 173 => .fld_value_zero
  | 181 => .fld_negligible_kinds
  | 187 => .fld_sizes
  | 192 => .fld_thresholds
  | 196 => .fld_matdata
  | 200 => .fld_active
  | 204 => .fld_expr_anchors
  | 208 => .fld_cfg_anchors
  | 212 => .fld_expr_adm
  | 216 => .fld_expr_des
  | 220 => .fld_restriction
  | 224 => .fld_realization
  | 228 => .fld_cfg_adm
  | 232 => .fld_coherent
  | 236 => .fld_boundary
  | 240 => .fld_assign_domains
  | 244 => .fld_assign_maps
  | 248 => .fld_role
  | 252 => .fld_psi
  | 256 => .fld_active_star
  | 260 => .fld_desc
  | 264 => .fld_cfg_class
  | 268 => .fld_active_union
  | 272 => .fld_assign_graphs
  | 276 => .fld_local_domains
  | 280 => .fld_local_graphs
  | 284 => .fld_universe
  | 288 => .fld_channel_pred
  | 292 => .fld_channels
  | 296 => .fld_W
  | 300 => .fld_W_zero
  | 304 => .fld_W_add
  | 308 => .fld_W_neg
  | 312 => .fld_scalar
  | 316 => .fld_term
  | 320 => .fld_families
  | 324 => .fld_composite
  | _ => .fld_zero

theorem label_injective : Function.Injective labelCode := by
  have hl : ∀ l : Label, inverseLabel (labelCode l) = l := by
    intro l
    cases l <;> rfl
  exact Function.LeftInverse.injective hl

theorem exact_rows : everyLabel.map (fun l => (rowCode l,labelCode l,valueCode l)) = rows_record := by
  decide

theorem record_lookup (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx332) x y ↔ ∃ l : Label, x = f (labelCode l) ∧ y = f (valueCode l) := by
  rw [graph_record hD x y, ← exact_rows]
  constructor
  · rintro ⟨r,hr,hx,hy⟩
    obtain ⟨l,_,rfl⟩ := List.mem_map.mp hr
    exact ⟨l,hx,hy⟩
  · rintro ⟨l,hx,hy⟩
    exact ⟨_, List.mem_map.mpr ⟨l,every_label l,rfl⟩,hx,hy⟩

theorem record_label_value (hD : Exact mem fastKids f) (hi : Function.Injective f) (l : Label) (y : U) :
    GraphRel mem (f idx332) (f (labelCode l)) y ↔ y = f (valueCode l) := by
  rw [record_lookup hD]
  constructor
  · rintro ⟨k,hk,hy⟩
    have he := label_injective (hi hk)
    subst k
    exact hy
  · intro hy
    exact ⟨l,rfl,hy⟩

theorem graph_single_iff (g a b : U) (rows : List (Fin 333 × Fin 333 × Fin 333))
    (r : Fin 333 × Fin 333 × Fin 333) (hr : rows = [r])
    (h : ∀ x y, GraphRel mem g x y ↔ ∃ t ∈ rows, x = f t.2.1 ∧ y = f t.2.2)
    (ha : f r.2.1 = a) (hb : f r.2.2 = b) (x y : U) :
    GraphRel mem g x y ↔ x = a ∧ y = b := by
  rw [h x y, hr]
  constructor
  · rintro ⟨t,ht,hx,hy⟩
    have he := List.mem_singleton.mp ht
    subst t
    exact ⟨hx.trans ha,hy.trans hb⟩
  · rintro ⟨hx,hy⟩
    exact ⟨r,by simp,hx.trans ha.symm,hy.trans hb.symm⟩

theorem exact_W_add (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx156) x y ↔ x = f idx119 ∧ y = f idx83 :=
  graph_single_iff _ _ _ rows_W_add (idx146,idx119,idx83) rfl (graph_W_add hD) rfl rfl x y

theorem exact_W_neg (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx135) x y ↔ x = f idx83 ∧ y = f idx83 :=
  graph_single_iff _ _ _ rows_W_neg (idx119,idx83,idx83) rfl (graph_W_neg hD) rfl rfl x y

theorem exact_active (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx82) x y ↔ x = f idx30 ∧ y = f idx23 :=
  graph_single_iff _ _ _ rows_active (idx67,idx30,idx23) rfl (graph_active hD) rfl rfl x y

theorem exact_assign_domains (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx95) x y ↔ x = f idx43 ∧ y = f idx23 :=
  graph_single_iff _ _ _ rows_assign_domains (idx79,idx43,idx23) rfl (graph_assign_domains hD) rfl rfl x y

theorem exact_assign_graphs (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx153) x y ↔ x = f idx43 ∧ y = f idx116 :=
  graph_single_iff _ _ _ rows_assign_graphs (idx140,idx43,idx116) rfl (graph_assign_graphs hD) rfl rfl x y

theorem exact_assign_graphs_inner_0 (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx116) x y ↔ x = f idx4 ∧ y = f idx70 :=
  graph_single_iff _ _ _ rows_assign_graphs_inner_0 (idx100,idx4,idx70) rfl (graph_assign_graphs_inner_0 hD) rfl rfl x y

theorem exact_assign_maps (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx153) x y ↔ x = f idx43 ∧ y = f idx116 :=
  graph_single_iff _ _ _ rows_assign_maps (idx140,idx43,idx116) rfl (graph_assign_maps hD) rfl rfl x y

theorem exact_assign_maps_inner_0 (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx116) x y ↔ x = f idx4 ∧ y = f idx70 :=
  graph_single_iff _ _ _ rows_assign_maps_inner_0 (idx100,idx4,idx70) rfl (graph_assign_maps_inner_0 hD) rfl rfl x y

theorem exact_base (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx51) x y ↔ x = f idx0 ∧ y = f idx8 :=
  graph_single_iff _ _ _ rows_base (idx32,idx0,idx8) rfl (graph_base hD) rfl rfl x y

theorem exact_cfg_anchors (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx93) x y ↔ x = f idx30 ∧ y = f idx54 :=
  graph_single_iff _ _ _ rows_cfg_anchors (idx76,idx30,idx54) rfl (graph_cfg_anchors hD) rfl rfl x y

theorem exact_cfg_anchors_inner_0 (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx54) x y ↔ x = f idx4 ∧ y = f idx2 :=
  graph_single_iff _ _ _ rows_cfg_anchors_inner_0 (idx42,idx4,idx2) rfl (graph_cfg_anchors_inner_0 hD) rfl rfl x y

theorem exact_expr_anchors (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx91) x y ↔ x = f idx11 ∧ y = f idx54 :=
  graph_single_iff _ _ _ rows_expr_anchors (idx73,idx11,idx54) rfl (graph_expr_anchors hD) rfl rfl x y

theorem exact_expr_anchors_inner_0 (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx54) x y ↔ x = f idx4 ∧ y = f idx2 :=
  graph_single_iff _ _ _ rows_expr_anchors_inner_0 (idx42,idx4,idx2) rfl (graph_expr_anchors_inner_0 hD) rfl rfl x y

theorem exact_inv (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx29) x y ↔ x = f idx1 ∧ y = f idx1 :=
  graph_single_iff _ _ _ rows_inv (idx10,idx1,idx1) rfl (graph_inv hD) rfl rfl x y

theorem exact_local_domains (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx120) x y ↔ x = f idx75 ∧ y = f idx23 :=
  graph_single_iff _ _ _ rows_local_domains (idx106,idx75,idx23) rfl (graph_local_domains hD) rfl rfl x y

theorem exact_local_graphs (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx154) x y ↔ x = f idx75 ∧ y = f idx116 :=
  graph_single_iff _ _ _ rows_local_graphs (idx141,idx75,idx116) rfl (graph_local_graphs hD) rfl rfl x y

theorem exact_local_graphs_inner_0 (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx116) x y ↔ x = f idx4 ∧ y = f idx70 :=
  graph_single_iff _ _ _ rows_local_graphs_inner_0 (idx100,idx4,idx70) rfl (graph_local_graphs_inner_0 hD) rfl rfl x y

theorem exact_matdata (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx69) x y ↔ x = f idx11 ∧ y = f idx23 :=
  graph_single_iff _ _ _ rows_matdata (idx53,idx11,idx23) rfl (graph_matdata hD) rfl rfl x y

theorem exact_term (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx186) x y ↔ x = f idx163 ∧ y = f idx83 :=
  graph_single_iff _ _ _ rows_term (idx179,idx163,idx83) rfl (graph_term hD) rfl rfl x y

theorem exact_value_spaces (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx134) x y ↔ x = f idx43 ∧ y = f idx90 :=
  graph_single_iff _ _ _ rows_value_spaces (idx114,idx43,idx90) rfl (graph_value_spaces hD) rfl rfl x y

theorem exact_value_zero (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx118) x y ↔ x = f idx43 ∧ y = f idx70 :=
  graph_single_iff _ _ _ rows_value_zero (idx103,idx43,idx70) rfl (graph_value_zero hD) rfl rfl x y

theorem members_W (hD : Exact mem fastKids f) (x : U) : mem x (f idx104) ↔ x = f idx83 :=
  singleton_row hD idx104 idx83 rfl x

theorem members_W_add (hD : Exact mem fastKids f) (x : U) : mem x (f idx156) ↔ x = f idx146 :=
  singleton_row hD idx156 idx146 rfl x

theorem members_W_neg (hD : Exact mem fastKids f) (x : U) : mem x (f idx135) ↔ x = f idx119 :=
  singleton_row hD idx135 idx119 rfl x

theorem members_active (hD : Exact mem fastKids f) (x : U) : mem x (f idx82) ↔ x = f idx67 :=
  singleton_row hD idx82 idx67 rfl x

theorem members_active_star (hD : Exact mem fastKids f) (x : U) : mem x (f idx23) ↔ x = f idx4 :=
  singleton_row hD idx23 idx4 rfl x

theorem members_active_union (hD : Exact mem fastKids f) (x : U) : mem x (f idx23) ↔ x = f idx4 :=
  singleton_row hD idx23 idx4 rfl x

theorem members_assign_domains (hD : Exact mem fastKids f) (x : U) : mem x (f idx95) ↔ x = f idx79 :=
  singleton_row hD idx95 idx79 rfl x

theorem members_assign_graphs (hD : Exact mem fastKids f) (x : U) : mem x (f idx153) ↔ x = f idx140 :=
  singleton_row hD idx153 idx140 rfl x

theorem members_assign_maps (hD : Exact mem fastKids f) (x : U) : mem x (f idx153) ↔ x = f idx140 :=
  singleton_row hD idx153 idx140 rfl x

theorem members_base (hD : Exact mem fastKids f) (x : U) : mem x (f idx51) ↔ x = f idx32 :=
  singleton_row hD idx51 idx32 rfl x

theorem members_boundary (hD : Exact mem fastKids f) (x : U) : mem x (f idx49) ↔ x = f idx30 :=
  singleton_row hD idx49 idx30 rfl x

theorem members_cfg_adm (hD : Exact mem fastKids f) (x : U) : mem x (f idx49) ↔ x = f idx30 :=
  singleton_row hD idx49 idx30 rfl x

theorem members_cfg_anchors (hD : Exact mem fastKids f) (x : U) : mem x (f idx93) ↔ x = f idx76 :=
  singleton_row hD idx93 idx76 rfl x

theorem members_cfg_class (hD : Exact mem fastKids f) (x : U) : mem x (f idx49) ↔ x = f idx30 :=
  singleton_row hD idx49 idx30 rfl x

theorem members_channel_pred (hD : Exact mem fastKids f) (x : U) : mem x (f idx171) ↔ x = f idx163 :=
  singleton_row hD idx171 idx163 rfl x

theorem members_channels (hD : Exact mem fastKids f) (x : U) : mem x (f idx171) ↔ x = f idx163 :=
  singleton_row hD idx171 idx163 rfl x

theorem members_coherent (hD : Exact mem fastKids f) (x : U) : mem x (f idx49) ↔ x = f idx30 :=
  singleton_row hD idx49 idx30 rfl x

theorem members_config (hD : Exact mem fastKids f) (x : U) : mem x (f idx49) ↔ x = f idx30 :=
  singleton_row hD idx49 idx30 rfl x

theorem members_desc (hD : Exact mem fastKids f) (x : U) : mem x (f idx49) ↔ x = f idx30 :=
  singleton_row hD idx49 idx30 rfl x

theorem members_expr (hD : Exact mem fastKids f) (x : U) : mem x (f idx33) ↔ x = f idx11 :=
  singleton_row hD idx33 idx11 rfl x

theorem members_expr_adm (hD : Exact mem fastKids f) (x : U) : mem x (f idx33) ↔ x = f idx11 :=
  singleton_row hD idx33 idx11 rfl x

theorem members_expr_anchors (hD : Exact mem fastKids f) (x : U) : mem x (f idx91) ↔ x = f idx73 :=
  singleton_row hD idx91 idx73 rfl x

theorem members_expr_des (hD : Exact mem fastKids f) (x : U) : mem x (f idx33) ↔ x = f idx11 :=
  singleton_row hD idx33 idx11 rfl x

theorem members_inv (hD : Exact mem fastKids f) (x : U) : mem x (f idx29) ↔ x = f idx10 :=
  singleton_row hD idx29 idx10 rfl x

theorem members_kinds (hD : Exact mem fastKids f) (x : U) : mem x (f idx65) ↔ x = f idx43 :=
  singleton_row hD idx65 idx43 rfl x

theorem members_local_domains (hD : Exact mem fastKids f) (x : U) : mem x (f idx120) ↔ x = f idx106 :=
  singleton_row hD idx120 idx106 rfl x

theorem members_local_graphs (hD : Exact mem fastKids f) (x : U) : mem x (f idx154) ↔ x = f idx141 :=
  singleton_row hD idx154 idx141 rfl x

theorem members_matdata (hD : Exact mem fastKids f) (x : U) : mem x (f idx69) ↔ x = f idx53 :=
  singleton_row hD idx69 idx53 rfl x

theorem members_material (hD : Exact mem fastKids f) (x : U) : mem x (f idx23) ↔ x = f idx4 :=
  singleton_row hD idx23 idx4 rfl x

theorem members_material_ann (hD : Exact mem fastKids f) (x : U) : ¬ mem x (f idx0) :=
  pinned_empty hD x

theorem members_material_rel (hD : Exact mem fastKids f) (x : U) : ¬ mem x (f idx0) :=
  pinned_empty hD x

theorem members_negligible_kinds (hD : Exact mem fastKids f) (x : U) : ¬ mem x (f idx0) :=
  pinned_empty hD x

theorem members_one (hD : Exact mem fastKids f) (x : U) : mem x (f idx1) ↔ x = f idx0 :=
  singleton_row hD idx1 idx0 rfl x

theorem members_psi (hD : Exact mem fastKids f) (x : U) : mem x (f idx49) ↔ x = f idx30 :=
  singleton_row hD idx49 idx30 rfl x

theorem members_realization (hD : Exact mem fastKids f) (x : U) : mem x (f idx81) ↔ x = f idx64 :=
  singleton_row hD idx81 idx64 rfl x

theorem members_restriction (hD : Exact mem fastKids f) (x : U) : mem x (f idx68) ↔ x = f idx52 :=
  singleton_row hD idx68 idx52 rfl x

theorem members_role (hD : Exact mem fastKids f) (x : U) : mem x (f idx152) ↔ x = f idx139 :=
  singleton_row hD idx152 idx139 rfl x

theorem members_roles (hD : Exact mem fastKids f) (x : U) : mem x (f idx78) ↔ x = f idx55 :=
  singleton_row hD idx78 idx55 rfl x

theorem members_sizes (hD : Exact mem fastKids f) (x : U) : ¬ mem x (f idx0) :=
  pinned_empty hD x

theorem members_support (hD : Exact mem fastKids f) (x : U) : mem x (f idx8) ↔ x = f idx2 :=
  singleton_row hD idx8 idx2 rfl x

theorem members_term (hD : Exact mem fastKids f) (x : U) : mem x (f idx186) ↔ x = f idx179 :=
  singleton_row hD idx186 idx179 rfl x

theorem members_thresholds (hD : Exact mem fastKids f) (x : U) : ¬ mem x (f idx0) :=
  pinned_empty hD x

theorem members_universe (hD : Exact mem fastKids f) (x : U) : mem x (f idx171) ↔ x = f idx163 :=
  singleton_row hD idx171 idx163 rfl x

theorem members_value_spaces (hD : Exact mem fastKids f) (x : U) : mem x (f idx134) ↔ x = f idx114 :=
  singleton_row hD idx134 idx114 rfl x

theorem members_value_zero (hD : Exact mem fastKids f) (x : U) : mem x (f idx118) ↔ x = f idx103 :=
  singleton_row hD idx118 idx103 rfl x

theorem members_zero (hD : Exact mem fastKids f) (x : U) : ¬ mem x (f idx0) :=
  pinned_empty hD x

theorem members_value_space (hD : Exact mem fastKids f) (x : U) : mem x (f idx90) ↔ x = f idx70 :=
  singleton_row hD idx90 idx70 rfl x

private theorem p52 (hD : Exact mem fastKids f) : PairCode mem (f idx52) (f idx11) (f idx11) :=
  ⟨f idx33, f idx33, singleton_row hD idx33 idx11 rfl, diagonal_row hD idx33 idx11 rfl, diagonal_row hD idx52 idx33 rfl⟩

private theorem p64 (hD : Exact mem fastKids f) : PairCode mem (f idx64) (f idx11) (f idx30) :=
  ⟨f idx33, f idx44, singleton_row hD idx33 idx11 rfl, doubleton_row hD idx44 idx11 idx30 rfl, doubleton_row hD idx64 idx33 idx44 rfl⟩

private theorem p75 (hD : Exact mem fastKids f) : PairCode mem (f idx75) (f idx30) (f idx43) :=
  ⟨f idx49, f idx62, singleton_row hD idx49 idx30 rfl, doubleton_row hD idx62 idx30 idx43 rfl, doubleton_row hD idx75 idx49 idx62 rfl⟩

private theorem p89 (hD : Exact mem fastKids f) : PairCode mem (f idx89) (f idx43) (f idx55) :=
  ⟨f idx65, f idx74, singleton_row hD idx65 idx43 rfl, doubleton_row hD idx74 idx43 idx55 rfl, doubleton_row hD idx89 idx65 idx74 rfl⟩

private theorem p107 (hD : Exact mem fastKids f) : PairCode mem (f idx107) (f idx70) (f idx55) :=
  ⟨f idx90, f idx88, singleton_row hD idx90 idx70 rfl, (fun x => (doubleton_row hD idx88 idx55 idx70 rfl x).trans or_comm), (fun x => (doubleton_row hD idx107 idx88 idx90 rfl x).trans or_comm)⟩

private theorem p112 (hD : Exact mem fastKids f) : PairCode mem (f idx112) (f idx4) (f idx89) :=
  ⟨f idx23, f idx99, singleton_row hD idx23 idx4 rfl, doubleton_row hD idx99 idx4 idx89 rfl, doubleton_row hD idx112 idx23 idx99 rfl⟩

private theorem p125 (hD : Exact mem fastKids f) : PairCode mem (f idx125) (f idx43) (f idx107) :=
  ⟨f idx65, f idx113, singleton_row hD idx65 idx43 rfl, doubleton_row hD idx113 idx43 idx107 rfl, doubleton_row hD idx125 idx65 idx113 rfl⟩

private theorem p139 (hD : Exact mem fastKids f) : PairCode mem (f idx139) (f idx30) (f idx112) :=
  ⟨f idx49, f idx123, singleton_row hD idx49 idx30 rfl, doubleton_row hD idx123 idx30 idx112 rfl, doubleton_row hD idx139 idx49 idx123 rfl⟩

private theorem p148 (hD : Exact mem fastKids f) : PairCode mem (f idx148) (f idx4) (f idx125) :=
  ⟨f idx23, f idx138, singleton_row hD idx23 idx4 rfl, doubleton_row hD idx138 idx4 idx125 rfl, doubleton_row hD idx148 idx23 idx138 rfl⟩

private theorem p163 (hD : Exact mem fastKids f) : PairCode mem (f idx163) (f idx30) (f idx148) :=
  ⟨f idx49, f idx158, singleton_row hD idx49 idx30 rfl, doubleton_row hD idx158 idx30 idx148 rfl, doubleton_row hD idx163 idx49 idx158 rfl⟩

def Tuple2 (mem : U → U → Prop) (r x0 x1 : U) : Prop :=
  PairCode mem r x0 x1

def Tuple4 (mem : U → U → Prop) (r x0 x1 x2 x3 : U) : Prop :=
  ∃ t0 t1, PairCode mem r x0 t0 ∧ PairCode mem t0 x1 t1 ∧ PairCode mem t1 x2 x3

def Tuple5 (mem : U → U → Prop) (r x0 x1 x2 x3 x4 : U) : Prop :=
  ∃ t0 t1 t2, PairCode mem r x0 t0 ∧ PairCode mem t0 x1 t1 ∧ PairCode mem t1 x2 t2 ∧ PairCode mem t2 x3 x4

theorem tuple_channel_pred (hD : Exact mem fastKids f) (x0 x1 x2 x3 x4 : U) :
    (∃ r, mem r (f idx171) ∧ Tuple5 mem r x0 x1 x2 x3 x4) ↔
    x0 = f idx30 ∧ x1 = f idx4 ∧ x2 = f idx43 ∧ x3 = f idx70 ∧ x4 = f idx55 := by
  constructor
  · rintro ⟨r,hr,ht⟩
    have he := (singleton_row hD idx171 idx163 rfl r).mp hr
    subst r
    rcases ht with ⟨t0,t1,t2,h0,h1,h2,h3⟩
    obtain ⟨e0,et0⟩ := pair_code_injective mem h0 (p163 hD)
    subst t0
    obtain ⟨e1,et1⟩ := pair_code_injective mem h1 (p148 hD)
    subst t1
    obtain ⟨e2,et2⟩ := pair_code_injective mem h2 (p125 hD)
    subst t2
    obtain ⟨e3,e4⟩ := pair_code_injective mem h3 (p107 hD)
    exact ⟨e0,e1,e2,e3,e4⟩
  · rintro ⟨rfl,rfl,rfl,rfl,rfl⟩
    refine ⟨f idx163,(singleton_row hD idx171 idx163 rfl _).mpr rfl,?_⟩
    exact ⟨f idx148,f idx125,f idx107,p163 hD,p148 hD,p125 hD,p107 hD⟩

theorem tuple_channels (hD : Exact mem fastKids f) (x0 x1 x2 x3 x4 : U) :
    (∃ r, mem r (f idx171) ∧ Tuple5 mem r x0 x1 x2 x3 x4) ↔
    x0 = f idx30 ∧ x1 = f idx4 ∧ x2 = f idx43 ∧ x3 = f idx70 ∧ x4 = f idx55 := by
  constructor
  · rintro ⟨r,hr,ht⟩
    have he := (singleton_row hD idx171 idx163 rfl r).mp hr
    subst r
    rcases ht with ⟨t0,t1,t2,h0,h1,h2,h3⟩
    obtain ⟨e0,et0⟩ := pair_code_injective mem h0 (p163 hD)
    subst t0
    obtain ⟨e1,et1⟩ := pair_code_injective mem h1 (p148 hD)
    subst t1
    obtain ⟨e2,et2⟩ := pair_code_injective mem h2 (p125 hD)
    subst t2
    obtain ⟨e3,e4⟩ := pair_code_injective mem h3 (p107 hD)
    exact ⟨e0,e1,e2,e3,e4⟩
  · rintro ⟨rfl,rfl,rfl,rfl,rfl⟩
    refine ⟨f idx163,(singleton_row hD idx171 idx163 rfl _).mpr rfl,?_⟩
    exact ⟨f idx148,f idx125,f idx107,p163 hD,p148 hD,p125 hD,p107 hD⟩

theorem tuple_realization (hD : Exact mem fastKids f) (x0 x1 : U) :
    (∃ r, mem r (f idx81) ∧ Tuple2 mem r x0 x1) ↔
    x0 = f idx11 ∧ x1 = f idx30 := by
  constructor
  · rintro ⟨r,hr,ht⟩
    have he := (singleton_row hD idx81 idx64 rfl r).mp hr
    subst r
    have h0 := ht
    obtain ⟨e0,e1⟩ := pair_code_injective mem h0 (p64 hD)
    exact ⟨e0,e1⟩
  · rintro ⟨rfl,rfl⟩
    refine ⟨f idx64,(singleton_row hD idx81 idx64 rfl _).mpr rfl,?_⟩
    exact p64 hD

theorem tuple_restriction (hD : Exact mem fastKids f) (x0 x1 : U) :
    (∃ r, mem r (f idx68) ∧ Tuple2 mem r x0 x1) ↔
    x0 = f idx11 ∧ x1 = f idx11 := by
  constructor
  · rintro ⟨r,hr,ht⟩
    have he := (singleton_row hD idx68 idx52 rfl r).mp hr
    subst r
    have h0 := ht
    obtain ⟨e0,e1⟩ := pair_code_injective mem h0 (p52 hD)
    exact ⟨e0,e1⟩
  · rintro ⟨rfl,rfl⟩
    refine ⟨f idx52,(singleton_row hD idx68 idx52 rfl _).mpr rfl,?_⟩
    exact p52 hD

theorem tuple_role (hD : Exact mem fastKids f) (x0 x1 x2 x3 : U) :
    (∃ r, mem r (f idx152) ∧ Tuple4 mem r x0 x1 x2 x3) ↔
    x0 = f idx30 ∧ x1 = f idx4 ∧ x2 = f idx43 ∧ x3 = f idx55 := by
  constructor
  · rintro ⟨r,hr,ht⟩
    have he := (singleton_row hD idx152 idx139 rfl r).mp hr
    subst r
    rcases ht with ⟨t0,t1,h0,h1,h2⟩
    obtain ⟨e0,et0⟩ := pair_code_injective mem h0 (p139 hD)
    subst t0
    obtain ⟨e1,et1⟩ := pair_code_injective mem h1 (p112 hD)
    subst t1
    obtain ⟨e2,e3⟩ := pair_code_injective mem h2 (p89 hD)
    exact ⟨e0,e1,e2,e3⟩
  · rintro ⟨rfl,rfl,rfl,rfl⟩
    refine ⟨f idx139,(singleton_row hD idx152 idx139 rfl _).mpr rfl,?_⟩
    exact ⟨f idx112,f idx89,p139 hD,p112 hD,p89 hD⟩

theorem tuple_universe (hD : Exact mem fastKids f) (x0 x1 x2 x3 x4 : U) :
    (∃ r, mem r (f idx171) ∧ Tuple5 mem r x0 x1 x2 x3 x4) ↔
    x0 = f idx30 ∧ x1 = f idx4 ∧ x2 = f idx43 ∧ x3 = f idx70 ∧ x4 = f idx55 := by
  constructor
  · rintro ⟨r,hr,ht⟩
    have he := (singleton_row hD idx171 idx163 rfl r).mp hr
    subst r
    rcases ht with ⟨t0,t1,t2,h0,h1,h2,h3⟩
    obtain ⟨e0,et0⟩ := pair_code_injective mem h0 (p163 hD)
    subst t0
    obtain ⟨e1,et1⟩ := pair_code_injective mem h1 (p148 hD)
    subst t1
    obtain ⟨e2,et2⟩ := pair_code_injective mem h2 (p125 hD)
    subst t2
    obtain ⟨e3,e4⟩ := pair_code_injective mem h3 (p107 hD)
    exact ⟨e0,e1,e2,e3,e4⟩
  · rintro ⟨rfl,rfl,rfl,rfl,rfl⟩
    refine ⟨f idx163,(singleton_row hD idx171 idx163 rfl _).mpr rfl,?_⟩
    exact ⟨f idx148,f idx125,f idx107,p163 hD,p148 hD,p125 hD,p107 hD⟩

theorem local_key_pair (hD : Exact mem fastKids f) : PairCode mem (f idx75) (f idx30) (f idx43) := p75 hD

end DSDFormal.VP16Record
#print axioms DSDFormal.VP16Record.every_label
#print axioms DSDFormal.VP16Record.label_injective
#print axioms DSDFormal.VP16Record.exact_rows
#print axioms DSDFormal.VP16Record.record_lookup
#print axioms DSDFormal.VP16Record.record_label_value
#print axioms DSDFormal.VP16Record.graph_single_iff
#print axioms DSDFormal.VP16Record.exact_W_add
#print axioms DSDFormal.VP16Record.exact_W_neg
#print axioms DSDFormal.VP16Record.exact_active
#print axioms DSDFormal.VP16Record.exact_assign_domains
#print axioms DSDFormal.VP16Record.exact_assign_graphs
#print axioms DSDFormal.VP16Record.exact_assign_graphs_inner_0
#print axioms DSDFormal.VP16Record.exact_assign_maps
#print axioms DSDFormal.VP16Record.exact_assign_maps_inner_0
#print axioms DSDFormal.VP16Record.exact_base
#print axioms DSDFormal.VP16Record.exact_cfg_anchors
#print axioms DSDFormal.VP16Record.exact_cfg_anchors_inner_0
#print axioms DSDFormal.VP16Record.exact_expr_anchors
#print axioms DSDFormal.VP16Record.exact_expr_anchors_inner_0
#print axioms DSDFormal.VP16Record.exact_inv
#print axioms DSDFormal.VP16Record.exact_local_domains
#print axioms DSDFormal.VP16Record.exact_local_graphs
#print axioms DSDFormal.VP16Record.exact_local_graphs_inner_0
#print axioms DSDFormal.VP16Record.exact_matdata
#print axioms DSDFormal.VP16Record.exact_term
#print axioms DSDFormal.VP16Record.exact_value_spaces
#print axioms DSDFormal.VP16Record.exact_value_zero
#print axioms DSDFormal.VP16Record.members_W
#print axioms DSDFormal.VP16Record.members_W_add
#print axioms DSDFormal.VP16Record.members_W_neg
#print axioms DSDFormal.VP16Record.members_active
#print axioms DSDFormal.VP16Record.members_active_star
#print axioms DSDFormal.VP16Record.members_active_union
#print axioms DSDFormal.VP16Record.members_assign_domains
#print axioms DSDFormal.VP16Record.members_assign_graphs
#print axioms DSDFormal.VP16Record.members_assign_maps
#print axioms DSDFormal.VP16Record.members_base
#print axioms DSDFormal.VP16Record.members_boundary
#print axioms DSDFormal.VP16Record.members_cfg_adm
#print axioms DSDFormal.VP16Record.members_cfg_anchors
#print axioms DSDFormal.VP16Record.members_cfg_class
#print axioms DSDFormal.VP16Record.members_channel_pred
#print axioms DSDFormal.VP16Record.members_channels
#print axioms DSDFormal.VP16Record.members_coherent
#print axioms DSDFormal.VP16Record.members_config
#print axioms DSDFormal.VP16Record.members_desc
#print axioms DSDFormal.VP16Record.members_expr
#print axioms DSDFormal.VP16Record.members_expr_adm
#print axioms DSDFormal.VP16Record.members_expr_anchors
#print axioms DSDFormal.VP16Record.members_expr_des
#print axioms DSDFormal.VP16Record.members_inv
#print axioms DSDFormal.VP16Record.members_kinds
#print axioms DSDFormal.VP16Record.members_local_domains
#print axioms DSDFormal.VP16Record.members_local_graphs
#print axioms DSDFormal.VP16Record.members_matdata
#print axioms DSDFormal.VP16Record.members_material
#print axioms DSDFormal.VP16Record.members_material_ann
#print axioms DSDFormal.VP16Record.members_material_rel
#print axioms DSDFormal.VP16Record.members_negligible_kinds
#print axioms DSDFormal.VP16Record.members_one
#print axioms DSDFormal.VP16Record.members_psi
#print axioms DSDFormal.VP16Record.members_realization
#print axioms DSDFormal.VP16Record.members_restriction
#print axioms DSDFormal.VP16Record.members_role
#print axioms DSDFormal.VP16Record.members_roles
#print axioms DSDFormal.VP16Record.members_sizes
#print axioms DSDFormal.VP16Record.members_support
#print axioms DSDFormal.VP16Record.members_term
#print axioms DSDFormal.VP16Record.members_thresholds
#print axioms DSDFormal.VP16Record.members_universe
#print axioms DSDFormal.VP16Record.members_value_spaces
#print axioms DSDFormal.VP16Record.members_value_zero
#print axioms DSDFormal.VP16Record.members_zero
#print axioms DSDFormal.VP16Record.members_value_space
#print axioms DSDFormal.VP16Record.tuple_channel_pred
#print axioms DSDFormal.VP16Record.tuple_channels
#print axioms DSDFormal.VP16Record.tuple_realization
#print axioms DSDFormal.VP16Record.tuple_restriction
#print axioms DSDFormal.VP16Record.tuple_role
#print axioms DSDFormal.VP16Record.tuple_universe
#print axioms DSDFormal.VP16Record.local_key_pair
