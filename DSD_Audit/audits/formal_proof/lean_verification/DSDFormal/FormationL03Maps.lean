import DSDFormal.FormationL02
import DSDFormal.FormationL03Comparison

/- P13 §6.2–6.4, primitive premodel map fragment. The quantity kind carrier
   and dependent value family are held fixed; values can be mapped per kind.
   Material-record/anchor/size/term conditions of E1/E7/E9 are separate
   obligations. No assertion of full descriptor isomorphism is made here. -/
namespace DSDFormal.Formation.L03
universe u
noncomputable section
open Classical

variable {E M P R E' M' P' R' E'' M'' P'' R'' K : Type u}
variable {V : K → Type u}

structure MapData (E M P R E' M' P' R' : Type u) (K : Type u) (V : K → Type u) where
  expr : E → E'
  mat : M → M'
  cfg : P → P'
  roleMap : R → R'
  valMap : (k : K) → V k → V k

def MapData.ident : MapData E M P R E M P R K V :=
  ⟨id,id,id,id,fun _ => id⟩

def MapData.thenMap (f : MapData E M P R E' M' P' R' K V)
    (g : MapData E' M' P' R' E'' M'' P'' R'' K V) :
    MapData E M P R E'' M'' P'' R'' K V :=
  ⟨g.expr ∘ f.expr,g.mat ∘ f.mat,g.cfg ∘ f.cfg,g.roleMap ∘ f.roleMap,
    fun k => g.valMap k ∘ f.valMap k⟩

def MapData.channel (f : MapData E M P R E' M' P' R' K V)
    (c : Formation.Channel P M K R V) : Formation.Channel P' M' K R' V :=
  ⟨f.cfg c.config,f.mat c.material,c.kind,f.valMap c.kind c.value,f.roleMap c.role⟩

variable {D : Formation.Premodel E M P K R V}
variable {B : Formation.Premodel E' M' P' K R' V}
variable {C : Formation.Premodel E'' M'' P'' K R'' V}

structure Forward (D : Formation.Premodel E M P K R V)
    (B : Formation.Premodel E' M' P' K R' V)
    (f : MapData E M P R E' M' P' R' K V) : Prop where
  exprAdm : ∀ e, D.exprAdm e → B.exprAdm (f.expr e)
  exprDes : ∀ e, D.exprDes e → B.exprDes (f.expr e)
  restrict : ∀ a b, D.restriction a b → B.restriction (f.expr a) (f.expr b)
  realize : ∀ e p, D.realization e p → B.realization (f.expr e) (f.cfg p)
  cfgAdm : ∀ p, D.cfgAdm p → B.cfgAdm (f.cfg p)
  coherent : ∀ p, D.coherent p → B.coherent (f.cfg p)
  boundary : ∀ p, D.boundary p → B.boundary (f.cfg p)
  active : ∀ p a, D.active p a → B.active (f.cfg p) (f.mat a)
  graph : ∀ k a v, D.assignment k a = some v →
    B.assignment k (f.mat a) = some (f.valMap k v)
  role : ∀ p a k r, D.role p a k r → B.role (f.cfg p) (f.mat a) k (f.roleMap r)

structure Reflect (D : Formation.Premodel E M P K R V)
    (B : Formation.Premodel E' M' P' K R' V)
    (f : MapData E M P R E' M' P' R' K V) : Prop where
  exprAdm : ∀ e, B.exprAdm (f.expr e) → D.exprAdm e
  exprDes : ∀ e, B.exprDes (f.expr e) → D.exprDes e
  restrict : ∀ a b, B.restriction (f.expr a) (f.expr b) → D.restriction a b
  realize : ∀ e p, B.realization (f.expr e) (f.cfg p) → D.realization e p
  cfgAdm : ∀ p, B.cfgAdm (f.cfg p) → D.cfgAdm p
  coherent : ∀ p, B.coherent (f.cfg p) → D.coherent p
  boundary : ∀ p, B.boundary (f.cfg p) → D.boundary p
  active : ∀ p a, B.active (f.cfg p) (f.mat a) → D.active p a
  graph : ∀ k a v, B.assignment k (f.mat a) = some (f.valMap k v) →
    D.assignment k a = some v
  role : ∀ p a k r, B.role (f.cfg p) (f.mat a) k (f.roleMap r) → D.role p a k r

structure InjectiveParts (f : MapData E M P R E' M' P' R' K V) : Prop where
  expr : Function.Injective f.expr
  mat : Function.Injective f.mat
  cfg : Function.Injective f.cfg
  roleMap : Function.Injective f.roleMap
  valMap : ∀ k, Function.Injective (f.valMap k)

