# Claude Lean 초안 B03·B04·B06 + B05.1 대응 원장 (2026-12-27)

상태: CLAUDE_LOCAL_STRICT_PASS / GPT_CI_PENDING. 저장소 push 없음.

- 기준: `fpa/lean-bootstrap-20261225` @ `c85e187a624971297f9e9af1ab1242086b054677` (B05.1 증거 커밋). 패치 `B03_B04_B06.patch`를 그 위에 적용한다.
- Claude 로컬 실행: Lean 4.19.0 + Mathlib 캐시. `lake build` 성공, 워크플로 strict 모듈 14개(기존 11 + B03·B04·B06) 모두 exit 0·출력 0줄. `Audit.lean` 265줄, `check_axioms.py`: `265 registered theorem reports; allowed standard dependencies only.`
- 앞 222줄은 GPT `B05_0ea39b90_dependencies.txt`와 바이트 동일. 신규 43줄: 없음 6 / Quot.sound 5 / propext+Quot.sound 2 / 표준 3종 30. `native_decide`·`sorry`·추가 공리 없음.
- 등급 기호는 A 대응표와 같다(C 구체 완전 / F 일반 단편 / P 부분 / S 추상 골격 / H 보조).

## 행별 대응 (B05.1 14행 + Claude 43행)

