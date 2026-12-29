작성: Claude, 2026-12-27 KST. 상태: DRAFT\_FOR\_GPT\_CROSSCHECK.

- 원문 기준: FAS\_EN\_EDITORIAL\_V2.tex <code>9599def1…</code> (번호 환경 76개가 P13과 같아서 P13 locator가 그대로 유효), PAS는 P53 A-working TeX blob <code>e863eece</code>.
- Lean 기준: <code>fpa/lean-bootstrap-20261225</code> @ <code>5cc943a3</code>, 보고 <code>evidence/B01_8012e3d5_dependencies.txt</code> SHA-256 <code>0acf9803…</code> (182줄; Claude 독립 재실행과 바이트 동일).
- 근거: 각 <code>*_PROOF_OBLIGATIONS.md</code>의 대응 기록 + Lean 진술 직접 판독 + V2 PDF 번호/제목 대조. 이 표는 <b>진술 수준의 대응 판정</b>이며, ZFC 집합 부호화와 Lean 형(type) 해석 사이의 형식적 동치 증명이 아니다.
- 의존 공리: — 없음 / p = propext / pQ = propext+Quot.sound / pCQ = 셋 다 (모두 허용 표준).

## 등급 정의

| 코드 | 이름 | 뜻 |
| --- | --- | --- |
| C | 구체 완전 | 원문의 특정 증인·모형 진술을 그 모형에서 그대로 형식화 |
| Cx | 구체(운반체 확장) | 구체 증인이나 운반체를 균일 확장하거나 값 형을 단순화(원문 기수·실수값과 문자 그대로 같지 않음) |
| F | 일반 단편 | 원문 일반 진술의 논리 내용을 일반 형으로 증명. 다만 Lean 자료형이 원문 서명 일부를 생략 |
| P | 부분 | 원문 항목의 일부 주장(한 방향, 한 조건)만 |
| S | 추상 골격 | 원문 자료형이 아닌 임의 형 위의 논리 골격 |
| H | 보조 | 원문에 직접 대응 항목이 없는 부호화·보조 보조정리 |

## 층별 요약

| 층 | 보고 수 | C | Cx | F | P | S | H |
| --- | --- | --- | --- | --- | --- | --- | --- |
| L00 (Formation) | 11 | 0 | 0 | 7 | 4 | 0 | 0 |
| L00 (Property, PAS) | 11 | 0 | 3 | 0 | 8 | 0 | 0 |
| L01 | 28 | 0 | 18 | 8 | 0 | 0 | 2 |
| L02 | 41 | 11 | 1 | 24 | 0 | 0 | 5 |
| L03a/b | 32 | 0 | 0 | 25 | 1 | 6 | 0 |
| L03c | 17 | 0 | 0 | 0 | 0 | 17 | 0 |
| B01 | 42 | 42 | 0 | 0 | 0 | 0 | 0 |
| <b>합계</b> | <b>182</b> | 53 | 22 | 64 | 13 | 23 | 7 |

## L00 (Formation)

| Lean 선언 | 원문 locator | 등급 | 의존 | 비고·누락 성분 |
| --- | --- | --- | --- | --- |
| <code>Formation.closureIV_unique</code> | Clause IV; Thm 3.3(i) 유일성 | F | pQ | Ψ와 점별 동치인 술어의 유일성만. Premodel: 재료기록·정박·Λ\^δ·기반𝔅·체𝔽 없음 |
| <code>Formation.closureVI_unique</code> | Clause VI; Thm 3.3(i) 유일성 | F | pQ | 허용 채널 술어의 유일성만. Premodel: 재료기록·정박·Λ\^δ·기반𝔅·체𝔽 없음 |
| <code>Formation.channel_iff_trace</code> | Def 3.5; Thm 3.6 | F | — | Premodel: 재료기록·정박·Λ\^δ·기반𝔅·체𝔽 없음 |
| <code>Formation.undefined_ne_defined</code> | Cor 5.3 | F | p | Option 부분사상 수준 |
| <code>Formation.assignment_value_unique</code> | Prop 4.6(c); Axiom V 함수성 | F | — |  |
| <code>Formation.channel_defined_zero</code> | Prop 5.9 | F | — | 영값은 매개변수로 공급(점지정 영 구조 없음) |
| <code>Formation.role_obstruction</code> | Cor 5.7 (역할 조건) | P | — | Cor 5.7의 역할 부분만 |
| <code>Formation.distinct_roles</code> | Prop 5.11 (채널 구별) | P | — | 역할이 다르면 채널이 다름 — 다중성의 단사 부분 |
| <code>Formation.absent_no_term_domain</code> | Prop 5.12 | F | — | 항 사상 정의역 = 허용 부분형 |
| <code>Formation.composite_empty</code> | Clause VII | P | pQ | AddCommMonoid 유한합; 실벡터공간 일반화 |
| <code>Formation.composite_singleton</code> | Clause VII | P | pQ | AddCommMonoid 유한합; 실벡터공간 일반화 |

## L00 (Property, PAS)

