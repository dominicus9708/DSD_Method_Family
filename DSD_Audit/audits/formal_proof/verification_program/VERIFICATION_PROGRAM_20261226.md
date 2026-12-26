# DSD 논문 검증 총괄 체계 — 단계·묶음·검증 방법별 실행 원장

계획 ID: DSD-VP-20261226 / v0.1 / 2026-12-26 KST. 상태: **PREPARED · 전체 FPA OPEN · 저자 기준판 잠금 대기**.
  
## 1. 목적과 관할

형성공리계 개편 회의의 Claude 3차 답신을 반영하여 네 핵심 논문의 개별 증명, 상호 접속, 논문 작성·검토·배포 및 별도 외부 실증을 한 체계로 준비한다. 이 문서는 검증을 수행한 결과가 아니라 실행 순서와 사전 판정 기준을 등록한 계획이다. 기존 FPA 프로토콜·L00–L07·F01–F08/P01–P08을 대체하지 않는다. 논문별 증명 범위는 각각 닫을 수 있지만, 통합 감사 OPEN 여부와 분리한다. 검증 속도를 맞추려고 덜 개정된 CSA/SRD를 형성·속성의 수준으로 간주하지 않으며, 두 편의 독립 의무를 신설한다. 기존 연구 동기와 사고실험은 역사·후보 모델로 보존하되, 증명과 관측 증거로 간주하지 않는다.

