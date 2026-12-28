import DSDFormal.FormationB081

/- B11 — V2 Cor 6.6 and 6.7, on the existing same-universe typed
   fragment. This is a Mathlib category with genuine term-aware maps.
   Full objects retain a valid FullExpansion (not just arbitrary carriers).
   The inclusion preorder is formulated over a common ambient carrier pack:
   injective labels identify each coordinate carrier with its image, and
   inclusion means the coordinate and term maps commute with those labels.
   No claim about the whole ZFC-coded metatheoretic class is made. -/
namespace DSDFormal.Formation.B11

universe u
noncomputable section
open L01 L02 B02 B07 B071 B081
open CategoryTheory

structure CarrierPack (𝕜 : Type u) [Field 𝕜] where
  E : Type u
  M : Type u
  P : Type u
  K : Type u
  R : Type u
  V : K → Type u
  W : Type u
  [addW : AddCommGroup W]
  [moduleW : Module 𝕜 W]

attribute [instance] CarrierPack.addW CarrierPack.moduleW

structure Model (S : Type u) (Sig : MaterialSignature.{u})
    (𝕜 : Type u) [Field 𝕜] where
  carriers : CarrierPack 𝕜
  input : FixedInput carriers.E carriers.M carriers.P carriers.K carriers.R S carriers.V Sig
  term : Admitted input.input.anchored.base → carriers.W
  expansion : FullExpansion input.input term

variable {S : Type u} {Sig : MaterialSignature.{u}}
variable {𝕜 : Type u} [Field 𝕜]

abbrev CoordMap (A B : CarrierPack 𝕜) :=
  DepMap A.E A.M A.P A.K A.R B.E B.M B.P B.K B.R A.V B.V

structure ForwardHom (A B : Model S Sig 𝕜) where
  coords : CoordMap A.carriers B.carriers
  linear : A.carriers.W →ₗ[𝕜] B.carriers.W
  valid : FullForward 𝕜 A.input B.input A.term B.term coords linear

variable {A B C D : Model S Sig 𝕜}

theorem forward_hom_ext {f g : ForwardHom A B} (hc : f.coords = g.coords)
    (hl : f.linear = g.linear) : f = g := by
  cases f
  cases g
  cases hc
  cases hl
  rfl

def forwardId (A : Model S Sig 𝕜) : ForwardHom A A :=
  ⟨DepMap.idMap,LinearMap.id,full_forward_id 𝕜 A.term⟩

def forwardComp (f : ForwardHom A B) (g : ForwardHom B C) : ForwardHom A C :=
  ⟨f.coords.comp g.coords,g.linear.comp f.linear,full_forward_comp 𝕜 f.valid g.valid⟩

theorem forward_id_comp (f : ForwardHom A B) :
    forwardComp (forwardId A) f = f := by
  apply forward_hom_ext
  · rfl
  · ext x
    rfl

theorem forward_comp_id (f : ForwardHom A B) :
    forwardComp f (forwardId B) = f := by
  apply forward_hom_ext
  · rfl
  · ext x
    rfl

theorem forward_assoc (f : ForwardHom A B) (g : ForwardHom B C) (h : ForwardHom C D) :
    forwardComp (forwardComp f g) h = forwardComp f (forwardComp g h) := by
  apply forward_hom_ext
  · rfl
  · ext x
    rfl

/- Actual Mathlib category, objects in Type (u+1), homs in Type u. -/
instance : Category.{u} (Model S Sig 𝕜) where
  Hom := ForwardHom
  id := forwardId
  comp := forwardComp
  id_comp := forward_id_comp
  comp_id := forward_comp_id
  assoc := forward_assoc

theorem category_id_coords (A : Model S Sig 𝕜) :
    (𝟙 A : ForwardHom A A).coords = DepMap.idMap := rfl

theorem category_comp_coords (f : A ⟶ B) (g : B ⟶ C) :
    (f ≫ g : ForwardHom A C).coords = (f : ForwardHom A B).coords.comp
      (g : ForwardHom B C).coords := rfl

theorem category_comp_terms (f : A ⟶ B) (g : B ⟶ C) :
    (f ≫ g : ForwardHom A C).linear = (g : ForwardHom B C).linear.comp
      (f : ForwardHom A B).linear := rfl

structure EmbHom (A B : Model S Sig 𝕜) where
  forward : ForwardHom A B
  valid : FullEmbedding 𝕜 A.input B.input A.term B.term forward.coords forward.linear