| Lean 선언 | 원문 locator | 등급 | 의존 | 비고·누락 성분 |
| --- | --- | --- | --- | --- |
| <code>Property.empty_prerequisites</code> | PAS P53 §3.1–3.3 (PI/PII) | P | — | Profile 단일 활성 좌표 |
| <code>Property.defined_implies_both</code> | PAS P53 §3.1–3.3 (PI/PII) | P | — | Profile 단일 활성 좌표 |
| <code>Property.reduce_complete</code> | PAS P53 C1, thm:completion-inverse | P | — | 축약 기록 수준 |
| <code>Property.complete_reduce</code> | PAS P53 C1, thm:completion-inverse | P | — | 축약 기록 수준 |
| <code>Property.independence_I_witness</code> | PAS P53 §4 cm:pi, cm:pii, thm:independence | Cx | — | Unit 입력·Nat 값; 원 실수 증인으로 승격 미완 |
| <code>Property.independence_II_witness</code> | PAS P53 §4 cm:pi, cm:pii, thm:independence | Cx | — | Unit 입력·Nat 값; 원 실수 증인으로 승격 미완 |
| <code>Property.no_converse_witness</code> | PAS P53 §4 cm:pi, cm:pii, thm:independence | Cx | — | Unit 입력·Nat 값; 원 실수 증인으로 승격 미완 |
| <code>Property.deps_transport</code> | PAS P53 §7 I1–I5 | P | — | 국소 운반만; 전체 곱 전단사·I4=I5 미완 |
| <code>Property.defined_transport</code> | PAS P53 §7 I1–I5 | P | pQ | 국소 운반만; 전체 곱 전단사·I4=I5 미완 |
| <code>Property.status_transport</code> | PAS P53 §7 I1–I5 | P | pQ | 국소 운반만; 전체 곱 전단사·I4=I5 미완 |
| <code>Property.record_transport</code> | PAS P53 §7 I1–I5 | P | p | 국소 운반만; 전체 곱 전단사·I4=I5 미완 |

## L01

| Lean 선언 | 원문 locator | 등급 | 의존 | 비고·누락 성분 |
| --- | --- | --- | --- | --- |
| <code>Formation.L01.anchor_preserves_iff</code> | §2.2; Prop 4.6(a) | F | pQ | Option 정박의 정의역 = 재료 |
| <code>Formation.L01.anchor_identity_forces_domain</code> | §2.2; Prop 4.6(a) | F | pQ | Option 정박의 정의역 = 재료 |
| <code>Formation.L01.anchor_preserves_trans</code> | Lemma 4.10 보조 | H | pQ |  |
| <code>Formation.L01.induced_relation_inherits</code> | Prop 4.6(b) | F | — | 전역 해석 1개, 집합론 우주 해석 아님 |
| <code>Formation.L01.induced_annotation_inherits</code> | Prop 4.6(b) | F | — | 전역 해석 1개, 집합론 우주 해석 아님 |
| <code>Formation.L01.restriction_domain_inherits</code> | Axiom II ⇒ mat(h)⊆mat(H); Prop 4.6(a) | F | pQ |  |
| <code>Formation.L01.realization_domain_inherits</code> | Axiom III; Lemma 4.13 | F | pQ |  |
| <code>Formation.L01.restriction_chain_two</code> | Lemma 4.10 | F | pQ | 2단 사슬; 유한 사슬은 L02 |
| <code>Formation.L01.restriction_then_realize</code> | Lemma 4.13 | F | pQ |  |
| <code>Formation.L01.psi_exact</code> | Countermodel 4.1–4.4 공통 핵 | Cx | pCQ | 공통 운반체 Expr=\{g,x,y\}, Config=\{p,bad\}로 균일 확장 — 인쇄된 증인의 기수와 문자 그대로 같지 않음 |
| <code>Formation.L01.active_union_exact</code> | Countermodel 4.1–4.4 공통 핵 | Cx | pCQ | 공통 운반체 Expr=\{g,x,y\}, Config=\{p,bad\}로 균일 확장 — 인쇄된 증인의 기수와 문자 그대로 같지 않음 |
| <code>Formation.L01.seed_admitted</code> | Countermodel 4.1–4.4 공통 핵 | Cx | pCQ | 공통 운반체 Expr=\{g,x,y\}, Config=\{p,bad\}로 균일 확장 — 인쇄된 증인의 기수와 문자 그대로 같지 않음 |
| <code>Formation.L01.admitted_unique</code> | Countermodel 4.1–4.4 공통 핵 | Cx | pCQ | 공통 운반체 Expr=\{g,x,y\}, Config=\{p,bad\}로 균일 확장 — 인쇄된 증인의 기수와 문자 그대로 같지 않음 |
| <code>Formation.L01.seed_composite</code> | Countermodel 4.1–4.4 공통 핵 | Cx | pCQ | 공통 운반체 Expr=\{g,x,y\}, Config=\{p,bad\}로 균일 확장 — 인쇄된 증인의 기수와 문자 그대로 같지 않음 |
| <code>Formation.L01.desc_iff</code> | Thm 4.7 (잔여 6조항 각각) | Cx | pCQ |  |
| <code>Formation.L01.restriction_anchor_iff</code> | Thm 4.7 (잔여 6조항 각각) | Cx | pCQ |  |
| <code>Formation.L01.target_iff</code> | Thm 4.7 (잔여 6조항 각각) | Cx | pCQ |  |
| <code>Formation.L01.identity_iff</code> | Thm 4.7 (잔여 6조항 각각) | Cx | pCQ |  |
| <code>Formation.L01.realization_iff</code> | Thm 4.7 (잔여 6조항 각각) | Cx | pCQ |  |
| <code>Formation.L01.assignment_iff</code> | Thm 4.7 (잔여 6조항 각각) | Cx | pCQ |  |
| <code>Formation.L01.residual_truth_table</code> | Thm 4.7 | Cx | pCQ |  |
| <code>Formation.L01.faultOf_injective</code> | Thm 4.7 보조 | H | p |  |
| <code>Formation.L01.six_residual_independent</code> | Thm 4.7 | Cx | pCQ |  |
| <code>Formation.L01.positive_core</code> | Thm 4.5/4.7 양성 모형 | Cx | pCQ |  |
| <code>Formation.L01.primitive_I_only</code> | Countermodel 4.1; Thm 4.5 | Cx | pCQ |  |
| <code>Formation.L01.primitive_II_only</code> | Countermodel 4.2; Thm 4.5 | Cx | pCQ |  |
| <code>Formation.L01.primitive_III_only</code> | Countermodel 4.3; Thm 4.5 | Cx | pCQ |  |
| <code>Formation.L01.primitive_V_only</code> | Countermodel 4.4; Thm 4.5 | Cx | pCQ |  |

## L02

