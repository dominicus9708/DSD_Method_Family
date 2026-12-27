# A — 원문 ↔ Lean 대응표 초안 (FAS V2 / PAS P53, 182 등록 보고)

작성: Claude, 2026-12-27 KST. 상태: DRAFT_FOR_GPT_CROSSCHECK.

- 원문 기준: FAS_EN_EDITORIAL_V2.tex `9599def1…` (번호 환경 76개가 P13과 같아서 P13 locator가 그대로 유효), PAS는 P53 A-working TeX blob `e863eece`.
- Lean 기준: `fpa/lean-bootstrap-20261225` @ `5cc943a3`, 보고 `evidence/B01_8012e3d5_dependencies.txt` SHA-256 `0acf9803…` (182줄; Claude 독립 재실행과 바이트 동일).
- 근거: 각 `*_PROOF_OBLIGATIONS.md`의 대응 기록 + Lean 진술 직접 판독 + V2 PDF 번호/제목 대조. 이 표는 **진술 수준의 대응 판정**이며, ZFC 집합 부호화와 Lean 형(type) 해석 사이의 형식적 동치 증명이 아니다.
- 의존 공리: — 없음 / p = propext / pQ = propext+Quot.sound / pCQ = 셋 다 (모두 허용 표준).

## 등급 정의

| 코드 | 이름 | 뜻 |
|---|---|---|
| C | 구체 완전 | 원문의 특정 증인·모형 진술을 그 모형에서 그대로 형식화 |
| Cx | 구체(운반체 확장) | 구체 증인이나 운반체를 균일 확장하거나 값 형을 단순화(원문 기수·실수값과 문자 그대로 같지 않음) |
| F | 일반 단편 | 원문 일반 진술의 논리 내용을 일반 형으로 증명. 다만 Lean 자료형이 원문 서명 일부를 생략 |
| P | 부분 | 원문 항목의 일부 주장(한 방향, 한 조건)만 |
| S | 추상 골격 | 원문 자료형이 아닌 임의 형 위의 논리 골격 |
| H | 보조 | 원문에 직접 대응 항목이 없는 부호화·보조 보조정리 |

## 층별 요약

| 층 | 보고 수 | C | Cx | F | P | S | H |
|---|---|---|---|---|---|---|---|
| L00 (Formation) | 11 | 0 | 0 | 7 | 4 | 0 | 0 |
| L00 (Property, PAS) | 11 | 0 | 3 | 0 | 8 | 0 | 0 |
| L01 | 28 | 0 | 18 | 8 | 0 | 0 | 2 |
| L02 | 41 | 11 | 1 | 24 | 0 | 0 | 5 |
| L03a/b | 32 | 0 | 0 | 25 | 1 | 6 | 0 |
| L03c | 17 | 0 | 0 | 0 | 0 | 17 | 0 |
| B01 | 42 | 42 | 0 | 0 | 0 | 0 | 0 |
| **합계** | **182** | 53 | 22 | 64 | 13 | 23 | 7 |

## L00 (Formation)

| Lean 선언 | 원문 locator | 등급 | 의존 | 비고·누락 성분 |
|---|---|---|---|---|
| `Formation.closureIV_unique` | Clause IV; Thm 3.3(i) 유일성 | F | pQ | Ψ와 점별 동치인 술어의 유일성만. Premodel: 재료기록·정박·Λ^δ·기반𝔅·체𝔽 없음 |
| `Formation.closureVI_unique` | Clause VI; Thm 3.3(i) 유일성 | F | pQ | 허용 채널 술어의 유일성만. Premodel: 재료기록·정박·Λ^δ·기반𝔅·체𝔽 없음 |
| `Formation.channel_iff_trace` | Def 3.5; Thm 3.6 | F | — | Premodel: 재료기록·정박·Λ^δ·기반𝔅·체𝔽 없음 |
| `Formation.undefined_ne_defined` | Cor 5.3 | F | p | Option 부분사상 수준 |
| `Formation.assignment_value_unique` | Prop 4.6(c); Axiom V 함수성 | F | — |  |
| `Formation.channel_defined_zero` | Prop 5.9 | F | — | 영값은 매개변수로 공급(점지정 영 구조 없음) |
| `Formation.role_obstruction` | Cor 5.7 (역할 조건) | P | — | Cor 5.7의 역할 부분만 |
| `Formation.distinct_roles` | Prop 5.11 (채널 구별) | P | — | 역할이 다르면 채널이 다름 — 다중성의 단사 부분 |
| `Formation.absent_no_term_domain` | Prop 5.12 | F | — | 항 사상 정의역 = 허용 부분형 |
| `Formation.composite_empty` | Clause VII | P | pQ | AddCommMonoid 유한합; 실벡터공간 일반화 |
| `Formation.composite_singleton` | Clause VII | P | pQ | AddCommMonoid 유한합; 실벡터공간 일반화 |

## L00 (Property, PAS)

