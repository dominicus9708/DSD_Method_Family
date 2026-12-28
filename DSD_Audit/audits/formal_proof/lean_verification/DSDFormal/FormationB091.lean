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

/- Source structure equality compares actual raw channel records across the
   two different Admitted subtypes, not merely role labels. -/
abbrev RawChannel := Formation.Channel Idx B09Grid.Material Unit Role B09Grid.V

def rawLocal (g : Bool) (i : Idx) : Set RawChannel :=
  {c | Formation.admitted (B09Grid.base g) c ∧ c.config = i}

theorem raw_local_family (g : Bool) (i : Idx) (c : RawChannel) :
    c ∈ rawLocal g i ↔
      ∃ d : Admitted (B09Grid.input g).input.anchored.base,
        d ∈ B09Grid.family g i ∧ d.val = c := by
  constructor
  · rintro ⟨hc,hi⟩
    exact ⟨⟨c,hc⟩,(B09Grid.family_exact g i ⟨c,hc⟩).mpr hi,rfl⟩
  · rintro ⟨d,hd,rfl⟩
    exact ⟨d.property,(B09Grid.family_exact g i d).mp hd⟩

theorem raw_local_iff (g : Bool) (i : Idx) (c : RawChannel) :
    c ∈ rawLocal g i ↔ ∃ r : Role, allowed g i r ∧ c = candidate g i r := by
  constructor
  · rintro ⟨hc,hci⟩
    obtain ⟨ir,hir⟩ := (admitted_bijective g).2 ⟨c,hc⟩
    have hh : candidate g ir.val.1 ir.val.2 = c :=
      congrArg Subtype.val hir
    have hi : ir.val.1 = i := (congrArg (fun c : RawChannel => c.config) hh).trans hci
    refine ⟨ir.val.2,hi ▸ ir.property,?_⟩
    rw [← hi]
    exact hh.symm
  · rintro ⟨r,hr,rfl⟩
    exact ⟨candidate_admitted g i r hr,rfl⟩

theorem actual_local_agreement (i : Idx) :
    rawLocal false i = rawLocal true i ↔ i.val < 125 := by
  by_cases hi : i.val < 125
  · constructor
    · intro _
      exact hi
    · intro _
      ext c
      rw [raw_local_iff,raw_local_iff]
      have hc (r : Role) : candidate false i r = candidate true i r := by
        simp [candidate,qVal,hi]
      constructor
      · rintro ⟨r,_,hr⟩
        exact ⟨r,Or.inl rfl,hr.trans (hc r)⟩
      · rintro ⟨r,_,hr⟩
        exact ⟨r,Or.inr (Or.inl hi),hr.trans (hc r).symm⟩
  · constructor
    · intro he
      have hm : candidate true i 2 ∈ rawLocal true i :=
        (raw_local_iff true i _).mpr ⟨2,Or.inl rfl,rfl⟩
      rw [← he] at hm
      obtain ⟨r,hr,hh⟩ := (raw_local_iff false i _).mp hm
      have hr' : (2 : Role) = r := congrArg (fun c : RawChannel => c.role) hh
      subst r
      have hn0 : (2 : Role) ≠ 0 := by decide
      have hn1 : (2 : Role) ≠ 1 := by decide
      have hnot : ¬ allowed false i (2 : Role) := by simp [allowed,hi,hn0,hn1]
      exact False.elim (hnot hr)
    · intro h
      exact False.elim (hi h)

theorem actual_mismatch_count :
    Nat.card {i : Idx // rawLocal false i ≠ rawLocal true i} = 387 := by
  rw [← B09Grid.mismatch_count]
  let e : {i : Idx // rawLocal false i ≠ rawLocal true i} ≃
      {i : Idx // localRoles false i ≠ localRoles true i} :=
    ⟨fun i => ⟨i.val,by simpa only [ne_eq,actual_local_agreement,role_agree_iff] using i.property⟩,
      fun i => ⟨i.val,by simpa only [ne_eq,actual_local_agreement,role_agree_iff] using i.property⟩,
      fun _ => Subtype.ext rfl,fun _ => Subtype.ext rfl⟩
  exact Nat.card_congr e

theorem actual_mismatch_coincidences :
    Nat.card {i : Idx // rawLocal false i ≠ rawLocal true i ∧
      Formation.compose (B09Grid.base false) (B09Grid.term false) (B09Grid.family false i) =
      Formation.compose (B09Grid.base true) (B09Grid.term true) (B09Grid.family true i)} = 127 := by
  rw [← B09Grid.mismatch_coincidence_count]
  let e : {i : Idx // rawLocal false i ≠ rawLocal true i ∧
      Formation.compose (B09Grid.base false) (B09Grid.term false) (B09Grid.family false i) =
      Formation.compose (B09Grid.base true) (B09Grid.term true) (B09Grid.family true i)} ≃
    {i : Idx // localRoles false i ≠ localRoles true i ∧
      Formation.compose (B09Grid.base false) (B09Grid.term false) (B09Grid.family false i) =
      Formation.compose (B09Grid.base true) (B09Grid.term true) (B09Grid.family true i)} :=
    ⟨fun i => ⟨i.val,by simpa only [ne_eq,actual_local_agreement,role_agree_iff] using i.property⟩,
      fun i => ⟨i.val,by simpa only [ne_eq,actual_local_agreement,role_agree_iff] using i.property⟩,
      fun _ => Subtype.ext rfl,fun _ => Subtype.ext rfl⟩
  exact Nat.card_congr e

end
end DSDFormal.Formation.B091