structure SurjectiveParts (f : MapData E M P R E' M' P' R' K V) : Prop where
  expr : Function.Surjective f.expr
  mat : Function.Surjective f.mat
  cfg : Function.Surjective f.cfg
  roleMap : Function.Surjective f.roleMap
  valMap : ∀ k, Function.Surjective (f.valMap k)

def WitnessReflect (D : Formation.Premodel E M P K R V)
    (B : Formation.Premodel E' M' P' K R' V)
    (f : MapData E M P R E' M' P' R' K V) : Prop :=
  ∀ p, Formation.psi B (f.cfg p) → Formation.psi D p

def Embedded (D : Formation.Premodel E M P K R V)
    (B : Formation.Premodel E' M' P' K R' V)
    (f : MapData E M P R E' M' P' R' K V) : Prop :=
  Forward D B f ∧ Reflect D B f ∧ InjectiveParts f ∧ WitnessReflect D B f

theorem forward_identity (D : Formation.Premodel E M P K R V) :
    Forward D D MapData.ident := by
  constructor <;> intros <;> assumption

theorem reflect_identity (D : Formation.Premodel E M P K R V) :
    Reflect D D MapData.ident := by
  constructor <;> intros <;> assumption

theorem injective_identity : InjectiveParts (MapData.ident : MapData E M P R E M P R K V) := by
  constructor
  · intro _ _ h
    exact h
  · intro _ _ h
    exact h
  · intro _ _ h
    exact h
  · intro _ _ h
    exact h
  · intro _ _ _ h
    exact h

theorem surjective_identity : SurjectiveParts (MapData.ident : MapData E M P R E M P R K V) := by
  exact ⟨fun x => ⟨x,rfl⟩,fun x => ⟨x,rfl⟩,fun x => ⟨x,rfl⟩,fun x => ⟨x,rfl⟩,
    fun _ x => ⟨x,rfl⟩⟩

variable {f : MapData E M P R E' M' P' R' K V}
variable {g : MapData E' M' P' R' E'' M'' P'' R'' K V}

theorem forward_comp (hf : Forward D B f) (hg : Forward B C g) :
    Forward D C (f.thenMap g) := by
  exact ⟨fun e h => hg.exprAdm _ (hf.exprAdm e h),
    fun e h => hg.exprDes _ (hf.exprDes e h),
    fun a b h => hg.restrict _ _ (hf.restrict a b h),
    fun e p h => hg.realize _ _ (hf.realize e p h),
    fun p h => hg.cfgAdm _ (hf.cfgAdm p h),
    fun p h => hg.coherent _ (hf.coherent p h),
    fun p h => hg.boundary _ (hf.boundary p h),
    fun p a h => hg.active _ _ (hf.active p a h),
    fun k a v h => hg.graph _ _ _ (hf.graph k a v h),
    fun p a k r h => hg.role _ _ _ _ (hf.role p a k r h)⟩

theorem reflect_comp (hf : Reflect D B f) (hg : Reflect B C g) :
    Reflect D C (f.thenMap g) := by
  exact ⟨fun e h => hf.exprAdm e (hg.exprAdm _ h),
    fun e h => hf.exprDes e (hg.exprDes _ h),
    fun a b h => hf.restrict a b (hg.restrict _ _ h),
    fun e p h => hf.realize e p (hg.realize _ _ h),
    fun p h => hf.cfgAdm p (hg.cfgAdm _ h),
    fun p h => hf.coherent p (hg.coherent _ h),
    fun p h => hf.boundary p (hg.boundary _ h),
    fun p a h => hf.active p a (hg.active _ _ h),
    fun k a v h => hf.graph k a v (hg.graph _ _ _ h),
    fun p a k r h => hf.role p a k r (hg.role _ _ _ _ h)⟩

theorem injective_comp (hf : InjectiveParts f) (hg : InjectiveParts g) :
    InjectiveParts (f.thenMap g) :=
  ⟨hg.expr.comp hf.expr,hg.mat.comp hf.mat,hg.cfg.comp hf.cfg,hg.roleMap.comp hf.roleMap,
    fun k => (hg.valMap k).comp (hf.valMap k)⟩

theorem surjective_comp (hf : SurjectiveParts f) (hg : SurjectiveParts g) :
    SurjectiveParts (f.thenMap g) :=
  ⟨hg.expr.comp hf.expr,hg.mat.comp hf.mat,hg.cfg.comp hf.cfg,hg.roleMap.comp hf.roleMap,
    fun k => (hg.valMap k).comp (hf.valMap k)⟩

theorem channel_comp (c : Formation.Channel P M K R V) :
    (f.thenMap g).channel c = g.channel (f.channel c) := rfl