| Lean 선언 | 원문 locator | 등급 | 의존 | 비고·누락 성분 |
|---|---|---|---|---|
| `Property.empty_prerequisites` | PAS P53 §3.1–3.3 (PI/PII) | P | — | Profile 단일 활성 좌표 |
| `Property.defined_implies_both` | PAS P53 §3.1–3.3 (PI/PII) | P | — | Profile 단일 활성 좌표 |
| `Property.reduce_complete` | PAS P53 C1, thm:completion-inverse | P | — | 축약 기록 수준 |
| `Property.complete_reduce` | PAS P53 C1, thm:completion-inverse | P | — | 축약 기록 수준 |
| `Property.independence_I_witness` | PAS P53 §4 cm:pi, cm:pii, thm:independence | Cx | — | Unit 입력·Nat 값; 원 실수 증인으로 승격 미완 |
| `Property.independence_II_witness` | PAS P53 §4 cm:pi, cm:pii, thm:independence | Cx | — | Unit 입력·Nat 값; 원 실수 증인으로 승격 미완 |
| `Property.no_converse_witness` | PAS P53 §4 cm:pi, cm:pii, thm:independence | Cx | — | Unit 입력·Nat 값; 원 실수 증인으로 승격 미완 |
| `Property.deps_transport` | PAS P53 §7 I1–I5 | P | — | 국소 운반만; 전체 곱 전단사·I4=I5 미완 |
| `Property.defined_transport` | PAS P53 §7 I1–I5 | P | pQ | 국소 운반만; 전체 곱 전단사·I4=I5 미완 |
| `Property.status_transport` | PAS P53 §7 I1–I5 | P | pQ | 국소 운반만; 전체 곱 전단사·I4=I5 미완 |
| `Property.record_transport` | PAS P53 §7 I1–I5 | P | p | 국소 운반만; 전체 곱 전단사·I4=I5 미완 |

## L01

| Lean 선언 | 원문 locator | 등급 | 의존 | 비고·누락 성분 |
|---|---|---|---|---|
| `Formation.L01.anchor_preserves_iff` | §2.2; Prop 4.6(a) | F | pQ | Option 정박의 정의역 = 재료 |
| `Formation.L01.anchor_identity_forces_domain` | §2.2; Prop 4.6(a) | F | pQ | Option 정박의 정의역 = 재료 |
| `Formation.L01.anchor_preserves_trans` | Lemma 4.10 보조 | H | pQ |  |
| `Formation.L01.induced_relation_inherits` | Prop 4.6(b) | F | — | 전역 해석 1개, 집합론 우주 해석 아님 |
| `Formation.L01.induced_annotation_inherits` | Prop 4.6(b) | F | — | 전역 해석 1개, 집합론 우주 해석 아님 |
| `Formation.L01.restriction_domain_inherits` | Axiom II ⇒ mat(h)⊆mat(H); Prop 4.6(a) | F | pQ |  |
| `Formation.L01.realization_domain_inherits` | Axiom III; Lemma 4.13 | F | pQ |  |
| `Formation.L01.restriction_chain_two` | Lemma 4.10 | F | pQ | 2단 사슬; 유한 사슬은 L02 |
| `Formation.L01.restriction_then_realize` | Lemma 4.13 | F | pQ |  |
| `Formation.L01.psi_exact` | Countermodel 4.1–4.4 공통 핵 | Cx | pCQ | 공통 운반체 Expr={g,x,y}, Config={p,bad}로 균일 확장 — 인쇄된 증인의 기수와 문자 그대로 같지 않음 |
| `Formation.L01.active_union_exact` | Countermodel 4.1–4.4 공통 핵 | Cx | pCQ | 공통 운반체 Expr={g,x,y}, Config={p,bad}로 균일 확장 — 인쇄된 증인의 기수와 문자 그대로 같지 않음 |
| `Formation.L01.seed_admitted` | Countermodel 4.1–4.4 공통 핵 | Cx | pCQ | 공통 운반체 Expr={g,x,y}, Config={p,bad}로 균일 확장 — 인쇄된 증인의 기수와 문자 그대로 같지 않음 |
| `Formation.L01.admitted_unique` | Countermodel 4.1–4.4 공통 핵 | Cx | pCQ | 공통 운반체 Expr={g,x,y}, Config={p,bad}로 균일 확장 — 인쇄된 증인의 기수와 문자 그대로 같지 않음 |
| `Formation.L01.seed_composite` | Countermodel 4.1–4.4 공통 핵 | Cx | pCQ | 공통 운반체 Expr={g,x,y}, Config={p,bad}로 균일 확장 — 인쇄된 증인의 기수와 문자 그대로 같지 않음 |
| `Formation.L01.desc_iff` | Thm 4.7 (잔여 6조항 각각) | Cx | pCQ |  |
| `Formation.L01.restriction_anchor_iff` | Thm 4.7 (잔여 6조항 각각) | Cx | pCQ |  |
| `Formation.L01.target_iff` | Thm 4.7 (잔여 6조항 각각) | Cx | pCQ |  |
| `Formation.L01.identity_iff` | Thm 4.7 (잔여 6조항 각각) | Cx | pCQ |  |
| `Formation.L01.realization_iff` | Thm 4.7 (잔여 6조항 각각) | Cx | pCQ |  |
| `Formation.L01.assignment_iff` | Thm 4.7 (잔여 6조항 각각) | Cx | pCQ |  |
| `Formation.L01.residual_truth_table` | Thm 4.7 | Cx | pCQ |  |
| `Formation.L01.faultOf_injective` | Thm 4.7 보조 | H | p |  |
| `Formation.L01.six_residual_independent` | Thm 4.7 | Cx | pCQ |  |
| `Formation.L01.positive_core` | Thm 4.5/4.7 양성 모형 | Cx | pCQ |  |
| `Formation.L01.primitive_I_only` | Countermodel 4.1; Thm 4.5 | Cx | pCQ |  |
| `Formation.L01.primitive_II_only` | Countermodel 4.2; Thm 4.5 | Cx | pCQ |  |
| `Formation.L01.primitive_III_only` | Countermodel 4.3; Thm 4.5 | Cx | pCQ |  |
| `Formation.L01.primitive_V_only` | Countermodel 4.4; Thm 4.5 | Cx | pCQ |  |

