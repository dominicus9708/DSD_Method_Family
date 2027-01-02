import VP13Decode

open scoped BigOperators
namespace DSDFormal.VP14Transport
open DSDFormal.VP13Decode
variable {U : Type*} {mem : U → U → Prop}

def EmptyCode (mem : U → U → Prop) (z : U) : Prop := ∀ x, ¬ mem x z

/-- A code for an actual set graph, with exact domain and range, unique
    outputs and unique preimages. The row condition excludes junk rows. -/
def InternalBijection (mem : U → U → Prop) (g A B : U) : Prop :=
  (∀ r, mem r g → ∃ a b, mem a A ∧ mem b B ∧ PairCode mem r a b) ∧
  (∀ a b, GraphRel mem g a b → mem a A ∧ mem b B) ∧
  (∀ a, mem a A → ∃! b, mem b B ∧ GraphRel mem g a b) ∧
  (∀ b, mem b B → ∃! a, mem a A ∧ GraphRel mem g a b)

/-- Internal finiteness relative to the supplied internal omega object.
    We do not identify this with Lean Set.Finite in arbitrary models. -/
def InternallyFinite (mem : U → U → Prop) (omega S : U) : Prop :=
  ∃ n, mem n omega ∧ ∃ g, InternalBijection mem g n S

/-- The two properties of the internal omega object needed for the 0/1 proof.
    This is an interface to ZFC omega, not a construction of omega. -/
def InductiveAt (mem : U → U → Prop) (omega z : U) : Prop :=
  mem z omega ∧ ∀ n, mem n omega → ∀ s, (∀ x, mem x s ↔ mem x n ∨ x = n) → mem s omega

/-- Pairing supplies singleton and Kuratowski pair objects in the ambient model. -/
theorem pairing_singleton
    (pairing : ∀ a b : U, ∃ p, Double mem p a b) (a : U) :
    ∃ s, Single mem s a := by
  obtain ⟨s,hs⟩ := pairing a a
  exact ⟨s, fun x => (hs x).trans ⟨fun h => h.elim id id, Or.inl⟩⟩

theorem pairing_paircode
    (pairing : ∀ a b : U, ∃ p, Double mem p a b) (a b : U) :
    ∃ p, PairCode mem p a b := by
  obtain ⟨s,hs⟩ := pairing_singleton (mem := mem) pairing a
  obtain ⟨t,ht⟩ := pairing a b
  obtain ⟨p,hp⟩ := pairing s t
  exact ⟨p,s,t,hs,ht,hp⟩

theorem empty_internal_bijection {z S : U} (hz : EmptyCode mem z)
    (hS : EmptyCode mem S) : InternalBijection mem z z S := by
  refine ⟨?_,?_,?_,?_⟩
  · intro r hr; exact (hz r hr).elim
  · rintro a b ⟨r,hr,_⟩; exact (hz r hr).elim
  · intro a ha; exact (hz a ha).elim
  · intro b hb; exact (hS b hb).elim

/-- A graph with exactly one Kuratowski row is a bijection of singleton codes.
    Coordinate injectivity is inherited from VP13, not from an external list. -/
theorem singleton_internal_bijection {A B a b : U}
    (pairing : ∀ x y : U, ∃ p, Double mem p x y)
    (hA : Single mem A a) (hB : Single mem B b) :
    ∃ g, InternalBijection mem g A B := by
  obtain ⟨p,hp⟩ := pairing_paircode (mem := mem) pairing a b
  obtain ⟨g,hg⟩ := pairing_singleton (mem := mem) pairing p
  have hgraph : ∀ x y, GraphRel mem g x y ↔ x = a ∧ y = b := by
    intro x y
    constructor
    · rintro ⟨r,hr,hpair⟩
      have hre : r = p := (hg r).mp hr
      subst r
      exact pair_code_injective mem hpair hp
    · rintro ⟨rfl,rfl⟩
      exact ⟨p,(hg p).mpr rfl,hp⟩
  have ha : mem a A := (hA a).mpr rfl
  have hb : mem b B := (hB b).mpr rfl
  refine ⟨g,?_,?_,?_,?_⟩
  · intro r hr
    have hre : r = p := (hg r).mp hr
    subst r
    exact ⟨a,b,ha,hb,hp⟩
  · intro x y hxy
    obtain ⟨rfl,rfl⟩ := (hgraph x y).mp hxy
    exact ⟨ha,hb⟩
  · intro x hx
    have hxa : x = a := (hA x).mp hx
    subst x
    refine ⟨b,⟨hb,(hgraph a b).mpr ⟨rfl,rfl⟩⟩,?_⟩
    intro y hy
    exact ((hgraph a y).mp hy.2).2
  · intro y hy
    have hyb : y = b := (hB y).mp hy
    subst y
    refine ⟨a,⟨ha,(hgraph a b).mpr ⟨rfl,rfl⟩⟩,?_⟩
    intro x hx
    exact ((hgraph x b).mp hx.2).1

