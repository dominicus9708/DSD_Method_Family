# A 추가분 — B02(11) · B023(15) 대응 (208 보고 기준)

작성: Claude, 2026-12-27. 기준 보고 `B023_4b8248af_dependencies.txt` SHA-256 `b8ca058f…`(Claude 독립 재실행과 바이트 동일). A 182행 원본은 변경하지 않는다.

| Lean 선언 | 원문 locator | 등급 | 의존 | 비고 |
|---|---|---|---|---|
| `Formation.B02.anchor_image_subset` | Def 6.2 (F1) 보조 | H | — | Option 정박 순방향 ⇒ 재료 상 ⊆ |
| `Formation.B02.anchor_image_eq` | Def 6.10 (E1) 보조 | H | pQ | 순방향+반영+전사 ⇒ 재료 상 = |
| `Formation.B02.forward_expr_material` | Def 6.2 (F1) f_M[mat_L(x)] ⊆ mat_M(f_E x) | F | pCQ | 고정 K/V. 재료서명·정박 포함 |
| `Formation.B02.forward_active_material` | Def 6.2 (F1) 활성 재료 | F | pCQ | 고정 K/V |
| `Formation.B02.forward_channel` | Prop 6.3 (허용 채널 보존) | F | pCQ | L03.forward_channel 재사용; 정박 자료는 이 결론에 쓰이지 않음 |
| `Formation.B02.strict_expr_material` | Def 6.10 (E1) Φ_M[mat]=mat | F | pCQ | 고정 K/V |
| `Formation.B02.strict_active_material` | Def 6.10 (E1) Φ_M[act]=act | F | pCQ | 고정 K/V |
| `Formation.B02.strict_record_relation` | Def 6.10 (E1) 재료기록 동형(관계) | F | pCQ | 주석은 외부 공역 고정 등식으로 별도 필드 |
| `Formation.B02.strict_size_presence` | Def 6.10 (E7) Λ^δ 소속 동치 | F | pCQ | 고정 K: τ_Λ=id |
| `Formation.B02.strict_embedded` | Prop 6.11 (strict ⇒ embedding 방향) | F | pCQ | 고정 K/V; 역방향(전단사 embedding ⇒ strict)은 정박판 미형식화 |
| `Formation.B02.strict_admitted_bijective` | Cor 6.12 (허용 채널 전단사) | F | pCQ | 고정 K/V |
| `Formation.B023.candidate_injective` | Def 6.10 Φ̂_C 단사 | F | pCQ | 종류 등식을 먼저 얻은 뒤 섬유값 단사 — 종속 섬유 처리 정확 |
| `Formation.B023.candidate_surjective` | Def 6.10 Φ̂_C 전사 | F | pQ |  |
| `Formation.B023.candidate_bijective` | Def 6.10 Φ̂_C 전단사 | F | pCQ |  |
| `Formation.B023.expr_material_image` | Def 6.10 (E1) Φ_M[mat_L(x)]=mat_M(Φ_E x) | F | pCQ | 정박 순방향+반영+Φ_M 전사로 유도(가정 아님) |
| `Formation.B023.active_iff` | Def 6.10 (E1) 활성 소속 동치 | F | pCQ |  |
| `Formation.B023.active_material_image` | Def 6.10 (E1) Φ_M[act]=act | F | pCQ |  |
| `Formation.B023.psi_iff` | Def 6.10 (E4) 귀결: 기술가능성 보존·반영 | F | pCQ | 반영에 Φ_E 전사 사용 |
| `Formation.B023.assignment_domain_iff` | Def 6.10 (E5); E5 회복 단락; Prop 6.11 증명 | F | pCQ | E6 + I_λ 전사로 E5 유도 — 원문 단락과 정확히 같은 논증 |
| `Formation.B023.size_presence_iff` | Def 6.10 (E7) 소속 동치 | F | pCQ | 노름·δ 등식은 sizeForward 필드(가정) |
| `Formation.B023.admitted_iff` | Clause VI 운반 (Cor 6.12 전제) | F | pCQ |  |
| `Formation.B023.admitted_bijective` | Def 6.10 (E9)의 '유도된 채널 전단사'; Cor 6.12 | F | pCQ |  |
| `Formation.B023.finite_family_bijective` | Clause VII 유한 가족 보조 | H | pQ |  |
| `Formation.B023.admitted_family_bijective` | Cor 6.12 (유한 가족 전단사) | F | pCQ |  |
| `Formation.B023.linear_composite_transport` | Def 6.10 (E9) ⇒ Cor 6.12 합성 보존 | F | pCQ | J: 임의 체 𝕜 위 LinearEquiv — 기반 체 𝔽와의 동일시는 자료형 밖 |
| `Formation.B023.graph_iff_without_surjectivity_not_domain` | Def 6.10 E5 회복 단락의 전사성 필요(국소 대조) | H | p | Option 값의 명제 사례; 사상 I를 변수로 두지 않음 |

합계 26: F 22 / H 4. 새로 연결되는 미형식화 항목 없음(21개 유지). 기존 F 등급 행 중 Def 6.10/Prop 6.11/Cor 6.12는 정박·재료서명·Λ^δ·종속 재색인을 포함한 더 강한 F로 보강됨.