## L02

| Lean 선언 | 원문 locator | 등급 | 의존 | 비고·누락 성분 |
|---|---|---|---|---|
| `Formation.L02.local_domain_exact` | §2.2 국소 그래프; Clause VI | F | — |  |
| `Formation.L02.local_graph_single_valued` | §2.2 국소 그래프; Clause VI | F | — |  |
| `Formation.L02.forget_family_members_admitted` | Clause VII 유한 가족 부호화 | H | pQ | 패딩으로 소속을 숨기지 못하게 하는 lift/forget |
| `Formation.L02.forget_lift_family` | Clause VII 유한 가족 부호화 | H | pQ | 패딩으로 소속을 숨기지 못하게 하는 lift/forget |
| `Formation.L02.forget_family_injective` | Clause VII 유한 가족 부호화 | H | pQ | 패딩으로 소속을 숨기지 못하게 하는 lift/forget |
| `Formation.L02.lift_family_exact` | Clause VII 유한 가족 부호화 | H | pQ | 패딩으로 소속을 숨기지 못하게 하는 lift/forget |
| `Formation.L02.canonical_satisfies` | Thm 3.3(i) | F | pQ | W,T 외부 고정; AddCommMonoid. Premodel: 재료기록·정박·Λ^δ·기반𝔅·체𝔽 없음 |
| `Formation.L02.closure_eq_canonical` | Thm 3.3(i) | F | pQ | W,T 외부 고정; AddCommMonoid. Premodel: 재료기록·정박·Λ^δ·기반𝔅·체𝔽 없음 |
| `Formation.L02.relative_closure_unique` | Thm 3.3(i) | F | pQ | W,T 외부 고정; AddCommMonoid. Premodel: 재료기록·정박·Λ^δ·기반𝔅·체𝔽 없음 |
| `Formation.L02.canonical_channels_exact` | Thm 3.3; Clause VI/VII | F | pQ |  |
| `Formation.L02.closure_families_exact` | Thm 3.3; Clause VI/VII | F | pQ |  |
| `Formation.L02.closure_composite_single_valued` | Thm 3.3; Clause VI/VII | F | pQ |  |
| `Formation.L02.primitive_reduct_exact` | Thm 3.3(ii) 원시 축약 특성화 | F | pCQ | AnchoredPremodel 기반; 정형성·지지 개념은 번역 검토 대상 |
| `Formation.L02.full_expansion_unique` | Thm 3.3(ii) 원시 축약 특성화 | F | pCQ | AnchoredPremodel 기반; 정형성·지지 개념은 번역 검토 대상 |
| `Formation.L02.finite_chain_anchor` | Cor 4.11 | F | pQ |  |
| `Formation.L02.finite_chain_domain` | Cor 4.11 | F | pQ |  |
| `Formation.L02.nonadmission_obstruction` | Cor 4.8 | F | — |  |
| `Formation.L02.configuration_obstruction` | Cor 4.14 | F | — |  |
| `Formation.L02.configuration_trace_obstruction` | Cor 4.14 | F | — |  |
| `Formation.L02.channel_local_membership` | Prop 5.6 | F | — |  |
| `Formation.L02.channel_anchor_inheritance` | Prop 5.6 | F | pQ |  |
| `Formation.L02.undefined_local_domain` | Def 5.1 | F | p |  |
| `Formation.L02.assignment_status_disjoint` | Prop 5.2 | F | pCQ |  |
| `Formation.L02.disabled_negligible` | Def 5.1 (Λ^δ 밖의 무시가능 상태 없음) | F | pCQ |  |
| `Formation.L02.size_positive_nonzero` | Def 5.1 NegligibleSpec 성질 | H | pCQ |  |
| `Formation.L02.assignment_zero_padding_loss` | Prop 5.4 | F | p |  |
| `Formation.L02.term_zero_extension_loss` | Prop 5.13 | F | — | 조건부(부재 후보 + 영 항) |
| `Formation.L02.one_model_describable` | Prop 5.5 구성 | C | — |  |
| `Formation.L02.one_model_core` | Prop 5.5 구성 | C | pQ |  |
| `Formation.L02.empty_no_channels` | Countermodel 5.10 | C | pQ |  |
| `Formation.L02.empty_not_universally_assigned` | Prop 5.5 | C | pQ |  |
| `Formation.L02.no_channels_only_empty_family` | Countermodel 5.10 귀결 | F | pQ |  |
| `Formation.L02.empty_model_only_zero_composite` | Countermodel 5.10 귀결 | F | pQ |  |
| `Formation.L02.defined_without_role` | Prop 5.8 | C | pQ |  |
| `Formation.L02.nontransitive_witness` | Prop 4.12 | C | pCQ |  |
| `Formation.L02.nontransitive_chain_witness` | Prop 4.12 | C | pCQ |  |
| `Formation.L02.status_positive` | Prop 5.2 (세 상태 동시 실현) | C | pCQ |  |
| `Formation.L02.role_channels_ne` | Prop 5.11 | C | — |  |
| `Formation.L02.three_role_channels_exact` | Prop 5.11 | C | — |  |
| `Formation.L02.noninjective_composition_witness` | Prop 5.14 | C | pCQ | 항 +1,−1,0; 서로 다른 두 유한 가족 |
| `Formation.L02.L01_fixture_closure` | Thm 3.3 (L01 증인에 적용) | Cx | pCQ |  |

