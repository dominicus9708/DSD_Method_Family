import VP14PinnedTransport
import VP15Omega
import VP15Algebra

open scoped BigOperators
namespace DSDFormal.VP15Pinned
open DSDFormal.VP12Concrete DSDFormal.VP13Decode DSDFormal.VP13Pinned
open DSDFormal.VP14Transport DSDFormal.VP14Pinned DSDFormal.VP15Omega DSDFormal.VP15Algebra
set_option maxHeartbeats 0
set_option maxRecDepth 100000
variable {U : Type*} {mem : U → U → Prop} {f : Fin 333 → U}

theorem pinned_least_family_iff (hD : Exact mem fastKids f)
    (pairing : ∀ a b : U, ∃ p, Double mem p a b) {omega : U}
    (hω : LeastInductiveAt mem omega (f idx0))
    (hf : ∀ t : U, (∀ x, mem x t → mem x (f idx171)) ↔ mem t (f idx174))
    (S : U) : mem S (f idx174) ↔
      ((∀ x, mem x S → mem x (f idx171)) ∧ InternallyFinite mem omega S) :=
  pinned_internal_family_iff hD pairing hω.1 hf S

theorem pinned_omega_and_family
    (hD : Exact mem fastKids f)
    (ext : ∀ a b : U, (∀ x, mem x a ↔ mem x b) → a = b)
    (pairing : ∀ a b : U, ∃ p, Double mem p a b)
    {I : U} (hI : InductiveAt mem I (f idx0))
    (sep : ∃ w : U, ∀ x, mem x w ↔ mem x I ∧
      ∀ J, InductiveAt mem J (f idx0) → mem x J)
    (hf : ∀ t : U, (∀ x, mem x t → mem x (f idx171)) ↔ mem t (f idx174)) :
    ∃! w, LeastInductiveAt mem w (f idx0) ∧
      ∀ S, mem S (f idx174) ↔
      ((∀ x, mem x S → mem x (f idx171)) ∧ InternallyFinite mem w S) := by
  obtain ⟨w,hw,huniq⟩ := least_inductive_exists_unique ext hI sep
  exact ⟨w,⟨hw,fun S => pinned_least_family_iff hD pairing hw hf S⟩,
    fun v hv => huniq v hv.1⟩

local instance : Fact (Nat.Prime 2) := ⟨by decide⟩
noncomputable def gf2Field : Field (ZMod 2) := inferInstance

abbrev ZeroSpace := PUnit.{1}
noncomputable def gf2ZeroModule : Module (ZMod 2) ZeroSpace := inferInstance

def gfEncode (f : Fin 333 → U) (a : ZMod 2) : U :=
  if a = 0 then f idx0 else f idx1

theorem gf_cases (a : ZMod 2) : a = 0 ∨ a = 1 := by
  fin_cases a <;> first | exact Or.inl rfl | exact Or.inr rfl

theorem gf_zero (f : Fin 333 → U) : gfEncode f 0 = f idx0 := by
  simp [gfEncode]

theorem gf_one (f : Fin 333 → U) : gfEncode f 1 = f idx1 := by
  simp [gfEncode]

theorem gf_injective (hi : Function.Injective f) : Function.Injective (gfEncode f) := by
  have hne : f idx0 ≠ f idx1 := fun h => (by decide : idx0 ≠ idx1) (hi h)
  intro a b hab
  rcases gf_cases a with rfl | rfl <;> rcases gf_cases b with rfl | rfl
  · rfl
  · exact (hne (by simpa only [gf_zero,gf_one] using hab)).elim
  · exact (hne (by simpa only [gf_zero,gf_one] using hab.symm)).elim
  · rfl