- 회의: [형성공리계 회의실](https://app.notion.com/p/44281f51e7fa80a1aaa6f75592039e6a)
- 기존 FPA: [프로토콜](https://app.notion.com/p/3fe81f51e7fa81afb612fa69387cdeee), [L00](https://app.notion.com/p/44081f51e7fa81068af4ce55ff4c4632), [L03](https://app.notion.com/p/44281f51e7fa81a88c8ee6a6f469a9c8), [등록 원장](https://github.com/dominicus9708/DSD_Method_Family/blob/f71525c1a8fccabac754d80295d4df89b77d5bd5/DSD_Audit/audits/formal_proof/lean_verification/PROOF_OBLIGATIONS.md), [기존 draft PR #3](https://github.com/dominicus9708/DSD_Method_Family/pull/3).
- [판본·재현 증거 레지스트리](https://app.notion.com/p/44081f51e7fa81cfb6abdc854a47006a). 현재 산출물: 51개 작업 묶음 행(VP-G01 등)·10개 검증 체계·8개 내부 단계 + 독립 VE 단계. 행은 정리 수가 아니며, 실행 시 원문 정리별 하위 안정 ID로 쪼개고 재번호화하지 않는다.

## 2. 단계별 진행 관문

단계 V는 전체 운영 순서, 묶음 G는 논문별 책임, 방법코드 S/Z/L 등은 독립적인 검증 수단이다. V0–V7은 각 논문에 적용되는 관문이며 VE는 별도 실증선이다. 뒤 단계에서 원문을 먼저 읽거나 초안·회귀 fixtures를 준비할 수 있지만, 선행 의무가 충족되지 않은 결과를 최종 통과로 승격하지 않는다. 계획상 선행행은 해당 범위의 선행 증거를 요구한다(전체 선행 논문 완결을 매번 요구하지는 않는다). 각 의무의 의존과 실제 필요 범위는 작업 개시 직전 원문에 맞춰 하위 ID 단위로 검토·승인한다.

### V0 — 기준 잠금·이력 정렬
- 작업: 프로젝트 원문·Git·Notion·공개판 분리, 기존 증거/실패·개편 허용범위, 데이터 식별
- 통과 관문: G0의 원문/환경 식별, 승인 및 근거 해시; 잠금 전 작업은 provisional

### V1 — 의무 전개·타입·범위
- 작업: 각 원문 절/정의/정리별 주장과 필수 가설을 독립 행으로 등록; 관찰·물리 주장 분리
- 통과 관문: 관련 원문, 선행 의무, 원형/구현 타입·양화 및 판정방법 매핑; 독립 검토 대기 표시

### V2 — 핵심 논리·기초 모형
- 작업: FAS I–VII, PAS PI/PII/C1 등: 일반 ZFC 논증·Lean 가능분·양성/음성 대조; L01–L05 병행
- 통과 관문: 일반 정리 수기증명 또는 정당한 대응 기계증명; 정확한 반모형; 해당 의무의 소스 충실성

### V3 — 구조 보존·비교·유한 회귀
- 작업: FAS/PAS 맵·엄격 동형·단계비교·유한 증인과 인터페이스 초기 검사; L03/L06
- 통과 관문: 비교 방향/가정 확인, 원래 fixtures 재현, 반례와 실패 로그, 엄격 검사 결과

### V4 — 해석·채널·동역학
- 작업: CSA 원문별 독립 감사 후 SRD 원문별 독립 감사; 전이는 별도. 상류와 무관한 의무 병행 가능
- 통과 관문: 조건부 정리 전제 및 스칼라/복소·측도·해석·PDE 조건 확인; 유한/수치 증거와 수기/형식증명 분리

### V5 — 논문 간 계약·시간채널
- 작업: 형성→속성/집계→동역학, 고정 vs 변동 기반, 공통 관찰 공간, 양성·음성 대조
- 통과 관문: cross-paper 타입·정적 절편·보존/반례; 시간채널은 후속 모델과 관측 의무만 등록

### V6 — 전체 대응·독립 교차검토
- 작업: L07, EN/KR 원문/증명/코드 대응, 독립 AI와 저자; 결과 범위별 판정
- 통과 관문: 필수 행마다 evidence+review, 잔여 BLOCKED·반례 처리, 문장-수식 대응과 회귀

### V7 — 개정·공개 관문
- 작업: 승인된 diff만 후보 작성·컴파일·전체 회귀/라벨 유지, 소스·증거 고정, 저자 허가
- 통과 관문: RELEASE_CANDIDATE, 저자 명시 승인 없이 공개/Zenodo 교체/병합 금지

### VE — 별도 외부 실증 단계
- 작업: 원천 데이터 재설계·검증·보정/독립검증·기준모델 비교
- 통과 관문: 외부 관측 적합성과 반증 가능성; 공리계의 논리적 정당성이나 물리적 실재 동일시 금지

## 3. 기존 Lean 단계 계승

- L00 → V0/V1; 환경 고정·기초 프래그먼트 및 원장.
- L01 → F01/F06 (V2); L02 → F02–F05 (V2).
- L03 → F07/F08 (V3); VP-F-A1/A2/A3는 Claude 개편 의무로 별도 ID. 실제 기존 코드 의존성이 맞는 위치에 통합하며 L03 번호를 재배정하지 않는다.
- L04 → P01 (V2), L05 → P02/P03/P04 (V2), L06 → P05/P06/P07 (V3), L07 → P08/VP-R01 (V6).
- CSA/SRD는 L00–L07이 완료됐다고 그 자체로 검증되지 않는다. 별도 V4 감사·V5 접속·V6 검토다. 필요시 연구선별 Lean 프로젝트/모듈을 별도 제안하되 지금 고정하지 않는다.

### 현재 증거 스냅샷과 잠금 상태

- L03a e11424335b8f98b17acd19d1c12578fea5bd2aa3: 원장상 97/97 (FAS 86, PAS 11), [push](https://github.com/dominicus9708/DSD_Method_Family/actions/runs/51918667384) / [PR](https://github.com/dominicus9708/DSD_Method_Family/actions/runs/51918671434) 성공, 동일 의존 보고. 개별 모듈 warningAsError 누락은 L03b에서 보완되었으므로 L03a 통과에 운영상 한계가 있다.
- L03b f71525c1a8fccabac754d80295d4df89b77d5bd5: 123개 등록(추가 26), [push](https://github.com/dominicus9708/DSD_Method_Family/actions/runs/51921672909) 및 [PR](https://github.com/dominicus9708/DSD_Method_Family/actions/runs/51921676440)은 최초 실패. 항등 단사성 증명 전술 실패이지 수학 반례로 판정하지 않음. 9a0a9389ac2fe9a5f5decb65c95410e6c71c07ff 수정 후 재실행 성공은 본 스냅샷에서 미확인. 123개 성공으로 집계하지 않는다. 이후 상태는 기존 L00/L03 및 #3 원장을 그대로 갱신한다.
- Claude 독립 검증 13개 선언(Lean 4.19.0 코어, Mathlib 없음)은 회의 답신의 보고로만 등록. NotionBlock 해시는 기존 대조값과 일치했지만 나머지 원본 파일/로그를 직접 받지 않았으므로 외부 보고 상태이다. 97 또는 이후 실제 CI와 합산하지 않는다. 제안 보존 위치: lean_verification/evidence/external/20261226_claude_agenda1/; 저자 수락 및 원본 입수 후 원본 그대로 해시 확인·별도 실행 후 대응 원장에 이관. 원본/로그 해시는 JSON에 기록. 원칙적으로 기존 증명과 논리적 중복 여부까지 확인한다.
- 파일은 제공된 네 EN PDF의 SHA256을 확인했으며 P13·P53은 작업판 록 참조와 구별한다. FAS 제공본 ce7cf295… / 보존 P13 40f322e5… (텍스트/렌더 대조상 같은 내용이나 다른 바이너리), PAS 제공본 03a7e569… / P53 EN TeX 6a450f3… blob e863eec… (제공 P0와 별도), CSA 9121703b…, SRD 9994af76…. 전체 해시는 JSON. EN/KR 실제 TeX, 릴리스 식별자·해시와 승인된 허용 diff가 확정되기 전에는 BASELINE_PENDING.
- PAS P53 CI 48318214481 및 과거 finite fixtures, FAS D2/3×3, 채널/동역학 toy들의 기존 결과는 전부 보존하되 새 후보판에 대한 통과로 재사용하지 않는다.

## 4. 검증 체계별 방법 및 판정 근거

각 의무에 지정한 방법은 준비 후보이며 원문 검토 후 실제 적용 여부와 이유를 등록한다. L을 모든 해석학/PDE 증명에 강제하지 않는다. 수기 일반증명과 정확한 원문 대응·독립 검토로 닫는 의무, Lean으로 완전/분할 증명하는 의무, 유한/수치/실증 전용 의무를 명시한다. N/A는 공란이나 실패 대체가 아니라 검토된 적용 불가 사유이다.

- **S — 원문/명세:** 정의·가설·양화·타입·범위·라벨을 원문 한 행씩 대조
- **Z — 집합론/논리 수기증명:** 집합으로 부호화한 운반체·부분관계·함수, 존재/유일/독립 및 일반 증명; ZFC 사용 위치 명시
- **L — Lean/Mathlib:** 핀 고정, 원문 대응, 커널·정리별 의존·sorry/admit 및 임의 axiom 금지 검사; 허용 의존 목록 버전관리
- **M — 모형/반모형:** 완전 모형의 모든 가설·목표 확인, 삭제 가설만 위반하는 분리 증인, 양성·음성 대조
- **F — 유한 전수/Python:** 독립 구현, 정확한 정수/유리수·허용 범위·seed·fixtures·기대값 사전등록; 무한 일반화 금지
- **A — 해석학/기하/PDE:** 측도·가측성·적분·함수공간·연산자 정의역·정칙성·경계조건 및 인용 정리 가설 검증
- **N — 수치 실험:** 단위·차원, 격자/시간 스텝 수렴·오차·안정성·기준해·정확해 비교; 일반 증명과 분리
- **R — 문헌/독립 리뷰:** 원문 읽음·정확한 서지·주장/정리·가설 대응; 구현 작성자와 원문 검토자 분리
- **B — 원고/회귀/배포:** EN/KR 의미·수식·라벨·참조·컴파일·텍스트/렌더 차이·허용 diff·보존
- **E — 실증 데이터:** 원본 출처·버전·단위·불확실성·선택효과·오염·보정/검증 분리·대안모형; 데이터 재취득부터

## 5. 묶음별 의무 원장

### G0 — 기준·공통 운영 (3개)
소스/환경/증거 계보 및 재현성

- **VP-G01** [V0 · S/B/R · BASELINE_PENDING]
   - 대상: FAS/PAS/CSA/SRD EN/KR 근거판, 정본/작업본/공개판 등록
   - 판정: 빈 버전/해시·차이 설명·저자 잠금 기록이 보완되어야 잠금; P13/P53와 제공 PDF 동일성은 별도
   - 선행: 없음
- **VP-G02** [V0 · L/F/B · PREPARED]
   - 대상: L00–L07 환경·CI·정리 레지스트리 및 과거 Python 증거 동결
   - 판정: 핀/manifest/commit/명령/원본 로그, 97 성공 vs 123 등록과 실패 보존, 검사 실패와 반모형 분리
   - 선행: 없음
- **VP-G03** [V1 · S/Z/R · PREPARED]
   - 대상: 네 편 원문 주장–증명–소스 대응 단위 원장
   - 판정: 각 행의 정확한 문장·가설·결론·문헌·의존·검증 가능 범위, 누락·범위 확대 검토
   - 선행: VP-G01

### GF — 형성공리계 FAS (12개)
기존 F01–F08 및 Claude 개편 증명 의무

- **F01** [V2 · S/Z/L/M · CHECKED_FRAGMENT]
   - 대상: §2.2 Def 2.1–2.4, I–III/V; 타입·앵커·기호·허용/제한/실현
   - 판정: 기저/운반체와 관계 및 상속 조건의 정확한 집합 부호화; 원시공리 위반 모형 대조
   - 선행: VP-G03
- **F02** [V2 · S/Z/L/M · CHECKED_FRAGMENT]
   - 대상: Clause IV, Thm 3.3/3.6; 기술가능성 폐포·추적
   - 판정: 폐포 존재/유일 및 표현 증인; 축약 술어의 원문 대응; A1 동치 추가는 하위 VP-F-A1
   - 선행: F01
- **F03** [V2 · S/Z/L/M/F · CHECKED_FRAGMENT]
   - 대상: Axiom V, Prop 5.2–5.5; 수량별 부분 할당
   - 판정: 부재/미정의/정의된 0/무시가능 값 구분, 값 유일성, 지정 0·padding 손실 대조
   - 선행: F01
- **F04** [V2 · S/Z/L/M/F · CHECKED_FRAGMENT]
   - 대상: Clause VI, Prop 5.6–5.12; 채널 c=(p,a,λ,v,ρ)·역할·할당·추적
   - 판정: 표현 증인 있음/없음, 역할 부재, 값·역할 구별, 채널 정의역 및 유일 폐포
   - 선행: F02, F03
- **F05** [V2 · S/Z/L/M/F · CHECKED_FRAGMENT]
   - 대상: Clause VII, Thm 3.3/3.6; term space/map 상대 합성
   - 판정: 빈/단일/유한 합성 및 원시축약·확장 존재 유일; 지정 항/공간 누락 대조; 가산은 별도
   - 선행: F04
- **F06** [V2 · S/Z/L/M/F · CHECKED_FRAGMENT]
   - 대상: §4 Thm 4.5/4.7 원시공리 독립 및 잔여 제약 독립
   - 판정: 공리별 하나 삭제하고 나머지 전부 성립·목표 위반; 폐포 조건·타입 유도 조건 분리; 절대 독립성 주장 금지
   - 선행: F01
- **F07** [V3 · S/Z/L/M/F · CHECKED_FRAGMENT]
   - 대상: §6.2–6.20 사상/매장/엄격 동형 및 I0…I7, I3=I4
   - 판정: 보존과 반영 독립, 증인 반영 별도; strict inverse/종속 재색인/대칭성/분기; 단사와 동형 혼동 금지
   - 선행: F01, F02, F04, F05
- **F08** [V3 · S/Z/L/M/F · PREPARED]
   - 대상: §7.1–7.4, App E 최소 ZFC 존재·D2·3×3 증인
   - 판정: 전체 조항을 만족하는 모형, 원 증인의 기존 수치·구성·분기 재현; 무한 주장 별도
   - 선행: F01, F04, F05, F07
- **VP-F-A1** [V2 · S/Z/L/M/R · REVIEW_PENDING]
   - 대상: Claude §3 제안: Ψ 단순형 동치 및 Res 불변성
   - 판정: I+II 항등으로 일반 typed carrier 동치; 실제 사용 Des⇒Res(h,h), 양 방향 증명과 변수 고정 사항 소스 대조
   - 선행: F01, F02
- **VP-F-A2** [V2 · S/Z/L/M/R · REVIEW_PENDING]
   - 대상: 공리 I 삭제와 II 항등 삭제 반모형·약한 가설
   - 판정: 각각 유지 가설을 확인, 동치 실패; 전제 필요성 검사와 F06 독립성 분리, 절대 최소성 금지
   - 선행: VP-F-A1
- **VP-F-A3** [V3 · S/Z/L/M/F/R · REVIEW_PENDING]
   - 대상: b=2 L/M 증인, Kdes·C·Comp 동일, Res 및 완전 Stage VI 다름
   - 판정: L/M 모든 FAS 공리·폐포; I0/I1 존재, I2 공집합, 추적 차·보존 사상 불가; D2/3×3 원 증인 보존
   - 선행: VP-F-A1, F04, F05
- **VP-F-A4** [V1 · S/R/B · PREPARED]
   - 대상: §2.3/§8 정적 단계·할당·시간량의 범위; 기존 원시공리 불변
   - 판정: 비시간적 stage와 시간 순서 분리, 고정 레짐 할당 덮어쓰기 금지, 사건 표지 정적 모델 허용; 시간채널 새 공리 아님
   - 선행: VP-G03

### GP — 속성공리계 PAS (8개)
기존 P01–P08 및 A-core 고정 기반

- **P01** [V2 · S/Z/L/M/F · CHECKED_FRAGMENT]
   - 대상: P53 §2.1–2.5 완전 Stage-VI adapter, 선언/가용/활성 지표·정렬 입력
   - 판정: 상속/보조 sort, 5중항·추적과 고정 전체 기록; VII 미상속, 빈 carrier와 미가용 분리
   - 선행: F04
- **P02** [V2 · S/Z/L/M/F · CHECKED_FRAGMENT]
   - 대상: §3.1–3.3 PI/PII·상태·선행조건
   - 판정: 모든 상태 상호배타·총괄, 선언/가용/활성·정의 없는 값/0 구분 및 원문 가설
   - 선행: P01
- **P03** [V2 · S/Z/L/M · CHECKED_FRAGMENT]
   - 대상: C1 전체 descriptor completion/reduction
   - 판정: 원시→파생→원시 역 및 정확 전체 record 유일성, 축약 record만 성공한 경우 분리
   - 선행: P02
- **P04** [V2 · S/Z/L/M/F · CHECKED_FRAGMENT]
   - 대상: §4 PI/PII 독립·역명제 반모형
   - 판정: 원문의 실수 증인과 모든 선언/활성 조건 재현, Unit/Nat 축약 모형 한계 명시
   - 선행: P01, P02
- **P05** [V3 · S/Z/L/M · PREPARED]
   - 대상: §5–6 활성 기술자/사상·매장·엄격 동형
   - 판정: 고정 기반·공유 서명·상속 sort 항등, 제품 전단사 및 역·합성, 임의 totalization 금지
   - 선행: P01, P03
- **P06** [V3 · S/Z/L/M/F · CHECKED_FRAGMENT]
   - 대상: §7 I1–I5 단계 비교 및 I4=I5
   - 판정: kind/status 전단사와 전체 records, 동치와 최초 분기 대칭성; 국소 transport에서 전역으로
   - 선행: P05
- **P07** [V3 · S/Z/L/M/F · PREPARED]
   - 대상: §8–11 유한 실현·상관·모형 존재 및 폐포
   - 판정: 모든 허용 Stage-VI에 대한 일반 존재, 유한 실현 정확성·branch/correlation 검증; P53 fixtures와 분리 비교
   - 선행: P03, P05, P06
- **P08** [V6 · S/Z/L/R/B · PREPARED]
   - 대상: P53 A-core 소스 대응·§10 interfaces·EN/KR·S01–S04·A/B 구분
   - 판정: P53 CI 48318214481의 유한 증거와 새 일반 검증 구분, 양언어와 원문 대응 전수
   - 선행: P01, P02, P03, P04, P05, P06, P07

### GC — 채널별 정적집계 CSA (7개)
원문 분석수학과 유한 실현

- **VP-C01** [V1 · S/Z/A · PREPARED]
   - 대상: CSA §2–3 fixed Stage VI, PAS 선택, Banach term·measure·weight
   - 판정: 일반 FAS 체와 ℝ/ℂ 분석 특수화·가측성/적분가능성·status 계약 분리
   - 선행: VP-G03
- **VP-C02** [V4 · S/Z/A/L/M/F · PREPARED]
   - 대상: §4 component term map·Bochner·선형·존재/비유일
   - 판정: a.e. 동일성·가중곱 가측/Bochner 적분가능성과 고정 데이터 가정; 비유일 증인
   - 선행: VP-C01
- **VP-C03** [V4 · S/Z/A/L/M/F · PREPARED]
   - 대상: §5–6 유한 합성·선택적 가산 확장
   - 판정: FAS 유한 도메인과 가산 수렴 조건 분리; 절대수렴/교환정당화 필요한 경우 증명, 발산 대조
   - 선행: VP-C02
- **VP-C04** [V4 · S/Z/A/L/M/F · PREPARED]
   - 대상: §7–8 typed-property bridge와 집계
   - 판정: 다입력 속성의 채널 배정은 별도 데이터; 선언/활성/정의/0 및 provenance 유지
   - 선행: VP-C01, VP-C02, P01
- **VP-C05** [V4 · S/Z/A/L/N · PREPARED]
   - 대상: §9–10 bounds·continuity·covariance
   - 판정: 노름/측도/가중치 가정, perturbation·transport 식 조건, strict equivalence에서만 보존 확인
   - 선행: VP-C02, VP-C03, VP-C04
- **VP-C06** [V4 · S/Z/A/L/M/F · PREPARED]
   - 대상: §11–12 support kernel·복원·Dw 특수화
   - 판정: 고정 support kernel 조건, collision 반례, Dw의 차원 해석 및 단조/가법 불자동성
   - 선행: VP-C03, VP-C04
- **VP-C07** [V4 · S/A/M/F/N/R · PREPARED]
   - 대상: §13 및 후속 결론/부록 finite witnesses·회귀
   - 판정: 실수/복소 toy 조건, 기존 결과 재실행과 독립 fixture; 수치 결과와 일반명제 분리
   - 선행: VP-C02, VP-C03, VP-C04, VP-C05, VP-C06

### GD — 구조적 재정렬 동역학 SRD (9개)
상태·계승·분석/PDE·전이·판독

- **VP-D01** [V1 · S/Z/A · PREPARED]
   - 대상: SRD §2–3 상태·regular support·static-slice
   - 판정: fixed Stage VI/optional PAS·rank·분석 실현; 상태 admissibility 및 time parameter 공급 조건
   - 선행: VP-G03
- **VP-D02** [V4 · S/Z/L/M/F · PREPARED]
   - 대상: §4–5 lineage·계승·재정렬 classes
   - 판정: 채널 동일성/계승 별도 데이터; 상태·도메인 전이, 정규/형성 전이·보존 가설 대조
   - 선행: VP-D01
- **VP-D03** [V4 · S/A/L/M/N · PREPARED]
   - 대상: §6 동적 적분·정적 절편·변동 측도
   - 판정: 시간 미분/적분 교환 지배조건, 변수 측도 별도; 슬라이스 동치 및 위반 대조
   - 선행: VP-D01, VP-C02, VP-C03
- **VP-D04** [V4 · S/A/Z/L/M/N · PREPARED]
   - 대상: §7–8 구성적 bridge·수송/결합/완화/PDE
   - 판정: 계수 추출 비정준성, 연산자 역할과 covariance, 초기/경계조건·정칙성·well-posedness 해당 주장만
   - 선행: VP-D01, VP-D03, VP-C04
- **VP-D05** [V4 · S/A/L/M/N · PREPARED]
   - 대상: §9–10 구조정보 전파·특성상한·rank
   - 판정: 국소화·영역 정의, 쌍곡 조건 및 에너지/특성 추정; rank만으로 속도 결정 불가·등방 반례, 물리 광속과 구분
   - 선행: VP-D04
- **VP-D06** [V4 · S/Z/A/M/F/N · PREPARED]
   - 대상: §11–13 방향 구조 엔트로피·identity·collapse·residual
   - 판정: 정규화/metric/분포, 계승 기준과 보조 진단 분리, residual carrier 가정·퇴화 대조
   - 선행: VP-D02, VP-D03
- **VP-D07** [V4 · S/Z/A/L/M/F/N · PREPARED]
   - 대상: §14 hybrid status/기하/레짐 전이·balance
   - 판정: 전이 전후 base·carrier·lineage·jump map 및 보존/비보존 조건; 정규 PDE 자동연장 금지
   - 선행: VP-D02, VP-D04
- **VP-D08** [V4 · S/Z/A/L/M/F · PREPARED]
   - 대상: §15–16 projection·latent distinction·Dw(t)
   - 판정: readout collision, O의 커널·판독 가능성 범위, entropy/단조 자동 주장 금지
   - 선행: VP-D02, VP-D03
- **VP-D09** [V4 · S/A/M/F/N/R · PREPARED]
   - 대상: §17 toy/countermodels 및 결론/부록
   - 판정: 기존 rank/aggregate/status/speed 증인 재실행, 분석 기준해/수렴·실패 보존
   - 선행: VP-D03, VP-D04, VP-D05, VP-D06, VP-D07, VP-D08

### GX — 논문 간 교차 계약 (4개)
상류–하류 보존·분기 및 시간채널

- **VP-X01** [V5 · S/Z/L/M/F/R · PREPARED]
   - 대상: FAS–PAS 완전 Stage VI 계약
   - 판정: 동일 base의 P53 adapter, L/M은 C가 동일하나 완전 base 다름; 교차기반 비교 자동 금지
   - 선행: F04, P01, VP-F-A3
- **VP-X02** [V5 · S/Z/A/L/M/F · PREPARED]
   - 대상: FAS/PAS–CSA 정적 전송
   - 판정: 채널 identity·지원·상태, term map 별도, 실·복소 특수화. 미배정/부재/0 대조와 유한 합성 교환 여부
   - 선행: F05, P01, VP-C03, VP-C04
- **VP-X03** [V5 · S/Z/A/L/M/F · PREPARED]
   - 대상: CSA–SRD static-slice·regular epoch·전이
   - 판정: fixed Stage VI에서만 정규 evolution, q/Q 또는 원시자료 변경은 새 기록; 동일 C라도 분리
   - 선행: VP-X02, VP-D03, VP-D07
- **VP-X04** [V5 · S/Z/M/F/R · PREPARED]
   - 대상: 시간축/시간채널 후속 후보: 공통 Y 및 O1:X1→Y, O2:X2→Y
   - 판정: 동일 B 비교와 교차 B 분리, O1(x1)=O2(x2)는 지정 관측에 상대적인 비식별; 추가 계량/시간 가정 명시. 새로운 FAS 공리 아님
   - 선행: VP-X01, VP-D08, VP-F-A4

### GR — 통합검토·출판 (5개)
논증 대응·양언어·재현·저자 승인

- **VP-R01** [V6 · S/Z/L/R/B · PREPARED]
   - 대상: L07 및 FAS/PAS 전역 source-to-formal correspondence
   - 판정: 원문 진술·가설·양화/유니버스·ZFC 해석·Finset/Option 대응, Lean 4와 ZFC 동일시 금지, independent review
   - 선행: F08, P08, VP-F-A1, VP-F-A2, VP-F-A3, VP-F-A4
- **VP-R02** [V6 · S/A/L/R/B · PREPARED]
   - 대상: CSA/SRD 및 전체 인터페이스 원장 교차 검토
   - 판정: Lean 적용 가능한 부분/해석학 수기증명/N/A 사유, 판정 근거·불합격·범위 명시
   - 선행: VP-C07, VP-D09, VP-X01, VP-X02, VP-X03
- **VP-R03** [V7 · S/B/R · BASELINE_PENDING]
   - 대상: FAS 개편 후보 EN/KR §1,2.3,3,7,8,App B/C 및 문헌
   - 판정: 저자 허용 diff, 기존 번호·label·D2/3×3 증인 보존, 양언어 semantic diff·컴파일·원본 대비 회귀
   - 선행: VP-R01
- **VP-R04** [V7 · S/B/R · BASELINE_PENDING]
   - 대상: FAS 개정판 독립 승인 및 공개 판단
   - 판정: 영향받는 CSA/SRD 접점은 최소 해당 의무 통과 또는 범위 보류·명시, 미해결 핵심 반례 공개 차단, 저자 승인
   - 선행: VP-R03, VP-X01
- **VP-R05** [V7 · S/B/R · BASELINE_PENDING]
   - 대상: 네 편 별도 개정판·통합 증거 인덱스·릴리스 판단
   - 판정: 논문별 실제 통과 범위와 잔여, 통합 감사 OPEN 유지 가능; 한 편 승인으로 다른 편 완료 금지
   - 선행: VP-R02, VP-R04

### GE — 외부 관측·물리응용 (3개)
독립 연구 트랙, 본 공리계와 분리

- **VP-E01** [VE · E/F/R · PREPARED]
   - 대상: 기존 천체 추출 데이터 격리·원인 분류·원천 재취득
   - 판정: 관측/카탈로그 원본, object ID, 단위·좌표·시각/계·불확실성·변환 및 lineage 재구축; 기존 수치 신뢰 보류
   - 선행: 없음
- **VP-E02** [VE · E/A/N/F/R · PREPARED]
   - 대상: 기준 모델/보정/독립 검증·오차·민감도 사전등록
   - 판정: 단위 일치, 잠금 데이터와 holdout, 기존 이론 대조·불확실성·실패 기준; 재정의/재적합 이력
   - 선행: VP-E01
- **VP-E03** [VE · E/A/N/R · PREPARED]
   - 대상: 외부 모델–관측 접속, 구조적 중력 등 별도 가설
   - 판정: 모델의 실제 적용 조건 및 상류 증명 범위 명시, 예측과 관측 비교 재현, 물리 주장 독립 검증
   - 선행: VP-E02

## 6. Claude 합의 사항의 개편 예산·검증 트랙

- §1 읽고 승인된 관련 문헌, §2.3 stage와 시간 순서의 분리, §3 Ψ 단순형과 고정 자료에서의 Res 불변성, §7 b=2 증인, §8 정적성·시간량·판독, 부록 B/C 및 참고문헌. 기존 공리 I–III/V와 폐포 IV/VI/VII의 원시 정의, 기존 정리 번호/라벨, D2(b=3)와 3×3(b=5) 보존. 구체 번호는 실제 TeX 환경을 확인하여 할당. 광범위 방어문 정리, 새로운 시간공리, 추가 물리 주장은 이 diff에서 제외.
- Ψ 동치는 임의 typed carrier 위 일반 정리임; 유한 증명으로 대체하지 않는다. 실제 사용되는 약한 Des⇒Res(h,h), I 또는 II 항등 삭제 반모형, 완전 FAS 모형 L/M과 상대 비교의 증인, 원문 대응을 별도 판정.
- 같은 Kdes/C/Comp ≠ 같은 전체 Stage VI. P53 고정 기반 비교는 다른 base에 적용하지 않는다. 공통 기저 혹은 명시적 cross-base 구조 없이는 일반화하지 않는다.
- 정적 형성공리계, 시간 표지/수량의 조건부 배치, 동역학적 진화 및 형성 전이, 관찰자 판독의 네 층 분리. X1과 X2가 같은 B라는 보장 없음. 공통 Y와 O1, O2를 먼저 정의하여 지정 판독의 비식별성만 검토. 실제 시간축의 실재·물리적 동일성/시공간 계량 도출을 주장하지 않는다.
- 결정 대기 4가지: 저자 diff 채택, 실제 읽고 인용할 문헌, Claude 원본 위치/통합 형태, EN/KR 기준판 잠금 시점. 이번에는 검증 계획만 준비하여 권고 경로를 남긴다. 네 결정이 완료되지 않아도 음성대조·의무 초안 작성 등 되돌릴 수 있는 작업은 provisional로 할 수 있다. 본문 수정·합병·출판은 대기.

## 7. 증거의 기본 단위 및 진행 상태

각 논문 정리 또는 가설 한 행은 원장 묶음 ID의 안정된 하위 ID로 등록한다(예: F07.001, VP-F-A1.001; 새 행 추가, 기존 행 삭제·재번호 금지). 원문 locator와 정확한 source SHA, 일반/축약/유한 범위를 명시한다. 다음 필드는 최소 필수이다.

```text
obligation_id / parent_group / manuscript / revision / source_sha256 (or commit+blob)
source_locator / original_statement / quantifiers / hypotheses / conclusion
source_to_formal_map / interpretation (sets, dependent types, finite encoding)
depends_on / verification_method / applicability / expected_outcome
implementation_location / theorem_names / toolchain / manifest / config / command
fixtures / seed / input hashes / output hashes / log and artifact links
observed_result / negative_control / precise_scope / limitations / failure_category
executor / independent_source_reviewer / review_record / timestamp KST
method_state / source_review_state / gate_state / supersedes / follow_up
```

상태 운영:
- PREPARED: 등록 예정·계획만 존재. BASELINE_PENDING: 권위 기준판/저자 승인 미확정.
- READY: 해당 하위 의무의 기준판·가설·의존·기대값·방법 확정. RUNNING: 수행 중이며 성공으로 표시 금지.
- CHECKED_FRAGMENT: 기존 범위 제한 검증 있음; 전역 의무 통과 아님. REVIEW_PENDING: 별도 증거/소스 대응/독립 리뷰 중.
- COUNTEREXAMPLE: 원문 가설 아래 결론 실패가 재현된 경우. 그 행·의존 행 BLOCKED, 원래 반례·원인·수정 후보 보존. 예상된 가설삭제 반례는 대조군 통과이지 원 정리 반례가 아님.
- FAILED_INFRA: 설치/CI/전술/도구·입력 오류 등; 수학적 불성립과 분리. 증명 실패 원인이 불명확하면 PROOF_OPEN으로 두며 자동으로 수학적 반례라고 하지 않음.
- ACCEPTED_SCOPE: 해당 원문 범위에서 필요한 방법별 증거와 독립 대응 리뷰 충족. METHOD_NOT_APPLICABLE: 검토자가 근거를 수락한 방법에만 적용. BLOCKED: 누락 기준·중요 반례 등 이유 명시. RELEASE_CANDIDATE: 해당 판본 릴리스 관문을 통과한 후 저자 승인 대기.
- 외부 보고 EXTERNAL_REPORTED는 직접 재실행/원본 대조와 다름. 방법별 성공/실패와 원문 대응 및 출판 판정은 각각 독립 필드로 둔다.
- 상태·환경 변경은 append-only 이력(판본/시간/이유/이전 기록 링크). 동일 정리 중복·표현변환·유한 모형·타 AI 결과를 독립 일반 증명 수에 합산하지 않는다.

## 8. 운영 책임·실행 규칙

- 저자 Kwon Dominicus: 실제 개편 범위/정본·참고문헌·공개 승인, 연구 해석 판단. 
- ChatGPT와 Claude: 한쪽은 원문/가설 대응 및 구현, 다른 쪽은 독립 반례·번역 및 결과 재검토를 맡되 각 묶음마다 교대 가능하다. AI 동의 자체가 학술적 인증은 아니다. 독립 검토가 수학적으로 필요하면 외부 전문가 검토를 요청할 수 있도록 원장 남김.
- Lean/Python/수치 도구: 정확한 실행, 증거 산출. 등록 수, 실제 컴파일 수, 의존 통과 수, 원문 대응 완료 수, 일반 증명 완료 수, 반례/보류 수를 별개 집계. 동일 commit의 push/PR 두 결과를 두 정리로 계산하지 않음.
- 원문 대응 책임: 원문 정리의 가설·양화·결론이 Lean 진술보다 넓으면 좁은 검증으로 기록. Set/Finset/Option·종속 타입과 ZFC 집합 부호화 사이 표현/추출을 검토. Lean 커널과 `#print axioms`는 정의된 진술 및 의존을 확인하는 증거이지 ZFC 전체 무모순성 인증이 아니다. 승인된 환경/정리만 인정하며 신규 임의 axiom·sorry/admit·우회 코드 또는 참으로 바꾸는 조정 금지.
- 수치/유한 검사: 예상값은 실행 전에 고정하고 exact arithmetic 가능하면 사용. 부동소수 근사면 오차 한계(절대·상대, 노름), 단위, 수렴률, 격자·seed, 기준해를 먼저 등록. 임의 합격률·허용 오차를 사후 정하지 않는다. 입력/회귀 결과와 최초 실패를 함께 보존.
- 외부 데이터: 기존 천체 데이터 결과는 오류 가능성이 제기된 역사적 자료로 격리; 삭제하지 않는다. 원소 ID·단위·표준/좌표·시점·오차·변환·원출처 재확인부터. 공식 원본, 독립 cross-check 및 기준모델을 비교하고 calibration/holdout 분리. 데이터를 재구축하기 전 물리적 적합도/중력상수 유도 등 결론을 확정하지 않는다. 구체 데이터셋은 향후 실증 의무에서 조사한다.

## 9. 실행 착수 순서

1. 기존 #3 진행을 그대로 유지한다. L03b 수정 후 실제 CI·정리별 의존 결과를 기존 L03에 기록; 성공/실패 모두 보존. 본 문서는 별도 documentation branch에 저장.
2. VP-G01/G03: 저자 승인 가능 범위 확인 및 EN/KR 기준판·fixed source exact locator 등록. 새 FAS 개편 의무 VP-F-A1~A4에 일반 논증, 모형/반모형, 실제 원문 대응·별도 CI를 연결. Claude 파일 원본 확보 전 외부 보고로만 둔다. 
3. FAS L03/L04 이전 남은 F07/F08 및 VP-X01의 adapter 접점을 체크. 기존 L04–L07로 PAS 검증 확장. 진행 중 증명 작업과 문헌/원문 대응 초안은 동시 준비 가능.
4. CSA·SRD는 VP-C01/D01 원문 구조·타입·해석 전제의 문장 목록 작성부터 병행 시작. 실제 분석 의무는 해당 상류 계약 확보 후 증명, V4/V5/V6로 점차 확장.
5. FAS 후보 원고 준비(저자 채택 후)와 하류 영향 감사. 시간채널 후속 실험은 VP-X04로 유지하며 검증되지 않은 가정을 핵심 원시공리로 올리지 않는다.
6. 결과 통합 리뷰 및 회귀, 판본별 공개 판단. 외부 VE는 데이터 재설계부터 독립적으로 수행.

## 10. 저장 및 문서 계보

- 기계 원장 `VERIFICATION_PLAN_20261226.json`은 51개 묶음 행, 선행 참조, 방법, 초기 상태, 판정 기준을 담는다. ID 중복 없음·참조 유효·의존 그래프 무순환을 생성 시 검사하였다. 이것은 원장 구조 검사이며 논문 정리 증명이 아니다. 추후 행별 정확한 source locator·owner·reviewer·evidence를 채우며 신규 기록 추가. 
- 저장소: [verification_program](https://github.com/dominicus9708/DSD_Method_Family/tree/fpa/verification-program-20261226/DSD_Audit/audits/formal_proof/verification_program). 기존 main/PR #3, 논문 원문, Lean·Python 구현, Zenodo 및 기존 감사기록은 이번 계획 작업에서 변경하지 않는다.