theorem zero_one_in_omega {z o omega : U} (hz : EmptyCode mem z)
    (ho : Single mem o z) (hω : InductiveAt mem omega z) :
    mem z omega ∧ mem o omega := by
  refine ⟨hω.1,hω.2 z hω.1 o ?_⟩
  intro x
  exact (ho x).trans ⟨Or.inr, fun h => h.elim (fun hx => (hz x hx).elim) id⟩

theorem empty_or_singleton_internal_finite {z o omega S a : U}
    (pairing : ∀ x y : U, ∃ p, Double mem p x y)
    (hz : EmptyCode mem z) (ho : Single mem o z) (hω : InductiveAt mem omega z)
    (hS : EmptyCode mem S ∨ Single mem S a) : InternallyFinite mem omega S := by
  have hn := zero_one_in_omega hz ho hω
  rcases hS with he | hs
  · exact ⟨z,hn.1,z,empty_internal_bijection hz he⟩
  · obtain ⟨g,hg⟩ := singleton_internal_bijection pairing ho hs
    exact ⟨o,hn.2,g,hg⟩

/-- The exact family code includes every ambient member, not merely forward
    decoding of supplied channels. -/
def ExactEnumeration {C : Type*} (mem : U → U → Prop) (S : U)
    (code : C → U) (F : Finset C) : Prop :=
  ∀ x, mem x S ↔ ∃ c ∈ F, x = code c

theorem enumeration_unique {C : Type*} {code : C → U} {S : U}
    (hc : Function.Injective code) {F G : Finset C}
    (hF : ExactEnumeration mem S code F) (hG : ExactEnumeration mem S code G) : F = G := by
  apply Finset.ext
  intro c
  constructor
  · intro hm
    obtain ⟨d,hd,he⟩ := (hG (code c)).mp ((hF (code c)).mpr ⟨c,hm,rfl⟩)
    have hcd : c = d := hc he
    subst d
    exact hd
  · intro hm
    obtain ⟨d,hd,he⟩ := (hF (code c)).mp ((hG (code c)).mpr ⟨c,hm,rfl⟩)
    have hcd : c = d := hc he
    subst d
    exact hd

/-- Actual members of a coded singleton are equivalent to the typed Unit carrier. -/
def singleton_carrier_equiv {s a : U} (hs : Single mem s a) : Unit ≃ {x : U // mem x s} where
  toFun _ := ⟨a,(hs a).mpr rfl⟩
  invFun _ := ()
  left_inv x := by cases x; rfl
  right_inv x := Subtype.ext ((hs x.val).mp x.property).symm

/-- For an empty or singleton family there is exactly one typed enumeration.
    The membership specification ranges over all ambient U. -/
theorem unit_family_enumeration {S a : U}
    (hS : EmptyCode mem S ∨ Single mem S a) :
    ∃! F : Finset Unit, ExactEnumeration mem S (fun _ : Unit => a) F := by
  classical
  have hi : Function.Injective (fun _ : Unit => a) := fun _ _ _ => Subsingleton.elim _ _
  rcases hS with he | hs
  · have hF : ExactEnumeration mem S (fun _ : Unit => a) ∅ := by
      intro x
      constructor
      · intro hx; exact (he x hx).elim
      · rintro ⟨u,hu,_⟩; simp at hu
    exact ⟨∅,hF,fun G hG => enumeration_unique hi hG hF⟩
  · have hF : ExactEnumeration mem S (fun _ : Unit => a) {()} := by
      intro x
      constructor
      · intro hx; exact ⟨(),by simp,(hs x).mp hx⟩
      · rintro ⟨u,_,hx⟩; exact (hs x).mpr hx
    exact ⟨{()},hF,fun G hG => enumeration_unique hi hG hF⟩

/-- Terms need not lie in a subsingleton space: graph lookup and injective
    value encoding force each actual term to be zero. -/
theorem sum_from_zero_encoded_terms {C W : Type*} [AddCommMonoid W]
    (encode : W → U) (hinj : Function.Injective encode) (z : U)
    (hz : encode 0 = z) (T : C → W) (F : Finset C)
    (hT : ∀ c ∈ F, encode (T c) = z) :
    encode (∑ c ∈ F, T c) = z := by
  have hsum : (∑ c ∈ F, T c) = 0 := by
    apply Finset.sum_eq_zero
    intro c hc
    exact hinj ((hT c hc).trans hz.symm)
  exact (congrArg encode hsum).trans hz

end DSDFormal.VP14Transport
#print axioms DSDFormal.VP14Transport.pairing_singleton
#print axioms DSDFormal.VP14Transport.pairing_paircode
#print axioms DSDFormal.VP14Transport.empty_internal_bijection
#print axioms DSDFormal.VP14Transport.singleton_internal_bijection
#print axioms DSDFormal.VP14Transport.zero_one_in_omega
#print axioms DSDFormal.VP14Transport.empty_or_singleton_internal_finite
#print axioms DSDFormal.VP14Transport.enumeration_unique
#print axioms DSDFormal.VP14Transport.singleton_carrier_equiv
#print axioms DSDFormal.VP14Transport.unit_family_enumeration
#print axioms DSDFormal.VP14Transport.sum_from_zero_encoded_terms
