import DSDFormal.FormationB04

/- B07 (Claude draft): V2 §6.1–6.3 general forward formation maps with a
   dependent kind map, on the anchored FixedInput interface.
   * Def 6.2 (F1)–(F6) with τ_Λ : K → K' arbitrary and zero-preserving
     I_λ : V_λ → V'_{τ_Λ λ}; material-record homomorphism, anchors,
     Λ^δ size/threshold transport.
   * Prop 6.3: Ψ, active material, A*, admitted channels; composite
     preservation for an injective induced channel map.
   * Thm 6.5: identity and composition of forward maps and of embeddings;
     the induced channel map of a composite is the composite.
   * Def 6.4 (R1)–(R5) + witness reflection; (R1) is proved equivalent to
     the anchor-reflection form used here.
   * Thm 6.8: embeddings preserve and reflect Ψ and admission; induced
     channel map injective; composites preserved.
   * Prop 6.11 BOTH directions: strict base-fixed isomorphism (B023/B04)
     ⇔ embedding with every carrier, kind, role, value and term map bijective.
   Typed same-universe fragment, common S and Sig; 𝕜 is an arbitrary field
   standing for 𝔽 (identification OPEN); Cor 6.6/6.7 only componentwise. -/
namespace DSDFormal.Formation.B07

universe u
noncomputable section
open L01 L02 B02 B023

section Maps

