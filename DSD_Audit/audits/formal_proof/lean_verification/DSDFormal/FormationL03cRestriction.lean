/-
  L03c candidate module — FAS-R01 restriction-stage obligations.
  Source: Claude independent check 2026-12-26 (Agenda1_v2.lean e2f30aeb…, Incoming.lean d66b1c4b…),
  merged without changing any proof term; only namespaces renamed and #print lines moved to Audit.lean.
  Lean core only (no Mathlib import needed). Toolchain: leanprover/lean4:v4.19.0.
  Scope: abstract logical skeleton of FAS Def. 2.1 / Axioms I, II(identity) / Def. 6.15 (S3) / Def. 3.5,
  not the full FAS signature.
-/
namespace DSDFormal.L03c.Agenda1
section General
variable {E P : Type}
variable (Res : E → E → Prop) (DesE AdmE : E → Prop)
variable (Realize : E → P → Prop) (ConfAdm : P → Prop)
def Psi (p : P) : Prop := ∃ H h, Res H h ∧ DesE h ∧ Realize h p ∧ ConfAdm p
def PsiS (p : P) : Prop := ∃ h, DesE h ∧ Realize h p ∧ ConfAdm p
theorem psi_iff_psiS (axI : ∀ h, DesE h → AdmE h)
    (axII_id : ∀ h, AdmE h → Res h h) (p : P) :
    Psi Res DesE Realize ConfAdm p ↔ PsiS DesE Realize ConfAdm p := by
  constructor
  · rintro ⟨_, h, _, hD, hR, hC⟩; exact ⟨h, hD, hR, hC⟩
  · rintro ⟨h, hD, hR, hC⟩; exact ⟨h, h, axII_id h (axI h hD), hD, hR, hC⟩
theorem psi_invariant_in_Res (Res₁ Res₂ : E → E → Prop)
    (axI : ∀ h, DesE h → AdmE h)
    (id₁ : ∀ h, AdmE h → Res₁ h h) (id₂ : ∀ h, AdmE h → Res₂ h h) (p : P) :
    Psi Res₁ DesE Realize ConfAdm p ↔ Psi Res₂ DesE Realize ConfAdm p :=
  (psi_iff_psiS Res₁ DesE AdmE Realize ConfAdm axI id₁ p).trans
    (psi_iff_psiS Res₂ DesE AdmE Realize ConfAdm axI id₂ p).symm
end General
theorem identity_clause_needed :
    ¬ (∀ p : Unit,
        Psi (fun (_ _ : Unit) => False) (fun _ => True) (fun _ _ => True) (fun _ => True) p ↔
        PsiS (fun (_ : Unit) => True) (fun (_ : Unit) (_ : Unit) => True) (fun _ => True) p) := by
  intro hall
  have hS : PsiS (fun (_ : Unit) => True) (fun (_ : Unit) (_ : Unit) => True) (fun _ => True) () :=
    ⟨(), trivial, trivial, trivial⟩
  obtain ⟨_, _, hRes, _⟩ := (hall ()).mpr hS
  exact hRes
inductive Ex | H | h deriving DecidableEq
inductive Cfg | p deriving DecidableEq
open Ex
def ResL (x y : Ex) : Prop := x = y ∨ (x = H ∧ y = h)
def ResM (x y : Ex) : Prop := x = y
def Des  : Ex → Prop := fun x => x = h
def Adm  : Ex → Prop := fun _ => True
def Real : Ex → Cfg → Prop := fun x _ => x = h
def CAdm : Cfg → Prop := fun _ => True
theorem L_axioms : (∀ x, Des x → Adm x) ∧ (∀ x, Adm x → ResL x x) :=
  ⟨fun _ _ => trivial, fun _ _ => Or.inl rfl⟩
theorem M_axioms : (∀ x, Des x → Adm x) ∧ (∀ x, Adm x → ResM x x) :=
  ⟨fun _ _ => trivial, fun _ _ => rfl⟩
theorem same_Psi (q : Cfg) : Psi ResL Des Real CAdm q ↔ Psi ResM Des Real CAdm q :=
  psi_invariant_in_Res Des Adm Real CAdm ResL ResM
    (fun _ _ => trivial) (fun _ _ => Or.inl rfl) (fun _ _ => rfl) q
theorem p_describable : Psi ResL Des Real CAdm Cfg.p :=
  ⟨H, h, Or.inr ⟨rfl, rfl⟩, rfl, rfl, trivial⟩
theorem no_Res_preserving_map (f : Ex → Ex) :
    ¬ (∀ x y, ResL x y ↔ ResM (f x) (f y)) := by
  intro hf
  have e : f H = f h := (hf H h).mp (Or.inr ⟨rfl, rfl⟩)
  have back : ResL h H := (hf h H).mpr e.symm
  rcases back with hh | ⟨hh, _⟩ <;> cases hh
def TrPair (Res : Ex → Ex → Prop) (H' h' : Ex) : Prop :=
  Res H' h' ∧ Des h' ∧ Real h' Cfg.p ∧ CAdm Cfg.p
theorem trace_L_has_Hh : TrPair ResL H h := ⟨Or.inr ⟨rfl, rfl⟩, rfl, rfl, trivial⟩
theorem trace_M_lacks_Hh : ¬ TrPair ResM H h := fun ⟨hr, _⟩ => by cases hr
theorem trace_both_have_hh : TrPair ResL h h ∧ TrPair ResM h h :=
  ⟨⟨Or.inl rfl, rfl, rfl, trivial⟩, ⟨rfl, rfl, rfl, trivial⟩⟩
end DSDFormal.L03c.Agenda1

namespace DSDFormal.L03c.Agenda1