| Lean 선언 | 원문 locator (V2) | 등급 | 의존 | 비고 |
|---|---|---|---|---|
| `B05.stage_zero_iff` | Def 6.15 (S1) | H | pCQ | I₀ 소속의 단순 전개 |
| `B05.nested` | Thm 6.16 첫 주장 (I_{k+1} ⊆ I_k) | F | pCQ |  |
| `B05.early_term_irrelevant` | Def 6.15 'J arbitrary before Stage 7' | F | pCQ | J를 바꿔도 k<7 소속 불변 |
| `B05.coordinates_of_requirements` | Def 6.15 (S1)–(S7) ⇒ Def 6.10 (E1)–(E8) | F | pCQ |  |
| `B05.stage_zero_of_strict` | Def 6.10 ⇒ Def 6.15 단계 조건 | F | pCQ | 엄격좌표 전제. B06 I₃=I₄ 증명에는 쓰지 않음 |
| `B05.stage_four_of_strict` | Def 6.10 ⇒ Def 6.15 단계 조건 | F | pCQ | 엄격좌표 전제. B06 I₃=I₄ 증명에는 쓰지 않음 |
| `B05.stage_five_of_strict` | Def 6.10 ⇒ Def 6.15 단계 조건 | F | pCQ | 엄격좌표 전제. B06 I₃=I₄ 증명에는 쓰지 않음 |
| `B05.stage_seven_iff_strict` | Thm 6.16 (I₇ ≠ ∅ ⇔ 엄격동형) | F | pCQ | 같은 J가 θ.term과 같고 선형 동형; E9의 목표 허용 채널 존재 명시 |
| `B05.strict_nonempty_iff` | Thm 6.16 (I₇ ≠ ∅ ⇔ 엄격동형) | F | pCQ | 같은 J가 θ.term과 같고 선형 동형; E9의 목표 허용 채널 존재 명시 |
| `B05.final_empty_iff_not_strict` | Thm 6.16 (I₇ ≠ ∅ ⇔ 엄격동형) | F | pCQ | 같은 J가 θ.term과 같고 선형 동형; E9의 목표 허용 채널 존재 명시 |
| `B05.first_branch_exists_unique` | Def 6.15 b(L,M) 정의의 잘 정의됨 | F | pCQ |  |
| `B05.branch_excludes_strict` | Thm 6.16 귀결 | F | pCQ |  |
| `B05.branch_exists_iff_not_strict` | Thm 6.16 귀결 | F | pCQ |  |
| `B05.branch_zero_iff` | Def 6.15 뒤 'b=0 해석' 단락 | F | pCQ |  |
| `B04.symm_value_heq` | Thm 6.14 보조 (역·합성 재색인, 종속 섬유 운반) | H | pQ | τ_Λ(τ_Λ⁻¹k')=k' 을 따른 Equiv.cast; 공리 추가 없음 |
| `B04.channel_symm_channel` | Thm 6.14 보조 (역·합성 재색인, 종속 섬유 운반) | H | pQ | τ_Λ(τ_Λ⁻¹k')=k' 을 따른 Equiv.cast; 공리 추가 없음 |
| `B04.channel_trans` | Thm 6.14 보조 (역·합성 재색인, 종속 섬유 운반) | H | Q | τ_Λ(τ_Λ⁻¹k')=k' 을 따른 Equiv.cast; 공리 추가 없음 |
| `B04.channel_refl` | Thm 6.14 보조 (역·합성 재색인, 종속 섬유 운반) | H | Q | τ_Λ(τ_Λ⁻¹k')=k' 을 따른 Equiv.cast; 공리 추가 없음 |
| `B04.assignment_heq` | Thm 6.14 보조 (역·합성 재색인, 종속 섬유 운반) | H | — | τ_Λ(τ_Λ⁻¹k')=k' 을 따른 Equiv.cast; 공리 추가 없음 |
| `B04.zero_heq` | Thm 6.14 보조 (역·합성 재색인, 종속 섬유 운반) | H | — | τ_Λ(τ_Λ⁻¹k')=k' 을 따른 Equiv.cast; 공리 추가 없음 |
| `B04.strict_refl` | Thm 6.14 (Def 6.10 (E1)–(E8)의 반사·대칭·추이) | F | pCQ | 공통 S·Sig 고정(FixedInput) |
| `B04.strict_symm` | Thm 6.14 (Def 6.10 (E1)–(E8)의 반사·대칭·추이) | F | pCQ | 공통 S·Sig 고정(FixedInput) |
| `B04.strict_trans` | Thm 6.14 (Def 6.10 (E1)–(E8)의 반사·대칭·추이) | F | pCQ | 공통 S·Sig 고정(FixedInput) |
| `B04.iso_refl` | Thm 6.14 (E9와 𝕜-선형 J 포함 엄격동형이 동치관계) | F | pCQ | 𝕜와 기반 체 𝔽의 동일시는 자료형 밖 |
| `B04.iso_symm` | Thm 6.14 (E9와 𝕜-선형 J 포함 엄격동형이 동치관계) | F | pCQ | 𝕜와 기반 체 𝔽의 동일시는 자료형 밖 |
| `B04.iso_trans` | Thm 6.14 (E9와 𝕜-선형 J 포함 엄격동형이 동치관계) | F | pCQ | 𝕜와 기반 체 𝔽의 동일시는 자료형 밖 |
| `B04.iso_iff_stage_seven` | Thm 6.16 (I₇ ≠ ∅ ⇔ ≅) — B05.1 인터페이스와 연결 | F | pCQ |  |
| `B06.psi_iff_of_stages` | Thm 6.17 (ii) 증명 (단계 1–3 ⇒ Ψ 보존·반영, Clause IV, Φ_P 전단사) | F | pCQ | stage_four_of_strict 미사용 |
| `B06.stage_four_of_stages` | Thm 6.17 (ii) 증명 (단계 1–3 ⇒ Ψ 보존·반영, Clause IV, Φ_P 전단사) | F | pCQ | stage_four_of_strict 미사용 |
| `B06.stage_six_candidate_bijective` | Thm 6.17 (iii) | F | pCQ |  |
| `B06.three_subset_four` | Thm 6.17 (ii) I₃ = I₄ | F | pCQ |  |
| `B06.stage_three_eq_four` | Thm 6.17 (ii) I₃ = I₄ | F | pCQ |  |
| `B06.first_branch_ne_four` | Cor 6.18 b ≠ 4 | F | pCQ | L03의 가설 I₄=I₃을 유도된 정리로 대체 |
| `B06.not_first_branch_four` | Cor 6.18 b ≠ 4 | F | pCQ | L03의 가설 I₄=I₃을 유도된 정리로 대체 |
| `B06.stage_six_admitted_iff` | Thm 6.17 (iii) | F | pCQ |  |
| `B06.stage_six_admitted_bijective` | Thm 6.17 (iii) | F | pCQ |  |
| `B06.stage_seven_composites` | Thm 6.17 (iv) | F | pCQ | 유한 가족 전단사 + θ.term(=J) 아래 합성 보존 |
| `B03.cm_core` | Countermodel 4.9 | C | Q | E={x}, AdmE 참·DesE 거짓, 항등 Res(x,x), 나머지 공; 원시 핵 + 폐쇄 확장 존재 |
| `B03.countermodel_4_9` | Countermodel 4.9 | C | pCQ | E={x}, AdmE 참·DesE 거짓, 항등 Res(x,x), 나머지 공; 원시 핵 + 폐쇄 확장 존재 |
| `B03.reduce_refl` | Prop 2.5 (좌표 삭제 법칙, 임의 형 탑) | S | — | 정의상 성립(rfl) |
| `B03.reduce_comp` | Prop 2.5 (좌표 삭제 법칙, 임의 형 탑) | S | — | 정의상 성립(rfl) |
| `B03.reduce_truncate` | Prop 2.5 (좌표 삭제 법칙, 임의 형 탑) | S | — | 정의상 성립(rfl) |
| `B03.reduce_apply` | Prop 2.5 (좌표 삭제 법칙, 임의 형 탑) | S | — | 정의상 성립(rfl) |
| `B03.prop_2_5` | Prop 2.5 (실제 FixedInput의 단계 기록에 적용) | P | pCQ | 단계 좌표가 Def 2.4의 일부(예: 단계 4의 DesCfg·K^des, 단계 5의 노름 자료, 단계 7의 W·D^comp·Comp)를 별도 좌표로 두지 않음; 0≤i≤j≤k≤7 전 범위 |
| `B03.const_preserves` | Cor 7.4 첫 문장 (모든 n≥1에 |M|=n 형성유한 완전모형) | C | Q | 종류·역할 공; '임의 부분 할당·역할 자료' 셋째 문장은 미형식화 |
| `B03.n_core` | Cor 7.4 첫 문장 (모든 n≥1에 |M|=n 형성유한 완전모형) | C | Q | 종류·역할 공; '임의 부분 할당·역할 자료' 셋째 문장은 미형식화 |
| `B03.cor_7_4_exists` | Cor 7.4 첫 문장 (모든 n≥1에 |M|=n 형성유한 완전모형) | C | pCQ | 종류·역할 공; '임의 부분 할당·역할 자료' 셋째 문장은 미형식화 |
| `B03.cor_7_4_pairwise` | Cor 7.4 둘째 문장 (쌍별 비동형) | F | pCQ | B04.StrictIso 기준, 모든 항 자료에 대해 |
| `B03.q_core` | 신규 b=7 증인 자료 (V2 미수록) | C | pCQ |  |
| `B03.chan_admitted` | 신규 b=7 증인 자료 (V2 미수록) | C | pCQ |  |
| `B03.admitted_exact` | 신규 b=7 증인 자료 (V2 미수록) | C | pCQ |  |
| `B03.q_full_models` | 신규 b=7 증인 자료 (V2 미수록) | C | pCQ |  |
| `B03.q_admitted_two` | 신규 b=7 증인 자료 (V2 미수록) | C | pCQ |  |
| `B03.identity_in_six` | 신규 b=7 증인: I₆ ≠ ∅, I₇ = ∅, FirstBranch 7 | C | pCQ | J의 단일값성만 사용; V2 추가 여부는 저자 결정 |
| `B03.seven_empty` | 신규 b=7 증인: I₆ ≠ ∅, I₇ = ∅, FirstBranch 7 | C | pCQ | J의 단일값성만 사용; V2 추가 여부는 저자 결정 |
| `B03.first_branch_seven` | 신규 b=7 증인: I₆ ≠ ∅, I₇ = ∅, FirstBranch 7 | C | pCQ | J의 단일값성만 사용; V2 추가 여부는 저자 결정 |
| `B03.not_strict_seven` | 신규 b=7 증인: I₆ ≠ ∅, I₇ = ∅, FirstBranch 7 | C | pCQ | J의 단일값성만 사용; V2 추가 여부는 저자 결정 |

합계: B05.1 14행 {'H': 1, 'F': 13} / Claude 43행 {'H': 6, 'F': 18, 'C': 14, 'S': 4, 'P': 1}.

## A 역방향 지표 변화 제안 (GPT 대조 후 확정)

- 새로 연결: **Prop 2.5 (P/S), Countermodel 4.9 (C), Thm 6.14 (F), Cor 7.4 (C/F)** → 미연결 21 → **17**.
  - 남은 17: Rem 3.1, Rem 3.4, Rem 6.9, Rem 6.13, Def 6.1, Thm 6.20, Def 6.21, Prop 6.22, Thm 6.23, Cor 6.24–6.26, Thm 7.1, Cor 7.2, Thm 7.3, §7.3 D2, §7.4 3×3.
- 등급 상향:
  - Thm 6.16: S → F (B05.1)
  - Thm 6.17: P → F ((ii)–(iv); (i) 절단 결정성은 미형식화)
  - Cor 6.18: P → F (가설 I₄ = I₃이 유도 정리로 바뀜)
- 그대로인 것: Thm 6.19는 S 유지(B05.2 대칭·불변성 대기). Prop 6.11 정박·교차종류 역방향은 OPEN.

## 한계 (주장하지 않는 것)

- 모두 공통 지지 S·재료서명 Sig·같은 우주의 형 해석 단편이다. 기반 객체 전체의 동일성, 체 𝕜와 𝔽의 동일시, ZFC 부호화는 OPEN이다.
- Thm 6.17 (i)(단계 절단이 앞 단계로 유일하게 결정됨)은 이번 범위가 아니다. L02 `closure_eq_canonical`이 Clause IV/VI/VII 결정성의 재료다.
- Prop 2.5 인스턴스는 Def 2.4의 좌표 목록 일부를 합쳐 둔 기록이다(P).
- Cor 7.4 셋째 문장(임의 유한 부분 할당·역할 자료 허용)과 Thm 7.3(임의 seed 실현)은 미형식화다.
- b = 7 증인은 V2에 없는 신규 후보다. 원고 반영 여부는 저자 결정이다.