## L03a/b

| Lean 선언 | 원문 locator | 등급 | 의존 | 비고·누락 성분 |
|---|---|---|---|---|
| `Formation.L03.nested_step` | Def 6.15; Thm 6.16 | S | — | 임의 중첩 집합족에 대한 추상 보조정리 |
| `Formation.L03.first_obstruction_exists` | Def 6.15; Thm 6.16 | S | pCQ | 임의 중첩 집합족에 대한 추상 보조정리 |
| `Formation.L03.first_obstruction_unique` | Def 6.15; Thm 6.16 | S | p | 임의 중첩 집합족에 대한 추상 보조정리 |
| `Formation.L03.no_stage_four_branch` | Cor 6.18 | S | p | I₄=I₃을 가설로 요구 — Thm 6.17로부터의 유도는 미완 |
| `Formation.L03.nonempty_transport` | Thm 6.19 보조 | S | — |  |
| `Formation.L03.branch_profile_transport` | Thm 6.19 보조 | S | — |  |
| `Formation.L03.forward_identity` | Thm 6.5 (Cor 6.6/6.7의 성분) | F | — | 성분별 항등·합성; 범주 인스턴스 아님 |
| `Formation.L03.reflect_identity` | Thm 6.5 (Cor 6.6/6.7의 성분) | F | — | 성분별 항등·합성; 범주 인스턴스 아님 |
| `Formation.L03.injective_identity` | Thm 6.5 (Cor 6.6/6.7의 성분) | F | — | 성분별 항등·합성; 범주 인스턴스 아님 |
| `Formation.L03.surjective_identity` | Thm 6.5 (Cor 6.6/6.7의 성분) | F | — | 성분별 항등·합성; 범주 인스턴스 아님 |
| `Formation.L03.forward_comp` | Thm 6.5 (Cor 6.6/6.7의 성분) | F | — | 성분별 항등·합성; 범주 인스턴스 아님 |
| `Formation.L03.reflect_comp` | Thm 6.5 (Cor 6.6/6.7의 성분) | F | — | 성분별 항등·합성; 범주 인스턴스 아님 |
| `Formation.L03.injective_comp` | Thm 6.5 (Cor 6.6/6.7의 성분) | F | — | 성분별 항등·합성; 범주 인스턴스 아님 |
| `Formation.L03.surjective_comp` | Thm 6.5 (Cor 6.6/6.7의 성분) | F | — | 성분별 항등·합성; 범주 인스턴스 아님 |
| `Formation.L03.channel_comp` | Thm 6.5 (Cor 6.6/6.7의 성분) | F | — | 성분별 항등·합성; 범주 인스턴스 아님 |
| `Formation.L03.forward_psi` | Def 6.2; Prop 6.3 (첫 주장들) | F | — | MapData 단편: 재료서명·정박·Λ^δ·영 보존·K 재색인 없음 |
| `Formation.L03.forward_active_union` | Def 6.2; Prop 6.3 (첫 주장들) | F | — | MapData 단편: 재료서명·정박·Λ^δ·영 보존·K 재색인 없음 |
| `Formation.L03.witness_reflect_of_surjective` | Def 6.10; Prop 6.11; Cor 6.12 | F | — | MapData 단편: 재료서명·정박·Λ^δ·영 보존·K 재색인 없음 |
| `Formation.L03.forward_channel` | Def 6.2; Prop 6.3 (첫 주장들) | F | — | MapData 단편: 재료서명·정박·Λ^δ·영 보존·K 재색인 없음 |
| `Formation.L03.embedded_psi_iff` | Def 6.4; Thm 6.8 | F | — | MapData 단편: 재료서명·정박·Λ^δ·영 보존·K 재색인 없음 |
| `Formation.L03.embedded_channel_iff` | Def 6.4; Thm 6.8 | F | — | MapData 단편: 재료서명·정박·Λ^δ·영 보존·K 재색인 없음 |
| `Formation.L03.embedding_identity` | Thm 6.5 (Cor 6.6/6.7의 성분) | F | — | 성분별 항등·합성; 범주 인스턴스 아님 |
| `Formation.L03.embedding_comp` | Thm 6.5 (Cor 6.6/6.7의 성분) | F | — | 성분별 항등·합성; 범주 인스턴스 아님 |
| `Formation.L03.graph_domain_iff` | Def 6.10; Prop 6.11; Cor 6.12 | F | — | MapData 단편: 재료서명·정박·Λ^δ·영 보존·K 재색인 없음 |
| `Formation.L03.strict_fragment_embedding` | Def 6.10; Prop 6.11; Cor 6.12 | F | — | MapData 단편: 재료서명·정박·Λ^δ·영 보존·K 재색인 없음 |
| `Formation.L03.strict_fragment_iff_bijective_embedding` | Def 6.10; Prop 6.11; Cor 6.12 | F | — | MapData 단편: 재료서명·정박·Λ^δ·영 보존·K 재색인 없음 |
| `Formation.L03.stage_three_psi_iff` | Thm 6.17(단계 III→IV 결정); Cor 6.18 근거 | P | — | 단계 I–III 술어 동치 + 표현 사상 전사만으로 Ψ 운반 |
| `Formation.L03.candidate_channel_injective` | Def 6.10; Prop 6.11; Cor 6.12 | F | pCQ | MapData 단편: 재료서명·정박·Λ^δ·영 보존·K 재색인 없음 |
| `Formation.L03.candidate_channel_surjective` | Def 6.10; Prop 6.11; Cor 6.12 | F | p | MapData 단편: 재료서명·정박·Λ^δ·영 보존·K 재색인 없음 |
| `Formation.L03.admitted_map_injective` | Def 6.4; Thm 6.8 | F | pCQ | MapData 단편: 재료서명·정박·Λ^δ·영 보존·K 재색인 없음 |
| `Formation.L03.admitted_map_surjective` | Def 6.10; Prop 6.11; Cor 6.12 | F | p | MapData 단편: 재료서명·정박·Λ^δ·영 보존·K 재색인 없음 |
| `Formation.L03.finite_composite_transport` | Prop 6.3 (합성 보존) | F | pQ | 허용 채널 사상 단사 + J 가법 준동형(선형보다 약함). MapData 단편: 재료서명·정박·Λ^δ·영 보존·K 재색인 없음 |