/-- Weaker sufficient premise: Des(h) ⇒ Res(h,h) alone gives the equivalence. -/
theorem psi_iff_psiS_weak {E P : Type} (Res : E → E → Prop) (DesE : E → Prop)
    (Realize : E → P → Prop) (ConfAdm : P → Prop)
    (hw : ∀ h, DesE h → Res h h) (p : P) :
    Psi Res DesE Realize ConfAdm p ↔ PsiS DesE Realize ConfAdm p := by
  constructor
  · rintro ⟨_, h, _, hD, hR, hC⟩; exact ⟨h, hD, hR, hC⟩
  · rintro ⟨h, hD, hR, hC⟩; exact ⟨h, h, hw h hD, hD, hR, hC⟩

/-- ChatGPT's Axiom-I-removal countermodel: h describable but not admitted, Res = ∅.
    The identity clause (Adm ⇒ Res h h) holds vacuously, yet the equivalence fails. -/
theorem axiomI_needed :
    let Res : Unit → Unit → Prop := fun _ _ => False
    let Des : Unit → Prop := fun _ => True
    let Adm : Unit → Prop := fun _ => False
    (∀ h, Adm h → Res h h) ∧ ¬ (∀ h, Des h → Adm h) ∧
    ¬ (Psi Res Des (fun (_ : Unit) (_ : Unit) => True) (fun _ => True) () ↔
       PsiS Des (fun (_ : Unit) (_ : Unit) => True) (fun _ => True) ()) := by
  refine ⟨fun _ h => h, fun hI => hI () trivial, ?_⟩
  intro hiff
  obtain ⟨_, _, hRes, _⟩ := hiff.mpr ⟨(), trivial, trivial, trivial⟩
  exact hRes

end DSDFormal.L03c.Agenda1

/- Claude independent check of ChatGPT VP01 "Incoming" claims, 2026-12-26. Lean 4.19.0 core. -/
namespace DSDFormal.L03c.Incoming

def Psi {E P : Type} (Res : E → E → Prop) (Des : E → Prop)
    (Realize : E → P → Prop) (ConfAdm : P → Prop) (p : P) : Prop :=
  ∃ H h, Res H h ∧ Des h ∧ Realize h p ∧ ConfAdm p
def PsiS {E P : Type} (Des : E → Prop)
    (Realize : E → P → Prop) (ConfAdm : P → Prop) (p : P) : Prop :=
  ∃ h, Des h ∧ Realize h p ∧ ConfAdm p
def Incoming {E : Type} (Res : E → E → Prop) (Des : E → Prop) : Prop :=
  ∀ h, Des h → ∃ H, Res H h

/-- Sufficiency: Incoming alone gives Ψ ↔ ΨS for every Realize, ConfAdm, p. -/
theorem incoming_sufficient {E P : Type} (Res : E → E → Prop) (Des : E → Prop)
    (hin : Incoming Res Des) (Realize : E → P → Prop) (ConfAdm : P → Prop) (p : P) :
    Psi Res Des Realize ConfAdm p ↔ PsiS Des Realize ConfAdm p := by
  constructor
  · rintro ⟨_, h, _, hD, hR, hC⟩; exact ⟨h, hD, hR, hC⟩
  · rintro ⟨h, hD, hR, hC⟩
    obtain ⟨H, hRes⟩ := hin h hD
    exact ⟨H, h, hRes, hD, hR, hC⟩

/-- Uniform necessity: with P nonempty and Realize, ConfAdm unconstrained,
    equivalence for all choices forces Incoming. Constructive: Realize := (· = h0). -/
theorem incoming_uniform_necessary {E P : Type} [Inhabited P]
    (Res : E → E → Prop) (Des : E → Prop)
    (hall : ∀ (Realize : E → P → Prop) (ConfAdm : P → Prop) (p : P),
      Psi Res Des Realize ConfAdm p ↔ PsiS Des Realize ConfAdm p) :
    Incoming Res Des := by
  intro h0 hD0
  have key := (hall (fun h _ => h = h0) (fun _ => True) default).mpr
    ⟨h0, hD0, rfl, trivial⟩
  obtain ⟨H, h, hRes, _, hEq, _⟩ := key
  exact ⟨H, hEq ▸ hRes⟩

/-- Pointwise (fixed Realize/p) necessity fails: Incoming false at h0,
    yet Ψ ↔ ΨS holds because h0 realizes nothing. -/
inductive Ex | h0 | h1
open Ex
theorem incoming_not_necessary_pointwise :
    let Res : Ex → Ex → Prop := fun x y => x = h1 ∧ y = h1
    let Des : Ex → Prop := fun _ => True
    let Realize : Ex → Unit → Prop := fun x _ => x = h1
    ¬ Incoming Res Des ∧
    (Psi Res Des Realize (fun _ => True) () ↔ PsiS Des Realize (fun _ => True) ()) := by
  refine ⟨?_, ?_⟩
  · intro hin
    obtain ⟨H, _, hy⟩ := hin h0 trivial
    cases hy
  · constructor
    · rintro ⟨_, h, _, hD, hR, hC⟩; exact ⟨h, hD, hR, hC⟩
    · rintro ⟨h, hD, hR, hC⟩
      exact ⟨h1, h, ⟨rfl, hR⟩, hD, hR, hC⟩

/-- I + II-identity implies Incoming (so in full FAS models Incoming always holds). -/
theorem I_IIid_implies_incoming {E : Type} (Res : E → E → Prop) (Des Adm : E → Prop)
    (axI : ∀ h, Des h → Adm h) (axIIid : ∀ h, Adm h → Res h h) : Incoming Res Des :=
  fun h hD => ⟨h, axIIid h (axI h hD)⟩

end DSDFormal.L03c.Incoming