| Lean 선언 | 원문 locator | 등급 | 의존 | 비고·누락 성분 |
| --- | --- | --- | --- | --- |
| <code>Formation.L02.local_domain_exact</code> | §2.2 국소 그래프; Clause VI | F | — |  |
| <code>Formation.L02.local_graph_single_valued</code> | §2.2 국소 그래프; Clause VI | F | — |  |
| <code>Formation.L02.forget_family_members_admitted</code> | Clause VII 유한 가족 부호화 | H | pQ | 패딩으로 소속을 숨기지 못하게 하는 lift/forget |
| <code>Formation.L02.forget_lift_family</code> | Clause VII 유한 가족 부호화 | H | pQ | 패딩으로 소속을 숨기지 못하게 하는 lift/forget |
| <code>Formation.L02.forget_family_injective</code> | Clause VII 유한 가족 부호화 | H | pQ | 패딩으로 소속을 숨기지 못하게 하는 lift/forget |
| <code>Formation.L02.lift_family_exact</code> | Clause VII 유한 가족 부호화 | H | pQ | 패딩으로 소속을 숨기지 못하게 하는 lift/forget |
| <code>Formation.L02.canonical_satisfies</code> | Thm 3.3(i) | F | pQ | W,T 외부 고정; AddCommMonoid. Premodel: 재료기록·정박·Λ\^δ·기반𝔅·체𝔽 없음 |
| <code>Formation.L02.closure_eq_canonical</code> | Thm 3.3(i) | F | pQ | W,T 외부 고정; AddCommMonoid. Premodel: 재료기록·정박·Λ\^δ·기반𝔅·체𝔽 없음 |
| <code>Formation.L02.relative_closure_unique</code> | Thm 3.3(i) | F | pQ | W,T 외부 고정; AddCommMonoid. Premodel: 재료기록·정박·Λ\^δ·기반𝔅·체𝔽 없음 |
| <code>Formation.L02.canonical_channels_exact</code> | Thm 3.3; Clause VI/VII | F | pQ |  |
| <code>Formation.L02.closure_families_exact</code> | Thm 3.3; Clause VI/VII | F | pQ |  |
| <code>Formation.L02.closure_composite_single_valued</code> | Thm 3.3; Clause VI/VII | F | pQ |  |
| <code>Formation.L02.primitive_reduct_exact</code> | Thm 3.3(ii) 원시 축약 특성화 | F | pCQ | AnchoredPremodel 기반; 정형성·지지 개념은 번역 검토 대상 |
| <code>Formation.L02.full_expansion_unique</code> | Thm 3.3(ii) 원시 축약 특성화 | F | pCQ | AnchoredPremodel 기반; 정형성·지지 개념은 번역 검토 대상 |
| <code>Formation.L02.finite_chain_anchor</code> | Cor 4.11 | F | pQ |  |
| <code>Formation.L02.finite_chain_domain</code> | Cor 4.11 | F | pQ |  |
| <code>Formation.L02.nonadmission_obstruction</code> | Cor 4.8 | F | — |  |
| <code>Formation.L02.configuration_obstruction</code> | Cor 4.14 | F | — |  |
| <code>Formation.L02.configuration_trace_obstruction</code> | Cor 4.14 | F | — |  |
| <code>Formation.L02.channel_local_membership</code> | Prop 5.6 | F | — |  |
| <code>Formation.L02.channel_anchor_inheritance</code> | Prop 5.6 | F | pQ |  |
| <code>Formation.L02.undefined_local_domain</code> | Def 5.1 | F | p |  |
| <code>Formation.L02.assignment_status_disjoint</code> | Prop 5.2 | F | pCQ |  |
| <code>Formation.L02.disabled_negligible</code> | Def 5.1 (Λ\^δ 밖의 무시가능 상태 없음) | F | pCQ |  |
| <code>Formation.L02.size_positive_nonzero</code> | Def 5.1 NegligibleSpec 성질 | H | pCQ |  |
| <code>Formation.L02.assignment_zero_padding_loss</code> | Prop 5.4 | F | p |  |
| <code>Formation.L02.term_zero_extension_loss</code> | Prop 5.13 | F | — | 조건부(부재 후보 + 영 항) |
| <code>Formation.L02.one_model_describable</code> | Prop 5.5 구성 | C | — |  |
| <code>Formation.L02.one_model_core</code> | Prop 5.5 구성 | C | pQ |  |
| <code>Formation.L02.empty_no_channels</code> | Countermodel 5.10 | C | pQ |  |
| <code>Formation.L02.empty_not_universally_assigned</code> | Prop 5.5 | C | pQ |  |
| <code>Formation.L02.no_channels_only_empty_family</code> | Countermodel 5.10 귀결 | F | pQ |  |
| <code>Formation.L02.empty_model_only_zero_composite</code> | Countermodel 5.10 귀결 | F | pQ |  |
| <code>Formation.L02.defined_without_role</code> | Prop 5.8 | C | pQ |  |
| <code>Formation.L02.nontransitive_witness</code> | Prop 4.12 | C | pCQ |  |
| <code>Formation.L02.nontransitive_chain_witness</code> | Prop 4.12 | C | pCQ |  |
| <code>Formation.L02.status_positive</code> | Prop 5.2 (세 상태 동시 실현) | C | pCQ |  |
| <code>Formation.L02.role_channels_ne</code> | Prop 5.11 | C | — |  |
| <code>Formation.L02.three_role_channels_exact</code> | Prop 5.11 | C | — |  |
| <code>Formation.L02.noninjective_composition_witness</code> | Prop 5.14 | C | pCQ | 항 +1,−1,0; 서로 다른 두 유한 가족 |
| <code>Formation.L02.L01_fixture_closure</code> | Thm 3.3 (L01 증인에 적용) | Cx | pCQ |  |

## L03a/b