theorem emb_hom_ext {f g : EmbHom A B} (h : f.forward = g.forward) : f = g := by
  cases f
  cases g
  cases h
  rfl

def embId (A : Model S Sig 𝕜) : EmbHom A A :=
  ⟨forwardId A,full_embedding_id 𝕜 A.term⟩

def embComp (f : EmbHom A B) (g : EmbHom B C) : EmbHom A C :=
  ⟨forwardComp f.forward g.forward,full_embedding_comp 𝕜 f.valid g.valid⟩

theorem emb_id_comp (f : EmbHom A B) : embComp (embId A) f = f :=
  emb_hom_ext (forward_id_comp _)

theorem emb_comp_id (f : EmbHom A B) : embComp f (embId B) = f :=
  emb_hom_ext (forward_comp_id _)

theorem emb_assoc (f : EmbHom A B) (g : EmbHom B C) (h : EmbHom C D) :
    embComp (embComp f g) h = embComp f (embComp g h) :=
  emb_hom_ext (forward_assoc _ _ _)

/- Use a one-field wrapper so that the two distinct Category instances
   coexist. The object map is an actual bijection, not a restriction. -/
structure EmbModel (S : Type u) (Sig : MaterialSignature.{u})
    (𝕜 : Type u) [Field 𝕜] where
  model : Model S Sig 𝕜

instance : Category.{u} (EmbModel S Sig 𝕜) where
  Hom X Y := EmbHom X.model Y.model
  id X := embId X.model
  comp := embComp
  id_comp := emb_id_comp
  comp_id := emb_comp_id
  assoc := emb_assoc

def embeddingInclusion : EmbModel S Sig 𝕜 ⥤ Model S Sig 𝕜 where
  obj X := X.model
  map f := f.forward
  map_id _ := rfl
  map_comp _ _ := rfl

theorem embedding_inclusion_objects :
    Function.Bijective (embeddingInclusion (S := S) (Sig := Sig) (𝕜 := 𝕜)).obj := by
  constructor
  · intro X Y h
    cases X
    cases Y
    cases h
    rfl
  · intro X
    exact ⟨⟨X⟩,rfl⟩

theorem embedding_inclusion_hom_injective {X Y : EmbModel S Sig 𝕜} :
    Function.Injective (fun f : X ⟶ Y =>
      (embeddingInclusion (S := S) (Sig := Sig) (𝕜 := 𝕜)).map f) := by
  intro f g h
  exact emb_hom_ext h

theorem embedding_inclusion_exact (f : ForwardHom A B) :
    (∃ g : EmbHom A B, g.forward = f) ↔
      FullEmbedding 𝕜 A.input B.input A.term B.term f.coords f.linear := by
  constructor
  · rintro ⟨g,rfl⟩
    exact g.valid
  · intro h
    exact ⟨⟨f,h⟩,rfl⟩

/- Cor 6.7. Label every actual coordinate and term space into a common
   ambient carrier. An inclusion embedding is an actual EmbHom whose
   coordinate and linear maps become literal inclusions on these images.
   The ambient is not assumed to be a full model. -/
structure Located (S : Type u) (Sig : MaterialSignature.{u})
    (𝕜 : Type u) [Field 𝕜] (Ω : CarrierPack 𝕜) where
  model : Model S Sig 𝕜
  labels : CoordMap model.carriers Ω
  labels_inj : labels.Injective
  termLabel : model.carriers.W →ₗ[𝕜] Ω.W
  termLabel_inj : Function.Injective termLabel

variable {Ω : CarrierPack 𝕜}

def IsInclusion {X Y : Located S Sig 𝕜 Ω} (f : EmbHom X.model Y.model) : Prop :=
  f.forward.coords.comp Y.labels = X.labels ∧
    Y.termLabel.comp f.forward.linear = X.termLabel

def Submodel (X Y : Located S Sig 𝕜 Ω) : Prop :=
  ∃ f : EmbHom X.model Y.model, IsInclusion (X := X) (Y := Y) f

theorem inclusion_id (X : Located S Sig 𝕜 Ω) :
    IsInclusion (X := X) (Y := X) (embId X.model) := by
  constructor
  · rfl
  · ext x
    rfl

