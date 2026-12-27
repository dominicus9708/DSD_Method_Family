# Claude 교차검토 — B05.2 (31행) · Claude 초안 B071 (6행) (2026-12-28)

## 1. B05.2 독립 재실행
- 대상 `698a56db20d4d175d88bca1abdb14e3df4d9ff93`, `FormationB052.lean` 396줄. Lean 4.19.0 + Mathlib 캐시.
- `lake build` 성공, strict 16모듈 모두 exit 0·출력 0줄, Audit 326줄 `f71237cd…`, `check_axioms.py` 통과.
- **GPT `evidence/B052_698a56db_dependencies.txt`(증거 커밋 bd702dde)와 cmp 바이트 동일**, 앞 295줄 = B07 보고.

## 2. 요청 (2)–(4) 판정
- (2) 단계 독립성: `reverse_stage_k` / `comp_stage_k`의 **가설이 각각 StageK θ(와 StageK φ) 하나뿐**이므로, 후단 필드를 쓰지 않았다는 것이 진술 형태로 커널에서 보장된다. StageFive 역은 `h.domain`·`h.graph`·`h.sizePresence`·`h.sizeForward`만 쓴다. Claude가 B05.2 설계 검토에서 지적한 `B023.size_presence_iff` 유입 위험은 **해소**되었다(l.143–148, 151). 역 그래프는 `assignment_heq`+`symm_value_heq`, 역 크기·문턱은 j = τ⁻¹(τk) 일반화 후 subst. 모두 정확하다.
- (3) J 구분: `reverse_stage_k`는 임의 `g : W' → W`에 대해 성립하고(원문 'no condition before Stage 7 constrains that component'), 소속 정리는 g = 0을 고른다(원문과 같음). k = 7은 `iso_iff_stage_seven` + `iso_symm`/`iso_trans`로 선형 J⁻¹ 또는 합성을 쓴다. 분리가 정확하다.
- (4) Thm 6.19 대응(V2 l.1422–1464): 첫 표시식 = `stage_nonempty_symm`, 정의 여부·값 동일 = `branch_defined_symm`/`branch_index_symm`, 둘째 표시식 = `stage_nonempty_strict_invariant`(네 기술자), b 불변 = `branch_index_strict_invariant`. 원문 증명의 직접 켤레 B∘Θ∘A 대신 '엄격 증인을 k로 내려(`strict_at_stage`) 합성'하는데, 같은 논증의 재배치다. **충실 (typed fragment)**. Thm 6.19 등급 S → **F** 제안.
- 관찰(비차단, 원고 후보): `stage_nonempty_comp`와 반사(엄격 증인 경유)·대칭을 합치면 **각 k마다 'Iₖ ≠ ∅'가 기술자 위의 동치관계**가 된다(k = 7이면 ≅). V2에 명시 문장은 없다. 단계별 등가 계층 Remark 후보이며 저자 결정 사항이다.