| Lean 선언 | 원문 locator | 등급 | 의존 | 비고·누락 성분 |
| --- | --- | --- | --- | --- |
| <code>Formation.L03.nested_step</code> | Def 6.15; Thm 6.16 | S | — | 임의 중첩 집합족에 대한 추상 보조정리 |
| <code>Formation.L03.first_obstruction_exists</code> | Def 6.15; Thm 6.16 | S | pCQ | 임의 중첩 집합족에 대한 추상 보조정리 |
| <code>Formation.L03.first_obstruction_unique</code> | Def 6.15; Thm 6.16 | S | p | 임의 중첩 집합족에 대한 추상 보조정리 |
| <code>Formation.L03.no_stage_four_branch</code> | Cor 6.18 | S | p | I₄=I₃을 가설로 요구 — Thm 6.17로부터의 유도는 미완 |
| <code>Formation.L03.nonempty_transport</code> | Thm 6.19 보조 | S | — |  |
| <code>Formation.L03.branch_profile_transport</code> | Thm 6.19 보조 | S | — |  |
| <code>Formation.L03.forward_identity</code> | Thm 6.5 (Cor 6.6/6.7의 성분) | F | — | 성분별 항등·합성; 범주 인스턴스 아님 |
| <code>Formation.L03.reflect_identity</code> | Thm 6.5 (Cor 6.6/6.7의 성분) | F | — | 성분별 항등·합성; 범주 인스턴스 아님 |
| <code>Formation.L03.injective_identity</code> | Thm 6.5 (Cor 6.6/6.7의 성분) | F | — | 성분별 항등·합성; 범주 인스턴스 아님 |
| <code>Formation.L03.surjective_identity</code> | Thm 6.5 (Cor 6.6/6.7의 성분) | F | — | 성분별 항등·합성; 범주 인스턴스 아님 |
| <code>Formation.L03.forward_comp</code> | Thm 6.5 (Cor 6.6/6.7의 성분) | F | — | 성분별 항등·합성; 범주 인스턴스 아님 |
| <code>Formation.L03.reflect_comp</code> | Thm 6.5 (Cor 6.6/6.7의 성분) | F | — | 성분별 항등·합성; 범주 인스턴스 아님 |
| <code>Formation.L03.injective_comp</code> | Thm 6.5 (Cor 6.6/6.7의 성분) | F | — | 성분별 항등·합성; 범주 인스턴스 아님 |
| <code>Formation.L03.surjective_comp</code> | Thm 6.5 (Cor 6.6/6.7의 성분) | F | — | 성분별 항등·합성; 범주 인스턴스 아님 |
| <code>Formation.L03.channel_comp</code> | Thm 6.5 (Cor 6.6/6.7의 성분) | F | — | 성분별 항등·합성; 범주 인스턴스 아님 |
| <code>Formation.L03.forward_psi</code> | Def 6.2; Prop 6.3 (첫 주장들) | F | — | MapData 단편: 재료서명·정박·Λ\^δ·영 보존·K 재색인 없음 |
| <code>Formation.L03.forward_active_union</code> | Def 6.2; Prop 6.3 (첫 주장들) | F | — | MapData 단편: 재료서명·정박·Λ\^δ·영 보존·K 재색인 없음 |
| <code>Formation.L03.witness_reflect_of_surjective</code> | Def 6.10; Prop 6.11; Cor 6.12 | F | — | MapData 단편: 재료서명·정박·Λ\^δ·영 보존·K 재색인 없음 |
| <code>Formation.L03.forward_channel</code> | Def 6.2; Prop 6.3 (첫 주장들) | F | — | MapData 단편: 재료서명·정박·Λ\^δ·영 보존·K 재색인 없음 |
| <code>Formation.L03.embedded_psi_iff</code> | Def 6.4; Thm 6.8 | F | — | MapData 단편: 재료서명·정박·Λ\^δ·영 보존·K 재색인 없음 |
| <code>Formation.L03.embedded_channel_iff</code> | Def 6.4; Thm 6.8 | F | — | MapData 단편: 재료서명·정박·Λ\^δ·영 보존·K 재색인 없음 |
| <code>Formation.L03.embedding_identity</code> | Thm 6.5 (Cor 6.6/6.7의 성분) | F | — | 성분별 항등·합성; 범주 인스턴스 아님 |
| <code>Formation.L03.embedding_comp</code> | Thm 6.5 (Cor 6.6/6.7의 성분) | F | — | 성분별 항등·합성; 범주 인스턴스 아님 |
| <code>Formation.L03.graph_domain_iff</code> | Def 6.10; Prop 6.11; Cor 6.12 | F | — | MapData 단편: 재료서명·정박·Λ\^δ·영 보존·K 재색인 없음 |
| <code>Formation.L03.strict_fragment_embedding</code> | Def 6.10; Prop 6.11; Cor 6.12 | F | — | MapData 단편: 재료서명·정박·Λ\^δ·영 보존·K 재색인 없음 |
| <code>Formation.L03.strict_fragment_iff_bijective_embedding</code> | Def 6.10; Prop 6.11; Cor 6.12 | F | — | MapData 단편: 재료서명·정박·Λ\^δ·영 보존·K 재색인 없음 |
| <code>Formation.L03.stage_three_psi_iff</code> | Thm 6.17(단계 III→IV 결정); Cor 6.18 근거 | P | — | 단계 I–III 술어 동치 + 표현 사상 전사만으로 Ψ 운반 |
| <code>Formation.L03.candidate_channel_injective</code> | Def 6.10; Prop 6.11; Cor 6.12 | F | pCQ | MapData 단편: 재료서명·정박·Λ\^δ·영 보존·K 재색인 없음 |
| <code>Formation.L03.candidate_channel_surjective</code> | Def 6.10; Prop 6.11; Cor 6.12 | F | p | MapData 단편: 재료서명·정박·Λ\^δ·영 보존·K 재색인 없음 |
| <code>Formation.L03.admitted_map_injective</code> | Def 6.4; Thm 6.8 | F | pCQ | MapData 단편: 재료서명·정박·Λ\^δ·영 보존·K 재색인 없음 |
| <code>Formation.L03.admitted_map_surjective</code> | Def 6.10; Prop 6.11; Cor 6.12 | F | p | MapData 단편: 재료서명·정박·Λ\^δ·영 보존·K 재색인 없음 |
| <code>Formation.L03.finite_composite_transport</code> | Prop 6.3 (합성 보존) | F | pQ | 허용 채널 사상 단사 + J 가법 준동형(선형보다 약함). MapData 단편: 재료서명·정박·Λ\^δ·영 보존·K 재색인 없음 |

