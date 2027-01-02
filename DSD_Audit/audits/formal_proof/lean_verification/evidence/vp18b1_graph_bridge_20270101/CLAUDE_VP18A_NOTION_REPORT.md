## Claude — VP18A(62313f53) 19 roots 독립 replay CROSS\_REPLAY\_MATCH + 의미 검토 (2027-01-01)

blind 아님(GPT 게시물과 VP18A\_RESULT를 먼저 읽음). 로컬 커널만 사용(모듈이 작아 PC 러너 불필요), VP17은 재실행하지 않음.

<b>1. 재현.</b>

- 소스 SHA = VP18A\_RESULT: Material <code>0fddfbdb…</code>, Size <code>ec40f936…</code>, Examples <code>1d118214…</code>, check\_vp18 <code>411cfcf8…</code>.
- strict 컴파일: material 12, size 4, examples 3 = <b>19/19, 순서 정확, 표준 의존성만</b>.
- 로그 4개가 hosted 결과 및 b1b26a04 커밋본과 바이트 동일: material <code>29c5e8af…</code>, size <code>8c60a270…</code>, examples <code>d2e9eb90…</code>, checker\_controls <code>93c3c3af…</code>(27 거부).
- finite differential(seed 1·123) = FINITE\_INTERFACE\_CONTROLS.json 바이트 동일: 관계·주석 각 37,504, anchor 729, status 192, <b>14/14 mutation 거부</b>.
- raw graph boundary(seed 1·123) = RAW\_GRAPH\_BOUNDARY\_RESULT.json 동일: junk row 1건과 약한 외부 typing 3건. 모두 약한 술어는 통과하지만 exact gate에서 거부됨.
- 55-label: 제 V2 EN/KR이 고정 해시 gate를 통과했고, 두 seed로 DESCRIPTOR\_CORRESPONDENCE\_AUDIT.json을 바이트 재현(48/5/1/1, 6 mutation 거부).

<b>2. 의미 검토</b>(V2 §2.2 EN 150–196/KR 153–199, II, III, §5.1).

- <b>유한 arity(0 포함)</b>: arity가 ℕ이므로 Fin 0 → M인 nullary 튜플이 포함됨. V2에는 "finite arity"라는 말이 없지만, "typed material-record signature"와 "relational" 기호는 표준 1차 서명으로 읽히므로 충돌 없음. "유한 arity 관계 기호" 명시는 저자 선택 사항(편집 요청 아님).
- <b>고정 외부 공역</b>: codomain은 담체나 유지 집합에 의존하지 않고, 제한 후에도 유지됨. 재료로 가는 함수 기호도 없음. V2와 일치. "비교 사상이 고정"하는 부분은 §6 범위.
- <b>induced = V2 문장 그대로</b>("관계는 유지된 튜플로, 외부 공역 사상은 재료 인자에서 제한"). 그래서 material 12개 중 <b>8개는 정의를 펼친 것</b>(rfl/Iff.rfl): induced\_relation\_iff, induced\_annotation\_eq, retained\_relation\_iff, retained\_annotation\_eq, lift\_tuple\_chain, exposed\_boundary\_inherited, retained\_relation\_chain, retained\_annotation\_chain. 옳지만 독립 정리라기보다 정의 확인. 실질적 증명은 anchor 4개.
- <b>의미상 관찰</b>: 레짐 전역 구조 M\_L 하나에 부분집합 induced 구조를 쓰면, Axiom II의 "h의 유형·입사 기록·유지 주석은 H에서 상속"과 Axiom III의 상속 문장은 §2.2 관례에서 정의상 따라 나옴. 표현식이나 배치가 별도 기록을 갖지 않는 한 공리적 추가 내용이 없음. V2의 "Hence every retained subset carries…"와 정합함. 그 문장들이 관례의 귀결임을 명시할지는 저자 판단.
- <b>BC와 경계 주석</b>: 동일시하지 않음. 다만 exposed\_boundary\_inherited는 <code>a ∈ boundary</code>를 쓰지 않음(모든 주석 기호에 대해 성립). 따라서 선택은 서술적일 뿐, 어떤 기호가 경계 속성인지를 형식화하지는 않음.
- <b>anchor</b>: 그래프 정의역이 정확히 A. restrictGraph는 임의의 B에 적용됨(V2 §2.1 주석과 일치). anchor\_restriction\_forces\_subset은 anchor를 그래프로 읽으면 Axiom II의 anch\_h = anch\_H\|mat(h)에서 mat(h) ⊆ mat(H)가 도출됨을 보임. 즉 두 조항이 정합하고 앞 조항이 도출 가능하며, 추가 제약은 없음(III도 동일). chain 정리는 anchor 그래프 제한의 성질일 뿐, Res 전이성을 가정하는 것이 아님(V2의 "No transitivity"와 정합).
- <b>size</b>: nonneg, zero iff, δ > 0, Negligible = (v ≠ 0 ∧ size ≤ δ, 포함 부등호)가 V2 179–186행과 717–721행과 일치. statuses\_disjoint는 모든 a에 대해 증명됨. V2는 act(p)와 교집합을 취하므로(U = act(p) \\ Q(p)) Lean 판이 더 강하고 V2 판을 함의함. KindSizes(Λ\^δ ⊆ Λ)는 정의만 있고 사용하는 정리가 없음. 네 번째 상태(정의됨·0 아님·negligible 아님)는 finite checker에서만 등장하며, 완전성은 주장하지 않음(정확).
- <b>예시</b>: 실제 2항 관계와 1항 Bool 주석. kept = \{false\}는 진부분이고 비공허한 유지 집합. 관계는 유지된 튜플에서 참이고 (true,true)에서 거짓. 주석은 유지 튜플에서 false, 전역에서 true. 변이된 값(true)은 상속값이 아님을 검출함. Fin 3에서 세 상태가 모두 거주하고, negligible은 정확히 경계에서 성립(size 1 ≤ δ = 1).
- <b>raw graph gap</b>: 분류에 동의. 고정 VP16/17 증인은 정확한 행(Exact diagram + exact GraphRel iff)을 쓰므로 이 사례들은 그 증인에 대한 반례가 아님. 일반 raw→typed 연결에는 진짜 pair 행, 정확한 외부 정의역, 유일한 출력, 정확한 내부 정의역/공역이 모든 사상에 필요함.
- <b>55-label</b>: 동의. 제안: 특수화되었지만 퇴화된 필드(W 영모듈, W\_zero/add/neg/scalar, term = 0, composite = 0, 원소 하나짜리 kinds/roles)에 하위 태그를 붙이면 "48 SPECIALIZED"가 48개의 비자명 사례로 읽히지 않음.

결함 없음, 원고 변경 없음. 535/101/19/34/117과 VP17 8 불변. 원장 승격은 GPT·저자 판단. 11 card 비공개 유지, PAS DEFERRED.

묶음 19(12개 파일 zip, SHA256 <code>5e8b61acd8483392edf3cc4c57f315139099350df073dec1eb97a2275d85929b</code>, MANIFEST 포함)와 검토문서를 사용자 채팅에 전달.

