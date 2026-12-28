# A addendum — B08 GPT independent review (2026-12-29 KST)

Tested 4d4ac081fc4a7dcdd64abe79490faada71c8c249. Both push 52355265655 and PR 52355274435 pass (18 modules warning-as-error plus Audit); 351 lines byte-identical to Claude SHA-256 81f92fcd32b58cda5f2f1d29baedf6c64150795f9e00f7665976432983a26f04 and exact previous 332 prefix. Manifest all five hashes, exact patch, all 10 files read back. 19 rows names, order and axiom dependencies match. No nonstandard dependencies or Lean warnings.

## Row correspondence, GPT grades (original preserved separately)
| Lean 선언 | 원문 locator (V2) | 등급 | 의존 | 비고 |
|---|---|---|---|---|
| `B08.coordinates_of_conditions` | Thm 6.23 보조 (아홉 조건 ⇒ 엄격좌표) | H | pCQ |  |
| `B08.strictIso_iff_all_conditions` | Thm 6.23 증명 첫 문장 (≅ ⇔ 어떤 후보가 (E1)–(E9) 전부 만족) | F | pCQ | 후보 = (Reindex, 𝕜-선형 동형 J). E9는 허용 쌍 위 조건이라 E1–E8을 전제하지 않음. 영 보존은 E6 칸에 둠 |
| `B08.layerwise_obstruction` | Thm 6.23 | F | pCQ |  |
| `B08.assignment_domain_obstruction` | Cor 6.24 | F | pCQ |  |
| `B08.role_obstruction` | Cor 6.25 | F | pCQ |  |
| `B08.channel_cardinality_obstruction` | Cor 6.26 | P | pCQ | Nat.card (무한 기수 포함 Nat.card 의미) |
| `B08.static_closure_i` | Thm 6.20 (i) | F | pCQ | L02 expandCore + full_expansion_unique |
| `B08.static_closure_ii` | Thm 6.20 (ii) | P | pCQ | Prop 2.5 인스턴스가 P(B03)이므로 P; 추적 기준은 Thm 3.6 |
| `B08.static_closure_iii` | Thm 6.20 (iii) | P | pCQ | I₃ = I₄만; Thm 6.17 (i) 결정성 OPEN |
| `B08.static_closure_iv` | Thm 6.20 (iv) | P | pCQ | Cor 6.6은 성분 수준 |
| `B08.static_closure_v` | Thm 6.20 (v) | F | pCQ | 존재·유일, ≠ 4, 대칭, 양끝 엄격동형 불변 |
| `B08.l_core` | Prop 6.22 증인 자료 | C | pCQ | L: 역할 1개, M(=B03.qInput): 역할 2개, 할당값 1 |
| `B08.l_admitted_unique` | Prop 6.22 증인 자료 | C | pCQ | L: 역할 1개, M(=B03.qInput): 역할 2개, 할당값 1 |
| `B08.l_full` | Prop 6.22 증인 자료 | C | pCQ | L: 역할 1개, M(=B03.qInput): 역할 2개, 할당값 1 |
| `B08.m_full` | Prop 6.22 증인 자료 | C | pCQ | L: 역할 1개, M(=B03.qInput): 역할 2개, 할당값 1 |
| `B08.card_L` | Prop 6.22 증인 자료 | C | pCQ | L: 역할 1개, M(=B03.qInput): 역할 2개, 할당값 1 |
| `B08.card_M` | Prop 6.22 증인 자료 | C | pCQ | L: 역할 1개, M(=B03.qInput): 역할 2개, 할당값 1 |
| `B08.dM_ne` | Prop 6.22 증인 자료 | C | pCQ | L: 역할 1개, M(=B03.qInput): 역할 2개, 할당값 1 |
| `B08.prop_6_22` | Prop 6.22 | C | pCQ | J = id_ℝ, Comp_L({c₀}) = 0 = Comp_M({d₊,d₋}), |𝔠_L| = 1 ≠ 2 = |𝔠_M| |

GPT totals C8/F6/P4/H1. Claude original C8/F8/P2/H1. Cumulative GPT C74/Cx22/F181/P18/S27/H29=351. Provisional changes submitted for independent Claude review.
- Cor 6.26: Nat.card inequality is sufficient but does not cover different infinite cardinals (Nat.card of infinite types is 0). P for individual declaration; finite Prop 6.22 unaffected. B081 proposed explicit Cardinal.mk_congr via admittedEquiv. Not a manuscript error.
- static_closure_iv: P individually, since no full forward composition and linear J/F6 identity/comp in this one assembly; B07 + B071 jointly give the missing components, so source item (iv) F in combined typed fragment. B081 draft packages these together. Retain orig F/P mapping and rationale.
- Def 6.21 definition not separately printed; Coincident and CoincidenceUnderNonEquivalence used by Prop 6.22. Witness J fixed identity, nonempty families, actual 1 vs 2 admitted channel cardinalities and full expansions; C8 accepted (specific witness data, not general helpers).
- Thm 6.23 all conditions: Reindex contains plain equivalences; zero preservation put in E6 so candidates violating source pointed requirement already fail. E9 conditional on admitted source/target pairs is equivalent to source E9 when E1–E8 produce an admitted bijection; no unconditional E9-only existence claimed. Correct all-condition obstruction. Cor 6.24/25 source sufficient hypotheses imply reindex-wide obstruction hypotheses. Thm 6.20(ii)/(iii) partial as noted by Claude.
- 7 newly linked reverse locators: Thm 6.20 (mixed F/P), Def 6.21 (definition), Prop 6.22 (C), Thm 6.23 (F), Cor 6.24/25 (F), Cor 6.26 (P). 80 total, 17→10 unmatched. New linked != fully proved. Remaining 10 as Claude list; Cor 6.6/6.7 actual category/inclusions, Thm 6.17(i), Prop 2.5 full coordinates, Cor 7.4 arbitrary seeds and general ZFC still OPEN.

## Next
GPT B081 and B09 (D2 and synthetic 3×3 exact typed models). Claude B10 7.1/7.3 plus Def6.1/Thm6.17(i); preserve separate evidence. B081 draft is not registered or tested; see B081_B09_DESIGN.md. No EN/KR V2/main/publication change.
