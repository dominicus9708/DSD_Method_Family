import DSDFormal.FormationB05

/- B06 (Claude draft): V2 Thm 6.17 (ii)–(iv) and Cor 6.18 on the B05.1
   staged-comparison interface. Stage 4 is DERIVED from stages 1–3 here;
   `stage_four_of_strict` (which presupposes full strict coordinates) is
   not used. Typed same-universe fragment; Thm 6.17 (i) (truncation
   determinacy) and the ZFC descriptor encoding are not claimed here. -/
namespace DSDFormal.Formation.B06

universe u
noncomputable section
open L01 L02 B02 B023 B05

variable {E M P K R E' M' P' K' R' S : Type u}
variable {V : K → Type u} {V' : K' → Type u}
variable {Sig : MaterialSignature.{u}}
variable {A : FixedInput E M P K R S V Sig}
variable {B : FixedInput E' M' P' K' R' S V' Sig}
variable {W W' : Type u}

/- Thm 6.17 proof, first step: conditions through Stage 3 preserve and
   reflect every conjunct of Ψ. Reflection uses surjectivity of Φ_E. -/
theorem psi_iff_of_stages {θ : Comparison A B W W'}
    (h1 : StageOne θ) (h2 : StageTwo θ) (h3 : StageThree θ) (p : P) :
    Formation.psi A.input.anchored.base p ↔
      Formation.psi B.input.anchored.base (θ.index.cfg p) := by
  constructor
  · rintro ⟨e,d,hr,hd,hz,ha,hc,hb⟩
    exact ⟨θ.index.expr e,θ.index.expr d,(h2 e d).mp hr,(h1.exprDes d).mp hd,
      (h3.realization d p).mp hz,(h3.cfgAdm p).mp ha,(h3.coherent p).mp hc,
      (h3.boundary p).mp hb⟩
  · rintro ⟨e,d,hr,hd,hz,ha,hc,hb⟩
    obtain ⟨e0,rfl⟩ := θ.index.expr.surjective e
    obtain ⟨d0,rfl⟩ := θ.index.expr.surjective d
    exact ⟨e0,d0,(h2 e0 d0).mpr hr,(h1.exprDes d0).mpr hd,
      (h3.realization d0 p).mpr hz,(h3.cfgAdm p).mpr ha,(h3.coherent p).mpr hc,
      (h3.boundary p).mpr hb⟩

/- Closure Clause IV + bijectivity of Φ_P: the Stage-4 condition follows. -/
theorem stage_four_of_stages {θ : Comparison A B W W'}
    (h1 : StageOne θ) (h2 : StageTwo θ) (h3 : StageThree θ) : StageFour θ := by
  refine ⟨psi_iff_of_stages h1 h2 h3,?_⟩
  ext y
  constructor
  · rintro ⟨p,hp,rfl⟩
    exact (psi_iff_of_stages h1 h2 h3 p).mp hp
  · intro hy
    obtain ⟨p,rfl⟩ := θ.index.cfg.surjective y
    exact ⟨p,(psi_iff_of_stages h1 h2 h3 p).mpr hy,rfl⟩

/- Thm 6.17 (iii), first half: the carrier, kind, value-space and role
   bijections of any comparison tuple induce a bijection of candidate-channel
   universes (no stage condition needed). -/
theorem stage_six_candidate_bijective (θ : Comparison A B W W') :
    Function.Bijective θ.index.channel :=
  B023.candidate_bijective

variable (𝕜 : Type u) [Field 𝕜]
variable [AddCommGroup W] [Module 𝕜 W] [AddCommGroup W'] [Module 𝕜 W']
variable (T : Admitted A.input.anchored.base → W)
variable (T' : Admitted B.input.anchored.base → W')

theorem three_subset_four : I 𝕜 T T' 3 ⊆ I 𝕜 T T' 4 := by
  intro θ h
  change Requirements 𝕜 T T' θ 3 at h
  change Requirements 𝕜 T T' θ 4
  have h1 := h.one (by decide)
  have h2 := h.two (by decide)
  have h3 := h.three (by decide)
  refine ⟨h.base,fun _ => h1,fun _ => h2,fun _ => h3,
    fun _ => stage_four_of_stages h1 h2 h3,?_,?_,?_⟩ <;>
    intro hn <;> exact absurd hn (by decide)

/- Thm 6.17 (ii). -/
theorem stage_three_eq_four : I 𝕜 T T' 3 = I 𝕜 T T' 4 :=
  Set.Subset.antisymm (three_subset_four 𝕜 T T') (nested 𝕜 T T' 3 4 (by decide))

/- Cor 6.18: whenever the first branching index is defined, it is not 4. -/
theorem first_branch_ne_four (k : Fin 8) (hk : FirstBranch 𝕜 T T' k) : k ≠ 4 :=
  L03.no_stage_four_branch (I 𝕜 T T') (stage_three_eq_four 𝕜 T T').symm k hk

theorem not_first_branch_four : ¬ FirstBranch 𝕜 T T' 4 :=
  fun h => first_branch_ne_four 𝕜 T T' 4 h rfl

/- Thm 6.17 (iii), second half: Θ ∈ I_6 preserves and reflects admission. -/
theorem stage_six_admitted_iff {θ : Comparison A B W W'} (h : θ ∈ I 𝕜 T T' 6)
    (c : Formation.Channel P M K R V) :
    Formation.admitted A.input.anchored.base c ↔
      Formation.admitted B.input.anchored.base (θ.index.channel c) :=
  B023.admitted_iff (coordinates_of_requirements 𝕜 T T' h (by decide)) c

theorem stage_six_admitted_bijective {θ : Comparison A B W W'} (h : θ ∈ I 𝕜 T T' 6) :
    Function.Bijective
      (B023.admittedMap (coordinates_of_requirements 𝕜 T T' h (by decide))) :=
  B023.admitted_bijective _

/- Thm 6.17 (iv): every Θ ∈ I_7 induces a bijection of finite admitted
   families and preserves finite composites under its term-space
   isomorphism (the same J that is θ.term). -/
theorem stage_seven_composites {θ : Comparison A B W W'} (h : θ ∈ I 𝕜 T T' 7) :
    ∃ hs : StrictCoordinates A B θ.index,
      Function.Bijective (fun G : Finset (Admitted A.input.anchored.base) =>
        G.map (B023.admittedEquiv hs).toEmbedding) ∧
      ∀ G : Finset (Admitted A.input.anchored.base),
        θ.term (Formation.compose A.input.anchored.base T G) =
          Formation.compose B.input.anchored.base T'
            (G.map (B023.admittedEquiv hs).toEmbedding) := by
  obtain ⟨hs,J,hJ,hterm⟩ := (stage_seven_iff_strict 𝕜 T T' θ).mp h
  refine ⟨hs,B023.admitted_family_bijective hs,?_⟩
  intro G
  rw [← hJ]
  exact B023.linear_composite_transport hs T T' J hterm G

end
end DSDFormal.Formation.B06