theorem forward_psi (hf : Forward D B f) (p : P) (hp : Formation.psi D p) :
    Formation.psi B (f.cfg p) := by
  rcases hp with ⟨a,b,hr,hd,hz,ha,hc,hb⟩
  exact ⟨f.expr a,f.expr b,hf.restrict _ _ hr,hf.exprDes _ hd,hf.realize _ _ hz,
    hf.cfgAdm _ ha,hf.coherent _ hc,hf.boundary _ hb⟩

theorem forward_active_union (hf : Forward D B f) (a : M) (ha : Formation.activeUnion D a) :
    Formation.activeUnion B (f.mat a) := by
  rcases ha with ⟨p,hp,ha⟩
  exact ⟨f.cfg p,forward_psi hf p hp,hf.active p a ha⟩

theorem witness_reflect_of_surjective (hr : Reflect D B f)
    (hs : Function.Surjective f.expr) : WitnessReflect D B f := by
  intro p hp
  rcases hp with ⟨a,b,hres,hd,hz,ha,hc,hb⟩
  rcases hs a with ⟨a0,ha0⟩
  rcases hs b with ⟨b0,hb0⟩
  rw [← ha0,← hb0] at hres
  rw [← hb0] at hd hz
  exact ⟨a0,b0,hr.restrict _ _ hres,hr.exprDes _ hd,hr.realize _ _ hz,
    hr.cfgAdm _ ha,hr.coherent _ hc,hr.boundary _ hb⟩

theorem forward_channel (hf : Forward D B f) (c : Formation.Channel P M K R V)
    (hc : Formation.admitted D c) : Formation.admitted B (f.channel c) :=
  ⟨forward_psi hf _ hc.1,hf.active _ _ hc.2.1,hf.graph _ _ _ hc.2.2.1,
    hf.role _ _ _ _ hc.2.2.2⟩

theorem embedded_psi_iff (hf : Embedded D B f) (p : P) :
    Formation.psi D p ↔ Formation.psi B (f.cfg p) :=
  ⟨forward_psi hf.1 p,hf.2.2.2 p⟩

theorem embedded_channel_iff (hf : Embedded D B f) (c : Formation.Channel P M K R V) :
    Formation.admitted D c ↔ Formation.admitted B (f.channel c) := by
  constructor
  · exact forward_channel hf.1 c
  · intro hc
    exact ⟨hf.2.2.2 _ hc.1,hf.2.1.active _ _ hc.2.1,hf.2.1.graph _ _ _ hc.2.2.1,
      hf.2.1.role _ _ _ _ hc.2.2.2⟩

theorem embedding_identity (D : Formation.Premodel E M P K R V) :
    Embedded D D MapData.ident :=
  ⟨forward_identity D,reflect_identity D,injective_identity,fun _ h => h⟩

theorem embedding_comp (hf : Embedded D B f) (hg : Embedded B C g) :
    Embedded D C (f.thenMap g) :=
  ⟨forward_comp hf.1 hg.1,reflect_comp hf.2.1 hg.2.1,
    injective_comp hf.2.2.1 hg.2.2.1,fun p h => hf.2.2.2 p (hg.2.2.2 _ h)⟩

theorem graph_domain_iff (hf : Forward D B f) (hr : Reflect D B f)
    (hs : ∀ k, Function.Surjective (f.valMap k)) (k : K) (a : M) :
    a ∈ L02.assignmentDomain D k ↔ f.mat a ∈ L02.assignmentDomain B k := by
  constructor
  · rintro ⟨v,hv⟩
    exact ⟨f.valMap k v,hf.graph k a v hv⟩
  · rintro ⟨v,hv⟩
    rcases hs k v with ⟨w,hw⟩
    rw [← hw] at hv
    exact ⟨w,hr.graph k a w hv⟩

theorem strict_fragment_embedding (hf : Forward D B f) (hr : Reflect D B f)
    (hi : InjectiveParts f) (hs : SurjectiveParts f) :
    Embedded D B f :=
  ⟨hf,hr,hi,witness_reflect_of_surjective hr hs.expr⟩

theorem strict_fragment_iff_bijective_embedding :
    (Forward D B f ∧ Reflect D B f ∧ InjectiveParts f ∧ SurjectiveParts f) ↔
      (Embedded D B f ∧ SurjectiveParts f) := by
  constructor
  · rintro ⟨hf,hr,hi,hs⟩
    exact ⟨strict_fragment_embedding hf hr hi hs,hs⟩
  · rintro ⟨he,hs⟩
    exact ⟨he.1,he.2.1,he.2.2.1,hs⟩

/- Stage-IV transport follows only from expression witnesses and configuration
   conditions (plus surjectivity of the expression map), not from later stages. -/
