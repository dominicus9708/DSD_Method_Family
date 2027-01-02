import VP13Decode

namespace DSDFormal.VP15Algebra
open DSDFormal.VP13Decode
variable {U : Type*} {mem : U → U → Prop}

/-- The other direction from pair_code_injective: extensionality makes
    two pair objects for the same coordinates equal, even on the diagonal. -/
theorem pair_object_unique
    (ext : ∀ a b : U, (∀ x, mem x a ↔ mem x b) → a = b)
    {p q a b : U} (hp : PairCode mem p a b) (hq : PairCode mem q a b) : p = q := by
  obtain ⟨s,t,hs,ht,hp⟩ := hp
  obtain ⟨s',t',hs',ht',hq⟩ := hq
  have hss : s = s' := ext s s' (fun x => (hs x).trans (hs' x).symm)
  have htt : t = t' := ext t t' (fun x => (ht x).trans (ht' x).symm)
  subst s'
  subst t'
  exact ext p q (fun x => (hp x).trans (hq x).symm)

/-- All ambient graph keys and values, not just evaluations at typed keys.
    Each actual graph row must be typed, and each typed input represented. -/
theorem binary_graph_transport {I A B C : Type*}
    (ext : ∀ a b : U, (∀ x, mem x a ↔ mem x b) → a = b)
    (f : I → U) (g : U) (rows : List (I × I × I))
    (ea : A → U) (eb : B → U) (ec : C → U) (op : A → B → C)
    (hg : ∀ k y, GraphRel mem g k y ↔
      ∃ r ∈ rows, k = f r.2.1 ∧ y = f r.2.2)
    (sound : ∀ r ∈ rows, ∃ a b, PairCode mem (f r.2.1) (ea a) (eb b) ∧
      f r.2.2 = ec (op a b))
    (complete : ∀ a b, ∃ r ∈ rows, PairCode mem (f r.2.1) (ea a) (eb b) ∧
      f r.2.2 = ec (op a b))
    (k y : U) : GraphRel mem g k y ↔
      ∃ a b, PairCode mem k (ea a) (eb b) ∧ y = ec (op a b) := by
  constructor
  · intro h
    obtain ⟨r,hr,hk,hy⟩ := (hg k y).mp h
    obtain ⟨a,b,hk',hy'⟩ := sound r hr
    subst k
    exact ⟨a,b,hk',hy.trans hy'⟩
  · rintro ⟨a,b,hk,hy⟩
    obtain ⟨r,hr,hpr,hyr⟩ := complete a b
    exact (hg k y).mpr ⟨r,hr,pair_object_unique ext hk hpr,hy.trans hyr.symm⟩

/-- Exact binary operation evaluation from graph correspondence and coordinate
    injectivity. The out-of-domain direction is in binary_graph_transport. -/
theorem binary_value_iff {A B C : Type*}
    (ea : A → U) (eb : B → U) (ec : C → U) (op : A → B → C)
    (hia : Function.Injective ea) (hib : Function.Injective eb)
    {g k : U} (a : A) (b : B) (y : U)
    (hk : PairCode mem k (ea a) (eb b))
    (hg : GraphRel mem g k y ↔
      ∃ a' b', PairCode mem k (ea a') (eb b') ∧ y = ec (op a' b')) :
    GraphRel mem g k y ↔ y = ec (op a b) := by
  constructor
  · intro h
    obtain ⟨a',b',hp,hy⟩ := hg.mp h
    obtain ⟨ha,hb⟩ := pair_code_injective mem hp hk
    rw [hia ha,hib hb] at hy
    exact hy
  · intro h
    exact hg.mpr ⟨a,b,hk,h⟩

/-- Unary graph with an explicit domain predicate (inverse excludes zero). -/
theorem unary_graph_transport {I A B : Type*}
    (f : I → U) (g : U) (rows : List (I × I × I))
    (ea : A → U) (eb : B → U) (D : A → Prop) (op : A → B)
    (hg : ∀ x y, GraphRel mem g x y ↔
      ∃ r ∈ rows, x = f r.2.1 ∧ y = f r.2.2)
    (sound : ∀ r ∈ rows, ∃ a, D a ∧ f r.2.1 = ea a ∧ f r.2.2 = eb (op a))
    (complete : ∀ a, D a → ∃ r ∈ rows, f r.2.1 = ea a ∧ f r.2.2 = eb (op a))
    (x y : U) : GraphRel mem g x y ↔
      ∃ a, D a ∧ x = ea a ∧ y = eb (op a) := by
  constructor
  · intro h
    obtain ⟨r,hr,hx,hy⟩ := (hg x y).mp h
    obtain ⟨a,ha,hx',hy'⟩ := sound r hr
    exact ⟨a,ha,hx.trans hx',hy.trans hy'⟩
  · rintro ⟨a,ha,hx,hy⟩
    obtain ⟨r,hr,hxr,hyr⟩ := complete a ha
    exact (hg x y).mpr ⟨r,hr,hx.trans hxr.symm,hy.trans hyr.symm⟩

end DSDFormal.VP15Algebra
#print axioms DSDFormal.VP15Algebra.pair_object_unique
#print axioms DSDFormal.VP15Algebra.binary_graph_transport
#print axioms DSDFormal.VP15Algebra.binary_value_iff

#print axioms DSDFormal.VP15Algebra.unary_graph_transport
