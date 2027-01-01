import VP13Decode

/-! Exact raw graph to dependent typed function bridge.
No assumption of surjectivity onto the allowed codomain.
The input graph is already set-coded; no arbitrary graph comprehension theorem. -/
namespace DSDFormal.VP18BGraph
open DSDFormal.VP13Decode
variable {U : Type*} {mem : U → U → Prop}

def NoJunk (mem : U → U → Prop) (g : U) : Prop :=
  ∀ r, mem r g → ∃ x y, PairCode mem r x y

structure ExactGraph (mem : U → U → Prop) (g : U)
    (D : U → Prop) (R : U → U → Prop) : Prop where
  rows : NoJunk mem g
  sound : ∀ x y, GraphRel mem g x y → D x ∧ R x y
  total : ∀ x, D x → ∃! y, GraphRel mem g x y

noncomputable def decode {g : U} {D : U → Prop} {R : U → U → Prop}
    (h : ExactGraph mem g D R) (x : {x // D x}) : {y // R x.val y} :=
  ⟨Classical.choose (h.total x.val x.property),
    (h.sound _ _ (Classical.choose_spec (h.total x.val x.property)).1).2⟩

theorem decode_lookup {g : U} {D : U → Prop} {R : U → U → Prop}
    (h : ExactGraph mem g D R) (x : {x // D x}) :
    GraphRel mem g x.val (decode h x).val :=
  (Classical.choose_spec (h.total x.val x.property)).1

theorem graph_lookup_iff {g : U} {D : U → Prop} {R : U → U → Prop}
    (h : ExactGraph mem g D R) (x y : U) :
    GraphRel mem g x y ↔ ∃ hx : D x, y = (decode h ⟨x,hx⟩).val := by
  constructor
  · intro hxy
    have hx := (h.sound x y hxy).1
    exact ⟨hx,(Classical.choose_spec (h.total x hx)).2 y hxy⟩
  · rintro ⟨hx,rfl⟩
    exact decode_lookup h ⟨x,hx⟩

theorem graph_domain_exact {g : U} {D : U → Prop} {R : U → U → Prop}
    (h : ExactGraph mem g D R) (x : U) :
    (∃ y, GraphRel mem g x y) ↔ D x := by
  constructor
  · rintro ⟨y,hxy⟩
    exact (h.sound x y hxy).1
  · intro hx
    exact ⟨_,decode_lookup h ⟨x,hx⟩⟩

theorem pair_object_unique
    (ext : ∀ a b : U, (∀ x, mem x a ↔ mem x b) → a = b)
    {p q a b : U} (hp : PairCode mem p a b) (hq : PairCode mem q a b) :
    p = q := by
  obtain ⟨s,t,hs,ht,hp⟩ := hp
  obtain ⟨s',t',hs',ht',hq⟩ := hq
  have he : s = s' := ext s s' (fun x => (hs x).trans (hs' x).symm)
  have he' : t = t' := ext t t' (fun x => (ht x).trans (ht' x).symm)
  subst s'
  subst t'
  exact ext p q (fun x => (hp x).trans (hq x).symm)

/-- Complete raw row recovery, rather than only equality of decoded lookups. -/
theorem rows_roundtrip
    (ext : ∀ a b : U, (∀ x, mem x a ↔ mem x b) → a = b)
    {g : U} {D : U → Prop} {R : U → U → Prop}
    (h : ExactGraph mem g D R) (r : U) :
    mem r g ↔ ∃ x : {x // D x}, PairCode mem r x.val (decode h x).val := by
  constructor
  · intro hr
    obtain ⟨a,b,hp⟩ := h.rows r hr
    obtain ⟨ha,he⟩ := (graph_lookup_iff h a b).mp ⟨r,hr,hp⟩
    exact ⟨⟨a,ha⟩,he ▸ hp⟩
  · rintro ⟨x,hp⟩
    obtain ⟨r',hr',hp'⟩ := decode_lookup h x
    have he := pair_object_unique ext hp hp'
    exact he.symm ▸ hr'

/-- Exact graph objects are determined by their ambient lookup relation. -/
theorem raw_graph_ext
    (ext : ∀ a b : U, (∀ x, mem x a ↔ mem x b) → a = b)
    {g g' : U} (hg : NoJunk mem g) (hg' : NoJunk mem g')
    (he : ∀ a b, GraphRel mem g a b ↔ GraphRel mem g' a b) :
    g = g' := by
  apply ext
  intro r
  constructor
  · intro hr
    obtain ⟨a,b,hp⟩ := hg r hr
    obtain ⟨r',hr',hp'⟩ := (he a b).mp ⟨r,hr,hp⟩
    exact (pair_object_unique ext hp hp').symm ▸ hr'
  · intro hr
    obtain ⟨a,b,hp⟩ := hg' r hr
    obtain ⟨r',hr',hp'⟩ := (he a b).mpr ⟨r,hr,hp⟩
    exact (pair_object_unique ext hp hp').symm ▸ hr'

/-- If the ambient carrier supplies all pair objects and a graph with exactly
    the prescribed rows, the graph encodes the given dependent function.
    Existence of such a graph for arbitrary external functions is NOT asserted. -/
theorem exact_of_function_rows
    {g : U} {D : U → Prop} {R : U → U → Prop}
    (q : (x : {x // D x}) → {y // R x.val y})
    (pairing : ∀ a b : U, ∃ r, PairCode mem r a b)
    (hr : ∀ r, mem r g ↔ ∃ x : {x // D x}, PairCode mem r x.val (q x).val) :
    ExactGraph mem g D R := by
  have lookup : ∀ a b, GraphRel mem g a b ↔ ∃ ha : D a, b = (q ⟨a,ha⟩).val := by
    intro a b
    constructor
    · rintro ⟨r,hgr,hp⟩
      obtain ⟨x,hq⟩ := (hr r).mp hgr
      obtain ⟨he,he'⟩ := pair_code_injective mem hp hq
      subst a
      exact ⟨x.property,he'⟩
    · rintro ⟨ha,rfl⟩
      obtain ⟨r,hp⟩ := pairing a (q ⟨a,ha⟩).val
      exact ⟨r,(hr r).mpr ⟨⟨a,ha⟩,hp⟩,hp⟩
  refine ⟨?_,?_,?_⟩
  · intro r hgr
    obtain ⟨x,hp⟩ := (hr r).mp hgr
    exact ⟨x.val,(q x).val,hp⟩
  · intro a b hab
    obtain ⟨ha,rfl⟩ := (lookup a b).mp hab
    exact ⟨ha,(q ⟨a,ha⟩).property⟩
  · intro a ha
    refine ⟨(q ⟨a,ha⟩).val,(lookup _ _).mpr ⟨ha,rfl⟩,?_⟩
    intro y hy
    obtain ⟨_,he⟩ := (lookup a y).mp hy
    exact he

/-- At the outer level the range is *inner exact graphs*, not arbitrary raw objects.
    Every index has exactly one graph, with dependent domains and allowed ranges. -/
abbrev ExactNested (mem : U → U → Prop) (g : U) (I : U → Prop)
    (D : U → U → Prop) (R : U → U → U → Prop) :=
  ExactGraph mem g I (fun i inner => ExactGraph mem inner (D i) (R i))

noncomputable def nestedDecode {g : U} {I : U → Prop}
    {D : U → U → Prop} {R : U → U → U → Prop}
    (h : ExactNested mem g I D R) (i : {i // I i}) :=
  decode (decode h i).property

/-- Full nested lookup iff. No hidden index, domain or output outside the range. -/
theorem nested_lookup_iff {g : U} {I : U → Prop}
    {D : U → U → Prop} {R : U → U → U → Prop}
    (h : ExactNested mem g I D R) (i a v : U) :
    (∃ inner, GraphRel mem g i inner ∧ GraphRel mem inner a v) ↔
    ∃ hi : I i, ∃ ha : D i a, v = (nestedDecode h ⟨i,hi⟩ ⟨a,ha⟩).val := by
  constructor
  · rintro ⟨inner,hout,hin⟩
    obtain ⟨hi,he⟩ := (graph_lookup_iff h i inner).mp hout
    subst inner
    obtain ⟨ha,hv⟩ := (graph_lookup_iff (decode h ⟨i,hi⟩).property a v).mp hin
    exact ⟨hi,ha,hv⟩
  · rintro ⟨hi,ha,rfl⟩
    exact ⟨_,decode_lookup h ⟨i,hi⟩,
      decode_lookup (decode h ⟨i,hi⟩).property ⟨a,ha⟩⟩

/-- Set-valued material/domain maps, restricted to the specified carrier. -/
theorem mapped_member_iff {g : U} {D C : U → Prop}
    (h : ExactGraph mem g D (fun _ S => ∀ a, mem a S → C a)) (x a : U) :
    (∃ S, GraphRel mem g x S ∧ mem a S) ↔
    ∃ hx : D x, mem a (decode h ⟨x,hx⟩).val := by
  constructor
  · rintro ⟨S,hs,ha⟩
    obtain ⟨hx,rfl⟩ := (graph_lookup_iff h x S).mp hs
    exact ⟨hx,ha⟩
  · rintro ⟨hx,ha⟩
    exact ⟨_,decode_lookup h ⟨x,hx⟩,ha⟩

/-- The pinned base convention is a singleton-key graph whose value is the
    support carrier. This does not define all arbitrary candidate bases. -/
theorem base_support_extraction {base key S : U}
    (h : ExactGraph mem base (fun x => x = key) (fun _ _ => True))
    (hs : GraphRel mem base key S) (a : U) :
    mem a S ↔ mem a (decode h ⟨key,rfl⟩).val := by
  obtain ⟨_,he⟩ := (graph_lookup_iff h key S).mp hs
  rw [he]

end DSDFormal.VP18BGraph
#print axioms DSDFormal.VP18BGraph.decode_lookup
#print axioms DSDFormal.VP18BGraph.graph_lookup_iff
#print axioms DSDFormal.VP18BGraph.graph_domain_exact
#print axioms DSDFormal.VP18BGraph.pair_object_unique
#print axioms DSDFormal.VP18BGraph.rows_roundtrip
#print axioms DSDFormal.VP18BGraph.raw_graph_ext
#print axioms DSDFormal.VP18BGraph.exact_of_function_rows
#print axioms DSDFormal.VP18BGraph.nested_lookup_iff
#print axioms DSDFormal.VP18BGraph.mapped_member_iff
#print axioms DSDFormal.VP18BGraph.base_support_extraction
