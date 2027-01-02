import Mathlib

/- FAS P13: initial fragment of §§2–5, not the complete set-theoretic model.
   Material relations, anchor inheritance, negligible values and maps remain open. -/
namespace DSDFormal.Formation
universe u

structure Premodel (E M P K R : Type u) (V : K → Type u) where
  exprAdm : E → Prop
  exprDes : E → Prop
  restriction : E → E → Prop
  realization : E → P → Prop
  cfgAdm : P → Prop
  coherent : P → Prop
  boundary : P → Prop
  active : P → M → Prop
  assignment : (k : K) → M → Option (V k)
  role : P → M → K → R → Prop

structure Channel (P M K R : Type u) (V : K → Type u) where
  config : P
  material : M
  kind : K
  value : V kind
  role : R

variable {E M P K R : Type u} {V : K → Type u}
variable (D : Premodel E M P K R V)

def psi (p : P) : Prop :=
  ∃ H h : E, D.restriction H h ∧ D.exprDes h ∧ D.realization h p ∧
    D.cfgAdm p ∧ D.coherent p ∧ D.boundary p

def activeUnion (a : M) : Prop := ∃ p, psi D p ∧ D.active p a

def soundI : Prop := ∀ x, D.exprDes x → D.exprAdm x

def soundV : Prop :=
  ∀ k a v, D.assignment k a = some v → activeUnion D a

def admitted (c : Channel P M K R V) : Prop :=
  psi D c.config ∧ D.active c.config c.material ∧
    D.assignment c.kind c.material = some c.value ∧
    D.role c.config c.material c.kind c.role

def trace (c : Channel P M K R V) (H h : E) : Prop :=
  D.restriction H h ∧ D.exprDes h ∧ D.realization h c.config ∧
  D.cfgAdm c.config ∧ D.coherent c.config ∧ D.boundary c.config ∧
  D.active c.config c.material ∧
  D.assignment c.kind c.material = some c.value ∧
  D.role c.config c.material c.kind c.role

theorem closureIV_unique (A B : P → Prop)
    (hA : ∀ p, A p ↔ psi D p) (hB : ∀ p, B p ↔ psi D p) : A = B :=
  funext fun p => propext ((hA p).trans (hB p).symm)

theorem closureVI_unique (A B : Channel P M K R V → Prop)
    (hA : ∀ c, A c ↔ admitted D c)
    (hB : ∀ c, B c ↔ admitted D c) : A = B :=
  funext fun c => propext ((hA c).trans (hB c).symm)

theorem channel_iff_trace (c : Channel P M K R V) :
    admitted D c ↔ ∃ H h, trace D c H h := by
  constructor
  · rintro ⟨⟨H, h, hr, he, hz, ha, hc, hb⟩, hm, hv, hrole⟩
    exact ⟨H, h, hr, he, hz, ha, hc, hb, hm, hv, hrole⟩
  · rintro ⟨H, h, hr, he, hz, ha, hc, hb, hm, hv, hrole⟩
    exact ⟨⟨H, h, hr, he, hz, ha, hc, hb⟩, hm, hv, hrole⟩

theorem undefined_ne_defined {k : K} {a : M} {v : V k}
    (h : D.assignment k a = none) : D.assignment k a ≠ some v := by
  rw [h]
  simp

theorem assignment_value_unique {k : K} {a : M} {v w : V k}
    (hv : D.assignment k a = some v) (hw : D.assignment k a = some w) :
    v = w := Option.some.inj (hv.symm.trans hw)

theorem channel_defined_zero (p : P) (a : M) (k : K) (z : V k) (r : R)
    (hp : psi D p) (ha : D.active p a)
    (hz : D.assignment k a = some z) (hr : D.role p a k r) :
    admitted D (⟨p, a, k, z, r⟩ : Channel P M K R V) :=
  ⟨hp, ha, hz, hr⟩

theorem role_obstruction (c : Channel P M K R V)
    (h : ¬ D.role c.config c.material c.kind c.role) : ¬ admitted D c :=
  fun hc => h hc.2.2.2

theorem distinct_roles (p : P) (a : M) (k : K) (v : V k) (r s : R)
    (h : r ≠ s) :
    (⟨p, a, k, v, r⟩ : Channel P M K R V) ≠ ⟨p, a, k, v, s⟩ := by
  intro he
  exact h (congrArg Channel.role he)

/- The term map's domain is the subtype of admitted channels; absent does not mean zero. -/
theorem absent_no_term_domain (c : Channel P M K R V) (hc : ¬ admitted D c) :
    ¬ ∃ t : { b : Channel P M K R V // admitted D b }, t.val = c := by
  rintro ⟨t, ht⟩
  apply hc
  rw [← ht]
  exact t.property

def compose {W : Type u} [AddCommMonoid W]
    (T : { c : Channel P M K R V // admitted D c } → W)
    (F : Finset { c : Channel P M K R V // admitted D c }) : W :=
  F.sum T

theorem composite_empty {W : Type u} [AddCommMonoid W]
    (T : { c : Channel P M K R V // admitted D c } → W) :
    compose D T ∅ = 0 := by simp [compose]

theorem composite_singleton {W : Type u} [AddCommMonoid W]
    (T : { c : Channel P M K R V // admitted D c } → W)
    (c : { c : Channel P M K R V // admitted D c }) :
    compose D T {c} = T c := by simp [compose]

end DSDFormal.Formation
