import VP14Transport
import Mathlib.SetTheory.ZFC.Basic

namespace DSDFormal.VP17Ambient
open DSDFormal.VP14Transport

abbrev zmem (x y : ZFSet.{0}) : Prop := x ∈ y

theorem zempty : ∃ e : ZFSet.{0}, ∀ x, ¬ zmem x e :=
  ⟨∅, ZFSet.not_mem_empty⟩

theorem zpair (a b : ZFSet.{0}) : ∃ c, ∀ x, zmem x c ↔ x = a ∨ x = b :=
  ⟨{a,b}, fun _ => ZFSet.mem_pair⟩

theorem zunion (a : ZFSet.{0}) : ∃ u, ∀ x, zmem x u ↔ ∃ y, zmem y a ∧ zmem x y :=
  ⟨ZFSet.sUnion a, fun _ => ZFSet.mem_sUnion⟩

theorem zext (a b : ZFSet.{0}) : (∀ x, zmem x a ↔ zmem x b) → a = b :=
  ZFSet.ext

theorem zinfinity (z : ZFSet.{0}) (hz : EmptyCode zmem z) :
    ∃ I, InductiveAt zmem I z := by
  have hz0 : z = ∅ := (ZFSet.eq_empty z).mpr hz
  subst z
  refine ⟨ZFSet.omega, ZFSet.omega_zero, ?_⟩
  intro n hn s hs
  have he : s = insert n n := ZFSet.ext (fun x =>
    (hs x).trans (or_comm.trans (ZFSet.mem_insert_iff (x := x) (y := n) (z := n)).symm))
  rw [he]
  exact ZFSet.omega_succ hn

theorem zseparation (z I : ZFSet.{0}) :
    ∃ w, ∀ x, zmem x w ↔ zmem x I ∧ ∀ J, InductiveAt zmem J z → zmem x J :=
  ⟨ZFSet.sep (fun x => ∀ J, InductiveAt zmem J z → zmem x J) I,
    fun _ => ZFSet.mem_sep⟩

end DSDFormal.VP17Ambient
#print axioms DSDFormal.VP17Ambient.zempty
#print axioms DSDFormal.VP17Ambient.zpair
#print axioms DSDFormal.VP17Ambient.zunion
#print axioms DSDFormal.VP17Ambient.zext
#print axioms DSDFormal.VP17Ambient.zinfinity
#print axioms DSDFormal.VP17Ambient.zseparation
