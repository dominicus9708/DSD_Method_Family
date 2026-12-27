# Claude Lean 초안 B07 대응 원장 (2026-12-28)

상태: CLAUDE_LOCAL_STRICT_PASS / GPT_CI_PENDING. 저장소 push 없음.

- 기준: `fpa/lean-bootstrap-20261225` @ `4fd250e95bb81b2151196090604c6022da6ebf8d`. 패치 `B07.patch`.
- Claude 로컬: `lake build` 성공, 워크플로 strict 15모듈(기존 14 + B07) 모두 exit 0·출력 0줄. Audit 295줄, `check_axioms.py`: `295 registered theorem reports; allowed standard dependencies only.` 앞 265줄 = GPT `B03_B04_B06_c93a6245_dependencies.txt`(67e2d71f…)와 바이트 동일. 신규 30줄: 없음 4 / Q 2 / Classical.choice+Quot.sound 1 / 표준 3종 23.

| Lean 선언 | 원문 locator (V2) | 등급 | 의존 | 비고 |
|---|---|---|---|---|
| `B07.channel_id` | Thm 6.5 (Φ̂ 항등·합성 공식) | F | — |  |
| `B07.channel_comp` | Thm 6.5 (Φ̂ 항등·합성 공식) | F | — |  |
| `B07.injective_id` | Thm 6.5 (임베딩 단사성의 항등·합성) | H | — |  |
| `B07.injective_comp` | Thm 6.5 (임베딩 단사성의 항등·합성) | H | — |  |
| `B07.channel_injective` | Thm 6.8 증명 '성분 단사 ⇒ 유도 채널 사상 단사' | F | pCQ | 종속 섬유: 종류 등식 후 값 단사 |
| `B07.ofReindex_channel` | Prop 6.11 보조 (Reindex ↔ 성분별 전단사 종속 사상) | H | Q | Equiv.ofBijective, cast 없음 |
| `B07.ofReindex_bijective` | Prop 6.11 보조 (Reindex ↔ 성분별 전단사 종속 사상) | H | Q | Equiv.ofBijective, cast 없음 |
| `B07.toReindex_channel` | Prop 6.11 보조 (Reindex ↔ 성분별 전단사 종속 사상) | H | CQ | Equiv.ofBijective, cast 없음 |
| `B07.forward_expr_material` | Def 6.2 (F1) 재료·활성 상 포함 | F | pCQ |  |
| `B07.forward_active` | Def 6.2 (F1) 재료·활성 상 포함 | F | pCQ |  |
| `B07.forward_psi` | Prop 6.3 (Ψ 보존, f_M[A*] ⊆ A*) | F | pCQ |  |
| `B07.forward_active_union` | Prop 6.3 (Ψ 보존, f_M[A*] ⊆ A*) | F | pCQ |  |
| `B07.forward_admitted` | Prop 6.3 (허용 채널 보존) | F | pCQ | Ψ: (F1)–(F3), 국소 그래프: (F1)+(F4), 역할: (F5) — 문안 보완안의 형식 근거 |
| `B07.forward_composite` | Prop 6.3 (단사 시 합성 보존) | F | pCQ | J: 𝕜-선형사상(전단사 불요) |
| `B07.forward_id` | Thm 6.5 (전방 사상 항등·합성, (F1)–(F6)) | F | pCQ |  |
| `B07.forward_comp` | Thm 6.5 (전방 사상 항등·합성, (F1)–(F6)) | F | pCQ |  |
| `B07.admittedMap_comp` | Thm 6.5 (전방 사상 항등·합성, (F1)–(F6)) | F | pCQ |  |
| `B07.term_id` | Thm 6.5 (전방 사상 항등·합성, (F1)–(F6)) | F | pCQ |  |
| `B07.term_comp` | Thm 6.5 (전방 사상 항등·합성, (F1)–(F6)) | F | pCQ |  |
| `B07.embedding_expr_material` | Def 6.4 (R1) 상 위의 정확한 재료·활성 소속 | F | pCQ | 정박 반영형과 원문 (R1)의 동치 |
| `B07.embedding_active_material` | Def 6.4 (R1) 상 위의 정확한 재료·활성 소속 | F | pCQ | 정박 반영형과 원문 (R1)의 동치 |
| `B07.embedding_psi_iff` | Thm 6.8 | F | pCQ |  |
| `B07.embedding_admitted_iff` | Thm 6.8 | F | pCQ |  |
| `B07.embedding_admitted_injective` | Thm 6.8 | F | pCQ |  |
| `B07.embedding_composite` | Thm 6.8 | F | pCQ |  |
| `B07.embedding_id` | Thm 6.5 (임베딩 항등·합성) | F | pCQ | Cor 6.6/6.7은 성분 수준만 |
| `B07.embedding_comp` | Thm 6.5 (임베딩 항등·합성) | F | pCQ | Cor 6.6/6.7은 성분 수준만 |
| `B07.strict_embedding` | Prop 6.11 정방향 (엄격 ⇒ 임베딩) | F | pCQ | 교차종류·정박 포함 |
| `B07.embedding_strict` | Prop 6.11 역방향 (전단사 임베딩 ⇒ 엄격좌표) | F | pCQ | E5는 B023.assignment_domain_iff로 회복 — 원문 증명과 같음 |
| `B07.strictIso_iff_bijective_embedding` | Prop 6.11 (항 자료·E9 포함 '정확히') | F | pCQ |  |

합계 30: {'F': 25, 'H': 5}.

## A 지표 영향 (제안)

- 새 미연결 해소 없음 (17 유지). Def 6.2/6.4, Prop 6.3, Thm 6.5, Thm 6.8, **Prop 6.11**의 일반 형식화가 정박·재료서명·Λ^δ·종속 τ_Λ 포함판으로 보강됨.
- Prop 6.11: 기존 '정박판 역방향 OPEN' → 양방향 F.
- Cor 6.6/6.7: 성분별 항등·합성만 (범주 인스턴스·부분모형 포함 사상 미형식화).

## 한계

- 공통 S·Sig·같은 우주 형 해석 단편. 𝕜 ↔ 𝔽 동일시, 기반 전체 동일성, ZFC OPEN.
- Def 6.4의 '재료기록 사상이 임베딩'은 관계 반영 + 주석 공역 고정 + f_M 단사로 표현.
- Def 6.4 '형성 부분모형'(포함 사상)과 Rem 6.9 미형식화.