variable {E M P K R E' M' P' K' R' E'' M'' P'' K'' R'' : Type u}
variable {V : K → Type u} {V' : K' → Type u} {V'' : K'' → Type u}

structure DepMap (E M P K R E' M' P' K' R' : Type u) (V : K → Type u)
    (V' : K' → Type u) where
  expr : E → E'
  mat : M → M'
  cfg : P → P'
  kind : K → K'
  roleMap : R → R'
  value : (k : K) → V k → V' (kind k)

namespace DepMap

def channel (f : DepMap E M P K R E' M' P' K' R' V V')
    (c : Formation.Channel P M K R V) : Formation.Channel P' M' K' R' V' :=
  ⟨f.cfg c.config,f.mat c.material,f.kind c.kind,f.value c.kind c.value,f.roleMap c.role⟩

def idMap : DepMap E M P K R E M P K R V V := ⟨id,id,id,id,id,fun _ v => v⟩

def comp (f : DepMap E M P K R E' M' P' K' R' V V')
    (g : DepMap E' M' P' K' R' E'' M'' P'' K'' R'' V' V'') :
    DepMap E M P K R E'' M'' P'' K'' R'' V V'' :=
  ⟨g.expr ∘ f.expr,g.mat ∘ f.mat,g.cfg ∘ f.cfg,g.kind ∘ f.kind,g.roleMap ∘ f.roleMap,
    fun k v => g.value (f.kind k) (f.value k v)⟩

structure Injective (f : DepMap E M P K R E' M' P' K' R' V V') : Prop where
  expr : Function.Injective f.expr
  mat : Function.Injective f.mat
  cfg : Function.Injective f.cfg
  kind : Function.Injective f.kind
  roleMap : Function.Injective f.roleMap
  value : ∀ k, Function.Injective (f.value k)

structure Bijective (f : DepMap E M P K R E' M' P' K' R' V V') : Prop where
  expr : Function.Bijective f.expr
  mat : Function.Bijective f.mat
  cfg : Function.Bijective f.cfg
  kind : Function.Bijective f.kind
  roleMap : Function.Bijective f.roleMap
  value : ∀ k, Function.Bijective (f.value k)

end DepMap

/- Thm 6.5: induced channel maps of identity and composite. -/
theorem channel_id (c : Formation.Channel P M K R V) :
    (DepMap.idMap : DepMap E M P K R E M P K R V V).channel c = c := rfl

theorem channel_comp (f : DepMap E M P K R E' M' P' K' R' V V')
    (g : DepMap E' M' P' K' R' E'' M'' P'' K'' R'' V' V'')
    (c : Formation.Channel P M K R V) :
    (f.comp g).channel c = g.channel (f.channel c) := rfl

theorem injective_id : (DepMap.idMap : DepMap E M P K R E M P K R V V).Injective :=
  ⟨Function.injective_id,Function.injective_id,Function.injective_id,
    Function.injective_id,Function.injective_id,fun _ => Function.injective_id⟩

theorem injective_comp {f : DepMap E M P K R E' M' P' K' R' V V'}
    {g : DepMap E' M' P' K' R' E'' M'' P'' K'' R'' V' V''}
    (hf : f.Injective) (hg : g.Injective) : (f.comp g).Injective :=
  ⟨hg.expr.comp hf.expr,hg.mat.comp hf.mat,hg.cfg.comp hf.cfg,hg.kind.comp hf.kind,
    hg.roleMap.comp hf.roleMap,fun k => (hg.value (f.kind k)).comp (hf.value k)⟩

/- Injective components give an injective candidate-channel map (dependent
   fibre handled by first identifying the kinds). -/
theorem channel_injective {f : DepMap E M P K R E' M' P' K' R' V V'}
    (hf : f.Injective) : Function.Injective f.channel := by
  classical
  intro c d he
  rcases c with ⟨p,a,k,v,r⟩
  rcases d with ⟨q,b,l,w,s⟩
  have hk : k = l := hf.kind (congrArg Formation.Channel.kind he)
  subst l
  have hp : p = q := hf.cfg (congrArg Formation.Channel.config he)
  have hm : a = b := hf.mat (congrArg Formation.Channel.material he)
  have hr : r = s := hf.roleMap (congrArg Formation.Channel.role he)
  let get : Formation.Channel P' M' K' R' V' → Option (V' (f.kind k)) :=
    fun ch => if h : ch.kind = f.kind k then some (h ▸ ch.value) else none
  have hv0 : f.value k v = f.value k w := by
    simpa [get, DepMap.channel] using congrArg get he
  have hv : v = w := hf.value k hv0
  subst q
  subst b
  subst s
  subst w
  rfl

/- Reindex (B023) as a dependent map, and the converse construction from a
   componentwise bijective dependent map. -/
def ofReindex (f : Reindex E M P K R E' M' P' K' R' V V') :
    DepMap E M P K R E' M' P' K' R' V V' :=
  ⟨f.expr,f.mat,f.cfg,f.kind,f.roleMap,fun k => f.value k⟩

theorem ofReindex_channel (f : Reindex E M P K R E' M' P' K' R' V V')
    (c : Formation.Channel P M K R V) : (ofReindex f).channel c = f.channel c := rfl

theorem ofReindex_bijective (f : Reindex E M P K R E' M' P' K' R' V V') :
    (ofReindex f).Bijective :=
  ⟨f.expr.bijective,f.mat.bijective,f.cfg.bijective,f.kind.bijective,
    f.roleMap.bijective,fun k => (f.value k).bijective⟩

def toReindex (g : DepMap E M P K R E' M' P' K' R' V V') (hb : g.Bijective) :
    Reindex E M P K R E' M' P' K' R' V V' where
  expr := Equiv.ofBijective g.expr hb.expr
  mat := Equiv.ofBijective g.mat hb.mat
  cfg := Equiv.ofBijective g.cfg hb.cfg
  kind := Equiv.ofBijective g.kind hb.kind
  roleMap := Equiv.ofBijective g.roleMap hb.roleMap
  value := fun k => Equiv.ofBijective (g.value k) (hb.value k)

theorem toReindex_channel (g : DepMap E M P K R E' M' P' K' R' V V') (hb : g.Bijective)
    (c : Formation.Channel P M K R V) : (toReindex g hb).channel c = g.channel c := rfl

end Maps

section Coordinates

variable {E M P K R E' M' P' K' R' E'' M'' P'' K'' R'' S : Type u}
variable {V : K → Type u} {V' : K' → Type u} {V'' : K'' → Type u}
variable {Sig : MaterialSignature.{u}}
variable {A : FixedInput E M P K R S V Sig}
variable {B : FixedInput E' M' P' K' R' S V' Sig}
variable {C : FixedInput E'' M'' P'' K'' R'' S V'' Sig}

/- Def 6.2 (F1)–(F5). -/
structure ForwardCoordinates (A : FixedInput E M P K R S V Sig)
    (B : FixedInput E' M' P' K' R' S V' Sig)
    (f : DepMap E M P K R E' M' P' K' R' V V') : Prop where
  relation : ∀ r xs, A.records.relation r xs → B.records.relation r (f.mat ∘ xs)
  annotation : ∀ i xs, B.records.annotation i (f.mat ∘ xs) = A.records.annotation i xs
  exprAnchor : ∀ e, AnchorForward f.mat (A.input.anchored.exprAnchor e)
    (B.input.anchored.exprAnchor (f.expr e))
  cfgAnchor : ∀ p, AnchorForward f.mat (A.input.anchored.cfgAnchor p)
    (B.input.anchored.cfgAnchor (f.cfg p))
  exprAdm : ∀ e, A.input.anchored.base.exprAdm e → B.input.anchored.base.exprAdm (f.expr e)
  exprDes : ∀ e, A.input.anchored.base.exprDes e → B.input.anchored.base.exprDes (f.expr e)
  cfgAdm : ∀ p, A.input.anchored.base.cfgAdm p → B.input.anchored.base.cfgAdm (f.cfg p)
  coherent : ∀ p, A.input.anchored.base.coherent p → B.input.anchored.base.coherent (f.cfg p)
  boundary : ∀ p, A.input.anchored.base.boundary p → B.input.anchored.base.boundary (f.cfg p)
  restriction : ∀ e d, A.input.anchored.base.restriction e d →
    B.input.anchored.base.restriction (f.expr e) (f.expr d)
  realization : ∀ e p, A.input.anchored.base.realization e p →
    B.input.anchored.base.realization (f.expr e) (f.cfg p)
  graph : ∀ k a v, A.input.anchored.base.assignment k a = some v →
    B.input.anchored.base.assignment (f.kind k) (f.mat a) = some (f.value k v)
  zero : ∀ k, f.value k (A.input.anchored.zero k) = B.input.anchored.zero (f.kind k)
  sizeForward : ∀ k s, A.input.sizes k = some s →
    ∃ t, B.input.sizes (f.kind k) = some t ∧
      (∀ v, t.size (f.value k v) = s.size v) ∧ t.delta = s.delta
  role : ∀ p a k r, A.input.anchored.base.role p a k r →
    B.input.anchored.base.role (f.cfg p) (f.mat a) (f.kind k) (f.roleMap r)

variable {f : DepMap E M P K R E' M' P' K' R' V V'}

/- (F1) material and active-material images. -/
theorem forward_expr_material (h : ForwardCoordinates A B f) (e : E) :
    f.mat '' anchorDomain (A.input.anchored.exprAnchor e) ⊆
      anchorDomain (B.input.anchored.exprAnchor (f.expr e)) :=
  anchor_image_subset _ _ _ (h.exprAnchor e)

theorem forward_active (h : ForwardCoordinates A B f) (p : P) (a : M)
    (ha : A.input.anchored.base.active p a) :
    B.input.anchored.base.active (f.cfg p) (f.mat a) := by
  obtain ⟨s,hs⟩ := (A.input.anchored.active_exact p a).mp ha
  exact (B.input.anchored.active_exact (f.cfg p) (f.mat a)).mpr ⟨s,h.cfgAnchor p a s hs⟩

/- Prop 6.3, first assertions. -/
theorem forward_psi (h : ForwardCoordinates A B f) (p : P)
    (hp : Formation.psi A.input.anchored.base p) :
    Formation.psi B.input.anchored.base (f.cfg p) := by
  rcases hp with ⟨e,d,hr,hd,hz,ha,hc,hb⟩
  exact ⟨f.expr e,f.expr d,h.restriction e d hr,h.exprDes d hd,h.realization d p hz,
    h.cfgAdm p ha,h.coherent p hc,h.boundary p hb⟩

theorem forward_active_union (h : ForwardCoordinates A B f) (a : M)
    (ha : Formation.activeUnion A.input.anchored.base a) :
    Formation.activeUnion B.input.anchored.base (f.mat a) := by
  rcases ha with ⟨p,hp,hpa⟩
  exact ⟨f.cfg p,forward_psi h p hp,forward_active h p a hpa⟩

/- Prop 6.3: admitted channels go to admitted channels. The first conjunct
   uses (F1)–(F3); the local assignment graph uses (F1) with (F4); the role
   uses (F5). -/
theorem forward_admitted (h : ForwardCoordinates A B f) (c : Formation.Channel P M K R V)
    (hc : Formation.admitted A.input.anchored.base c) :
    Formation.admitted B.input.anchored.base (f.channel c) := by
  rcases hc with ⟨hp,ha,hq,hr⟩
  exact ⟨forward_psi h _ hp,forward_active h _ _ ha,h.graph _ _ _ hq,h.role _ _ _ _ hr⟩

def fwdAdmittedMap (h : ForwardCoordinates A B f) :
    Admitted A.input.anchored.base → Admitted B.input.anchored.base :=
  fun c => ⟨f.channel c.val,forward_admitted h c.val c.prop⟩

section Terms

variable {𝕜 : Type u} [Field 𝕜] {W W' W'' : Type u}
variable [AddCommGroup W] [Module 𝕜 W] [AddCommGroup W'] [Module 𝕜 W']
variable [AddCommGroup W''] [Module 𝕜 W'']

/- (F6). -/
def TermCompatible (h : ForwardCoordinates A B f) (J : W →ₗ[𝕜] W')
    (T : Admitted A.input.anchored.base → W) (T' : Admitted B.input.anchored.base → W') :
    Prop :=
  ∀ c, J (T c) = T' (fwdAdmittedMap h c)

/- Prop 6.3, composite assertion. -/
theorem forward_composite (h : ForwardCoordinates A B f) (J : W →ₗ[𝕜] W')
    (T : Admitted A.input.anchored.base → W) (T' : Admitted B.input.anchored.base → W')
    (hterm : TermCompatible h J T T') (hinj : Function.Injective (fwdAdmittedMap h))
    (G : Finset (Admitted A.input.anchored.base)) :
    J (Formation.compose A.input.anchored.base T G) =
      Formation.compose B.input.anchored.base T' (G.map ⟨fwdAdmittedMap h,hinj⟩) := by
  change J (G.sum T) = (G.map ⟨fwdAdmittedMap h,hinj⟩).sum T'
  rw [map_sum,Finset.sum_map]
  apply Finset.sum_congr rfl
  intro c _
  exact hterm c

end Terms

/- Thm 6.5: identity and composition of forward maps. -/
theorem forward_id : ForwardCoordinates A A DepMap.idMap :=
  ⟨fun _ _ h => h,fun _ _ => rfl,fun _ _ _ h => h,fun _ _ _ h => h,fun _ h => h,fun _ h => h,
    fun _ h => h,fun _ h => h,fun _ h => h,fun _ _ h => h,fun _ _ h => h,fun _ _ _ h => h,
    fun _ => rfl,fun _ s hs => ⟨s,hs,fun _ => rfl,rfl⟩,fun _ _ _ _ h => h⟩

theorem forward_comp {g : DepMap E' M' P' K' R' E'' M'' P'' K'' R'' V' V''}
    (hf : ForwardCoordinates A B f) (hg : ForwardCoordinates B C g) :
    ForwardCoordinates A C (f.comp g) := by
  constructor
  · intro r xs hr; exact hg.relation r (f.mat ∘ xs) (hf.relation r xs hr)
  · intro i xs; exact (hg.annotation i (f.mat ∘ xs)).trans (hf.annotation i xs)
  · intro e x s hs; exact hg.exprAnchor (f.expr e) (f.mat x) s (hf.exprAnchor e x s hs)
  · intro p x s hs; exact hg.cfgAnchor (f.cfg p) (f.mat x) s (hf.cfgAnchor p x s hs)
  · intro e he; exact hg.exprAdm _ (hf.exprAdm e he)
  · intro e he; exact hg.exprDes _ (hf.exprDes e he)
  · intro p hp; exact hg.cfgAdm _ (hf.cfgAdm p hp)
  · intro p hp; exact hg.coherent _ (hf.coherent p hp)
  · intro p hp; exact hg.boundary _ (hf.boundary p hp)
  · intro e d hr; exact hg.restriction _ _ (hf.restriction e d hr)
  · intro e p hr; exact hg.realization _ _ (hf.realization e p hr)
  · intro k a v hq; exact hg.graph _ _ _ (hf.graph k a v hq)
  · intro k
    change g.value (f.kind k) (f.value k (A.input.anchored.zero k)) = _
    rw [hf.zero k,hg.zero (f.kind k)]
    rfl
  · intro k s hs
    obtain ⟨t,ht,hsz,hd⟩ := hf.sizeForward k s hs
    obtain ⟨u',hu,husz,hud⟩ := hg.sizeForward (f.kind k) t ht
    exact ⟨u',hu,fun v => (husz (f.value k v)).trans (hsz v),hud.trans hd⟩
  · intro p a k r hr; exact hg.role _ _ _ _ (hf.role p a k r hr)

theorem admittedMap_comp {g : DepMap E' M' P' K' R' E'' M'' P'' K'' R'' V' V''}
    (hf : ForwardCoordinates A B f) (hg : ForwardCoordinates B C g)
    (c : Admitted A.input.anchored.base) :
    fwdAdmittedMap (forward_comp hf hg) c = fwdAdmittedMap hg (fwdAdmittedMap hf c) :=
  Subtype.ext rfl

section TermLaws

variable {𝕜 : Type u} [Field 𝕜] {W W' W'' : Type u}
variable [AddCommGroup W] [Module 𝕜 W] [AddCommGroup W'] [Module 𝕜 W']
variable [AddCommGroup W''] [Module 𝕜 W'']

theorem term_id (T : Admitted A.input.anchored.base → W) :
    TermCompatible (forward_id (A := A)) (LinearMap.id : W →ₗ[𝕜] W) T T :=
  fun _ => rfl

theorem term_comp {g : DepMap E' M' P' K' R' E'' M'' P'' K'' R'' V' V''}
    {hf : ForwardCoordinates A B f} {hg : ForwardCoordinates B C g}
    {J : W →ₗ[𝕜] W'} {J' : W' →ₗ[𝕜] W''}
    {T : Admitted A.input.anchored.base → W} {T' : Admitted B.input.anchored.base → W'}
    {T'' : Admitted C.input.anchored.base → W''}
    (h1 : TermCompatible hf J T T') (h2 : TermCompatible hg J' T' T'') :
    TermCompatible (forward_comp hf hg) (J'.comp J) T T'' := by
  intro c
  rw [admittedMap_comp hf hg c,LinearMap.comp_apply,h1 c,h2]

end TermLaws

/- Def 6.4 (R1)–(R5) and witness reflection, with injectivity. -/
structure EmbeddingCoordinates (A : FixedInput E M P K R S V Sig)
    (B : FixedInput E' M' P' K' R' S V' Sig)
    (f : DepMap E M P K R E' M' P' K' R' V V') : Prop where
  forward : ForwardCoordinates A B f
  injective : f.Injective
  relationReflect : ∀ r xs, B.records.relation r (f.mat ∘ xs) → A.records.relation r xs
  exprAnchorReflect : ∀ e, AnchorReflect f.mat (A.input.anchored.exprAnchor e)
    (B.input.anchored.exprAnchor (f.expr e))
  cfgAnchorReflect : ∀ p, AnchorReflect f.mat (A.input.anchored.cfgAnchor p)
    (B.input.anchored.cfgAnchor (f.cfg p))
  exprAdm : ∀ e, B.input.anchored.base.exprAdm (f.expr e) → A.input.anchored.base.exprAdm e
  exprDes : ∀ e, B.input.anchored.base.exprDes (f.expr e) → A.input.anchored.base.exprDes e
  cfgAdm : ∀ p, B.input.anchored.base.cfgAdm (f.cfg p) → A.input.anchored.base.cfgAdm p
  coherent : ∀ p, B.input.anchored.base.coherent (f.cfg p) → A.input.anchored.base.coherent p
  boundary : ∀ p, B.input.anchored.base.boundary (f.cfg p) → A.input.anchored.base.boundary p
  restriction : ∀ e d, B.input.anchored.base.restriction (f.expr e) (f.expr d) →
    A.input.anchored.base.restriction e d
  realization : ∀ e p, B.input.anchored.base.realization (f.expr e) (f.cfg p) →
    A.input.anchored.base.realization e p
  graph : ∀ k a v, B.input.anchored.base.assignment (f.kind k) (f.mat a) = some (f.value k v) →
    A.input.anchored.base.assignment k a = some v
  sizeReflect : ∀ k, B.input.sizes (f.kind k) ≠ none → A.input.sizes k ≠ none
  role : ∀ p a k r, B.input.anchored.base.role (f.cfg p) (f.mat a) (f.kind k) (f.roleMap r) →
    A.input.anchored.base.role p a k r
  witness : ∀ p, Formation.psi B.input.anchored.base (f.cfg p) →
    Formation.psi A.input.anchored.base p

/- (R1) as stated in V2: material membership is exact on the image. -/
theorem embedding_expr_material (h : EmbeddingCoordinates A B f) (e : E) :
    f.mat '' anchorDomain (A.input.anchored.exprAnchor e) =
      anchorDomain (B.input.anchored.exprAnchor (f.expr e)) ∩ Set.range f.mat := by
  ext y
  constructor
  · rintro ⟨a,⟨s,hs⟩,rfl⟩
    exact ⟨⟨s,h.forward.exprAnchor e a s hs⟩,a,rfl⟩
  · rintro ⟨⟨s,hs⟩,a,rfl⟩
    exact ⟨a,⟨s,h.exprAnchorReflect e a s hs⟩,rfl⟩

theorem embedding_active_material (h : EmbeddingCoordinates A B f) (p : P) :
    f.mat '' {a | A.input.anchored.base.active p a} =
      {a | B.input.anchored.base.active (f.cfg p) a} ∩ Set.range f.mat := by
  ext y
  constructor
  · rintro ⟨a,ha,rfl⟩
    exact ⟨forward_active h.forward p a ha,a,rfl⟩
  · rintro ⟨hy,a,rfl⟩
    obtain ⟨s,hs⟩ := (B.input.anchored.active_exact (f.cfg p) (f.mat a)).mp hy
    exact ⟨a,(A.input.anchored.active_exact p a).mpr ⟨s,h.cfgAnchorReflect p a s hs⟩,rfl⟩

/- Thm 6.8. -/
theorem embedding_psi_iff (h : EmbeddingCoordinates A B f) (p : P) :
    Formation.psi A.input.anchored.base p ↔ Formation.psi B.input.anchored.base (f.cfg p) :=
  ⟨forward_psi h.forward p,h.witness p⟩

theorem embedding_admitted_iff (h : EmbeddingCoordinates A B f)
    (c : Formation.Channel P M K R V) :
    Formation.admitted A.input.anchored.base c ↔
      Formation.admitted B.input.anchored.base (f.channel c) := by
  refine ⟨forward_admitted h.forward c,?_⟩
  rintro ⟨hp,ha,hq,hr⟩
  refine ⟨h.witness _ hp,?_,h.graph _ _ _ hq,h.role _ _ _ _ hr⟩
  obtain ⟨s,hs⟩ := (B.input.anchored.active_exact _ _).mp ha
  exact (A.input.anchored.active_exact _ _).mpr ⟨s,h.cfgAnchorReflect _ _ s hs⟩

theorem embedding_admitted_injective (h : EmbeddingCoordinates A B f) :
    Function.Injective (fwdAdmittedMap h.forward) := by
  intro c d he
  exact Subtype.ext (channel_injective h.injective (congrArg Subtype.val he))

theorem embedding_composite {𝕜 : Type u} [Field 𝕜] {W W' : Type u}
    [AddCommGroup W] [Module 𝕜 W] [AddCommGroup W'] [Module 𝕜 W']
    (h : EmbeddingCoordinates A B f) (J : W →ₗ[𝕜] W')
    (T : Admitted A.input.anchored.base → W) (T' : Admitted B.input.anchored.base → W')
    (hterm : TermCompatible h.forward J T T') (G : Finset (Admitted A.input.anchored.base)) :
    J (Formation.compose A.input.anchored.base T G) =
      Formation.compose B.input.anchored.base T'
        (G.map ⟨fwdAdmittedMap h.forward,embedding_admitted_injective h⟩) :=
  forward_composite h.forward J T T' hterm (embedding_admitted_injective h) G

/- Thm 6.5 for embeddings. -/
theorem embedding_id : EmbeddingCoordinates A A DepMap.idMap :=
  ⟨forward_id,injective_id,fun _ _ h => h,fun _ _ _ h => h,fun _ _ _ h => h,fun _ h => h,
    fun _ h => h,fun _ h => h,fun _ h => h,fun _ h => h,fun _ _ h => h,fun _ _ h => h,
    fun _ _ _ h => h,fun _ h => h,fun _ _ _ _ h => h,fun _ h => h⟩

theorem embedding_comp {g : DepMap E' M' P' K' R' E'' M'' P'' K'' R'' V' V''}
    (hf : EmbeddingCoordinates A B f) (hg : EmbeddingCoordinates B C g) :
    EmbeddingCoordinates A C (f.comp g) := by
  refine ⟨forward_comp hf.forward hg.forward,injective_comp hf.injective hg.injective,
    ?_,?_,?_,?_,?_,?_,?_,?_,?_,?_,?_,?_,?_,?_⟩
  · intro r xs hr; exact hf.relationReflect r xs (hg.relationReflect r (f.mat ∘ xs) hr)
  · intro e x s hs; exact hf.exprAnchorReflect e x s (hg.exprAnchorReflect _ _ s hs)
  · intro p x s hs; exact hf.cfgAnchorReflect p x s (hg.cfgAnchorReflect _ _ s hs)
  · intro e he; exact hf.exprAdm e (hg.exprAdm _ he)
  · intro e he; exact hf.exprDes e (hg.exprDes _ he)
  · intro p hp; exact hf.cfgAdm p (hg.cfgAdm _ hp)
  · intro p hp; exact hf.coherent p (hg.coherent _ hp)
  · intro p hp; exact hf.boundary p (hg.boundary _ hp)
  · intro e d hr; exact hf.restriction e d (hg.restriction _ _ hr)
  · intro e p hr; exact hf.realization e p (hg.realization _ _ hr)
  · intro k a v hq; exact hf.graph k a v (hg.graph _ _ _ hq)
  · intro k hk; exact hf.sizeReflect k (hg.sizeReflect _ hk)
  · intro p a k r hr; exact hf.role p a k r (hg.role _ _ _ _ hr)
  · intro p hp; exact hf.witness p (hg.witness _ hp)

/- Prop 6.11, forward direction: strict coordinates give a componentwise
   bijective embedding. -/
theorem strict_embedding {f : Reindex E M P K R E' M' P' K' R' V V'}
    (h : StrictCoordinates A B f) : EmbeddingCoordinates A B (ofReindex f) := by
  have hfw : ForwardCoordinates A B (ofReindex f) :=
    ⟨fun r xs hr => (h.relation r xs).mp hr,h.annotation,h.exprAnchor,h.cfgAnchor,
      fun e => (h.exprAdm e).mp,fun e => (h.exprDes e).mp,fun p => (h.cfgAdm p).mp,
      fun p => (h.coherent p).mp,fun p => (h.boundary p).mp,
      fun e d => (h.restriction e d).mp,fun e p => (h.realization e p).mp,
      fun k a v => (h.graph k a v).mp,h.zero,h.sizeForward,fun p a k r => (h.role p a k r).mp⟩
  exact ⟨hfw,⟨f.expr.injective,f.mat.injective,f.cfg.injective,f.kind.injective,
      f.roleMap.injective,fun k => (f.value k).injective⟩,
    fun r xs hr => (h.relation r xs).mpr hr,h.exprAnchorReflect,h.cfgAnchorReflect,
    fun e => (h.exprAdm e).mpr,fun e => (h.exprDes e).mpr,fun p => (h.cfgAdm p).mpr,
    fun p => (h.coherent p).mpr,fun p => (h.boundary p).mpr,
    fun e d => (h.restriction e d).mpr,fun e p => (h.realization e p).mpr,
    fun k a v => (h.graph k a v).mpr,h.sizeReflect,fun p a k r => (h.role p a k r).mpr,
    fun p => (psi_iff h p).mpr⟩

/- Prop 6.11, converse direction: an embedding whose carrier, kind, role and
   pointed-space maps are bijective has strict coordinates. E5 is not a
   field of StrictCoordinates; B023.assignment_domain_iff recovers it from
   graph reflection and I_λ surjectivity, exactly as in the V2 proof. -/
theorem embedding_strict {g : DepMap E M P K R E' M' P' K' R' V V'}
    (h : EmbeddingCoordinates A B g) (hb : g.Bijective) :
    StrictCoordinates A B (toReindex g hb) :=
  ⟨fun r xs => ⟨h.forward.relation r xs,h.relationReflect r xs⟩,h.forward.annotation,
    h.forward.exprAnchor,h.exprAnchorReflect,h.forward.cfgAnchor,h.cfgAnchorReflect,
    fun e => ⟨h.forward.exprAdm e,h.exprAdm e⟩,fun e => ⟨h.forward.exprDes e,h.exprDes e⟩,
    fun e d => ⟨h.forward.restriction e d,h.restriction e d⟩,
    fun e p => ⟨h.forward.realization e p,h.realization e p⟩,
    fun p => ⟨h.forward.cfgAdm p,h.cfgAdm p⟩,fun p => ⟨h.forward.coherent p,h.coherent p⟩,
    fun p => ⟨h.forward.boundary p,h.boundary p⟩,
    fun k a v => ⟨h.forward.graph k a v,h.graph k a v⟩,h.forward.zero,h.forward.sizeForward,
    h.sizeReflect,fun p a k r => ⟨h.forward.role p a k r,h.role p a k r⟩⟩

/- Prop 6.11 with term data: B04.StrictIso (Def 6.10 incl. E9) is exactly an
   embedding with all displayed maps bijective and a bijective linear J
   satisfying (F6). -/
theorem strictIso_iff_bijective_embedding (𝕜 : Type u) [Field 𝕜] {W W' : Type u}
    [AddCommGroup W] [Module 𝕜 W] [AddCommGroup W'] [Module 𝕜 W']
    (T : Admitted A.input.anchored.base → W) (T' : Admitted B.input.anchored.base → W') :
    B04.StrictIso 𝕜 A B T T' ↔
      ∃ g : DepMap E M P K R E' M' P' K' R' V V', ∃ h : EmbeddingCoordinates A B g,
        g.Bijective ∧ ∃ J : W →ₗ[𝕜] W', Function.Bijective J ∧
          TermCompatible h.forward J T T' := by
  constructor
  · rintro ⟨f,hs,J,hJ⟩
    refine ⟨ofReindex f,strict_embedding hs,ofReindex_bijective f,J.toLinearMap,
      J.bijective,?_⟩
    intro c
    exact (hJ c).trans (congrArg T' (Subtype.ext rfl))
  · rintro ⟨g,h,hb,J,hJb,hJ⟩
    refine ⟨toReindex g hb,embedding_strict h hb,LinearEquiv.ofBijective J hJb,?_⟩
    intro c
    exact (hJ c).trans (congrArg T' (Subtype.ext rfl))

end Coordinates

end
end DSDFormal.Formation.B07