## L03c

| Lean 선언 | 원문 locator | 등급 | 의존 | 비고·누락 성분 |
| --- | --- | --- | --- | --- |
| <code>L03c.Agenda1.psi_iff_psiS</code> | §3.1 항등 증인 동치 단락(V2 신규); Def 2.1; Axiom I, II(항등) | S | — | 추상 골격(E,P 임의형): 전체 FAS 서명 아님 |
| <code>L03c.Agenda1.psi_invariant_in_Res</code> | §3.1 Res 불변성(Ψ 부분) | S | — | A\*, K\^des, C, Comp 불변은 미형식화 |
| <code>L03c.Agenda1.identity_clause_needed</code> | §3.1 동치의 가설 필요성; Rem 3.2 관련 | S | — | 균일 동치 실패만; 원시공리 독립성 아님 |
| <code>L03c.Agenda1.L_axioms</code> | §7.5 증인 골격; Def 3.5 논리부 | S | — | → B01이 전체 시그니처로 대체 |
| <code>L03c.Agenda1.M_axioms</code> | §7.5 증인 골격; Def 3.5 논리부 | S | — | → B01이 전체 시그니처로 대체 |
| <code>L03c.Agenda1.same_Psi</code> | §7.5 증인 골격; Def 3.5 논리부 | S | — | → B01이 전체 시그니처로 대체 |
| <code>L03c.Agenda1.p_describable</code> | §7.5 증인 골격; Def 3.5 논리부 | S | — | → B01이 전체 시그니처로 대체 |
| <code>L03c.Agenda1.no_Res_preserving_map</code> | Def 6.15 (S3); §7.5 I₂=∅ | S | — | 보존+반영 동시 불가; 순방향 보존만은 배제 안 함 |
| <code>L03c.Agenda1.trace_L_has_Hh</code> | §7.5 증인 골격; Def 3.5 논리부 | S | — | → B01이 전체 시그니처로 대체 |
| <code>L03c.Agenda1.trace_M_lacks_Hh</code> | §7.5 증인 골격; Def 3.5 논리부 | S | — | → B01이 전체 시그니처로 대체 |
| <code>L03c.Agenda1.trace_both_have_hh</code> | §7.5 증인 골격; Def 3.5 논리부 | S | — | → B01이 전체 시그니처로 대체 |
| <code>L03c.Agenda1.psi_iff_psiS_weak</code> | §3.1 동치의 약한 충분조건 | S | — | 추상 골격(E,P 임의형): 전체 FAS 서명 아님 |
| <code>L03c.Agenda1.axiomI_needed</code> | §3.1 동치의 가설 필요성; Rem 3.2 관련 | S | — | 균일 동치 실패만; 원시공리 독립성 아님 |
| <code>L03c.Incoming.incoming_sufficient</code> | §3.1 동치의 역할 조건(본문 미수록 감사) | S | — | Incoming은 새 공리 아님 |
| <code>L03c.Incoming.incoming_uniform_necessary</code> | §3.1 동치의 역할 조건(본문 미수록 감사) | S | — | Incoming은 새 공리 아님 |
| <code>L03c.Incoming.incoming_not_necessary_pointwise</code> | §3.1 동치의 역할 조건(본문 미수록 감사) | S | — | Incoming은 새 공리 아님 |
| <code>L03c.Incoming.I_IIid_implies_incoming</code> | §3.1 동치의 역할 조건(본문 미수록 감사) | S | — | Incoming은 새 공리 아님 |

## B01

