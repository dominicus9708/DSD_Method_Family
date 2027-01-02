import VP18BGraph
import DSDFormal.FormationL02

/-! Convert exact nested pure-set graph interfaces into the existing option
    representation of partial maps. No default value is assigned outside domain. -/
namespace DSDFormal.VP18BOption
open DSDFormal.VP13Decode DSDFormal.VP18BGraph

variable {U : Type*} {mem : U → U → Prop}

def NestedLookup (mem : U → U → Prop) (g i a v : U) : Prop :=
  ∃ inner, GraphRel mem g i inner ∧ GraphRel mem inner a v

noncomputable def optionOfNested {g : U} {I : U → Prop}
    {D : U → U → Prop} {R : U → U → U → Prop}
    (h : ExactNested mem g I D R) (i : {i // I i}) (a : U) :
    Option {v // R i.val a v} := by
  classical
  exact if ha : D i.val a then some (nestedDecode h i ⟨a,ha⟩) else none

theorem option_some_iff {g : U} {I : U → Prop}
    {D : U → U → Prop} {R : U → U → U → Prop}
    (h : ExactNested mem g I D R) (i : {i // I i}) (a : U)
    (v : {v // R i.val a v}) :
    optionOfNested h i a = some v ↔ NestedLookup mem g i.val a v.val := by
  classical
  by_cases ha : D i.val a
  · rw [optionOfNested, dif_pos ha]
    constructor
    · intro he
      have e : nestedDecode h i ⟨a,ha⟩ = v := Option.some.inj he
      exact (nested_lookup_iff h i.val a v.val).mpr
        ⟨i.property,ha,(congrArg Subtype.val e).symm⟩
    · intro hv
      obtain ⟨hi,ha',he⟩ := (nested_lookup_iff h i.val a v.val).mp hv
      exact congrArg some (Subtype.ext he.symm)
  · rw [optionOfNested, dif_neg ha]
    constructor
    · intro he
      cases he
    · intro hv
      obtain ⟨_,ha',_⟩ := (nested_lookup_iff h i.val a v.val).mp hv
      exact (ha ha').elim

theorem option_none_iff {g : U} {I : U → Prop}
    {D : U → U → Prop} {R : U → U → U → Prop}
    (h : ExactNested mem g I D R) (i : {i // I i}) (a : U) :
    optionOfNested h i a = none ↔ ¬ D i.val a := by
  classical
  by_cases ha : D i.val a <;> simp [optionOfNested,ha]

theorem option_domain_iff {g : U} {I : U → Prop}
    {D : U → U → Prop} {R : U → U → U → Prop}
    (h : ExactNested mem g I D R) (i : {i // I i}) (a : U) :
    (∃ v, optionOfNested h i a = some v) ↔ D i.val a := by
  classical
  by_cases ha : D i.val a <;> simp [optionOfNested,ha]

/-- A graph value must really be in the dependent allowed codomain even when
    the caller asks about an arbitrary ambient object. -/
theorem nested_ambient_iff {g : U} {I : U → Prop}
    {D : U → U → Prop} {R : U → U → U → Prop}
    (h : ExactNested mem g I D R) (i a v : U) :
    NestedLookup mem g i a v ↔
      ∃ hi : I i, ∃ hv : R i a v, optionOfNested h ⟨i,hi⟩ a = some ⟨v,hv⟩ := by
  constructor
  · intro hn
    obtain ⟨hi,ha,he⟩ := (nested_lookup_iff h i a v).mp hn
    have hv : R i a v := he.symm ▸ (nestedDecode h ⟨i,hi⟩ ⟨a,ha⟩).property
    exact ⟨hi,hv,(option_some_iff h ⟨i,hi⟩ a ⟨v,hv⟩).mpr hn⟩
  · rintro ⟨hi,hv,hs⟩
    exact (option_some_iff h ⟨i,hi⟩ a ⟨v,hv⟩).mp hs

/-- One-sided inclusion of exact partial maps implies the full restriction
    identity on the target domain. Does not imply any extra source restriction. -/
theorem nested_restriction_iff {source target i j : U}
    {I J : U → Prop} {D E : U → U → Prop} {R S : U → U → U → Prop}
    (h : ExactNested mem source I D R) (h' : ExactNested mem target J E S)
    (hj : J j)
    (pres : ∀ a v, NestedLookup mem target j a v → NestedLookup mem source i a v)
    (a v : U) :
    NestedLookup mem target j a v ↔ E j a ∧ NestedLookup mem source i a v := by
  constructor
  · intro ht
    obtain ⟨_,ha,_⟩ := (nested_lookup_iff h' j a v).mp ht
    exact ⟨ha,pres a v ht⟩
  · rintro ⟨ha,hv⟩
    let w := (nestedDecode h' ⟨j,hj⟩ ⟨a,ha⟩).val
    have hw : NestedLookup mem target j a w :=
      (nested_lookup_iff h' j a w).mpr ⟨hj,ha,rfl⟩
    obtain ⟨hi,hd,he⟩ := (nested_lookup_iff h i a v).mp hv
    obtain ⟨hi',hd',he'⟩ := (nested_lookup_iff h i a w).mp (pres a w hw)
    have eq : v = w := he.trans he'.symm
    exact eq.symm ▸ hw

theorem nested_preservation_domain {source target i j : U}
    {I J : U → Prop} {D E : U → U → Prop} {R S : U → U → U → Prop}
    (h : ExactNested mem source I D R) (h' : ExactNested mem target J E S)
    (hj : J j)
    (pres : ∀ a v, NestedLookup mem target j a v → NestedLookup mem source i a v)
    (a : U) (ha : E j a) : D i a := by
  let w := (nestedDecode h' ⟨j,hj⟩ ⟨a,ha⟩).val
  have hw : NestedLookup mem target j a w :=
    (nested_lookup_iff h' j a w).mpr ⟨hj,ha,rfl⟩
  obtain ⟨_,hd,_⟩ := (nested_lookup_iff h i a w).mp (pres a w hw)
  exact hd

end DSDFormal.VP18BOption
#print axioms DSDFormal.VP18BOption.option_some_iff
#print axioms DSDFormal.VP18BOption.option_none_iff
#print axioms DSDFormal.VP18BOption.option_domain_iff
#print axioms DSDFormal.VP18BOption.nested_ambient_iff
#print axioms DSDFormal.VP18BOption.nested_restriction_iff
#print axioms DSDFormal.VP18BOption.nested_preservation_domain