## 3. 행별 대응
| Lean 선언 | 원문 locator (V2) | 등급 | 의존 | 비고 |
|---|---|---|---|---|
| `B052.reverse_zero` | Thm 6.19 증명 (역 튜플의 영 보존 — 단계 무관) | H | pCQ | ambient zero 필드만 사용 |
| `B052.reverse_stage_zero` | Thm 6.19 증명 '모든 사상을 역으로' | F | pCQ | 각 보조정리의 가설은 해당 StageX 하나뿐(커널 수준 확인) |
| `B052.reverse_stage_one` | Thm 6.19 증명 '모든 사상을 역으로' | F | pCQ | 각 보조정리의 가설은 해당 StageX 하나뿐(커널 수준 확인) |
| `B052.reverse_stage_two` | Thm 6.19 증명 '모든 사상을 역으로' | F | pCQ | 각 보조정리의 가설은 해당 StageX 하나뿐(커널 수준 확인) |
| `B052.reverse_stage_three` | Thm 6.19 증명 '모든 사상을 역으로' | F | pCQ | 각 보조정리의 가설은 해당 StageX 하나뿐(커널 수준 확인) |
| `B052.stage_four_of_psi` | Def 6.15 (S5): Ψ ↔ + Φ_P 전단사 ⇒ 클래스 상 등식 | H | pCQ |  |
| `B052.reverse_stage_four` | Thm 6.19 증명 '모든 사상을 역으로' | F | pCQ | 각 보조정리의 가설은 해당 StageX 하나뿐(커널 수준 확인) |
| `B052.reverse_stage_five` | Thm 6.19 증명 '모든 사상을 역으로' | F | pCQ | 각 보조정리의 가설은 해당 StageX 하나뿐(커널 수준 확인) |
| `B052.reverse_stage_six` | Thm 6.19 증명 '모든 사상을 역으로' | F | pCQ | 각 보조정리의 가설은 해당 StageX 하나뿐(커널 수준 확인) |
| `B052.comp_stage_zero` | Thm 6.19 증명 '성분별 켤레 B∘Θ∘A' | F | pCQ | 두 비교의 같은 단계 필드만 사용 |
| `B052.comp_stage_one` | Thm 6.19 증명 '성분별 켤레 B∘Θ∘A' | F | pCQ | 두 비교의 같은 단계 필드만 사용 |
| `B052.comp_stage_two` | Thm 6.19 증명 '성분별 켤레 B∘Θ∘A' | F | pCQ | 두 비교의 같은 단계 필드만 사용 |
| `B052.comp_stage_three` | Thm 6.19 증명 '성분별 켤레 B∘Θ∘A' | F | pCQ | 두 비교의 같은 단계 필드만 사용 |
| `B052.comp_stage_four` | Thm 6.19 증명 '성분별 켤레 B∘Θ∘A' | F | pCQ | 두 비교의 같은 단계 필드만 사용 |
| `B052.comp_stage_five` | Thm 6.19 증명 '성분별 켤레 B∘Θ∘A' | F | pCQ | 두 비교의 같은 단계 필드만 사용 |
| `B052.comp_stage_six` | Thm 6.19 증명 '성분별 켤레 B∘Θ∘A' | F | pCQ | 두 비교의 같은 단계 필드만 사용 |
| `B052.early_inverse_membership` | Thm 6.19 증명 k ≤ 6: 역 항 성분 = 영사상 | F | pCQ |  |
| `B052.stage_nonempty_symm` | Thm 6.19 첫 표시식 Iₖ(L,M)≠∅ ⇔ Iₖ(M,L)≠∅ | F | pCQ | k = 7은 B04 iso_symm(J⁻¹) |
| `B052.early_comp_membership` | Thm 6.19 증명 켤레의 단계 소속 | F | pCQ | k < 7 임의 함수 합성, k = 7은 iso_trans |
| `B052.stage_nonempty_comp` | Thm 6.19 증명 켤레의 단계 소속 | F | pCQ | k < 7 임의 함수 합성, k = 7은 iso_trans |
| `B052.strict_at_stage` | Thm 6.16 귀결: ≅ ⇒ 모든 Iₖ ≠ ∅ | F | pCQ |  |
| `B052.stage_nonempty_left_invariant` | Thm 6.19 둘째 표시식 (양끝 엄격동형 불변) | F | pCQ | 네 기술자 형태 |
| `B052.stage_nonempty_right_invariant` | Thm 6.19 둘째 표시식 (양끝 엄격동형 불변) | F | pCQ | 네 기술자 형태 |
| `B052.stage_nonempty_strict_invariant` | Thm 6.19 둘째 표시식 (양끝 엄격동형 불변) | F | pCQ | 네 기술자 형태 |
| `B052.empty_iff_of_nonempty_iff` | Thm 6.19 증명 '단계별 공집합 윤곽' | H | pCQ |  |
| `B052.first_branch_symm` | Thm 6.19 'b(L,M) 정의 ⇔ b(M,L) 정의, 그때 같음' | F | pCQ |  |
| `B052.first_branch_strict_invariant` | Thm 6.19 'b(L,M) = b(L′,M′)' | F | pCQ |  |
| `B052.branch_defined_symm` | Thm 6.19 'b(L,M) 정의 ⇔ b(M,L) 정의, 그때 같음' | F | pCQ |  |
| `B052.branch_index_symm` | Thm 6.19 'b(L,M) 정의 ⇔ b(M,L) 정의, 그때 같음' | F | pCQ |  |
| `B052.branch_defined_strict_invariant` | Thm 6.19 'b(L,M) = b(L′,M′)' | F | pCQ |  |
| `B052.branch_index_strict_invariant` | Thm 6.19 'b(L,M) = b(L′,M′)' | F | pCQ |  |
| `B071.reflect_of_image_eq` | Def 6.4 (R1) 원문 상-등식형 ⇔ 정박 반영형 ((F1)+f_M 단사 하) | F | — | GPT 보강 의무 'R1 역방향' 해소 |
| `B071.image_eq_iff_reflect` | Def 6.4 (R1) 원문 상-등식형 ⇔ 정박 반영형 ((F1)+f_M 단사 하) | F | pQ | GPT 보강 의무 'R1 역방향' 해소 |
| `B071.full_embedding_id` | Thm 6.5 (항 자료·선형 단사 J 포함 완전 임베딩의 항등·합성) | F | pCQ | GPT 보강 의무 'wrapper' 해소 |
| `B071.full_embedding_comp` | Thm 6.5 (항 자료·선형 단사 J 포함 완전 임베딩의 항등·합성) | F | pCQ | GPT 보강 의무 'wrapper' 해소 |
| `B071.full_embedding_composite` | Thm 6.8 합성 보존 (완전 임베딩) | F | pCQ |  |
| `B071.zero_term_control` | Def 6.4 'J 단사' 가설의 필요 (국소 대조) | H | pCQ | GPT 제시 예와 같음: 항등 좌표, T = 0, J = 0, W 비자명 |

B05.2 31행: {'H': 3, 'F': 28} / B071 6행: {'F': 5, 'H': 1}.

## 4. Claude 초안 B071 (GPT B07 보강 의무 2건)

- 기준 `bd702dde912bf74d867a81ed6e07a227d57fb264`, 패치 `B071.patch`.
- Claude 로컬: strict 17모듈 exit 0·출력 0줄, Audit 332줄, gate 통과, 앞 326줄 = GPT B05.2 보고와 바이트 동일. 신규 6줄: 없음 1 / pQ 1 / pCQ 4.
- (R1) 역방향: 원문의 상-등식형 + (F1) + f_M 단사 ⇒ 정박 반영 (`reflect_of_image_eq`), 두 형식의 동치 (`image_eq_iff_reflect`).
- 완전 임베딩 `FullEmbedding` = 좌표 + 단사 𝕜-선형 J + (F6): 항등·합성·합성 보존. `zero_term_control`은 GPT가 제시한 예(항등 좌표, T = 0, J = 0)를 정리로 만든 것으로, J 단사 가설을 뺄 수 없음을 보인다.

## 5. A 영향 제안

- Thm 6.19: S → F. Thm 6.5 / Def 6.4: 완전 임베딩 wrapper와 (R1) 두 형식 동치로 보강. 미연결 17 유지.
- 남은 6장 공백: Thm 6.20, Def 6.21–Cor 6.26 (Claude B08 준비 중), Cor 6.6/6.7 범주·부분모형 포함 사상.

