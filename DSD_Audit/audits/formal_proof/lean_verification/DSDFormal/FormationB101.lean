import DSDFormal.FormationB10

/- B10.1: strengthen the certificate of the actual standard finite-data
   realization, without changing B10 or any manuscript axiom. The typed
   role seed and the admitted channels are in bijection even when the
   pointed value spaces are infinite. The actual witness carries the
   supplied domains/values, the standard Finsupp basis and finiteness. -/
namespace DSDFormal.Formation.B101

universe u
noncomputable section
open Classical L01 L02 B02 B10

variable {S : Type u} {Sig : MaterialSignature.{u}} {M Λ R : Type u}
variable {V : Λ → Type u} (X : Seed S Sig M Λ R V)

/-- The admitted channel has a role-seed key, by the exact Clause VI lemma. -/
def toRoleSeed (c : StdAdmitted X) : X.roleSeed :=
  ⟨channelKey X c, ((std_admitted_exact X c.val).mp c.property).1⟩

theorem to_role_seed_bijective : Function.Bijective (toRoleSeed X) := by
  constructor
  · intro c d h
    apply channelKey_injective X
    exact congrArg Subtype.val h
  · rintro ⟨⟨A, a, l, r⟩, hr⟩
    let c : StdAdmitted X :=
      ⟨⟨A, a, l, X.q l ⟨a, (X.typed A a l r hr).2⟩, r⟩,
        std_admitted_mk X A a l r hr⟩
    exact ⟨c, Subtype.ext rfl⟩

/-- For finite seeds this is the exact cardinal, not only an upper bound. -/
theorem admitted_role_card [Finite M] [Finite Λ] [Finite R] :
    Finite (StdAdmitted X) ∧ Nat.card (StdAdmitted X) = Nat.card X.roleSeed :=
  ⟨(std_formation_finite X).2.2.2.2.1,
    Nat.card_congr (Equiv.ofBijective (toRoleSeed X) (to_role_seed_bijective X))⟩

/-- Exact supplied assignment, including absence outside the supplied domain. -/
theorem assignment_exact (l : Λ) (a : M) :
    (stdBase X).assignment l a =
      if h : a ∈ X.dom l then some (X.q l ⟨a, h⟩) else none := rfl

/-- A single certificate for the specified witness, not an existential
    witness with unspecified term map. It exposes the extra details used
    in the proof of Thm 7.3 and the last sentence of Cor 7.4. -/
theorem standard_witness_certificate (𝕜 : Type u) [Field 𝕜]
    [Finite M] [Finite Λ] [Finite R] :
    Nonempty (FullExpansion (stdInput X) (stdTerm X 𝕜)) ∧
    (stdFixed X).records = X.records ∧
    (∀ e, anchorDomain ((stdAnchored X).exprAnchor e) = e) ∧
    (∀ p, (stdAnchored X).cfgAnchor p = anch X p) ∧
    (∀ p a, (stdBase X).active p a ↔ a ∈ p) ∧
    (∀ l a, a ∈ assignmentDomain (stdBase X) l ↔ a ∈ X.dom l) ∧
    (∀ l a, (stdBase X).assignment l a =
      if h : a ∈ X.dom l then some (X.q l ⟨a, h⟩) else none) ∧
    (∀ p a l r, (stdBase X).role p a l r ↔ (p, a, l, r) ∈ X.roleSeed) ∧
    (∀ l, (stdInput X).sizes l = none) ∧
    Finite M ∧ Finite (Set M) ∧ Finite Λ ∧ Finite R ∧ Finite (StdAdmitted X) ∧
    (∀ l, Finite (X.dom l)) ∧
    (∀ c, stdTerm X 𝕜 c =
      (Finsupp.basisSingleOne : Basis (StdAdmitted X) 𝕜 (StdW X 𝕜)) c) ∧
    (∀ G : Finset (StdAdmitted X),
      (stdExpansion X 𝕜).derived.composite G = G.sum (stdTerm X 𝕜)) := by
  have hf := std_formation_finite X
  exact ⟨⟨stdExpansion X 𝕜⟩, rfl, fun e => anch_domain X e, fun _ => rfl,
    std_active X, std_assign_domain X, assignment_exact X, fun _ _ _ _ => Iff.rfl,
    std_no_negligible X, hf.1, hf.2.1, hf.2.2.1, hf.2.2.2.1, hf.2.2.2.2.1,
    hf.2.2.2.2.2, std_term_basis X 𝕜, std_composite X 𝕜⟩

end
end DSDFormal.Formation.B101