theorem gf_carrier_exact (hD : Exact mem fastKids f) (x : U) :
    mem x (f idx2) ↔ ∃ a : ZMod 2, x = gfEncode f a := by
  rw [doubleton_row hD idx2 idx0 idx1 rfl x]
  constructor
  · rintro (hx | hx)
    · exact ⟨0, by simpa only [gf_zero] using hx⟩
    · exact ⟨1, by simpa only [gf_one] using hx⟩
  · rintro ⟨a,ha⟩
    rcases gf_cases a with rfl | rfl
    · exact Or.inl (by simpa only [gf_zero] using ha)
    · exact Or.inr (by simpa only [gf_one] using ha)

noncomputable def gf_carrier_equiv (hD : Exact mem fastKids f) (hi : Function.Injective f) :
    ZMod 2 ≃ {x : U // mem x (f idx2)} :=
  Equiv.ofBijective (fun a => ⟨gfEncode f a,(gf_carrier_exact hD _).mpr ⟨a,rfl⟩⟩) (by
    constructor
    · intro a b h
      exact gf_injective hi (congrArg Subtype.val h)
    · intro x
      obtain ⟨a,ha⟩ := (gf_carrier_exact hD x.val).mp x.property
      exact ⟨a,Subtype.ext ha.symm⟩)

def zeroEncode (f : Fin 333 → U) (_ : ZeroSpace) : U := f idx83

theorem zero_injective (f : Fin 333 → U) : Function.Injective (zeroEncode f) :=
  fun _ _ _ => Subsingleton.elim _ _

theorem zero_carrier_exact (hD : Exact mem fastKids f) (x : U) :
    mem x (f idx104) ↔ ∃ w : ZeroSpace, x = zeroEncode f w := by
  rw [singleton_row hD idx104 idx83 rfl x]
  exact ⟨fun hx => ⟨0,hx⟩,fun ⟨_,hx⟩ => hx⟩

noncomputable def zero_carrier_equiv (hD : Exact mem fastKids f) :
    ZeroSpace ≃ {x : U // mem x (f idx104)} :=
  Equiv.ofBijective (fun w => ⟨zeroEncode f w,(zero_carrier_exact hD _).mpr ⟨w,rfl⟩⟩) (by
    constructor
    · intro a b _
      exact Subsingleton.elim a b
    · intro x
      obtain ⟨w,hw⟩ := (zero_carrier_exact hD x.val).mp x.property
      exact ⟨w,Subtype.ext hw.symm⟩)

private theorem pair_3 (hD : Exact mem fastKids f) : PairCode mem (f idx3) (f idx0) (f idx0) :=
  ⟨f idx1, f idx1, singleton_row hD idx1 idx0 rfl, diagonal_row hD idx1 idx0 rfl, diagonal_row hD idx3 idx1 rfl⟩

private theorem pair_7 (hD : Exact mem fastKids f) : PairCode mem (f idx7) (f idx0) (f idx1) :=
  ⟨f idx1, f idx2, singleton_row hD idx1 idx0 rfl, doubleton_row hD idx2 idx0 idx1 rfl, doubleton_row hD idx7 idx1 idx2 rfl⟩

private theorem pair_9 (hD : Exact mem fastKids f) : PairCode mem (f idx9) (f idx1) (f idx0) :=
  ⟨f idx3, f idx2, singleton_row hD idx3 idx1 rfl, (fun x => (doubleton_row hD idx2 idx0 idx1 rfl x).trans or_comm), (fun x => (doubleton_row hD idx9 idx2 idx3 rfl x).trans or_comm)⟩

private theorem pair_10 (hD : Exact mem fastKids f) : PairCode mem (f idx10) (f idx1) (f idx1) :=
  ⟨f idx3, f idx3, singleton_row hD idx3 idx1 rfl, diagonal_row hD idx3 idx1 rfl, diagonal_row hD idx10 idx3 rfl⟩

private theorem pair_109 (hD : Exact mem fastKids f) : PairCode mem (f idx109) (f idx0) (f idx83) :=
  ⟨f idx1, f idx97, singleton_row hD idx1 idx0 rfl, doubleton_row hD idx97 idx0 idx83 rfl, doubleton_row hD idx109 idx1 idx97 rfl⟩

private theorem pair_110 (hD : Exact mem fastKids f) : PairCode mem (f idx110) (f idx1) (f idx83) :=
  ⟨f idx3, f idx98, singleton_row hD idx3 idx1 rfl, doubleton_row hD idx98 idx1 idx83 rfl, doubleton_row hD idx110 idx3 idx98 rfl⟩

private theorem pair_119 (hD : Exact mem fastKids f) : PairCode mem (f idx119) (f idx83) (f idx83) :=
  ⟨f idx104, f idx104, singleton_row hD idx104 idx83 rfl, diagonal_row hD idx104 idx83 rfl, diagonal_row hD idx119 idx104 rfl⟩

theorem pinned_gf_add (hD : Exact mem fastKids f)
    (ext : ∀ a b : U, (∀ x, mem x a ↔ mem x b) → a = b)
    (k y : U) : GraphRel mem (f idx48) k y ↔
      ∃ a b : ZMod 2, PairCode mem k (gfEncode f a) (gfEncode f b) ∧
        y = gfEncode f (a + b) := by
  apply binary_graph_transport ext f (f idx48) rows_add
    (gfEncode f) (gfEncode f) (gfEncode f) (fun a b => a + b) (graph_add hD)
  · intro r hr
    change r ∈ [(idx25,idx3,idx0), (idx38,idx10,idx0), (idx39,idx7,idx1), (idx40,idx9,idx1)] at hr
    rcases List.mem_cons.mp hr with h | hr
    · subst r
      exact ⟨0,0,by simpa only [gf_zero,gf_one] using pair_3 hD,by rw [show (0 : ZMod 2) + 0 = 0 from by decide, gf_zero]⟩
    rcases List.mem_cons.mp hr with h | hr
    · subst r
      exact ⟨1,1,by simpa only [gf_zero,gf_one] using pair_10 hD,by rw [show (1 : ZMod 2) + 1 = 0 from by decide, gf_zero]⟩
    rcases List.mem_cons.mp hr with h | hr
    · subst r
      exact ⟨0,1,by simpa only [gf_zero,gf_one] using pair_7 hD,by rw [show (0 : ZMod 2) + 1 = 1 from by decide, gf_one]⟩
    have h := List.mem_singleton.mp hr
    subst r
    exact ⟨1,0,by simpa only [gf_zero,gf_one] using pair_9 hD,by rw [show (1 : ZMod 2) + 0 = 1 from by decide, gf_one]⟩
  · intro a b
    rcases gf_cases a with rfl | rfl <;> rcases gf_cases b with rfl | rfl
    · exact ⟨(idx25,idx3,idx0),by decide,by simpa only [gf_zero,gf_one] using pair_3 hD,by rw [show (0 : ZMod 2) + 0 = 0 from by decide, gf_zero]⟩
    · exact ⟨(idx39,idx7,idx1),by decide,by simpa only [gf_zero,gf_one] using pair_7 hD,by rw [show (0 : ZMod 2) + 1 = 1 from by decide, gf_one]⟩
    · exact ⟨(idx40,idx9,idx1),by decide,by simpa only [gf_zero,gf_one] using pair_9 hD,by rw [show (1 : ZMod 2) + 0 = 1 from by decide, gf_one]⟩
    · exact ⟨(idx38,idx10,idx0),by decide,by simpa only [gf_zero,gf_one] using pair_10 hD,by rw [show (1 : ZMod 2) + 1 = 0 from by decide, gf_zero]⟩

theorem pinned_gf_mul (hD : Exact mem fastKids f)
    (ext : ∀ a b : U, (∀ x, mem x a ↔ mem x b) → a = b)
    (k y : U) : GraphRel mem (f idx47) k y ↔
      ∃ a b : ZMod 2, PairCode mem k (gfEncode f a) (gfEncode f b) ∧
        y = gfEncode f (a * b) := by
  apply binary_graph_transport ext f (f idx47) rows_mul
    (gfEncode f) (gfEncode f) (gfEncode f) (fun a b => a * b) (graph_mul hD)
  · intro r hr
    change r ∈ [(idx25,idx3,idx0), (idx36,idx7,idx0), (idx37,idx9,idx0), (idx41,idx10,idx1)] at hr
    rcases List.mem_cons.mp hr with h | hr
    · subst r
      exact ⟨0,0,by simpa only [gf_zero,gf_one] using pair_3 hD,by rw [show (0 : ZMod 2) * 0 = 0 from by decide, gf_zero]⟩
    rcases List.mem_cons.mp hr with h | hr
    · subst r
      exact ⟨0,1,by simpa only [gf_zero,gf_one] using pair_7 hD,by rw [show (0 : ZMod 2) * 1 = 0 from by decide, gf_zero]⟩
    rcases List.mem_cons.mp hr with h | hr
    · subst r
      exact ⟨1,0,by simpa only [gf_zero,gf_one] using pair_9 hD,by rw [show (1 : ZMod 2) * 0 = 0 from by decide, gf_zero]⟩
    have h := List.mem_singleton.mp hr
    subst r
    exact ⟨1,1,by simpa only [gf_zero,gf_one] using pair_10 hD,by rw [show (1 : ZMod 2) * 1 = 1 from by decide, gf_one]⟩
  · intro a b
    rcases gf_cases a with rfl | rfl <;> rcases gf_cases b with rfl | rfl
    · exact ⟨(idx25,idx3,idx0),by decide,by simpa only [gf_zero,gf_one] using pair_3 hD,by rw [show (0 : ZMod 2) * 0 = 0 from by decide, gf_zero]⟩
    · exact ⟨(idx36,idx7,idx0),by decide,by simpa only [gf_zero,gf_one] using pair_7 hD,by rw [show (0 : ZMod 2) * 1 = 0 from by decide, gf_zero]⟩
    · exact ⟨(idx37,idx9,idx0),by decide,by simpa only [gf_zero,gf_one] using pair_9 hD,by rw [show (1 : ZMod 2) * 0 = 0 from by decide, gf_zero]⟩
    · exact ⟨(idx41,idx10,idx1),by decide,by simpa only [gf_zero,gf_one] using pair_10 hD,by rw [show (1 : ZMod 2) * 1 = 1 from by decide, gf_one]⟩

theorem pinned_gf_neg (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx22) x y ↔
      ∃ a : ZMod 2, True ∧ x = gfEncode f a ∧ y = gfEncode f (-a) := by
  apply unary_graph_transport f (f idx22) rows_neg (gfEncode f) (gfEncode f)
    (fun _ => True) (fun a => -a) (graph_neg hD)
  · intro r hr
    change r ∈ [(idx3,idx0,idx0),(idx10,idx1,idx1)] at hr
    rcases List.mem_cons.mp hr with h | hr
    · subst r
      exact ⟨0,trivial,by rw [gf_zero],by rw [show -(0 : ZMod 2) = 0 from by decide,gf_zero]⟩
    have h := List.mem_singleton.mp hr
    subst r
    exact ⟨1,trivial,by rw [gf_one],by rw [show -(1 : ZMod 2) = 1 from by decide,gf_one]⟩
  · intro a _
    rcases gf_cases a with rfl | rfl
    · exact ⟨(idx3,idx0,idx0),by decide,by rw [gf_zero],by rw [show -(0 : ZMod 2) = 0 from by decide,gf_zero]⟩
    · exact ⟨(idx10,idx1,idx1),by decide,by rw [gf_one],by rw [show -(1 : ZMod 2) = 1 from by decide,gf_one]⟩

theorem pinned_gf_inv (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx29) x y ↔
      ∃ a : ZMod 2, a ≠ 0 ∧ x = gfEncode f a ∧ y = gfEncode f a⁻¹ := by
  apply unary_graph_transport f (f idx29) rows_inv (gfEncode f) (gfEncode f)
    (fun a => a ≠ 0) (fun a => a⁻¹) (graph_inv hD)
  · intro r hr
    change r ∈ [(idx10,idx1,idx1)] at hr
    have h := List.mem_singleton.mp hr
    subst r
    exact ⟨1,by decide,by rw [gf_one],by rw [show (1 : ZMod 2)⁻¹ = 1 from inv_one,gf_one]⟩
  · intro a ha
    rcases gf_cases a with rfl | rfl
    · exact (ha rfl).elim
    · exact ⟨(idx10,idx1,idx1),by decide,by rw [gf_one],by rw [show (1 : ZMod 2)⁻¹ = 1 from inv_one,gf_one]⟩

theorem pinned_inverse_zero_absent (hD : Exact mem fastKids f)
    (hi : Function.Injective f) (y : U) :
    ¬ GraphRel mem (f idx29) (gfEncode f 0) y := by
  intro h
  obtain ⟨a,ha,hx,_⟩ := (pinned_gf_inv hD _ _).mp h
  exact ha ((gf_injective hi hx).symm)

theorem pinned_gf_add_value (hD : Exact mem fastKids f)
    (ext : ∀ a b : U, (∀ x, mem x a ↔ mem x b) → a = b)
    (hi : Function.Injective f) (a b : ZMod 2) (k y : U)
    (hk : PairCode mem k (gfEncode f a) (gfEncode f b)) :
    GraphRel mem (f idx48) k y ↔ y = gfEncode f (a+b) :=
  binary_value_iff (gfEncode f) (gfEncode f) (gfEncode f) (fun a b => a+b)
    (gf_injective hi) (gf_injective hi) a b y hk (pinned_gf_add hD ext k y)

theorem pinned_gf_mul_value (hD : Exact mem fastKids f)
    (ext : ∀ a b : U, (∀ x, mem x a ↔ mem x b) → a = b)
    (hi : Function.Injective f) (a b : ZMod 2) (k y : U)
    (hk : PairCode mem k (gfEncode f a) (gfEncode f b)) :
    GraphRel mem (f idx47) k y ↔ y = gfEncode f (a*b) :=
  binary_value_iff (gfEncode f) (gfEncode f) (gfEncode f) (fun a b => a*b)
    (gf_injective hi) (gf_injective hi) a b y hk (pinned_gf_mul hD ext k y)

theorem pinned_zero_add (hD : Exact mem fastKids f)
    (ext : ∀ a b : U, (∀ x, mem x a ↔ mem x b) → a = b)
    (k y : U) : GraphRel mem (f idx156) k y ↔
      ∃ a b : ZeroSpace, PairCode mem k (zeroEncode f a) (zeroEncode f b) ∧
        y = zeroEncode f (a+b) := by
  apply binary_graph_transport ext f (f idx156) rows_W_add
    (zeroEncode f) (zeroEncode f) (zeroEncode f) (fun a b => a+b) (graph_W_add hD)
  · intro r hr
    change r ∈ [(idx146,idx119,idx83)] at hr
    have h := List.mem_singleton.mp hr
    subst r
    exact ⟨0,0,pair_119 hD,rfl⟩
  · intro _ _
    exact ⟨(idx146,idx119,idx83),by decide,pair_119 hD,rfl⟩

theorem pinned_zero_neg (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx135) x y ↔
      ∃ a : ZeroSpace, True ∧ x = zeroEncode f a ∧ y = zeroEncode f (-a) := by
  apply unary_graph_transport f (f idx135) rows_W_neg (zeroEncode f) (zeroEncode f)
    (fun _ => True) (fun a => -a) (graph_W_neg hD)
  · intro r hr
    change r ∈ [(idx119,idx83,idx83)] at hr
    have h := List.mem_singleton.mp hr
    subst r
    exact ⟨0,trivial,rfl,rfl⟩
  · intro _ _
    exact ⟨(idx119,idx83,idx83),by decide,rfl,rfl⟩

theorem pinned_zero_scalar (hD : Exact mem fastKids f)
    (ext : ∀ a b : U, (∀ x, mem x a ↔ mem x b) → a = b)
    (k y : U) : GraphRel mem (f idx155) k y ↔
      ∃ a : ZMod 2, ∃ w : ZeroSpace, PairCode mem k (gfEncode f a) (zeroEncode f w) ∧
        y = zeroEncode f (a • w) := by
  apply binary_graph_transport ext f (f idx155) rows_scalar
    (gfEncode f) (zeroEncode f) (zeroEncode f) (fun a w => a • w) (graph_scalar hD)
  · intro r hr
    change r ∈ [(idx144,idx109,idx83),(idx145,idx110,idx83)] at hr
    rcases List.mem_cons.mp hr with h | hr
    · subst r
      exact ⟨0,0,by simpa only [gf_zero,zeroEncode] using pair_109 hD,rfl⟩
    have h := List.mem_singleton.mp hr
    subst r
    exact ⟨1,0,by simpa only [gf_one,zeroEncode] using pair_110 hD,rfl⟩
  · intro a _
    rcases gf_cases a with rfl | rfl
    · exact ⟨(idx144,idx109,idx83),by decide,by simpa only [gf_zero,zeroEncode] using pair_109 hD,rfl⟩
    · exact ⟨(idx145,idx110,idx83),by decide,by simpa only [gf_one,zeroEncode] using pair_110 hD,rfl⟩

theorem pinned_zero_term (hD : Exact mem fastKids f) (x y : U) :
    GraphRel mem (f idx186) x y ↔ x = f idx163 ∧ y = zeroEncode f (0 : ZeroSpace) :=
  pinned_term_exact hD x y

theorem pinned_module_composite (hD : Exact mem fastKids f) (S : U)
    (hS : mem S (f idx174)) :
    ∃! F : Finset Unit, ExactEnumeration mem S (fun _ => f idx163) F ∧
      (∀ y, GraphRel mem (f idx189) S y ↔
        y = zeroEncode f (∑ c ∈ F, (fun _ : Unit => (0 : ZeroSpace)) c)) :=
  pinned_zero_composite hD (zeroEncode f) (zero_injective f) rfl S hS

end DSDFormal.VP15Pinned
#print axioms DSDFormal.VP15Pinned.pinned_least_family_iff
#print axioms DSDFormal.VP15Pinned.pinned_omega_and_family
#print axioms DSDFormal.VP15Pinned.gf2Field
#print axioms DSDFormal.VP15Pinned.gf2ZeroModule
#print axioms DSDFormal.VP15Pinned.gf_cases
#print axioms DSDFormal.VP15Pinned.gf_zero
#print axioms DSDFormal.VP15Pinned.gf_one
#print axioms DSDFormal.VP15Pinned.gf_injective
#print axioms DSDFormal.VP15Pinned.gf_carrier_exact
#print axioms DSDFormal.VP15Pinned.gf_carrier_equiv
#print axioms DSDFormal.VP15Pinned.zero_injective
#print axioms DSDFormal.VP15Pinned.zero_carrier_exact
#print axioms DSDFormal.VP15Pinned.zero_carrier_equiv
#print axioms DSDFormal.VP15Pinned.pinned_gf_add
#print axioms DSDFormal.VP15Pinned.pinned_gf_mul
#print axioms DSDFormal.VP15Pinned.pinned_gf_neg
#print axioms DSDFormal.VP15Pinned.pinned_gf_inv
#print axioms DSDFormal.VP15Pinned.pinned_inverse_zero_absent
#print axioms DSDFormal.VP15Pinned.pinned_gf_add_value
#print axioms DSDFormal.VP15Pinned.pinned_gf_mul_value
#print axioms DSDFormal.VP15Pinned.pinned_zero_add
#print axioms DSDFormal.VP15Pinned.pinned_zero_neg
#print axioms DSDFormal.VP15Pinned.pinned_zero_scalar
#print axioms DSDFormal.VP15Pinned.pinned_zero_term
#print axioms DSDFormal.VP15Pinned.pinned_module_composite