theorem stage_three_psi_iff (f : MapData E M P R E' M' P' R' K V)
    (hs : Function.Surjective f.expr)
    (hd : ∀ e, D.exprDes e ↔ B.exprDes (f.expr e))
    (hr : ∀ a b, D.restriction a b ↔ B.restriction (f.expr a) (f.expr b))
    (hz : ∀ e p, D.realization e p ↔ B.realization (f.expr e) (f.cfg p))
    (ha : ∀ p, D.cfgAdm p ↔ B.cfgAdm (f.cfg p))
    (hc : ∀ p, D.coherent p ↔ B.coherent (f.cfg p))
    (hb : ∀ p, D.boundary p ↔ B.boundary (f.cfg p)) (p : P) :
    Formation.psi D p ↔ Formation.psi B (f.cfg p) := by
  constructor
  · rintro ⟨a,b,hres,hdes,hreal,hAdm,hCo,hBd⟩
    exact ⟨f.expr a,f.expr b,(hr _ _).mp hres,(hd _).mp hdes,(hz _ _).mp hreal,
      (ha _).mp hAdm,(hc _).mp hCo,(hb _).mp hBd⟩
  · rintro ⟨a,b,hres,hdes,hreal,hAdm,hCo,hBd⟩
    rcases hs a with ⟨a0,ha0⟩
    rcases hs b with ⟨b0,hb0⟩
    rw [← ha0,← hb0] at hres
    rw [← hb0] at hdes hreal
    exact ⟨a0,b0,(hr _ _).mpr hres,(hd _).mpr hdes,(hz _ _).mpr hreal,
      (ha _).mpr hAdm,(hc _).mpr hCo,(hb _).mpr hBd⟩

theorem candidate_channel_injective (hi : InjectiveParts f) :
    Function.Injective f.channel := by
  classical
  intro c d he
  rcases c with ⟨p,a,k,v,r⟩
  rcases d with ⟨q,b,l,w,s⟩
  have hk : k = l := congrArg Formation.Channel.kind he
  subst l
  have hp : p = q := hi.cfg (congrArg Formation.Channel.config he)
  have hm : a = b := hi.mat (congrArg Formation.Channel.material he)
  have hrole : r = s := hi.roleMap (congrArg Formation.Channel.role he)
  let get : Formation.Channel P' M' K R' V → Option (V k) :=
    fun ch => if h : ch.kind = k then some (h ▸ ch.value) else none
  have hv0 : f.valMap k v = f.valMap k w := by
    simpa [get, MapData.channel] using congrArg get he
  have hv : v = w := hi.valMap k hv0
  subst q
  subst b
  subst s
  subst w
  rfl

theorem candidate_channel_surjective (hs : SurjectiveParts f) :
    Function.Surjective f.channel := by
  rintro ⟨p,a,k,v,r⟩
  obtain ⟨p0,hp⟩ := hs.cfg p
  obtain ⟨a0,ha⟩ := hs.mat a
  obtain ⟨v0,hv⟩ := hs.valMap k v
  obtain ⟨r0,hr⟩ := hs.roleMap r
  refine ⟨⟨p0,a0,k,v0,r0⟩,?_⟩
  simp only [MapData.channel,hp,ha,hv,hr]

/- A forward map induces a map of admitted channels, and a separate term
   condition yields finite composite preservation when that map is injective. -/
def admittedMap (hf : Forward D B f) : L02.Admitted D → L02.Admitted B :=
  fun c => ⟨f.channel c.val,forward_channel hf c.val c.property⟩

theorem admitted_map_injective (hf : Embedded D B f) :
    Function.Injective (admittedMap hf.1) := by
  intro c d he
  apply Subtype.ext
  exact candidate_channel_injective hf.2.2.1
    (congrArg (fun a : L02.Admitted B => a.val) he)

theorem admitted_map_surjective (hf : Embedded D B f) (hs : SurjectiveParts f) :
    Function.Surjective (admittedMap hf.1) := by
  intro c
  obtain ⟨d,he⟩ := candidate_channel_surjective hs c.val
  have hd : Formation.admitted D d := (embedded_channel_iff hf d).mpr (by rw [he]; exact c.property)
  exact ⟨⟨d,hd⟩,Subtype.ext he⟩

theorem finite_composite_transport {W W' : Type u} [AddCommMonoid W] [AddCommMonoid W']
    (hf : Forward D B f) (hi : Function.Injective (admittedMap hf))
    (T : L02.Admitted D → W) (T' : L02.Admitted B → W')
    (J : W →+ W') (hterm : ∀ c, J (T c) = T' (admittedMap hf c))
    (G : Finset (L02.Admitted D)) :
    J (Formation.compose D T G) =
      Formation.compose B T' (G.map ⟨admittedMap hf,hi⟩) := by
  simp only [Formation.compose, map_sum, Finset.sum_map, Function.Embedding.coeFn_mk, Function.comp_apply, hterm]

end
end DSDFormal.Formation.L03