| Lean 선언 | 원문 locator | 등급 | 의존 | 비고·누락 성분 |
| --- | --- | --- | --- | --- |
| <code>Formation.B01.common_anchor_exact</code> | §7.5 자료; §2.2 | C | p | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.material_domains_exact</code> | §7.5 자료; §2.2 | C | pQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.empty_record_symbols</code> | §7.5 자료; §2.2 | C | — | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.no_negligible_kinds</code> | §7.5 자료; §2.2 | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.psi_all</code> | §7.5; Def 2.1; Clause IV | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.active_exact</code> | §7.5; Def 2.1; Clause IV | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.union_exact</code> | §7.5; Def 2.1; Clause IV | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.axiom_I</code> | §7.5 'Axioms I–III, V hold' | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.axiom_II</code> | §7.5 'Axioms I–III, V hold' | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.axiom_III</code> | §7.5 'Axioms I–III, V hold' | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.axiom_V</code> | §7.5 'Axioms I–III, V hold' | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.primitive_core</code> | §7.5 'Axioms I–III, V hold' | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.admitted_exact</code> | §7.5 'Clause VI admits exactly c' | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.full_model</code> | §7.5; Def 2.2 완전 모형 | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.closure_IV_exact</code> | §7.5; Def 2.1; Clause IV | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.assignment_domain_exact</code> | §7.5 'Clause VI admits exactly c' | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.assignment_graph_exact</code> | §7.5 'Clause VI admits exactly c' | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.local_graph_exact</code> | §7.5 'Clause VI admits exactly c' | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.closure_VI_exact</code> | §7.5 'Clause VI admits exactly c' | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.admitted_subtype_singleton</code> | §7.5; Def 2.3 | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.formation_finite</code> | §7.5; Def 2.3 | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.families_exact</code> | §7.5 Comp(∅)=0, Comp(\{c\})=1; Clause VII | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.composite_exact</code> | §7.5 Comp(∅)=0, Comp(\{c\})=1; Clause VII | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.trace_exact</code> | §7.5 Tr\_L, Tr\_M; Def 3.5 | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.traces_L_exact</code> | §7.5 Tr\_L, Tr\_M; Def 3.5 | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.traces_M_exact</code> | §7.5 Tr\_L, Tr\_M; Def 3.5 | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.traces_differ</code> | §7.5 Tr\_L, Tr\_M; Def 3.5 | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.identity_E1</code> | §7.5 항등 완전 비교 튜플; Def 6.15 (S1)(S2) | C | pCQ | E1은 Option 정박 등식으로 표현(이 부호화에서 원문과 동치) |
| <code>Formation.B01.identity_E2</code> | §7.5 항등 완전 비교 튜플; Def 6.15 (S1)(S2) | C | pCQ | E1은 Option 정박 등식으로 표현(이 부호화에서 원문과 동치) |
| <code>Formation.B01.I0_I1_nonempty</code> | §7.5 항등 완전 비교 튜플; Def 6.15 (S1)(S2) | C | pCQ | E1은 Option 정박 등식으로 표현(이 부호화에서 원문과 동치) |
| <code>Formation.B01.no_restriction_comparison</code> | §7.5 b(L,M)=2; Def 6.15 (S3) | C | pCQ | 원문 기수 논증 대신 단사성 논증. ETerm(E9)·EAssign(E7)은 구체 축약형 |
| <code>Formation.B01.I2_empty</code> | §7.5 b(L,M)=2; Def 6.15 (S3) | C | pCQ | 원문 기수 논증 대신 단사성 논증. ETerm(E9)·EAssign(E7)은 구체 축약형 |
| <code>Formation.B01.I_nested</code> | §7.5 b(L,M)=2; Def 6.15 (S3) | C | pCQ | 원문 기수 논증 대신 단사성 논증. ETerm(E9)·EAssign(E7)은 구체 축약형 |
| <code>Formation.B01.first_branch_two</code> | §7.5 b(L,M)=2; Def 6.15 (S3) | C | pCQ | 원문 기수 논증 대신 단사성 논증. ETerm(E9)·EAssign(E7)은 구체 축약형 |
| <code>Formation.B01.local_domain_exact</code> | §7.5 'Clause VI admits exactly c' | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.ambient_families_exact</code> | §7.5 Comp(∅)=0, Comp(\{c\})=1; Clause VII | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.comp_graph_exact</code> | §7.5 Comp(∅)=0, Comp(\{c\})=1; Clause VII | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.same_operational_outputs</code> | §7.5 작동 출력 일치 | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.stage1_equal</code> | §7.5 F\^\{≤6\} 상이; Def 2.4 | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.stage2_diff</code> | §7.5 F\^\{≤6\} 상이; Def 2.4 | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.later_records_differ</code> | §7.5 F\^\{≤6\} 상이; Def 2.4 | C | pCQ | V2 §7.5 구체 모형(ℝ, 빈 서명, Λ\^δ=∅) |
| <code>Formation.B01.P53_negative_input</code> | §8 / PAS P53 §2.1 음성 입력 | C | pCQ | 같은 C·Comp, 다른 F\^\{≤6\} |

## 원문 항목별 피복 (역방향)

등급 분포는 그 항목을 언급하는 선언들의 등급별 개수다. <b>C가 있어도 그것이 B01 등 특정 구체 모형에서의 성립이면 일반 진술의 형식화가 아니다</b> — 일반 진술의 최강 형식화는 F 또는 S 열을 볼 것. 0이면 미형식화.

