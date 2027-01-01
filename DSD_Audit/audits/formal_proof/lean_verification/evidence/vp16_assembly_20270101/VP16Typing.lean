import VP16Core

namespace DSDFormal.VP16Typing
open DSDFormal.VP12Concrete DSDFormal.VP13Decode DSDFormal.VP13Pinned DSDFormal.VP14Pinned
open DSDFormal.VP16Record DSDFormal.VP16Core
set_option maxHeartbeats 0
set_option maxRecDepth 100000
variable {U : Type*} {mem : U → U → Prop} {f : Fin 333 → U}

/-- Domain and codomain are semantic predicates on ambient objects;
    exactly one result for each domain object, and no extra graph rows. -/
def TotalOn (D R : U → Prop) (g : U → U → Prop) : Prop :=
  (∀ x y, g x y → D x ∧ R y) ∧ ∀ x, D x → ∃! y, g x y

theorem singleton_total (D R : U → Prop) (g : U → U → Prop) (a b : U)
    (hd : ∀ x, D x ↔ x = a) (hr : R b)
    (hg : ∀ x y, g x y ↔ x = a ∧ y = b) : TotalOn D R g := by
  constructor
  · intro x y h
    obtain ⟨hx,rfl⟩ := (hg x y).mp h
    exact ⟨(hd x).mpr hx,hr⟩
  · intro x hx
    refine ⟨b,(hg x b).mpr ⟨(hd x).mp hx,rfl⟩,?_⟩
    intro y hy
    exact (hg x y).mp hy |>.2

/-- Exact outer and inner map typing for source primitive interface data.
    Empty signature/size families are handled separately, not erased. -/
def TypedInterfaces (mem : U → U → Prop) (d : Raw U) : Prop :=
  (∃ s, M mem d .fld_support s) ∧
  TotalOn (M mem d .fld_expr) (fun S => ∀ a, mem a S → M mem d .fld_material a)
    (G mem d .fld_matdata) ∧
  TotalOn (M mem d .fld_config) (fun S => ∀ a, mem a S → M mem d .fld_material a)
    (G mem d .fld_active) ∧
  (∀ h, M mem d .fld_expr h → TotalOn (InMapped mem d .fld_matdata h)
    (M mem d .fld_support) (Nested mem d .fld_expr_anchors h)) ∧
  (∀ p, M mem d .fld_config p → TotalOn (InMapped mem d .fld_active p)
    (M mem d .fld_support) (Nested mem d .fld_cfg_anchors p)) ∧
  (∀ k, M mem d .fld_kinds k → ∃! V, G mem d .fld_value_spaces k V) ∧
  (∀ k, M mem d .fld_kinds k → ∃! z, G mem d .fld_value_zero k z) ∧
  (∀ k z, G mem d .fld_value_zero k z → InMapped mem d .fld_value_spaces k z) ∧
  (∀ h H, Rel2 mem d .fld_restriction H h → M mem d .fld_expr H ∧ M mem d .fld_expr h) ∧
  (∀ h p, Rel2 mem d .fld_realization h p → M mem d .fld_expr h ∧ M mem d .fld_config p) ∧
  (∀ p a k r, Rel4 mem d .fld_role p a k r → M mem d .fld_config p ∧
      M mem d .fld_material a ∧ M mem d .fld_kinds k ∧ M mem d .fld_roles r) ∧
  (∀ x, M mem d .fld_expr_adm x → M mem d .fld_expr x) ∧
  (∀ x, M mem d .fld_expr_des x → M mem d .fld_expr x) ∧
  (∀ p, M mem d .fld_cfg_adm p → M mem d .fld_config p) ∧
  (∀ p, M mem d .fld_coherent p → M mem d .fld_config p) ∧
  (∀ p, M mem d .fld_boundary p → M mem d .fld_config p)

theorem pinned_typed_interfaces (hD : Exact mem fastKids f) : TypedInterfaces mem (pinned f) := by
  refine ⟨?_,?_,?_,?_,?_,?_,?_,?_,?_,?_,?_,?_,?_,?_,?_,?_⟩
  · exact ⟨f idx2,(members_support hD _).mpr rfl⟩
  · exact singleton_total _ _ _ (f idx11) (f idx23) (members_expr hD)
      (fun _ ha => ha) (exact_matdata hD)
  · exact singleton_total _ _ _ (f idx30) (f idx23) (members_config hD)
      (fun _ ha => ha) (exact_active hD)
  · intro h hh
    have he := (members_expr hD h).mp hh
    subst h
    apply singleton_total _ _ _ (f idx4) (f idx2)
    · intro a
      rw [norm_mat hD] <;> simp
    · exact (members_support hD _).mpr rfl
    · intro a s
      rw [norm_expr_anchor hD] <;> simp
  · intro p hp
    have he := (members_config hD p).mp hp
    subst p
    apply singleton_total _ _ _ (f idx4) (f idx2)
    · intro a
      rw [norm_active hD] <;> simp
    · exact (members_support hD _).mpr rfl
    · intro a s
      rw [norm_cfg_anchor hD] <;> simp
  · intro k hk
    have he := (members_kinds hD k).mp hk
    refine ⟨f idx90,(exact_value_spaces hD _ _).mpr ⟨he,rfl⟩,?_⟩
    intro V hV
    exact (exact_value_spaces hD _ _).mp hV |>.2
  · intro k hk
    have he := (members_kinds hD k).mp hk
    refine ⟨f idx70,(exact_value_zero hD _ _).mpr ⟨he,rfl⟩,?_⟩
    intro z hz
    exact (exact_value_zero hD _ _).mp hz |>.2
  · intro k z h
    exact (norm_val hD k z).mpr ((exact_value_zero hD k z).mp h)
  · intro h H hr
    obtain ⟨hH,hh⟩ := (norm_restriction hD H h).mp hr
    exact ⟨(members_expr hD H).mpr hH,(members_expr hD h).mpr hh⟩
  · intro h p hr
    obtain ⟨hh,hp⟩ := (norm_realization hD h p).mp hr
    exact ⟨(members_expr hD h).mpr hh,(members_config hD p).mpr hp⟩
  · intro p a k r hr
    obtain ⟨hp,ha,hk,hr'⟩ := (norm_role hD p a k r).mp hr
    exact ⟨(members_config hD p).mpr hp,(members_material hD a).mpr ha,
      (members_kinds hD k).mpr hk,(members_roles hD r).mpr hr'⟩
  · intro _ h
    exact h
  · intro _ h
    exact h
  · intro _ h
    exact h
  · intro _ h
    exact h
  · intro _ h
    exact h

end DSDFormal.VP16Typing
#print axioms DSDFormal.VP16Typing.singleton_total
#print axioms DSDFormal.VP16Typing.pinned_typed_interfaces
