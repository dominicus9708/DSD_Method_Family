import Mathlib

/- Draft next gate: bounded formula reflection independent of Python's signed
   proof tree. The domain of the semantic quantifiers is all of U. -/
namespace DSDFormal.VP12Bounded

inductive Term (n : Nat)
  | node : Fin n → Term n
  | var : Nat → Term n

inductive Formula (n : Nat)
  | bot
  | eq : Term n → Term n → Formula n
  | mem : Term n → Term n → Formula n
  | conj : Formula n → Formula n → Formula n
  | disj : Formula n → Formula n → Formula n
  | impl : Formula n → Formula n → Formula n
  | iff : Formula n → Formula n → Formula n
  | ball : Nat → Term n → Formula n → Formula n
  | bex : Nat → Term n → Formula n → Formula n

def bind {A : Type*} (e : Nat → A) (v : Nat) (a : A) : Nat → A :=
  fun x => if x = v then a else e x

def termVal {n : Nat} {A : Type*} (f : Fin n → A) (e : Nat → A) : Term n → A
  | .node i => f i
  | .var v => e v

def evaluate {n : Nat} (kids : Fin n → List (Fin n))
    (e : Nat → Fin n) : Formula n → Bool
  | .bot => false
  | .eq a b => decide (termVal id e a = termVal id e b)
  | .mem a b => decide (termVal id e a ∈ kids (termVal id e b))
  | .conj a b => evaluate kids e a && evaluate kids e b
  | .disj a b => evaluate kids e a || evaluate kids e b
  | .impl a b => !(evaluate kids e a) || evaluate kids e b
  | .iff a b => decide (evaluate kids e a = evaluate kids e b)
  | .ball v d p => (kids (termVal id e d)).all (fun k => evaluate kids (bind e v k) p)
  | .bex v d p => (kids (termVal id e d)).any (fun k => evaluate kids (bind e v k) p)

def holds {n : Nat} {U : Type*} (mem : U → U → Prop)
    (f : Fin n → U) (e : Nat → U) : Formula n → Prop
  | .bot => False
  | .eq a b => termVal f e a = termVal f e b
  | .mem a b => mem (termVal f e a) (termVal f e b)
  | .conj a b => holds mem f e a ∧ holds mem f e b
  | .disj a b => holds mem f e a ∨ holds mem f e b
  | .impl a b => holds mem f e a → holds mem f e b
  | .iff a b => holds mem f e a ↔ holds mem f e b
  | .ball v d p => ∀ x : U, mem x (termVal f e d) → holds mem f (bind e v x) p
  | .bex v d p => ∃ x : U, mem x (termVal f e d) ∧ holds mem f (bind e v x) p

theorem term_lift {n : Nat} {U : Type*} (f : Fin n → U) (e : Nat → Fin n)
    (t : Term n) : termVal f (f ∘ e) t = f (termVal id e t) := by
  cases t <;> rfl

theorem bind_lift {n : Nat} {U : Type*} (f : Fin n → U) (e : Nat → Fin n)
    (v : Nat) (k : Fin n) : bind (f ∘ e) v (f k) = f ∘ bind e v k := by
  funext x
  by_cases hx : x = v <;> simp [bind, hx]

/-- Reflection of every bounded formula, including both truth polarities.
    Exact membership prevents quantifiers from silently omitting ambient
    objects; injectivity prevents a false equality or membership atom. -/