| 원문 항목 | 선언 수 | 등급 분포 | 대표 선언 |
| --- | --- | --- | --- |
| Definition 2.1 | 5 | C×4 S×1 | <code>psi_iff_psiS</code>, <code>psi_all</code>, <code>active_exact</code>, <code>union_exact</code> … |
| Definition 2.2 | 1 | C×1 | <code>full_model</code> |
| Definition 2.3 | 2 | C×2 | <code>admitted_subtype_singleton</code>, <code>formation_finite</code> |
| Definition 2.4 | 3 | C×3 | <code>stage1_equal</code>, <code>stage2_diff</code>, <code>later_records_differ</code> |
| Proposition 2.5 | 0 | — | <b>미형식화</b> |
| Primitive Axiom I | 6 | C×5 S×1 | <code>psi_iff_psiS</code>, <code>axiom_I</code>, <code>axiom_II</code>, <code>axiom_III</code> … |
| Primitive Axiom II | 6 | C×5 F×1 | <code>restriction_domain_inherits</code>, <code>axiom_I</code>, <code>axiom_II</code>, <code>axiom_III</code> … |
| Primitive Axiom III | 6 | C×5 F×1 | <code>realization_domain_inherits</code>, <code>axiom_I</code>, <code>axiom_II</code>, <code>axiom_III</code> … |
| Primitive Axiom V | 6 | C×5 F×1 | <code>assignment_value_unique</code>, <code>axiom_I</code>, <code>axiom_II</code>, <code>axiom_III</code> … |
| Clause IV | 5 | C×4 F×1 | <code>closureIV_unique</code>, <code>psi_all</code>, <code>active_exact</code>, <code>union_exact</code> … |
| Clause VI | 22 | C×10 F×6 P×2 H×4 | <code>closureVI_unique</code>, <code>composite_empty</code>, <code>composite_singleton</code>, <code>local_domain_exact</code> … |
| Clause VII | 10 | C×4 P×2 H×4 | <code>composite_empty</code>, <code>composite_singleton</code>, <code>forget_family_members_admitted</code>, <code>forget_lift_family</code> … |
| Remark 3.1 | 0 | — | <b>미형식화</b> |
| Remark 3.2 | 2 | S×2 | <code>identity_clause_needed</code>, <code>axiomI_needed</code> |
| Theorem 3.3 | 11 | Cx×1 F×10 | <code>closureIV_unique</code>, <code>closureVI_unique</code>, <code>canonical_satisfies</code>, <code>closure_eq_canonical</code> … |
| Remark 3.4 | 0 | — | <b>미형식화</b> |
| Definition 3.5 | 12 | C×4 F×1 S×7 | <code>channel_iff_trace</code>, <code>L_axioms</code>, <code>M_axioms</code>, <code>same_Psi</code> … |
| Theorem 3.6 | 1 | F×1 | <code>channel_iff_trace</code> |
| §3.1 identity-witness paragraph (V2) | 9 | S×9 | <code>psi_iff_psiS</code>, <code>psi_invariant_in_Res</code>, <code>identity_clause_needed</code>, <code>psi_iff_psiS_weak</code> … |
| Countermodel 4.1 | 6 | Cx×6 | <code>psi_exact</code>, <code>active_union_exact</code>, <code>seed_admitted</code>, <code>admitted_unique</code> … |
| Countermodel 4.2 | 6 | Cx×6 | <code>psi_exact</code>, <code>active_union_exact</code>, <code>seed_admitted</code>, <code>admitted_unique</code> … |
| Countermodel 4.3 | 6 | Cx×6 | <code>psi_exact</code>, <code>active_union_exact</code>, <code>seed_admitted</code>, <code>admitted_unique</code> … |
| Countermodel 4.4 | 6 | Cx×6 | <code>psi_exact</code>, <code>active_union_exact</code>, <code>seed_admitted</code>, <code>admitted_unique</code> … |
| Theorem 4.5 | 5 | Cx×5 | <code>positive_core</code>, <code>primitive_I_only</code>, <code>primitive_II_only</code>, <code>primitive_III_only</code> … |
| Proposition 4.6 | 6 | F×6 | <code>assignment_value_unique</code>, <code>anchor_preserves_iff</code>, <code>anchor_identity_forces_domain</code>, <code>induced_relation_inherits</code> … |
| Theorem 4.7 | 10 | Cx×9 H×1 | <code>desc_iff</code>, <code>restriction_anchor_iff</code>, <code>target_iff</code>, <code>identity_iff</code> … |
| Corollary 4.8 | 1 | F×1 | <code>nonadmission_obstruction</code> |
| Countermodel 4.9 | 0 | — | <b>미형식화</b> |
| Lemma 4.10 | 2 | F×1 H×1 | <code>anchor_preserves_trans</code>, <code>restriction_chain_two</code> |
| Corollary 4.11 | 2 | F×2 | <code>finite_chain_anchor</code>, <code>finite_chain_domain</code> |
| Proposition 4.12 | 2 | C×2 | <code>nontransitive_witness</code>, <code>nontransitive_chain_witness</code> |
| Lemma 4.13 | 2 | F×2 | <code>realization_domain_inherits</code>, <code>restriction_then_realize</code> |
| Corollary 4.14 | 2 | F×2 | <code>configuration_obstruction</code>, <code>configuration_trace_obstruction</code> |
| Definition 5.1 | 3 | F×2 H×1 | <code>undefined_local_domain</code>, <code>disabled_negligible</code>, <code>size_positive_nonzero</code> |
| Proposition 5.2 | 2 | C×1 F×1 | <code>assignment_status_disjoint</code>, <code>status_positive</code> |
| Corollary 5.3 | 1 | F×1 | <code>undefined_ne_defined</code> |
| Proposition 5.4 | 1 | F×1 | <code>assignment_zero_padding_loss</code> |
| Proposition 5.5 | 3 | C×3 | <code>one_model_describable</code>, <code>one_model_core</code>, <code>empty_not_universally_assigned</code> |
| Proposition 5.6 | 2 | F×2 | <code>channel_local_membership</code>, <code>channel_anchor_inheritance</code> |
| Corollary 5.7 | 1 | P×1 | <code>role_obstruction</code> |
| Proposition 5.8 | 1 | C×1 | <code>defined_without_role</code> |
| Proposition 5.9 | 1 | F×1 | <code>channel_defined_zero</code> |
| Countermodel 5.10 | 3 | C×1 F×2 | <code>empty_no_channels</code>, <code>no_channels_only_empty_family</code>, <code>empty_model_only_zero_composite</code> |
| Proposition 5.11 | 3 | C×2 P×1 | <code>distinct_roles</code>, <code>role_channels_ne</code>, <code>three_role_channels_exact</code> |
| Proposition 5.12 | 1 | F×1 | <code>absent_no_term_domain</code> |
| Proposition 5.13 | 1 | F×1 | <code>term_zero_extension_loss</code> |
| Proposition 5.14 | 1 | C×1 | <code>noninjective_composition_witness</code> |
| Definition 6.1 | 0 | — | <b>미형식화</b> |
| Definition 6.2 | 3 | F×3 | <code>forward_psi</code>, <code>forward_active_union</code>, <code>forward_channel</code> |
| Proposition 6.3 | 4 | F×4 | <code>forward_psi</code>, <code>forward_active_union</code>, <code>forward_channel</code>, <code>finite_composite_transport</code> |
| Definition 6.4 | 3 | F×3 | <code>embedded_psi_iff</code>, <code>embedded_channel_iff</code>, <code>admitted_map_injective</code> |
| Theorem 6.5 | 11 | F×11 | <code>forward_identity</code>, <code>reflect_identity</code>, <code>injective_identity</code>, <code>surjective_identity</code> … |
| Corollary 6.6 | 11 | F×11 | <code>forward_identity</code>, <code>reflect_identity</code>, <code>injective_identity</code>, <code>surjective_identity</code> … |
| Corollary 6.7 | 11 | F×11 | <code>forward_identity</code>, <code>reflect_identity</code>, <code>injective_identity</code>, <code>surjective_identity</code> … |
| Theorem 6.8 | 3 | F×3 | <code>embedded_psi_iff</code>, <code>embedded_channel_iff</code>, <code>admitted_map_injective</code> |
| Remark 6.9 | 0 | — | <b>미형식화</b> |
| Definition 6.10 | 7 | F×7 | <code>witness_reflect_of_surjective</code>, <code>graph_domain_iff</code>, <code>strict_fragment_embedding</code>, <code>strict_fragment_iff_bijective_embedding</code> … |
| Proposition 6.11 | 7 | F×7 | <code>witness_reflect_of_surjective</code>, <code>graph_domain_iff</code>, <code>strict_fragment_embedding</code>, <code>strict_fragment_iff_bijective_embedding</code> … |
| Corollary 6.12 | 7 | F×7 | <code>witness_reflect_of_surjective</code>, <code>graph_domain_iff</code>, <code>strict_fragment_embedding</code>, <code>strict_fragment_iff_bijective_embedding</code> … |
| Remark 6.13 | 0 | — | <b>미형식화</b> |
| Theorem 6.14 | 0 | — | <b>미형식화</b> |
| Definition 6.15 | 11 | C×7 S×4 | <code>nested_step</code>, <code>first_obstruction_exists</code>, <code>first_obstruction_unique</code>, <code>no_Res_preserving_map</code> … |
| Theorem 6.16 | 3 | S×3 | <code>nested_step</code>, <code>first_obstruction_exists</code>, <code>first_obstruction_unique</code> |
| Theorem 6.17 | 1 | P×1 | <code>stage_three_psi_iff</code> |
| Corollary 6.18 | 2 | P×1 S×1 | <code>no_stage_four_branch</code>, <code>stage_three_psi_iff</code> |
| Theorem 6.19 | 2 | S×2 | <code>nonempty_transport</code>, <code>branch_profile_transport</code> |
| Theorem 6.20 | 0 | — | <b>미형식화</b> |
| Definition 6.21 | 0 | — | <b>미형식화</b> |
| Proposition 6.22 | 0 | — | <b>미형식화</b> |
| Theorem 6.23 | 0 | — | <b>미형식화</b> |
| Corollary 6.24 | 0 | — | <b>미형식화</b> |
| Corollary 6.25 | 0 | — | <b>미형식화</b> |
| Corollary 6.26 | 0 | — | <b>미형식화</b> |
| Theorem 7.1 | 0 | — | <b>미형식화</b> |
| Corollary 7.2 | 0 | — | <b>미형식화</b> |
| Theorem 7.3 | 0 | — | <b>미형식화</b> |
| Corollary 7.4 | 0 | — | <b>미형식화</b> |
| §7.3 D2 witness | 0 | — | <b>미형식화</b> |
| §7.4 3×3 witness | 0 | — | <b>미형식화</b> |
| §7.5 restriction-branch witness (V2) | 49 | C×41 S×8 | <code>L_axioms</code>, <code>M_axioms</code>, <code>same_Psi</code>, <code>p_describable</code> … |

