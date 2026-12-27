import DSDFormal.FormationB04

/- V2 Thm 6.19: actual staged symmetry and strict-isomorphism invariance.
   Early transport uses only the corresponding StageZero–StageSix fields.
   The inverse term map is arbitrary before stage 7, explicitly zero for
   the membership result. At 7 use the verified strict isomorphism laws.
   Typed common-S/Sig/field fragment; no ZFC descriptor claim. -/
namespace DSDFormal.Formation.B052

universe u
noncomputable section
open L01 L02 B02 B023 B05 B04

variable {E M P K R E' M' P' K' R' E'' M'' P'' K'' R'' S : Type u}
variable {V : K → Type u} {V' : K' → Type u} {V'' : K'' → Type u}
variable {Sig : MaterialSignature.{u}}
variable {A : FixedInput E M P K R S V Sig}
variable {B : FixedInput E' M' P' K' R' S V' Sig}
variable {C : FixedInput E'' M'' P'' K'' R'' S V'' Sig}
variable {W W' W'' : Type u}

/- Ambient inverse preserves pointed zero independently of every stage. -/
theorem reverse_zero (θ : Comparison A B W W') (k' : K') :
    (rinv θ.index).value k' (B.input.anchored.zero k') =
      A.input.anchored.zero ((rinv θ.index).kind k') := by
  obtain ⟨k,rfl⟩ := θ.index.kind.surjective k'
  rw [← θ.zero k]
  exact zero_heq A.input.anchored.zero (θ.index.kind.symm_apply_apply k) _
    (symm_value_heq θ.index k (A.input.anchored.zero k))

def reverseComparison (θ : Comparison A B W W') (g : W' → W) :
    Comparison B A W' W := ⟨rinv θ.index,reverse_zero θ,g⟩

def compComparison (θ : Comparison A B W W') (φ : Comparison B C W' W'') :
    Comparison A C W W'' where
  index := rcomp θ.index φ.index
  zero := by
    intro k
    change φ.index.value (θ.index.kind k) (θ.index.value k (A.input.anchored.zero k)) = _
    rw [θ.zero k,φ.zero (θ.index.kind k)]
    rfl
  term := φ.term ∘ θ.term

variable {θ : Comparison A B W W'} {φ : Comparison B C W' W''}
variable (g : W' → W)

theorem reverse_stage_zero (h : StageZero θ) : StageZero (reverseComparison θ g) := by
  constructor
  · intro r ys
    have h0 := h.relation r (θ.index.mat.symm ∘ ys)
    have hc : θ.index.mat ∘ (θ.index.mat.symm ∘ ys) = ys := by
      funext x; simp
    rw [hc] at h0
    exact h0.symm
  · intro i ys
    have h0 := h.annotation i (θ.index.mat.symm ∘ ys)
    have hc : θ.index.mat ∘ (θ.index.mat.symm ∘ ys) = ys := by
      funext x; simp
    rw [hc] at h0
    exact h0.symm
  · intro e x s hs
    have h0 := h.exprAnchorReflect (θ.index.expr.symm e) (θ.index.mat.symm x) s
    simpa [reverseComparison,rinv] using h0 (by simpa using hs)
  · intro e x s hs
    have h0 := h.exprAnchor (θ.index.expr.symm e) (θ.index.mat.symm x) s
      (by simpa [reverseComparison,rinv] using hs)
    simpa using h0
  · intro p x s hs
    have h0 := h.cfgAnchorReflect (θ.index.cfg.symm p) (θ.index.mat.symm x) s
    simpa [reverseComparison,rinv] using h0 (by simpa using hs)
  · intro p x s hs
    have h0 := h.cfgAnchor (θ.index.cfg.symm p) (θ.index.mat.symm x) s
      (by simpa [reverseComparison,rinv] using hs)
    simpa using h0

theorem reverse_stage_one (h : StageOne θ) : StageOne (reverseComparison θ g) := by
  constructor
  · intro e
    simpa [reverseComparison,rinv] using (h.exprAdm (θ.index.expr.symm e)).symm
  · intro e
    simpa [reverseComparison,rinv] using (h.exprDes (θ.index.expr.symm e)).symm

theorem reverse_stage_two (h : StageTwo θ) : StageTwo (reverseComparison θ g) := by
  intro e d
  simpa [reverseComparison,rinv] using (h (θ.index.expr.symm e) (θ.index.expr.symm d)).symm

theorem reverse_stage_three (h : StageThree θ) : StageThree (reverseComparison θ g) := by
  constructor
  · intro e p
    simpa [reverseComparison,rinv] using
      (h.realization (θ.index.expr.symm e) (θ.index.cfg.symm p)).symm
  · intro p
    simpa [reverseComparison,rinv] using (h.cfgAdm (θ.index.cfg.symm p)).symm
  · intro p
    simpa [reverseComparison,rinv] using (h.coherent (θ.index.cfg.symm p)).symm
  · intro p
    simpa [reverseComparison,rinv] using (h.boundary (θ.index.cfg.symm p)).symm

/- Class equality follows from its pointwise Ψ condition and cfg bijectivity. -/
theorem stage_four_of_psi (h : ∀ p,
    Formation.psi A.input.anchored.base p ↔
      Formation.psi B.input.anchored.base (θ.index.cfg p)) : StageFour θ := by
  refine ⟨h,?_⟩
  ext y
  constructor
  · rintro ⟨p,hp,rfl⟩
    exact (h p).mp hp
  · intro hy
    obtain ⟨p,rfl⟩ := θ.index.cfg.surjective y
    exact ⟨p,(h p).mpr hy,rfl⟩

theorem reverse_stage_four (h : StageFour θ) : StageFour (reverseComparison θ g) := by
  apply stage_four_of_psi
  intro p
  simpa [reverseComparison,rinv] using (h.psi (θ.index.cfg.symm p)).symm

/- Reverse E5–E7 uses only StageFive. In particular, the size presence
   equivalence is taken from this stage's own field, not StrictCoordinates. -/
theorem reverse_stage_five (h : StageFive θ) : StageFive (reverseComparison θ g) := by
  let f := θ.index
  constructor
  · intro k' a'
    obtain ⟨k,rfl⟩ := f.kind.surjective k'
    obtain ⟨a,rfl⟩ := f.mat.surjective a'
    change f.mat a ∈ assignmentDomain B.input.anchored.base (f.kind k) ↔
      (rinv f).mat (f.mat a) ∈ assignmentDomain A.input.anchored.base ((rinv f).kind (f.kind k))
    have hm : (rinv f).mat (f.mat a) = a := f.mat.symm_apply_apply a
    have hk : (rinv f).kind (f.kind k) = k := f.kind.symm_apply_apply k
    rw [hm,hk]
    exact (h.domain k a).symm
  · intro k' a' v'
    obtain ⟨k,rfl⟩ := f.kind.surjective k'
    obtain ⟨a,rfl⟩ := f.mat.surjective a'
    obtain ⟨v,rfl⟩ := (f.value k).surjective v'
    change B.input.anchored.base.assignment (f.kind k) (f.mat a) = some (f.value k v) ↔
      A.input.anchored.base.assignment ((rinv f).kind (f.kind k)) ((rinv f).mat (f.mat a)) =
        some ((rinv f).value (f.kind k) (f.value k v))
    have hA := assignment_heq (D := A.input.anchored.base) (f.kind.symm_apply_apply k) a
      ((rinv f).value (f.kind k) (f.value k v)) v (symm_value_heq f k v)
    have hm : (rinv f).mat (f.mat a) = a := f.mat.symm_apply_apply a
    rw [hm]
    exact (h.graph k a v).symm.trans hA.symm
  · intro k'
    obtain ⟨k,rfl⟩ := f.kind.surjective k'
    change B.input.sizes (f.kind k) ≠ none ↔ A.input.sizes ((rinv f).kind (f.kind k)) ≠ none
    have hk : (rinv f).kind (f.kind k) = k := f.kind.symm_apply_apply k
    rw [hk]
    exact (h.sizePresence k).symm
  · intro k' t ht
    obtain ⟨k,rfl⟩ := f.kind.surjective k'
    have hne : A.input.sizes k ≠ none := (h.sizePresence k).mpr (by rw [ht]; simp)
    obtain ⟨s,hs⟩ := Option.ne_none_iff_exists'.mp hne
    obtain ⟨t0,ht0,hsz,hdel⟩ := h.sizeForward k s hs
    rw [ht] at ht0
    cases ht0
    have key : ∀ (j : K) (hj : j = k) (q : V' (f.kind k) → V j),
        (∀ v, HEq (q (f.value k v)) v) →
        ∃ s', A.input.sizes j = some s' ∧ (∀ v', s'.size (q v') = t.size v') ∧
          s'.delta = t.delta := by
      intro j hj q hq
      subst hj
      refine ⟨s,hs,?_,hdel.symm⟩
      intro v'
      obtain ⟨v,rfl⟩ := (f.value j).surjective v'
      rw [eq_of_heq (hq v)]
      exact (hsz v).symm
    exact key (f.kind.symm (f.kind k)) (f.kind.symm_apply_apply k)
      ((rinv f).value (f.kind k)) (symm_value_heq f k)

theorem reverse_stage_six (h : StageSix θ) : StageSix (reverseComparison θ g) := by
  intro p a k r
  simpa [reverseComparison,rinv] using
    (h (θ.index.cfg.symm p) (θ.index.mat.symm a)
      (θ.index.kind.symm k) (θ.index.roleMap.symm r)).symm

/- Composition: each condition uses only the corresponding two stages. -/
theorem comp_stage_zero (h : StageZero θ) (h' : StageZero φ) :
    StageZero (compComparison θ φ) := by
  constructor
  · intro r xs
    exact (h.relation r xs).trans (h'.relation r (θ.index.mat ∘ xs))
  · intro i xs
    exact (h'.annotation i (θ.index.mat ∘ xs)).trans (h.annotation i xs)
  · intro e a s hs
    exact h'.exprAnchor (θ.index.expr e) (θ.index.mat a) s (h.exprAnchor e a s hs)
  · intro e a s hs
    exact h.exprAnchorReflect e a s (h'.exprAnchorReflect (θ.index.expr e) (θ.index.mat a) s hs)
  · intro p a s hs
    exact h'.cfgAnchor (θ.index.cfg p) (θ.index.mat a) s (h.cfgAnchor p a s hs)
  · intro p a s hs
    exact h.cfgAnchorReflect p a s (h'.cfgAnchorReflect (θ.index.cfg p) (θ.index.mat a) s hs)

theorem comp_stage_one (h : StageOne θ) (h' : StageOne φ) :
    StageOne (compComparison θ φ) :=
  ⟨fun e => (h.exprAdm e).trans (h'.exprAdm (θ.index.expr e)),
   fun e => (h.exprDes e).trans (h'.exprDes (θ.index.expr e))⟩

theorem comp_stage_two (h : StageTwo θ) (h' : StageTwo φ) :
    StageTwo (compComparison θ φ) :=
  fun e d => (h e d).trans (h' (θ.index.expr e) (θ.index.expr d))

theorem comp_stage_three (h : StageThree θ) (h' : StageThree φ) :
    StageThree (compComparison θ φ) :=
  ⟨fun e p => (h.realization e p).trans (h'.realization (θ.index.expr e) (θ.index.cfg p)),
   fun p => (h.cfgAdm p).trans (h'.cfgAdm (θ.index.cfg p)),
   fun p => (h.coherent p).trans (h'.coherent (θ.index.cfg p)),
   fun p => (h.boundary p).trans (h'.boundary (θ.index.cfg p))⟩

theorem comp_stage_four (h : StageFour θ) (h' : StageFour φ) :
    StageFour (compComparison θ φ) :=
  stage_four_of_psi (fun p => (h.psi p).trans (h'.psi (θ.index.cfg p)))

theorem comp_stage_five (h : StageFive θ) (h' : StageFive φ) :
    StageFive (compComparison θ φ) := by
  constructor
  · intro k a
    exact (h.domain k a).trans (h'.domain (θ.index.kind k) (θ.index.mat a))
  · intro k a v
    exact (h.graph k a v).trans (h'.graph (θ.index.kind k) (θ.index.mat a) (θ.index.value k v))
  · intro k
    exact (h.sizePresence k).trans (h'.sizePresence (θ.index.kind k))
  · intro k s hs
    obtain ⟨t,ht,hsz,hd⟩ := h.sizeForward k s hs
    obtain ⟨u',hu,husz,hud⟩ := h'.sizeForward (θ.index.kind k) t ht
    exact ⟨u',hu,fun v => (husz (θ.index.value k v)).trans (hsz v),hud.trans hd⟩

theorem comp_stage_six (h : StageSix θ) (h' : StageSix φ) :
    StageSix (compComparison θ φ) :=
  fun p a k r => (h p a k r).trans
    (h' (θ.index.cfg p) (θ.index.mat a) (θ.index.kind k) (θ.index.roleMap r))

variable (𝕜 : Type u) [Field 𝕜]
variable [AddCommGroup W] [Module 𝕜 W] [AddCommGroup W'] [Module 𝕜 W']
variable (T : Admitted A.input.anchored.base → W)
variable (T' : Admitted B.input.anchored.base → W')

/- For k<7 choose the zero term map, not an inverse of an arbitrary map. -/
theorem early_inverse_membership (k : Fin 8) (hk : k.val < 7) (h : θ ∈ I 𝕜 T T' k) :
    reverseComparison θ (fun _ => 0) ∈ I 𝕜 T' T k := by
  change Requirements 𝕜 T T' θ k at h
  change Requirements 𝕜 T' T (reverseComparison θ (fun _ => 0)) k
  exact ⟨reverse_stage_zero _ h.base,
    fun n => reverse_stage_one _ (h.one n),
    fun n => reverse_stage_two _ (h.two n),
    fun n => reverse_stage_three _ (h.three n),
    fun n => reverse_stage_four _ (h.four n),
    fun n => reverse_stage_five _ (h.five n),
    fun n => reverse_stage_six _ (h.six n),
    fun hn => False.elim (Nat.not_lt_of_ge hn hk)⟩

theorem stage_nonempty_symm (k : Fin 8) :
    (I 𝕜 T T' k).Nonempty ↔ (I 𝕜 T' T k).Nonempty := by
  by_cases hk : k.val < 7
  · constructor
    · rintro ⟨x,hx⟩
      exact ⟨reverseComparison x (fun _ => 0),early_inverse_membership 𝕜 T T' k hk hx⟩
    · rintro ⟨x,hx⟩
      exact ⟨reverseComparison x (fun _ => 0),early_inverse_membership 𝕜 T' T k hk hx⟩
  · have he : k = 7 := by omega
    subst k
    rw [← iso_iff_stage_seven 𝕜 T T',← iso_iff_stage_seven 𝕜 T' T]
    exact ⟨iso_symm 𝕜,iso_symm 𝕜⟩

variable [AddCommGroup W''] [Module 𝕜 W'']
variable (T'' : Admitted C.input.anchored.base → W'')

theorem early_comp_membership (k : Fin 8) (hk : k.val < 7)
    (h : θ ∈ I 𝕜 T T' k) (h' : φ ∈ I 𝕜 T' T'' k) :
    compComparison θ φ ∈ I 𝕜 T T'' k := by
  change Requirements 𝕜 T T' θ k at h
  change Requirements 𝕜 T' T'' φ k at h'
  change Requirements 𝕜 T T'' (compComparison θ φ) k
  exact ⟨comp_stage_zero h.base h'.base,
    fun n => comp_stage_one (h.one n) (h'.one n),
    fun n => comp_stage_two (h.two n) (h'.two n),
    fun n => comp_stage_three (h.three n) (h'.three n),
    fun n => comp_stage_four (h.four n) (h'.four n),
    fun n => comp_stage_five (h.five n) (h'.five n),
    fun n => comp_stage_six (h.six n) (h'.six n),
    fun hn => False.elim (Nat.not_lt_of_ge hn hk)⟩

theorem stage_nonempty_comp (k : Fin 8)
    (h : (I 𝕜 T T' k).Nonempty) (h' : (I 𝕜 T' T'' k).Nonempty) :
    (I 𝕜 T T'' k).Nonempty := by
  by_cases hk : k.val < 7
  · obtain ⟨x,hx⟩ := h
    obtain ⟨y,hy⟩ := h'
    exact ⟨compComparison x y,early_comp_membership 𝕜 T T' T'' k hk hx hy⟩
  · have he : k = 7 := by omega
    subst k
    exact (iso_iff_stage_seven 𝕜 T T'').mp (iso_trans 𝕜
      ((iso_iff_stage_seven 𝕜 T T').mpr h) ((iso_iff_stage_seven 𝕜 T' T'').mpr h'))

theorem strict_at_stage (h : StrictIso 𝕜 A B T T') (k : Fin 8) :
    (I 𝕜 T T' k).Nonempty := by
  obtain ⟨x,hx⟩ := (iso_iff_stage_seven 𝕜 T T').mp h
  have hk : k ≤ (7 : Fin 8) := by omega
  exact ⟨x,nested 𝕜 T T' k 7 hk hx⟩

/- Invariance under a strict change in the first or second argument. -/
theorem stage_nonempty_left_invariant (h : StrictIso 𝕜 A B T T') (k : Fin 8) :
    (I 𝕜 T T'' k).Nonempty ↔ (I 𝕜 T' T'' k).Nonempty := by
  constructor
  · intro h0
    exact stage_nonempty_comp 𝕜 T' T T'' k
      (strict_at_stage 𝕜 T' T (iso_symm 𝕜 h) k) h0
  · intro h0
    exact stage_nonempty_comp 𝕜 T T' T'' k (strict_at_stage 𝕜 T T' h k) h0

theorem stage_nonempty_right_invariant (h : StrictIso 𝕜 B C T' T'') (k : Fin 8) :
    (I 𝕜 T T' k).Nonempty ↔ (I 𝕜 T T'' k).Nonempty := by
  constructor
  · intro h0
    exact stage_nonempty_comp 𝕜 T T' T'' k h0 (strict_at_stage 𝕜 T' T'' h k)
  · intro h0
    exact stage_nonempty_comp 𝕜 T T'' T' k h0
      (strict_at_stage 𝕜 T'' T' (iso_symm 𝕜 h) k)

/- Four-descriptor form of the strict-conjugation result. -/
variable {E''' M''' P''' K''' R''' : Type u} {V''' : K''' → Type u}
variable {D : FixedInput E''' M''' P''' K''' R''' S V''' Sig}
variable {W''' : Type u} [AddCommGroup W'''] [Module 𝕜 W''']
variable (T''' : Admitted D.input.anchored.base → W''')

theorem stage_nonempty_strict_invariant
    (hL : StrictIso 𝕜 A B T T') (hR : StrictIso 𝕜 C D T'' T''') (k : Fin 8) :
    (I 𝕜 T T'' k).Nonempty ↔ (I 𝕜 T' T''' k).Nonempty :=
  (stage_nonempty_left_invariant 𝕜 T T' T'' hL k).trans
    (stage_nonempty_right_invariant 𝕜 T' T'' T''' hR k)

/- Branch predicates depend only on the per-stage emptiness profile. -/
theorem empty_iff_of_nonempty_iff {X Y : Type u} {s : Set X} {t : Set Y}
    (h : s.Nonempty ↔ t.Nonempty) : s = ∅ ↔ t = ∅ := by
  classical
  constructor
  · intro he
    by_contra hn
    obtain ⟨x,hx⟩ := h.mpr (Set.nonempty_iff_ne_empty.mpr hn)
    rw [he] at hx
    exact hx
  · intro he
    by_contra hn
    obtain ⟨x,hx⟩ := h.mp (Set.nonempty_iff_ne_empty.mpr hn)
    rw [he] at hx
    exact hx

theorem first_branch_symm (k : Fin 8) :
    FirstBranch 𝕜 T T' k ↔ FirstBranch 𝕜 T' T k := by
  change (I 𝕜 T T' k = ∅ ∧ ∀ j : Fin 8, j < k → I 𝕜 T T' j ≠ ∅) ↔
    (I 𝕜 T' T k = ∅ ∧ ∀ j : Fin 8, j < k → I 𝕜 T' T j ≠ ∅)
  have he (j : Fin 8) := empty_iff_of_nonempty_iff (stage_nonempty_symm 𝕜 T T' j)
  exact ⟨fun h => ⟨(he k).mp h.1,fun j hj hn => h.2 j hj ((he j).mpr hn)⟩,
    fun h => ⟨(he k).mpr h.1,fun j hj hn => h.2 j hj ((he j).mp hn)⟩⟩

theorem first_branch_strict_invariant
    (hL : StrictIso 𝕜 A B T T') (hR : StrictIso 𝕜 C D T'' T''') (k : Fin 8) :
    FirstBranch 𝕜 T T'' k ↔ FirstBranch 𝕜 T' T''' k := by
  change (I 𝕜 T T'' k = ∅ ∧ ∀ j : Fin 8, j < k → I 𝕜 T T'' j ≠ ∅) ↔
    (I 𝕜 T' T''' k = ∅ ∧ ∀ j : Fin 8, j < k → I 𝕜 T' T''' j ≠ ∅)
  have he (j : Fin 8) := empty_iff_of_nonempty_iff
    (stage_nonempty_strict_invariant 𝕜 T T' T'' T''' hL hR j)
  exact ⟨fun h => ⟨(he k).mp h.1,fun j hj hn => h.2 j hj ((he j).mpr hn)⟩,
    fun h => ⟨(he k).mpr h.1,fun j hj hn => h.2 j hj ((he j).mp hn)⟩⟩

/- Explicit consequences: simultaneous definedness and equal branch indices. -/
theorem branch_defined_symm :
    (∃ k : Fin 8, FirstBranch 𝕜 T T' k) ↔
      ∃ k : Fin 8, FirstBranch 𝕜 T' T k := by
  constructor
  · rintro ⟨k,h⟩
    exact ⟨k,(first_branch_symm 𝕜 T T' k).mp h⟩
  · rintro ⟨k,h⟩
    exact ⟨k,(first_branch_symm 𝕜 T T' k).mpr h⟩

theorem branch_index_symm {k l : Fin 8}
    (h : FirstBranch 𝕜 T T' k) (h' : FirstBranch 𝕜 T' T l) : k = l :=
  L03.first_obstruction_unique (I 𝕜 T T') k l h ((first_branch_symm 𝕜 T T' l).mpr h')

theorem branch_defined_strict_invariant
    (hL : StrictIso 𝕜 A B T T') (hR : StrictIso 𝕜 C D T'' T''') :
    (∃ k : Fin 8, FirstBranch 𝕜 T T'' k) ↔
      ∃ k : Fin 8, FirstBranch 𝕜 T' T''' k := by
  constructor
  · rintro ⟨k,h⟩
    exact ⟨k,(first_branch_strict_invariant 𝕜 T T' T'' T''' hL hR k).mp h⟩
  · rintro ⟨k,h⟩
    exact ⟨k,(first_branch_strict_invariant 𝕜 T T' T'' T''' hL hR k).mpr h⟩

theorem branch_index_strict_invariant
    (hL : StrictIso 𝕜 A B T T') (hR : StrictIso 𝕜 C D T'' T''') {k l : Fin 8}
    (h : FirstBranch 𝕜 T T'' k) (h' : FirstBranch 𝕜 T' T''' l) : k = l :=
  L03.first_obstruction_unique (I 𝕜 T T'') k l h
    ((first_branch_strict_invariant 𝕜 T T' T'' T''' hL hR l).mpr h')

end
end DSDFormal.Formation.B052
