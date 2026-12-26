import DSDFormal.FormationL03Maps

/- B02.1: lift the existing L03 fixed-kind map fragment to the actual
   anchored and size-bearing primitive inputs. Shared material signature
   and support are fixed at the type level. K and V remain shared; cross-kind
   reindexing, full scalar-field term lift and ZFC encoding are OPEN. -/
namespace DSDFormal.Formation.B02

universe u
noncomputable section
open L01 L02 L03

variable {E M P R E' M' P' R' K S : Type u} {V : K → Type u}
variable {Sig : MaterialSignature.{u}}

structure FixedInput (E M P K R S : Type u) (V : K → Type u)
    (Sig : MaterialSignature.{u}) where
  input : PrimitiveInput E M P K R S V
  signature_eq : input.anchored.signature = Sig

def FixedInput.records (A : FixedInput E M P K R S V Sig) :
    MaterialInterpretation Sig M :=
  cast (congrArg (fun σ => MaterialInterpretation σ M) A.signature_eq) A.input.anchored.records

def AnchorForward (f : M → M') (a : M → Option S) (b : M' → Option S) : Prop :=
  ∀ x s, a x = some s → b (f x) = some s

def AnchorReflect (f : M → M') (a : M → Option S) (b : M' → Option S) : Prop :=
  ∀ x s, b (f x) = some s → a x = some s

theorem anchor_image_subset (f : M → M') (a : M → Option S) (b : M' → Option S)
    (h : AnchorForward f a b) : f '' anchorDomain a ⊆ anchorDomain b := by
  rintro _ ⟨x, ⟨s, hs⟩, rfl⟩
  exact ⟨s, h x s hs⟩

theorem anchor_image_eq (f : M → M') (a : M → Option S) (b : M' → Option S)
    (h : AnchorForward f a b) (hr : AnchorReflect f a b)
    (hs : Function.Surjective f) : f '' anchorDomain a = anchorDomain b := by
  apply Set.Subset.antisymm (anchor_image_subset f a b h)
  intro y hy
  obtain ⟨x, rfl⟩ := hs y
  obtain ⟨s, hs⟩ := hy
  exact ⟨x, ⟨s, hr x s hs⟩, rfl⟩

variable {A : FixedInput E M P K R S V Sig}
variable {B : FixedInput E' M' P' K R' S V Sig}
variable {f : MapData E M P R E' M' P' R' K V}

structure AnchoredForward (A : FixedInput E M P K R S V Sig)
    (B : FixedInput E' M' P' K R' S V Sig)
    (f : MapData E M P R E' M' P' R' K V) : Prop where
  base : Forward A.input.anchored.base B.input.anchored.base f
  relation : ∀ r xs, A.records.relation r xs → B.records.relation r (f.mat ∘ xs)
  annotation : ∀ i xs, B.records.annotation i (f.mat ∘ xs) = A.records.annotation i xs
  exprAnchor : ∀ e, AnchorForward f.mat (A.input.anchored.exprAnchor e)
    (B.input.anchored.exprAnchor (f.expr e))
  configAnchor : ∀ p, AnchorForward f.mat (A.input.anchored.cfgAnchor p)
    (B.input.anchored.cfgAnchor (f.cfg p))
  zero : ∀ k, f.valMap k (A.input.anchored.zero k) = B.input.anchored.zero k
  size : ∀ k s, A.input.sizes k = some s →
    ∃ t, B.input.sizes k = some t ∧
      (∀ v, t.size (f.valMap k v) = s.size v) ∧ t.delta = s.delta

theorem forward_expr_material (h : AnchoredForward A B f) (e : E) :
    f.mat '' anchorDomain (A.input.anchored.exprAnchor e) ⊆
      anchorDomain (B.input.anchored.exprAnchor (f.expr e)) :=
  anchor_image_subset _ _ _ (h.exprAnchor e)

