# GPT cross-review of A addendum B05.1/B03/B04/B06

2026-12-27 KST. Source SHA256 9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7. Original Claude table preserved. This delta is a statement/locator review, not proof of translation to ZFC.

## Declaration-level dispositions

| Name | Source locator (Claude) | Claude grade | GPT grade | Allowed dependency code | Disposition |
|---|---|---|---|---|---|
| `B05.stage_zero_iff` | Def 6.15 (S1) | H | H | pCQ | Accepted with original scope: I₀ 소속의 단순 전개 |
| `B05.nested` | Thm 6.16 첫 주장 (I_{k+1} ⊆ I_k) | F | F | pCQ | Accepted as mapped, typed scope only. |
| `B05.early_term_irrelevant` | Def 6.15 'J arbitrary before Stage 7' | F | F | pCQ | Accepted with original scope: J를 바꿔도 k<7 소속 불변 |
| `B05.coordinates_of_requirements` | Def 6.15 (S1)–(S7) ⇒ Def 6.10 (E1)–(E8) | F | F | pCQ | Accepted as mapped, typed scope only. |
| `B05.stage_zero_of_strict` | Def 6.10 ⇒ Def 6.15 단계 조건 | F | F | pCQ | Accepted with original scope: 엄격좌표 전제. B06 I₃=I₄ 증명에는 쓰지 않음 |
| `B05.stage_four_of_strict` | Def 6.10 ⇒ Def 6.15 단계 조건 | F | F | pCQ | Accepted with original scope: 엄격좌표 전제. B06 I₃=I₄ 증명에는 쓰지 않음 |
| `B05.stage_five_of_strict` | Def 6.10 ⇒ Def 6.15 단계 조건 | F | F | pCQ | Accepted with original scope: 엄격좌표 전제. B06 I₃=I₄ 증명에는 쓰지 않음 |
| `B05.stage_seven_iff_strict` | Thm 6.16 (I₇ ≠ ∅ ⇔ 엄격동형) | F | F | pCQ | Accepted with original scope: 같은 J가 θ.term과 같고 선형 동형; E9의 목표 허용 채널 존재 명시 |
| `B05.strict_nonempty_iff` | Thm 6.16 (I₇ ≠ ∅ ⇔ 엄격동형) | F | F | pCQ | Accepted with original scope: 같은 J가 θ.term과 같고 선형 동형; E9의 목표 허용 채널 존재 명시 |
| `B05.final_empty_iff_not_strict` | Thm 6.16 (I₇ ≠ ∅ ⇔ 엄격동형) | F | F | pCQ | Accepted with original scope: 같은 J가 θ.term과 같고 선형 동형; E9의 목표 허용 채널 존재 명시 |
| `B05.first_branch_exists_unique` | Def 6.15 b(L,M) 정의의 잘 정의됨 | F | F | pCQ | Accepted as mapped, typed scope only. |
| `B05.branch_excludes_strict` | Thm 6.16 귀결 | F | F | pCQ | Accepted as mapped, typed scope only. |
| `B05.branch_exists_iff_not_strict` | Thm 6.16 귀결 | F | F | pCQ | Accepted as mapped, typed scope only. |
| `B05.branch_zero_iff` | Def 6.15 뒤 'b=0 해석' 단락 | F | F | pCQ | Accepted as mapped, typed scope only. |
| `B04.symm_value_heq` | Thm 6.14 보조 (역·합성 재색인, 종속 섬유 운반) | H | H | pQ | Accepted with original scope: τ_Λ(τ_Λ⁻¹k')=k' 을 따른 Equiv.cast; 공리 추가 없음 |
| `B04.channel_symm_channel` | Thm 6.14 보조 (역·합성 재색인, 종속 섬유 운반) | H | H | pQ | Accepted with original scope: τ_Λ(τ_Λ⁻¹k')=k' 을 따른 Equiv.cast; 공리 추가 없음 |
| `B04.channel_trans` | Thm 6.14 보조 (역·합성 재색인, 종속 섬유 운반) | H | H | Q | Accepted with original scope: τ_Λ(τ_Λ⁻¹k')=k' 을 따른 Equiv.cast; 공리 추가 없음 |
| `B04.channel_refl` | Thm 6.14 보조 (역·합성 재색인, 종속 섬유 운반) | H | H | Q | Accepted with original scope: τ_Λ(τ_Λ⁻¹k')=k' 을 따른 Equiv.cast; 공리 추가 없음 |
| `B04.assignment_heq` | Thm 6.14 보조 (역·합성 재색인, 종속 섬유 운반) | H | H | — | Accepted with original scope: τ_Λ(τ_Λ⁻¹k')=k' 을 따른 Equiv.cast; 공리 추가 없음 |
| `B04.zero_heq` | Thm 6.14 보조 (역·합성 재색인, 종속 섬유 운반) | H | H | — | Accepted with original scope: τ_Λ(τ_Λ⁻¹k')=k' 을 따른 Equiv.cast; 공리 추가 없음 |
| `B04.strict_refl` | Thm 6.14 (Def 6.10 (E1)–(E8)의 반사·대칭·추이) | F | F | pCQ | Accepted with original scope: 공통 S·Sig 고정(FixedInput) |
| `B04.strict_symm` | Thm 6.14 (Def 6.10 (E1)–(E8)의 반사·대칭·추이) | F | F | pCQ | Accepted with original scope: 공통 S·Sig 고정(FixedInput) |
| `B04.strict_trans` | Thm 6.14 (Def 6.10 (E1)–(E8)의 반사·대칭·추이) | F | F | pCQ | Accepted with original scope: 공통 S·Sig 고정(FixedInput) |
| `B04.iso_refl` | Thm 6.14 (E9와 𝕜-선형 J 포함 엄격동형이 동치관계) | F | F | pCQ | Accepted with original scope: 𝕜와 기반 체 𝔽의 동일시는 자료형 밖 |
| `B04.iso_symm` | Thm 6.14 (E9와 𝕜-선형 J 포함 엄격동형이 동치관계) | F | F | pCQ | Accepted with original scope: 𝕜와 기반 체 𝔽의 동일시는 자료형 밖 |
| `B04.iso_trans` | Thm 6.14 (E9와 𝕜-선형 J 포함 엄격동형이 동치관계) | F | F | pCQ | Accepted with original scope: 𝕜와 기반 체 𝔽의 동일시는 자료형 밖 |
| `B04.iso_iff_stage_seven` | Thm 6.16 (I₇ ≠ ∅ ⇔ ≅) — B05.1 인터페이스와 연결 | F | F | pCQ | Accepted as mapped, typed scope only. |
| `B06.psi_iff_of_stages` | Thm 6.17 (ii) 증명 (단계 1–3 ⇒ Ψ 보존·반영, Clause IV, Φ_P 전단사) | F | F | pCQ | Accepted with original scope: stage_four_of_strict 미사용 |
| `B06.stage_four_of_stages` | Thm 6.17 (ii) 증명 (단계 1–3 ⇒ Ψ 보존·반영, Clause IV, Φ_P 전단사) | F | F | pCQ | Accepted with original scope: stage_four_of_strict 미사용 |
| `B06.stage_six_candidate_bijective` | Thm 6.17 (iii) | F | F | pCQ | Accepted as mapped, typed scope only. |
| `B06.three_subset_four` | Thm 6.17 (ii) I₃ = I₄ | F | F | pCQ | Accepted as mapped, typed scope only. |
| `B06.stage_three_eq_four` | Thm 6.17 (ii) I₃ = I₄ | F | F | pCQ | Accepted as mapped, typed scope only. |
| `B06.first_branch_ne_four` | Cor 6.18 b ≠ 4 | F | F | pCQ | Accepted with original scope: L03의 가설 I₄=I₃을 유도된 정리로 대체 |
| `B06.not_first_branch_four` | Cor 6.18 b ≠ 4 | F | F | pCQ | Accepted with original scope: L03의 가설 I₄=I₃을 유도된 정리로 대체 |
| `B06.stage_six_admitted_iff` | Thm 6.17 (iii) | F | F | pCQ | Accepted as mapped, typed scope only. |
| `B06.stage_six_admitted_bijective` | Thm 6.17 (iii) | F | F | pCQ | Accepted as mapped, typed scope only. |
| `B06.stage_seven_composites` | Thm 6.17 (iv) | F | F | pCQ | Accepted with original scope: 유한 가족 전단사 + θ.term(=J) 아래 합성 보존 |
| `B03.cm_core` | Countermodel 4.9 | C | C | Q | Accepted with original scope: E={x}, AdmE 참·DesE 거짓, 항등 Res(x,x), 나머지 공; 원시 핵 + 폐쇄 확장 존재 |
| `B03.countermodel_4_9` | Countermodel 4.9 | C | C | pCQ | Accepted with original scope: E={x}, AdmE 참·DesE 거짓, 항등 Res(x,x), 나머지 공; 원시 핵 + 폐쇄 확장 존재 |
| `B03.reduce_refl` | Prop 2.5 (좌표 삭제 법칙, 임의 형 탑) | S | S | — | Accepted with original scope: 정의상 성립(rfl) |
| `B03.reduce_comp` | Prop 2.5 (좌표 삭제 법칙, 임의 형 탑) | S | S | — | Accepted with original scope: 정의상 성립(rfl) |
| `B03.reduce_truncate` | Prop 2.5 (좌표 삭제 법칙, 임의 형 탑) | S | S | — | Accepted with original scope: 정의상 성립(rfl) |
| `B03.reduce_apply` | Prop 2.5 (좌표 삭제 법칙, 임의 형 탑) | S | S | — | Accepted with original scope: 정의상 성립(rfl) |
| `B03.prop_2_5` | Prop 2.5 (실제 FixedInput의 단계 기록에 적용) | P | P | pCQ | Accepted with original scope: 단계 좌표가 Def 2.4의 일부(예: 단계 4의 DesCfg·K^des, 단계 5의 노름 자료, 단계 7의 W·D^comp·Comp)를 별도 좌표로 두지 않음; 0≤i≤j≤k≤7 전 범위 |
| `B03.const_preserves` | Cor 7.4 첫 문장 (모든 n≥1에 \|M\|=n 형성유한 완전모형) | C | H | Q | Generic anchor transport helper, not itself the concrete existence witness; still a supporting locator. |
| `B03.n_core` | Cor 7.4 첫 문장 (모든 n≥1에 \|M\|=n 형성유한 완전모형) | C | C | Q | Accepted with original scope: 종류·역할 공; '임의 부분 할당·역할 자료' 셋째 문장은 미형식화 |
| `B03.cor_7_4_exists` | Cor 7.4 첫 문장 (모든 n≥1에 \|M\|=n 형성유한 완전모형) | C | C | pCQ | Accepted with original scope: 종류·역할 공; '임의 부분 할당·역할 자료' 셋째 문장은 미형식화 |
| `B03.cor_7_4_pairwise` | Cor 7.4 둘째 문장 (쌍별 비동형) | F | F | pCQ | Accepted with original scope: B04.StrictIso 기준, 모든 항 자료에 대해 |
| `B03.q_core` | 신규 b=7 증인 자료 (V2 미수록) | C | C | pCQ | Accepted as mapped, typed scope only. |
| `B03.chan_admitted` | 신규 b=7 증인 자료 (V2 미수록) | C | C | pCQ | Accepted as mapped, typed scope only. |
| `B03.admitted_exact` | 신규 b=7 증인 자료 (V2 미수록) | C | C | pCQ | Accepted as mapped, typed scope only. |
| `B03.q_full_models` | 신규 b=7 증인 자료 (V2 미수록) | C | C | pCQ | Accepted as mapped, typed scope only. |
| `B03.q_admitted_two` | 신규 b=7 증인 자료 (V2 미수록) | C | C | pCQ | Accepted as mapped, typed scope only. |
| `B03.identity_in_six` | 신규 b=7 증인: I₆ ≠ ∅, I₇ = ∅, FirstBranch 7 | C | C | pCQ | Accepted with original scope: J의 단일값성만 사용; V2 추가 여부는 저자 결정 |
| `B03.seven_empty` | 신규 b=7 증인: I₆ ≠ ∅, I₇ = ∅, FirstBranch 7 | C | C | pCQ | Accepted with original scope: J의 단일값성만 사용; V2 추가 여부는 저자 결정 |
| `B03.first_branch_seven` | 신규 b=7 증인: I₆ ≠ ∅, I₇ = ∅, FirstBranch 7 | C | C | pCQ | Accepted with original scope: J의 단일값성만 사용; V2 추가 여부는 저자 결정 |
| `B03.not_strict_seven` | 신규 b=7 증인: I₆ ≠ ∅, I₇ = ∅, FirstBranch 7 | C | C | pCQ | Accepted with original scope: J의 단일값성만 사용; V2 추가 여부는 저자 결정 |

## Reverse coverage delta (existing 80 rows; do not count new V2-external witness as a new paper row)

| Item | Previous status | GPT reviewed update | Scope remaining |
|---|---|---|---|
| Prop 2.5 | Unlinked | P/S; 1 actual partial record + 4 abstract coordinate-erasure declarations | Complete Def 2.4 records, variable base/field |
| Countermodel 4.9 | Unlinked | C; cm_core, countermodel_4_9 | Typed singleton witness with identity restriction; whole ZFC open |
| Thm 6.14 | Unlinked | F; strict_refl/symm/trans and iso_refl/symm/trans; 6 dependent transport helpers | Common S, Sig, field typed fragment |
| Cor 7.4 | Unlinked | C/F; n_core, cor_7_4_exists, cor_7_4_pairwise; const_preserves H | Third sentence arbitrary finite assignment/role data unproved; finite carrier facts partly by explicit types |
| Thm 6.16 | S | F from B05 + B04.iso_iff_stage_seven | Full descriptor identification open |
| Thm 6.17 | P | F for (ii)–(iv) | (i) truncation determinacy still OPEN; not complete theorem certification |
| Cor 6.18 | P/S | F | General typed I3=I4 derived without strict coordinate assumption |
| Thm 6.19 | S | S unchanged | B05.2 design only |
| Prop 6.11 | F partial | F partial unchanged | Full anchored/cross-kind general embedding reverse direction open |

Four formerly unmatched rows now have locators; 80 original reverse rows, 17 unmatched (not 17 remaining complete proofs). The remaining 17: Rem 3.1; Rem 3.4; Def 6.1; Rem 6.9; Rem 6.13; Thm 6.20; Def 6.21; Prop 6.22; Thm 6.23; Cor 6.24–6.26; Thm 7.1; Cor 7.2; Thm 7.3; §7.3 D2; §7.4 3×3. Four remarks remain counted until explicit exclusion decision.

## Totals

Prior 208: C53/Cx22/F86/P13/S23/H11. B05.1: F13/H1. Claude 43 rows as proposed: C14/F18/P1/S4/H6. GPT reviewed B03.const_preserves C→H only, so new C13/F18/P1/S4/H7 and cumulative C66/Cx22/F117/P14/S27/H19 (265). Original grade counts if retained: C67/Cx22/F117/P14/S27/H18.

The b=7 witness is a new candidate (9 B03 declarations), not a V2 source locator. Its term obstruction is derived using surjectivity of admittedMap; because both source terms are 1 and target terms are 2 and 1, not even a single-valued J can satisfy E9. No paper addition has been authorized.