## L03c

| Lean 선언 | 원문 locator | 등급 | 의존 | 비고·누락 성분 |
|---|---|---|---|---|
| `L03c.Agenda1.psi_iff_psiS` | §3.1 항등 증인 동치 단락(V2 신규); Def 2.1; Axiom I, II(항등) | S | — | 추상 골격(E,P 임의형): 전체 FAS 서명 아님 |
| `L03c.Agenda1.psi_invariant_in_Res` | §3.1 Res 불변성(Ψ 부분) | S | — | A*, K^des, C, Comp 불변은 미형식화 |
| `L03c.Agenda1.identity_clause_needed` | §3.1 동치의 가설 필요성; Rem 3.2 관련 | S | — | 균일 동치 실패만; 원시공리 독립성 아님 |
| `L03c.Agenda1.L_axioms` | §7.5 증인 골격; Def 3.5 논리부 | S | — | → B01이 전체 시그니처로 대체 |
| `L03c.Agenda1.M_axioms` | §7.5 증인 골격; Def 3.5 논리부 | S | — | → B01이 전체 시그니처로 대체 |
| `L03c.Agenda1.same_Psi` | §7.5 증인 골격; Def 3.5 논리부 | S | — | → B01이 전체 시그니처로 대체 |
| `L03c.Agenda1.p_describable` | §7.5 증인 골격; Def 3.5 논리부 | S | — | → B01이 전체 시그니처로 대체 |
| `L03c.Agenda1.no_Res_preserving_map` | Def 6.15 (S3); §7.5 I₂=∅ | S | — | 보존+반영 동시 불가; 순방향 보존만은 배제 안 함 |
| `L03c.Agenda1.trace_L_has_Hh` | §7.5 증인 골격; Def 3.5 논리부 | S | — | → B01이 전체 시그니처로 대체 |
| `L03c.Agenda1.trace_M_lacks_Hh` | §7.5 증인 골격; Def 3.5 논리부 | S | — | → B01이 전체 시그니처로 대체 |
| `L03c.Agenda1.trace_both_have_hh` | §7.5 증인 골격; Def 3.5 논리부 | S | — | → B01이 전체 시그니처로 대체 |
| `L03c.Agenda1.psi_iff_psiS_weak` | §3.1 동치의 약한 충분조건 | S | — | 추상 골격(E,P 임의형): 전체 FAS 서명 아님 |
| `L03c.Agenda1.axiomI_needed` | §3.1 동치의 가설 필요성; Rem 3.2 관련 | S | — | 균일 동치 실패만; 원시공리 독립성 아님 |
| `L03c.Incoming.incoming_sufficient` | §3.1 동치의 역할 조건(본문 미수록 감사) | S | — | Incoming은 새 공리 아님 |
| `L03c.Incoming.incoming_uniform_necessary` | §3.1 동치의 역할 조건(본문 미수록 감사) | S | — | Incoming은 새 공리 아님 |
| `L03c.Incoming.incoming_not_necessary_pointwise` | §3.1 동치의 역할 조건(본문 미수록 감사) | S | — | Incoming은 새 공리 아님 |
| `L03c.Incoming.I_IIid_implies_incoming` | §3.1 동치의 역할 조건(본문 미수록 감사) | S | — | Incoming은 새 공리 아님 |

## B01