theorem forward_active_material (h : AnchoredForward A B f) (p : P) :
    f.mat '' {a | A.input.anchored.base.active p a} ⊆
      {a | B.input.anchored.base.active (f.cfg p) a} := by
  rintro _ ⟨a, ha, rfl⟩
  obtain ⟨s, hs⟩ := (A.input.anchored.active_exact p a).mp ha
  exact (B.input.anchored.active_exact (f.cfg p) (f.mat a)).mpr
    ⟨s, h.configAnchor p a s hs⟩

theorem forward_channel (h : AnchoredForward A B f)
    (c : Formation.Channel P M K R V)
    (hc : Formation.admitted A.input.anchored.base c) :
    Formation.admitted B.input.anchored.base (f.channel c) :=
  L03.forward_channel h.base c hc

structure AnchoredStrict (A : FixedInput E M P K R S V Sig)
    (B : FixedInput E' M' P' K R' S V Sig)
    (f : MapData E M P R E' M' P' R' K V) : Prop where
  forward : AnchoredForward A B f
  reflected : Reflect A.input.anchored.base B.input.anchored.base f
  injective : InjectiveParts f
  surjective : SurjectiveParts f
  relationReflect : ∀ r xs, B.records.relation r (f.mat ∘ xs) → A.records.relation r xs
  exprAnchorReflect : ∀ e, AnchorReflect f.mat (A.input.anchored.exprAnchor e)
    (B.input.anchored.exprAnchor (f.expr e))
  configAnchorReflect : ∀ p, AnchorReflect f.mat (A.input.anchored.cfgAnchor p)
    (B.input.anchored.cfgAnchor (f.cfg p))
  sizeReflect : ∀ k, B.input.sizes k ≠ none → A.input.sizes k ≠ none

theorem strict_expr_material (h : AnchoredStrict A B f) (e : E) :
    f.mat '' anchorDomain (A.input.anchored.exprAnchor e) =
      anchorDomain (B.input.anchored.exprAnchor (f.expr e)) :=
  anchor_image_eq _ _ _ (h.forward.exprAnchor e) (h.exprAnchorReflect e) h.surjective.mat

theorem strict_active_material (h : AnchoredStrict A B f) (p : P) :
    f.mat '' {a | A.input.anchored.base.active p a} =
      {a | B.input.anchored.base.active (f.cfg p) a} := by
  apply Set.Subset.antisymm (forward_active_material h.forward p)
  intro y hy
  obtain ⟨x, rfl⟩ := h.surjective.mat y
  obtain ⟨s, hs⟩ := (B.input.anchored.active_exact (f.cfg p) (f.mat x)).mp hy
  exact ⟨x, (A.input.anchored.active_exact p x).mpr
    ⟨s, h.configAnchorReflect p x s hs⟩, rfl⟩

theorem strict_record_relation (h : AnchoredStrict A B f) (r : Sig.Rel)
    (xs : Sig.RelArgs r → M) :
    A.records.relation r xs ↔ B.records.relation r (f.mat ∘ xs) :=
  ⟨h.forward.relation r xs, h.relationReflect r xs⟩

theorem strict_size_presence (h : AnchoredStrict A B f) (k : K) :
    A.input.sizes k ≠ none ↔ B.input.sizes k ≠ none := by
  constructor
  · intro ha hb
    cases hs : A.input.sizes k with
    | none => exact ha hs
    | some s =>
      obtain ⟨t, ht, _⟩ := h.forward.size k s hs
      rw [hb] at ht
      cases ht
  · exact h.sizeReflect k

theorem strict_embedded (h : AnchoredStrict A B f) :
    Embedded A.input.anchored.base B.input.anchored.base f :=
  ⟨h.forward.base, h.reflected, h.injective,
    witness_reflect_of_surjective h.reflected h.surjective.expr⟩

theorem strict_admitted_bijective (h : AnchoredStrict A B f) :
    Function.Bijective (admittedMap h.forward.base) :=
  ⟨admitted_map_injective (strict_embedded h),
    admitted_map_surjective (strict_embedded h) h.surjective⟩

end
end DSDFormal.Formation.B02