theorem evaluate_iff_holds {n : Nat} {U : Type*}
    (mem : U → U → Prop) (kids : Fin n → List (Fin n)) (f : Fin n → U)
    (hI : Function.Injective f)
    (hD : ∀ i x, mem x (f i) ↔ ∃ k, k ∈ kids i ∧ x = f k)
    (p : Formula n) (e : Nat → Fin n) :
    evaluate kids e p = true ↔ holds mem f (f ∘ e) p := by
  classical
  induction p generalizing e with
  | bot => simp [evaluate, holds]
  | eq a b =>
    simp only [evaluate, holds, term_lift, decide_eq_true_eq]
    exact ⟨congrArg f, fun h => hI h⟩
  | mem a b =>
    simp only [evaluate, holds, term_lift, decide_eq_true_eq, hD]
    constructor
    · intro h
      exact ⟨termVal id e a, h, rfl⟩
    · rintro ⟨k, hk, he⟩
      have he' := hI he
      simpa only [he'] using hk
  | conj a b ia ib =>
    have ha := ia e
    have hb := ib e
    cases h₁ : evaluate kids e a <;> cases h₂ : evaluate kids e b <;>
      simp [h₁] at ha <;> simp [h₂] at hb <;>
      simp [evaluate, holds, h₁, h₂, ha, hb]
  | disj a b ia ib =>
    have ha := ia e
    have hb := ib e
    cases h₁ : evaluate kids e a <;> cases h₂ : evaluate kids e b <;>
      simp [h₁] at ha <;> simp [h₂] at hb <;>
      simp [evaluate, holds, h₁, h₂, ha, hb]
  | impl a b ia ib =>
    have ha := ia e
    have hb := ib e
    cases h₁ : evaluate kids e a <;> cases h₂ : evaluate kids e b <;>
      simp [h₁] at ha <;> simp [h₂] at hb <;>
      simp [evaluate, holds, h₁, h₂, ha, hb]
  | iff a b ia ib =>
    have ha := ia e
    have hb := ib e
    cases h₁ : evaluate kids e a <;> cases h₂ : evaluate kids e b <;>
      simp [h₁] at ha <;> simp [h₂] at hb <;>
      simp [evaluate, holds, h₁, h₂, ha, hb]
  | ball v d p ih =>
    simp only [evaluate, holds, term_lift]
    constructor
    · intro hv x hx
      obtain ⟨k, hk, rfl⟩ := (hD (termVal id e d) x).mp hx
      rw [bind_lift]
      exact (ih (bind e v k)).mp ((List.all_eq_true.mp hv) k hk)
    · intro hp
      apply List.all_eq_true.mpr
      intro k hk
      apply (ih (bind e v k)).mpr
      rw [← bind_lift]
      exact hp (f k) ((hD (termVal id e d) (f k)).mpr ⟨k, hk, rfl⟩)
  | bex v d p ih =>
    simp only [evaluate, holds, term_lift]
    constructor
    · intro hv
      obtain ⟨k, hk, htrue⟩ := List.any_eq_true.mp hv
      refine ⟨f k, (hD (termVal id e d) (f k)).mpr ⟨k, hk, rfl⟩, ?_⟩
      rw [bind_lift]
      exact (ih (bind e v k)).mp htrue
    · rintro ⟨x, hx, hp⟩
      obtain ⟨k, hk, rfl⟩ := (hD (termVal id e d) x).mp hx
      apply List.any_eq_true.mpr
      refine ⟨k, hk, (ih (bind e v k)).mpr ?_⟩
      rw [← bind_lift]
      exact hp

theorem evaluate_false_iff_not_holds {n : Nat} {U : Type*}
    (mem : U → U → Prop) (kids : Fin n → List (Fin n)) (f : Fin n → U)
    (hI : Function.Injective f)
    (hD : ∀ i x, mem x (f i) ↔ ∃ k, k ∈ kids i ∧ x = f k)
    (p : Formula n) (e : Nat → Fin n) :
    evaluate kids e p = false ↔ ¬ holds mem f (f ∘ e) p := by
  rw [← evaluate_iff_holds mem kids f hI hD p e]
  cases evaluate kids e p <;> simp

end DSDFormal.VP12Bounded

#print axioms DSDFormal.VP12Bounded.term_lift
#print axioms DSDFormal.VP12Bounded.bind_lift
#print axioms DSDFormal.VP12Bounded.evaluate_iff_holds
#print axioms DSDFormal.VP12Bounded.evaluate_false_iff_not_holds
