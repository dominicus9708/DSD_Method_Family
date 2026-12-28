import DSDFormal.FormationB09D2
import DSDFormal.FormationB09Grid

/- B091: explicit row-major representation, mask bijection and configuration
   class cardinalities for the source witnesses. No physical interpretation. -/
namespace DSDFormal.Formation.B091

open L01 L02 B09Grid
noncomputable section
set_option maxHeartbeats 7000000
set_option maxRecDepth 12000

def rowMajor (x : Fin 3 × Fin 3) : B09Grid.Site :=
  ⟨3*x.1.val+x.2.val,by omega⟩

theorem row_major_bijective : Function.Bijective rowMajor := by
  constructor
  · intro x y h
    have hh : 3*x.1.val+x.2.val = 3*y.1.val+y.2.val := congrArg Fin.val h
    apply Prod.ext <;> apply Fin.ext <;> omega
  · intro j
    let x : Fin 3 × Fin 3 := (⟨j.val/3,by omega⟩,⟨j.val%3,by omega⟩)
    refine ⟨x,Fin.ext ?_⟩
    change 3*(j.val/3)+j.val%3 = j.val
    omega

def maskDecode (i : Idx) : Finset B09Grid.Site :=
  Finset.univ.filter (fun s => siteMember i s = true)

def maskSum (s : Finset B09Grid.Site) : ℕ :=
  s.sum (fun j => 2^j.val)

theorem mask_decode_membership (i : Idx) (s : B09Grid.Site) :
    s ∈ maskDecode i ↔ (B09Grid.base true).active i (Sum.inl s) := by
  rw [B09Grid.active_site]
  simp [maskDecode]

/- Small, fully decidable arithmetic round trip; checked by the kernel,
   not via native_decide. -/
theorem mask_reencode : ∀ i : Idx, maskSum (maskDecode i) = i.val := by
  decide

theorem mask_decode_injective : Function.Injective maskDecode := by
  intro i j h
  apply Fin.ext
  rw [← mask_reencode i,← mask_reencode j,h]

theorem mask_decode_surjective : Function.Surjective maskDecode := by
  classical
  have hc : (Finset.univ : Finset (Finset B09Grid.Site)).card = 512 := by
    simp [B09Grid.Site]
  have hi : ((Finset.univ : Finset Idx).image maskDecode).card = 512 := by
    rw [Finset.card_image_of_injective _ mask_decode_injective]
    simp [Idx]
  have he : (Finset.univ : Finset Idx).image maskDecode =
      (Finset.univ : Finset (Finset B09Grid.Site)) :=
    Finset.eq_of_subset_of_card_le (Finset.subset_univ _) (by omega)
  intro s
  have hm : s ∈ (Finset.univ : Finset Idx).image maskDecode := by
    rw [he]
    exact Finset.mem_univ _
  obtain ⟨i,_,hi⟩ := Finset.mem_image.mp hm
  exact ⟨i,hi⟩

theorem mask_bijection : Function.Bijective maskDecode :=
  ⟨mask_decode_injective,mask_decode_surjective⟩

theorem d2_config_counts :
    Nat.card {p : Unit // Formation.psi (B09D2.base true) p} = 1 ∧
    Nat.card {p : Unit // Formation.psi (B09D2.base false) p} = 0 := by
  constructor
  · let e : {p : Unit // Formation.psi (B09D2.base true) p} ≃ Unit :=
      ⟨Subtype.val,fun p => ⟨p,(B09D2.psi_iff true p).mpr rfl⟩,
        fun p => Subtype.ext rfl,fun _ => rfl⟩
    rw [Nat.card_congr e]
    simp
  · letI : IsEmpty {p : Unit // Formation.psi (B09D2.base false) p} :=
      ⟨fun p => by have h := (B09D2.psi_iff false p.val).mp p.property; cases h⟩
    simp

theorem grid_config_counts (g : Bool) :
    Nat.card {p : Idx // Formation.psi (B09Grid.base g) p} = 512 := by
  let e : {p : Idx // Formation.psi (B09Grid.base g) p} ≃ Idx :=
    ⟨Subtype.val,fun p => ⟨p,B09Grid.psi_all g p⟩,
      fun _ => Subtype.ext rfl,fun _ => rfl⟩
  rw [Nat.card_congr e]
  simp [Idx]

end
end DSDFormal.Formation.B091
