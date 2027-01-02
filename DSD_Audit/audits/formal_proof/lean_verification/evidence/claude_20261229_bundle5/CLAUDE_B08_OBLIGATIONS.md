# Claude Lean 초안 B08 대응 원장 (2026-12-29)

상태: CLAUDE_LOCAL_STRICT_PASS / GPT_CI_PENDING. 저장소 push 없음.

- 기준 `fpa/lean-bootstrap-20261225` @ `fab8b21eea54401d5de2fa656a971cb0f5932704`, 패치 `B08.patch` (+361, 삭제 0).
- Claude 로컬: `lake build` 성공, strict 18모듈 exit 0·출력 0줄, Audit 351줄, `check_axioms.py`: `351 registered theorem reports; allowed standard dependencies only.` **앞 332줄 = GPT `B071_3e9a51d8_dependencies.txt`와 바이트 동일.** 신규 19줄 모두 표준 3종(propext, Classical.choice, Quot.sound).

| Lean 선언 | 원문 locator (V2) | 등급 | 의존 | 비고 |
|---|---|---|---|---|
| `B08.coordinates_of_conditions` | Thm 6.23 보조 (아홉 조건 ⇒ 엄격좌표) | H | pCQ |  |
| `B08.strictIso_iff_all_conditions` | Thm 6.23 증명 첫 문장 (≅ ⇔ 어떤 후보가 (E1)–(E9) 전부 만족) | F | pCQ | 후보 = (Reindex, 𝕜-선형 동형 J). E9는 허용 쌍 위 조건이라 E1–E8을 전제하지 않음. 영 보존은 E6 칸에 둠 |
| `B08.layerwise_obstruction` | Thm 6.23 | F | pCQ |  |
| `B08.assignment_domain_obstruction` | Cor 6.24 | F | pCQ |  |
| `B08.role_obstruction` | Cor 6.25 | F | pCQ |  |
| `B08.channel_cardinality_obstruction` | Cor 6.26 | F | pCQ | Nat.card (무한 기수 포함 Nat.card 의미) |
| `B08.static_closure_i` | Thm 6.20 (i) | F | pCQ | L02 expandCore + full_expansion_unique |
| `B08.static_closure_ii` | Thm 6.20 (ii) | P | pCQ | Prop 2.5 인스턴스가 P(B03)이므로 P; 추적 기준은 Thm 3.6 |
| `B08.static_closure_iii` | Thm 6.20 (iii) | P | pCQ | I₃ = I₄만; Thm 6.17 (i) 결정성 OPEN |
| `B08.static_closure_iv` | Thm 6.20 (iv) | F | pCQ | Cor 6.6은 성분 수준 |
| `B08.static_closure_v` | Thm 6.20 (v) | F | pCQ | 존재·유일, ≠ 4, 대칭, 양끝 엄격동형 불변 |
| `B08.l_core` | Prop 6.22 증인 자료 | C | pCQ | L: 역할 1개, M(=B03.qInput): 역할 2개, 할당값 1 |
| `B08.l_admitted_unique` | Prop 6.22 증인 자료 | C | pCQ | L: 역할 1개, M(=B03.qInput): 역할 2개, 할당값 1 |
| `B08.l_full` | Prop 6.22 증인 자료 | C | pCQ | L: 역할 1개, M(=B03.qInput): 역할 2개, 할당값 1 |
| `B08.m_full` | Prop 6.22 증인 자료 | C | pCQ | L: 역할 1개, M(=B03.qInput): 역할 2개, 할당값 1 |
| `B08.card_L` | Prop 6.22 증인 자료 | C | pCQ | L: 역할 1개, M(=B03.qInput): 역할 2개, 할당값 1 |
| `B08.card_M` | Prop 6.22 증인 자료 | C | pCQ | L: 역할 1개, M(=B03.qInput): 역할 2개, 할당값 1 |
| `B08.dM_ne` | Prop 6.22 증인 자료 | C | pCQ | L: 역할 1개, M(=B03.qInput): 역할 2개, 할당값 1 |
| `B08.prop_6_22` | Prop 6.22 | C | pCQ | J = id_ℝ, Comp_L({c₀}) = 0 = Comp_M({d₊,d₋}), |𝔠_L| = 1 ≠ 2 = |𝔠_M| |

합계 19: {'H': 1, 'F': 8, 'P': 2, 'C': 8}. Def 6.21은 정의 `Coincident`/`CoincidenceUnderNonEquivalence`(보고 대상 아님)로 들어가 `prop_6_22`가 사용한다.

## A 지표 영향 (제안)

- 새로 연결: **Thm 6.20 (F/P), Def 6.21, Prop 6.22 (C), Thm 6.23 (F), Cor 6.24, Cor 6.25, Cor 6.26 (F)** → 미연결 17 → **10**.
- 남은 10: Rem 3.1, Rem 3.4, Rem 6.9, Rem 6.13 (해설, 형식화 제외 후보), Def 6.1, Thm 7.1, Cor 7.2 (ZFC), Thm 7.3, §7.3 D2, §7.4 3×3.
- 6장 수학 진술(정의·정리·명제·따름정리) 중 미연결은 **Def 6.1 하나**(완전 형성 기술자의 정의; Premodel/PrimitiveInput 자료형이 사실상 그 역할이나 명시 대응 선언 없음).

## 한계

- Thm 6.20 (ii)(iii)은 P: (ii)는 Prop 2.5 인스턴스의 부분 좌표, (iii)은 Thm 6.17 (i) 미형식화.
- Thm 6.23의 후보 집합은 Lean 형 해석의 (Reindex, J) 쌍이며 ZFC 집합 후보 전체와의 동일시는 OPEN.
- 공통 S·Sig·같은 우주 typed fragment, 𝕜 ↔ 𝔽 동일시 OPEN.