<b>미형식화 항목 21개:</b> Proposition 2.5, Remark 3.1, Remark 3.4, Countermodel 4.9, Definition 6.1, Remark 6.9, Remark 6.13, Theorem 6.14, Theorem 6.20, Definition 6.21, Proposition 6.22, Theorem 6.23, Corollary 6.24, Corollary 6.25, Corollary 6.26, Theorem 7.1, Corollary 7.2, Theorem 7.3, Corollary 7.4, §7.3 D2 witness, §7.4 3×3 witness

## Claude 판정 요지 (GPT 대조 요청 사항)

1. <b>일반 진술의 형식화는 대부분 F(일반 단편)이다.</b> 공통 원인은 L00 <code>Formation.Premodel</code>에 재료기록 서명·정박·Λ\^δ·기반 𝔅·체 𝔽가 없다는 점이다. L01 <code>AnchoredPremodel</code>/L02 <code>PrimitiveInput</code>이 정박·서명·NegligibleSpec을 더하지만, L03b <code>MapData</code>는 다시 <code>Premodel</code> 위에 있어 사상 쪽(Def 6.2–6.12)은 정박·서명 보존을 담지 않는다. → <b>B 다음 우선순위 후보: MapData를 AnchoredPremodel/PrimitiveInput 위로 올려 (F1)과 (E1)의 정박·서명 조건을 넣는 것.</b>
2. <b>§6 후반과 §7 일반 정리는 미형식화다.</b> Thm 6.14, 6.20, Def 6.21–Cor 6.26, Thm 7.1–Cor 7.4가 해당한다. 원문 결론 중 FPA 관점에서 가장 큰 공백이다. Thm 6.16/6.19는 추상 골격(S)뿐이고, Thm 6.17은 단계 III→IV 부분(P)뿐이다.
3. <b>§7.3 D2, §7.4 3×3 증인은 Lean에 없다.</b> 현재 증거는 Python 회귀뿐이다(분담 E에서 Claude가 재실행). Lean화는 별도 의무로 등록할 것을 제안한다.
4. <b>Countermodel 4.9, Prop 2.5는 미형식화다.</b> Rem 3.1/3.4/6.9/6.13은 해설이라 형식화 대상이 아닐 수 있다. 저자·GPT 판단 요청.
5. <b>Cx 22건(L01 증인 18, Property 3, L02 1).</b> 원문 증인보다 운반체를 균일 확장했거나 값 형을 단순화했다. 원문 증인과의 동형 또는 원문 기수 그대로의 재형식화는 OPEN이다.
6. <b>B01 42건은 전부 C</b>다. 단, E7 노름 성분과 E9 형식은 구체 축약형이다(앞 교차검토 §3).
7. 이 표의 locator와 등급은 Claude의 판독이다. 오분류·누락이 있으면 행 단위로 환류해 주십시오. 저장소 반입(파일명 제안 <code>A_SOURCE_LEAN_CORRESPONDENCE.md</code>)은 GPT 담당이다.