theorem inclusion_comp {X Y Z : Located S Sig 𝕜 Ω}
    {f : EmbHom X.model Y.model} {g : EmbHom Y.model Z.model}
    (hf : IsInclusion (X := X) (Y := Y) f)
    (hg : IsInclusion (X := Y) (Y := Z) g) :
    IsInclusion (X := X) (Y := Z) (embComp f g) := by
  rcases hf with ⟨hfc,hfl⟩
  rcases hg with ⟨hgc,hgl⟩
  constructor
  · change (f.forward.coords.comp g.forward.coords).comp Z.labels = X.labels
    change f.forward.coords.comp (g.forward.coords.comp Z.labels) = X.labels
    rw [hgc,hfc]
  · change Z.termLabel.comp (g.forward.linear.comp f.forward.linear) = X.termLabel
    change (Z.termLabel.comp g.forward.linear).comp f.forward.linear = X.termLabel
    rw [hgl,hfl]

theorem submodel_refl (X : Located S Sig 𝕜 Ω) : Submodel X X :=
  ⟨embId X.model,inclusion_id X⟩

theorem submodel_trans {X Y Z : Located S Sig 𝕜 Ω} :
    Submodel X Y → Submodel Y Z → Submodel X Z := by
  rintro ⟨f,hf⟩ ⟨g,hg⟩
  exact ⟨embComp f g,inclusion_comp hf hg⟩

/- Concrete Mathlib preorder instance, no antisymmetry or totality asserted. -/
instance : Preorder (Located S Sig 𝕜 Ω) where
  le := Submodel
  le_refl := submodel_refl
  le_trans := fun _ _ _ => submodel_trans

theorem submodel_iff_le (X Y : Located S Sig 𝕜 Ω) : Submodel X Y ↔ X ≤ Y := Iff.rfl

/- Check that commuting really implies set inclusion in the common ambient,
   rather than merely asserting the existence of an arbitrary embedding. -/
theorem inclusion_material_range {X Y : Located S Sig 𝕜 Ω} (h : Submodel X Y) :
    Set.range X.labels.mat ⊆ Set.range Y.labels.mat := by
  obtain ⟨f,hf,_⟩ := h
  rintro a ⟨x,rfl⟩
  refine ⟨f.forward.coords.mat x,?_⟩
  exact congrFun (congrArg DepMap.mat hf) x

theorem inclusion_term_range {X Y : Located S Sig 𝕜 Ω} (h : Submodel X Y) :
    Set.range X.termLabel ⊆ Set.range Y.termLabel := by
  obtain ⟨f,_,hf⟩ := h
  rintro a ⟨x,rfl⟩
  refine ⟨f.forward.linear x,?_⟩
  exact congrArg (fun J : X.model.carriers.W →ₗ[𝕜] Ω.W => J x) hf

theorem inclusion_other_ranges {X Y : Located S Sig 𝕜 Ω} (h : Submodel X Y) :
    Set.range X.labels.expr ⊆ Set.range Y.labels.expr ∧
    Set.range X.labels.cfg ⊆ Set.range Y.labels.cfg ∧
    Set.range X.labels.kind ⊆ Set.range Y.labels.kind ∧
    Set.range X.labels.roleMap ⊆ Set.range Y.labels.roleMap := by
  obtain ⟨f,hf,_⟩ := h
  refine ⟨?_,?_,?_,?_⟩
  · rintro a ⟨x,rfl⟩
    exact ⟨f.forward.coords.expr x,congrFun (congrArg DepMap.expr hf) x⟩
  · rintro a ⟨x,rfl⟩
    exact ⟨f.forward.coords.cfg x,congrFun (congrArg DepMap.cfg hf) x⟩
  · rintro a ⟨x,rfl⟩
    exact ⟨f.forward.coords.kind x,congrFun (congrArg DepMap.kind hf) x⟩
  · rintro a ⟨x,rfl⟩
    exact ⟨f.forward.coords.roleMap x,congrFun (congrArg DepMap.roleMap hf) x⟩

def valueLabel {Q Q' : CarrierPack 𝕜} (f : CoordMap Q Q') :
    (Σ k : Q.K, Q.V k) → (Σ k : Q'.K, Q'.V k) :=
  fun x => ⟨f.kind x.1,f.value x.1 x.2⟩

theorem inclusion_value_range {X Y : Located S Sig 𝕜 Ω} (h : Submodel X Y) :
    Set.range (valueLabel X.labels) ⊆ Set.range (valueLabel Y.labels) := by
  obtain ⟨f,hf,_⟩ := h
  rintro a ⟨x,rfl⟩
  refine ⟨valueLabel f.forward.coords x,?_⟩
  exact congrFun (congrArg valueLabel hf) x

end
end DSDFormal.Formation.B11