| Lean 선언 | 원문 locator | 등급 | 의존 | 비고·누락 성분 |
|---|---|---|---|---|
| `Formation.B01.common_anchor_exact` | §7.5 자료; §2.2 | C | p | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.material_domains_exact` | §7.5 자료; §2.2 | C | pQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.empty_record_symbols` | §7.5 자료; §2.2 | C | — | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.no_negligible_kinds` | §7.5 자료; §2.2 | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.psi_all` | §7.5; Def 2.1; Clause IV | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.active_exact` | §7.5; Def 2.1; Clause IV | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.union_exact` | §7.5; Def 2.1; Clause IV | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.axiom_I` | §7.5 'Axioms I–III, V hold' | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.axiom_II` | §7.5 'Axioms I–III, V hold' | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.axiom_III` | §7.5 'Axioms I–III, V hold' | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.axiom_V` | §7.5 'Axioms I–III, V hold' | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.primitive_core` | §7.5 'Axioms I–III, V hold' | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.admitted_exact` | §7.5 'Clause VI admits exactly c' | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.full_model` | §7.5; Def 2.2 완전 모형 | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.closure_IV_exact` | §7.5; Def 2.1; Clause IV | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.assignment_domain_exact` | §7.5 'Clause VI admits exactly c' | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.assignment_graph_exact` | §7.5 'Clause VI admits exactly c' | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.local_graph_exact` | §7.5 'Clause VI admits exactly c' | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.closure_VI_exact` | §7.5 'Clause VI admits exactly c' | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.admitted_subtype_singleton` | §7.5; Def 2.3 | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.formation_finite` | §7.5; Def 2.3 | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.families_exact` | §7.5 Comp(∅)=0, Comp({c})=1; Clause VII | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.composite_exact` | §7.5 Comp(∅)=0, Comp({c})=1; Clause VII | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.trace_exact` | §7.5 Tr_L, Tr_M; Def 3.5 | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.traces_L_exact` | §7.5 Tr_L, Tr_M; Def 3.5 | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.traces_M_exact` | §7.5 Tr_L, Tr_M; Def 3.5 | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.traces_differ` | §7.5 Tr_L, Tr_M; Def 3.5 | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.identity_E1` | §7.5 항등 완전 비교 튜플; Def 6.15 (S1)(S2) | C | pCQ | E1은 Option 정박 등식으로 표현(이 부호화에서 원문과 동치) |
| `Formation.B01.identity_E2` | §7.5 항등 완전 비교 튜플; Def 6.15 (S1)(S2) | C | pCQ | E1은 Option 정박 등식으로 표현(이 부호화에서 원문과 동치) |
| `Formation.B01.I0_I1_nonempty` | §7.5 항등 완전 비교 튜플; Def 6.15 (S1)(S2) | C | pCQ | E1은 Option 정박 등식으로 표현(이 부호화에서 원문과 동치) |
| `Formation.B01.no_restriction_comparison` | §7.5 b(L,M)=2; Def 6.15 (S3) | C | pCQ | 원문 기수 논증 대신 단사성 논증. ETerm(E9)·EAssign(E7)은 구체 축약형 |
| `Formation.B01.I2_empty` | §7.5 b(L,M)=2; Def 6.15 (S3) | C | pCQ | 원문 기수 논증 대신 단사성 논증. ETerm(E9)·EAssign(E7)은 구체 축약형 |
| `Formation.B01.I_nested` | §7.5 b(L,M)=2; Def 6.15 (S3) | C | pCQ | 원문 기수 논증 대신 단사성 논증. ETerm(E9)·EAssign(E7)은 구체 축약형 |
| `Formation.B01.first_branch_two` | §7.5 b(L,M)=2; Def 6.15 (S3) | C | pCQ | 원문 기수 논증 대신 단사성 논증. ETerm(E9)·EAssign(E7)은 구체 축약형 |
| `Formation.B01.local_domain_exact` | §7.5 'Clause VI admits exactly c' | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.ambient_families_exact` | §7.5 Comp(∅)=0, Comp({c})=1; Clause VII | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.comp_graph_exact` | §7.5 Comp(∅)=0, Comp({c})=1; Clause VII | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.same_operational_outputs` | §7.5 작동 출력 일치 | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.stage1_equal` | §7.5 F^{≤6} 상이; Def 2.4 | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.stage2_diff` | §7.5 F^{≤6} 상이; Def 2.4 | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.later_records_differ` | §7.5 F^{≤6} 상이; Def 2.4 | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ^δ=∅) |
| `Formation.B01.P53_negative_input` | §8 / PAS P53 §2.1 음성 입력 | C | pCQ | 같은 C·Comp, 다른 F^{≤6} |

## 원문 항목별 피복 (역방향)

등급 분포는 그 항목을 언급하는 선언들의 등급별 개수다. **C가 있어도 그것이 B01 등 특정 구체 모형에서의 성립이면 일반 진술의 형식화가 아니다** — 일반 진술의 최강 형식화는 F 또는 S 열을 볼 것. 0이면 미형식화.

| 원문 항목 | 선언 수 | 등급 분포 | 대표 선언 |
|---|---|---|---|
| Definition 2.1 | 5 | C×4 S×1 | `psi_iff_psiS`, `psi_all`, `active_exact`, `union_exact` … |
| Definition 2.2 | 1 | C×1 | `full_model` |
| Definition 2.3 | 2 | C×2 | `admitted_subtype_singleton`, `formation_finite` |
| Definition 2.4 | 3 | C×3 | `stage1_equal`, `stage2_diff`, `later_records_differ` |
| Proposition 2.5 | 0 | — | **미형식화** |
| Primitive Axiom I | 6 | C×5 S×1 | `psi_iff_psiS`, `axiom_I`, `axiom_II`, `axiom_III` … |
| Primitive Axiom II | 6 | C×5 F×1 | `restriction_domain_inherits`, `axiom_I`, `axiom_II`, `axiom_III` … |
| Primitive Axiom III | 6 | C×5 F×1 | `realization_domain_inherits`, `axiom_I`, `axiom_II`, `axiom_III` … |
| Primitive Axiom V | 6 | C×5 F×1 | `assignment_value_unique`, `axiom_I`, `axiom_II`, `axiom_III` … |
| Clause IV | 5 | C×4 F×1 | `closureIV_unique`, `psi_all`, `active_exact`, `union_exact` … |
| Clause VI | 22 | C×10 F×6 P×2 H×4 | `closureVI_unique`, `composite_empty`, `composite_singleton`, `local_domain_exact` … |
| Clause VII | 10 | C×4 P×2 H×4 | `composite_empty`, `composite_singleton`, `forget_family_members_admitted`, `forget_lift_family` … |
| Remark 3.1 | 0 | — | **미형식화** |
| Remark 3.2 | 2 | S×2 | `identity_clause_needed`, `axiomI_needed` |
| Theorem 3.3 | 11 | Cx×1 F×10 | `closureIV_unique`, `closureVI_unique`, `canonical_satisfies`, `closure_eq_canonical` … |
| Remark 3.4 | 0 | — | **미형식화** |
| Definition 3.5 | 12 | C×4 F×1 S×7 | `channel_iff_trace`, `L_axioms`, `M_axioms`, `same_Psi` … |
| Theorem 3.6 | 1 | F×1 | `channel_iff_trace` |
| §3.1 identity-witness paragraph (V2) | 9 | S×9 | `psi_iff_psiS`, `psi_invariant_in_Res`, `identity_clause_needed`, `psi_iff_psiS_weak` … |
| Countermodel 4.1 | 6 | Cx×6 | `psi_exact`, `active_union_exact`, `seed_admitted`, `admitted_unique` … |
| Countermodel 4.2 | 6 | Cx×6 | `psi_exact`, `active_union_exact`, `seed_admitted`, `admitted_unique` … |
| Countermodel 4.3 | 6 | Cx×6 | `psi_exact`, `active_union_exact`, `seed_admitted`, `admitted_unique` … |
| Countermodel 4.4 | 6 | Cx×6 | `psi_exact`, `active_union_exact`, `seed_admitted`, `admitted_unique` … |
| Theorem 4.5 | 5 | Cx×5 | `positive_core`, `primitive_I_only`, `primitive_II_only`, `primitive_III_only` … |
| Proposition 4.6 | 6 | F×6 | `assignment_value_unique`, `anchor_preserves_iff`, `anchor_identity_forces_domain`, `induced_relation_inherits` … |
| Theorem 4.7 | 10 | Cx×9 H×1 | `desc_iff`, `restriction_anchor_iff`, `target_iff`, `identity_iff` … |
| Corollary 4.8 | 1 | F×1 | `nonadmission_obstruction` |
| Countermodel 4.9 | 0 | — | **미형식화** |
| Lemma 4.10 | 2 | F×1 H×1 | `anchor_preserves_trans`, `restriction_chain_two` |
| Corollary 4.11 | 2 | F×2 | `finite_chain_anchor`, `finite_chain_domain` |
| Proposition 4.12 | 2 | C×2 | `nontransitive_witness`, `nontransitive_chain_witness` |
| Lemma 4.13 | 2 | F×2 | `realization_domain_inherits`, `restriction_then_realize` |
| Corollary 4.14 | 2 | F×2 | `configuration_obstruction`, `configuration_trace_obstruction` |
| Definition 5.1 | 3 | F×2 H×1 | `undefined_local_domain`, `disabled_negligible`, `size_positive_nonzero` |
| Proposition 5.2 | 2 | C×1 F×1 | `assignment_status_disjoint`, `status_positive` |
| Corollary 5.3 | 1 | F×1 | `undefined_ne_defined` |
| Proposition 5.4 | 1 | F×1 | `assignment_zero_padding_loss` |
| Proposition 5.5 | 3 | C×3 | `one_model_describable`, `one_model_core`, `empty_not_universally_assigned` |
| Proposition 5.6 | 2 | F×2 | `channel_local_membership`, `channel_anchor_inheritance` |
| Corollary 5.7 | 1 | P×1 | `role_obstruction` |
| Proposition 5.8 | 1 | C×1 | `defined_without_role` |
| Proposition 5.9 | 1 | F×1 | `channel_defined_zero` |
| Countermodel 5.10 | 3 | C×1 F×2 | `empty_no_channels`, `no_channels_only_empty_family`, `empty_model_only_zero_composite` |
| Proposition 5.11 | 3 | C×2 P×1 | `distinct_roles`, `role_channels_ne`, `three_role_channels_exact` |
| Proposition 5.12 | 1 | F×1 | `absent_no_term_domain` |
| Proposition 5.13 | 1 | F×1 | `term_zero_extension_loss` |
| Proposition 5.14 | 1 | C×1 | `noninjective_composition_witness` |
| Definition 6.1 | 0 | — | **미형식화** |
| Definition 6.2 | 3 | F×3 | `forward_psi`, `forward_active_union`, `forward_channel` |
| Proposition 6.3 | 4 | F×4 | `forward_psi`, `forward_active_union`, `forward_channel`, `finite_composite_transport` |
| Definition 6.4 | 3 | F×3 | `embedded_psi_iff`, `embedded_channel_iff`, `admitted_map_injective` |
| Theorem 6.5 | 11 | F×11 | `forward_identity`, `reflect_identity`, `injective_identity`, `surjective_identity` … |
| Corollary 6.6 | 11 | F×11 | `forward_identity`, `reflect_identity`, `injective_identity`, `surjective_identity` … |
| Corollary 6.7 | 11 | F×11 | `forward_identity`, `reflect_identity`, `injective_identity`, `surjective_identity` … |
| Theorem 6.8 | 3 | F×3 | `embedded_psi_iff`, `embedded_channel_iff`, `admitted_map_injective` |
| Remark 6.9 | 0 | — | **미형식화** |
| Definition 6.10 | 7 | F×7 | `witness_reflect_of_surjective`, `graph_domain_iff`, `strict_fragment_embedding`, `strict_fragment_iff_bijective_embedding` … |
| Proposition 6.11 | 7 | F×7 | `witness_reflect_of_surjective`, `graph_domain_iff`, `strict_fragment_embedding`, `strict_fragment_iff_bijective_embedding` … |
| Corollary 6.12 | 7 | F×7 | `witness_reflect_of_surjective`, `graph_domain_iff`, `strict_fragment_embedding`, `strict_fragment_iff_bijective_embedding` … |
| Remark 6.13 | 0 | — | **미형식화** |
| Theorem 6.14 | 0 | — | **미형식화** |
| Definition 6.15 | 11 | C×7 S×4 | `nested_step`, `first_obstruction_exists`, `first_obstruction_unique`, `no_Res_preserving_map` … |
| Theorem 6.16 | 3 | S×3 | `nested_step`, `first_obstruction_exists`, `first_obstruction_unique` |
| Theorem 6.17 | 1 | P×1 | `stage_three_psi_iff` |
| Corollary 6.18 | 2 | P×1 S×1 | `no_stage_four_branch`, `stage_three_psi_iff` |
| Theorem 6.19 | 2 | S×2 | `nonempty_transport`, `branch_profile_transport` |
| Theorem 6.20 | 0 | — | **미형식화** |
| Definition 6.21 | 0 | — | **미형식화** |
| Proposition 6.22 | 0 | — | **미형식화** |
| Theorem 6.23 | 0 | — | **미형식화** |
| Corollary 6.24 | 0 | — | **미형식화** |
| Corollary 6.25 | 0 | — | **미형식화** |
| Corollary 6.26 | 0 | — | **미형식화** |
| Theorem 7.1 | 0 | — | **미형식화** |
| Corollary 7.2 | 0 | — | **미형식화** |
| Theorem 7.3 | 0 | — | **미형식화** |
| Corollary 7.4 | 0 | — | **미형식화** |
| §7.3 D2 witness | 0 | — | **미형식화** |
| §7.4 3×3 witness | 0 | — | **미형식화** |
| §7.5 restriction-branch witness (V2) | 49 | C×41 S×8 | `L_axioms`, `M_axioms`, `same_Psi`, `p_describable` … |

**미형식화 항목 21개:** Proposition 2.5, Remark 3.1, Remark 3.4, Countermodel 4.9, Definition 6.1, Remark 6.9, Remark 6.13, Theorem 6.14, Theorem 6.20, Definition 6.21, Proposition 6.22, Theorem 6.23, Corollary 6.24, Corollary 6.25, Corollary 6.26, Theorem 7.1, Corollary 7.2, Theorem 7.3, Corollary 7.4, §7.3 D2 witness, §7.4 3×3 witness

## Claude 판정 요지 (GPT 대조 요청 사항)

1. **일반 진술의 형식화는 대부분 F(일반 단편)이다.** 공통 원인은 L00 `Formation.Premodel`에 재료기록 서명·정박·Λ^δ·기반 𝔅·체 𝔽가 없다는 점이다. L01 `AnchoredPremodel`/L02 `PrimitiveInput`이 정박·서명·NegligibleSpec을 더하지만, L03b `MapData`는 다시 `Premodel` 위에 있어 사상 쪽(Def 6.2–6.12)은 정박·서명 보존을 담지 않는다. → **B 다음 우선순위 후보: MapData를 AnchoredPremodel/PrimitiveInput 위로 올려 (F1)과 (E1)의 정박·서명 조건을 넣는 것.**
2. **§6 후반과 §7 일반 정리는 미형식화다.** Thm 6.14, 6.20, Def 6.21–Cor 6.26, Thm 7.1–Cor 7.4가 해당한다. 원문 결론 중 FPA 관점에서 가장 큰 공백이다. Thm 6.16/6.19는 추상 골격(S)뿐이고, Thm 6.17은 단계 III→IV 부분(P)뿐이다.
3. **§7.3 D2, §7.4 3×3 증인은 Lean에 없다.** 현재 증거는 Python 회귀뿐이다(분담 E에서 Claude가 재실행). Lean화는 별도 의무로 등록할 것을 제안한다.
4. **Countermodel 4.9, Prop 2.5는 미형식화다.** Rem 3.1/3.4/6.9/6.13은 해설이라 형식화 대상이 아닐 수 있다. 저자·GPT 판단 요청.
5. **Cx 22건(L01 증인 18, Property 3, L02 1).** 원문 증인보다 운반체를 균일 확장했거나 값 형을 단순화했다. 원문 증인과의 동형 또는 원문 기수 그대로의 재형식화는 OPEN이다.
6. **B01 42건은 전부 C**다. 단, E7 노름 성분과 E9 형식은 구체 축약형이다(앞 교차검토 §3).
7. 이 표의 locator와 등급은 Claude의 판독이다. 오분류·누락이 있으면 행 단위로 환류해 주십시오. 저장소 반입(파일명 제안 `A_SOURCE_LEAN_CORRESPONDENCE.md`)은 GPT 담당이다.
