# VP01 — 형성공리계 Ψ 동치, 제한 증인과 Stage-II 분기 검증 (2026-12-26 KST)

## 0. 작업·기준·증거 범위

WORK_ID: VP01-20261226 (V0/V1/V2/V3의 한정된 VT; VP-G01/G02/G03, VP-F-A1/A2/A3, VP-X01 부분). 실행: ChatGPT. 독립 검토: Claude에게 인계 가능, 아직 미검토. 저자: Kwon Dominicus. 저자 요청은 검증 선행 수행 및 기록 정리로 해석하며 최종 영한 정본 잠금·문헌 승인·출판 허가와 구분.

- 실제 PDF: FAS 2026.11.09 EN 34p SHA256 ce7cf295a1581154a4d5d2d125affbd6ffc1041f34c9687711fcebd5b8240bec. 본 작업에서 직접 읽은 §2.1–2.3 (pp.4–6), §3.1/§3.2 (pp.7–9), §4.1–4.2 (pp.9–11), §6.3 Definition 6.10 (pp.18–20), §6.4 Definition 6.15/Theorem 6.16 (p.21), §7.1–7.4 (pp.24–28). P13 보존 PDF와의 바이너리 차이, PAS 제공 PDF와 P53 작업 TeX 차이는 기존 레지스트리 참조. EN/KR 실제 확정 TeX/허용 diff는 잠금 전.
- PAS P53 EN TeX: [commit 6a450f3fd4251b91c3b9784a6e934feef0e75e56](https://github.com/dominicus9708/DSD_Method_Family/blob/6a450f3fd4251b91c3b9784a6e934feef0e75e56/DSD_Audit/audits/formal_proof/property_axiom_system/versions/2026-09-01/P53_indexed_descriptor_and_staged_proof/DSD_Property_Axiom_System_EN_P53_A_WORKING.tex), blob e863eeced17c4a5a8a21f75432d5aedf51879ffd §2.1–2.2 직접 대조.
- 프로젝트 네 EN PDF 해시 일치: FAS 위, PAS 03a7e5693b73f0332e71a5eb83483e4f3539fc940d5368d5eec1523867e3d79c, CSA 9121703b4f2a9c144eddfa81ad5527585ca16b2469dd50c72ac4babc1bbe8c4d, SRD 9994af76a1a0694e7c020ee2959d920966a4417940b0470e32068c43fa692176. 이는 파일 식별이지 네 편 전수 검증 아님.
- 기존 L03b 검사 커밋 9a0a9389ac2fe9a5f5decb65c95410e6c71c07ff: GitHub [push 51921917196](https://github.com/dominicus9708/DSD_Method_Family/actions/runs/51921917196), [PR 51921921166](https://github.com/dominicus9708/DSD_Method_Family/actions/runs/51921921166) 각각 success 직접 조회. [결과 원장](https://github.com/dominicus9708/DSD_Method_Family/blob/68474d8717c4f558c83e452c0984449198855e95/DSD_Audit/audits/formal_proof/lean_verification/evidence/L03B_RESULT.json) 123/123, FAS 112 + PAS 11, 50 무공리 의존, 나머지 73 표준 Lean 의존만, 6 모듈 개별 warningAsError 통과, 97 이전 의존행 동일. 최초 실패는 기존 기록 유지. 여기서 CI 상태·보존 JSON을 확인했으며 artifact 자체 재다운로드/재실행은 하지 않았다. #3 다른 작업을 변경하지 않았고 123은 현재 스냅샷(미래 실행은 L03 원장).
- Claude의 13개 외부 선언은 원본/로그 미수령. 이번 작업은 수기 일반 증명 및 독립 Python 재현이며 새로운 Lean 커널 검사 0개. 로컬 lean/lake 실행 파일 미설치. 기존 Lean 및 Claude 집계를 합산하지 않음.

## 1. 일반 집합론 논증 — VP-F-A1.001 / VP-F-A2.001

공통 set-sized E,P 및 Des⊆E, Adm⊆E, Res⊆E×E, Realize⊆E×P, ConfAdm⊆P를 두며 p∈P. ConfAdm은 원문 세 술어의 논리곱. 원래 증인형은 유지한다.

```text
Ψ(p) := ∃H∈E ∃h∈E (Res(H,h) ∧ Des(h) ∧ Realize(h,p) ∧ ConfAdm(p))
ΨS(p) := ∃h∈E (Des(h) ∧ Realize(h,p) ∧ ConfAdm(p))
I: ∀h (Des(h) ⇒ Adm(h))
II-id: ∀h (Adm(h) ⇒ Res(h,h))
```

(1) Ψ⇒ΨS: 증인 (H,h)에서 h를 취해 Res 조건만 버린다. 추가 공리 없음.
(2) ΨS⇒Ψ: h를 취한다. I 및 II-id로 Res(h,h), H=h. 따라서 임의 set-sized carrier에서 일반 동치. III, V, II의 물질/앵커 상속, 추이성, 유한성은 이 논증에 쓰이지 않는다. 원문 I·II를 보존하며 동치를 보조정리로만 제안.
(3) L/M에서 E,P,Des,Adm,Realize,ConfAdm 및 기타 데이터(할당 Q,q/역할, W,T 등)를 고정하고 Res만 각각 I·II-id를 만족하도록 바꾸면 ΨS가 동일하므로 Ψ, Descfg, Kdes, A*, A 동일. V의 도메인 조건·Γ·local Γ·Chan·C·Comp 동일. **이는 고정된 자료의 불변성이지 임의 모형 간 Q/q/T 일치가 아니다.** Tr(c), Res, 누적 F≤k(k≥2)는 다를 수 있다.

### 추가 정밀화 — VP-F-A2.002 (새로운 조건부 결과)

Claude와 합의한 약한 충분조건 Des(h)⇒Res(h,h)보다 더 약한, 정확한 존재조건이 있다.

```text
Incoming := ∀h∈E (Des(h) ⇒ ∃H∈E Res(H,h)).
Coverage(p) := ∃h (Des(h) ∧ Realize(h,p)) ⇒
               ∃h (Des(h) ∧ Realize(h,p) ∧ ∃H Res(H,h)).
```

- Incoming⇒∀p (Ψ=ΨS): ΨS의 h에 Incoming으로 H를 공급. 반대 방향은 무조건 성립.
- 고정 p에서 ConfAdm(p)가 참이면 Coverage(p)가 해당 동치의 필요충분조건(거짓이면 양쪽 모두 거짓). 모든 해당 h가 제한증인을 갖는다는 조건이 고정 p의 동치에 필요한 것은 아니다.
- E, Des, Res를 고정하고 비어 있지 않은 P 위의 Realize와 ConfAdm을 **제약 없이 가변하는 술어 수준**에서 모든 선택에 대해 Ψ↔ΨS가 성립한다면 Incoming은 필요하다. 반대라 가정해 Des(h0)이고 들어오는 Res가 없는 h0를 택한다. p0 하나를 골라 Realize를 (h0,p0)만 참, ConfAdm(p0)=true로 정의하면 ΨS 참, Ψ 거짓이므로 모순. P가 비었거나 III 등으로 실현을 제한하면 이 필요성 논증은 그대로 적용 불가(해당 singleton 실현 가능성을 별도 확인).
- 따라서 I∧II-id ⇒ Des(h)⇒Res(h,h) ⇒ Incoming ⇒ 동치. 마지막 두 조건은 본 공리계 일반형의 대체 공리가 아니다. Incoming이 약한 충분조건이라는 사실과 FAS의 제한관계 구조 보존/공리 독립성은 별개. h가 유일한 기술가능 표현이며 Res(H,h)가 있지만 Res(h,h)가 없는 모형은 Incoming이 항등보다 엄격히 약함을 보여준다(II-id 위반 해석). 
- 이 결론은 필요성의 양화 범위를 정밀화한 새로운 감사 후보로 Claude 검토에 넘긴다. 본문 핵심 개편 범위는 기존 동치와 한 줄 약한 전제를 유지하는 안 우선; Incoming을 새 공리/무조건 최소성 또는 본문 의무로 강제하지 않음.

## 2. 가설 제거 반모형 — VP-F-A2.003/004

양쪽 공통 E={h}, P={p}, M={a,b}, 공통 앵커 a↦sa, b↦sb, 빈 material signature, mat(h)=act(p)={a}, 동일 anchors, Des(h)=true, Realize(h,p), Adm_cfg=LC=BC=true, Res=∅. Λ={λ}, Vλ=W=R, 지정 0, Λδ=∅, Q=∅, q 빈 함수, R={ρ}, Role=∅. 원래 Ψ 거짓, ΨS 참. Clause IV/VI/VII에 따라 A*=∅, C=∅, T:∅→R, Dcomp={∅}, Comp(∅)=0. 두 해석 모두 III,V 및 폐포 성립.

- I 삭제: Adm=∅. II sound/identity 모두 공허하게 참, I만 위반. 
- II-id 삭제: Adm={h}. I와 II의 나머지 sound 조건 성립, identity만 위반. 
- 둘은 완전 FAS 모형이 아니라 약화 공리 해석이다. 원 논문 §4.1/4.2 전체 독립성을 새로 증명한 것이 아니다.
- Incoming-only 예: E={H,h}, mat(H)={a,b}, mat(h)={a}, 두 표현식 모두 허용, h만 기술가능. Res={(H,H),(H,h)}, Realize(h,p), p와 ConfAdm·할당·역할은 다음 증인과 동일. II-id만 위반하되 Incoming 및 동치 성립. 이것은 약한 충분조건의 엄격한 차이를 보이는 통제 사례, full FAS는 아님.

## 3. b=2 완전 형성 모형 — VP-F-A3.001 / VP-X01.001

L,M 공통: E={H,h}, P={p}, M_B={a,b}, Supp(B)={sa,sb}, 빈 material signature, mat(H)={a,b}, mat(h)=act(p)={a}, 공통 앵커 제한, Adm={H,h}, Des={h}, Realize={(h,p)}, 모든 ConfAdm 삼항 참. 한 quantity λ, 값/term 공간 R, 지정 0, Λδ=∅, Qλ={a}, q(a)=1, 단일 역할 ρ, Role={(p,a,λ,ρ)}. T(c)=1. 차이는 Res_L={(H,H),(h,h),(H,h)}, Res_M={(H,H),(h,h)}.

원문 I: Des⊆Adm. II: 자기제한 및 진제한 H→h에서 물질 포함 및 앵커 제한, 대상 허용, 빈 기록 서명 상속. III: act(p)=mat(h), 양쪽 앵커 일치, 기록 상속. IV: h의 자기제한 증인으로 p describable. V: Q={a}⊆A*={a}; 단일 부분함수. VI: 양쪽 동일 c=(p,a,λ,1,ρ), 유일한 승인 채널. VII: W=R의 유한 합으로 도메인 {∅,{c}}, Comp(∅)=0, Comp({c})=1. 이렇게 모든 원시 공리 및 폐포를 직접 확인. Theorem 3.3의 상대 폐포 논증과 일치. 실수 전체 값/term 공간은 무한이지만 Definition 2.3의 formation-finite 조건은 만족한다.

I0/I1: 모든 운반체·종류·역할·pointed value 공간 및 J를 항등으로 두면 E1/E2 성립. I2: E3의 Res 보존·반영이 요구되므로 어떤 비교 튜플도 불가(Res의 유한 원소 수 3/2, 표현식 전단사가 관계 전단사를 유도). 따라서 Definition 6.15/Thm 6.16에 따라 b=2, I2 이후 공집합. 두 쌍의 trace는 각각 (H,h,p,a,λ,1,ρ), (h,h,p,a,λ,1,ρ)의 2개와 후자 1개. 완전 F≤6은 이미 F≤2를 포함하므로 상이하다.

P53 §2.1의 고정 배경은 채널 집합 C가 아니라 완전 F≤6 record. 두 모델의 C/Comp가 같아도 P53 §6, §7의 동일 기반 비교에 자동 포함할 수 없다. 이것은 접속 계약의 음성 사례이며 PAS adapter 전체 증명이나 cross-base property 사상은 아니다. 기존 D2 b=3, 3×3 b=5 증인을 변경/대체하지 않았고 이번 실행에서 기존 fixtures를 재실행하지 않았다.

## 4. 독립 finite 검사의 사전 조건과 실제 실행 (방법 F/M)

GitHub에 [스크립트](https://github.com/dominicus9708/DSD_Method_Family/blob/376e26121be3345033a003fd9593369d125a6bcf/DSD_Audit/audits/formal_proof/verification_program/runs/20261226_VP01/verify_vp01.py)를 선등록한 커밋 3f1d09e70df78d302a9ba480451b9ce5c5168272를 읽어 동일 바이트로 실행했다. Python 3.12.16; 표준 라이브러리만 사용; 입력은 코드에 명시한 고정 finite fixtures 및 전체 조합, 외부 데이터나 난수 없음. 범위 E=0,1,2 원소, P=1 원소; Adm,Des의 모든 부분집합, Res의 모든 부분집합, Realize의 모든 부분집합, ConfAdm 세 독립 부울의 8가지. n별 예상 수 2^(3n+n²+3) = 8,128,8192. Uniform check는 E/Adm/Des/Res 고정 그룹별로 Realize/ConfAdm의 모든 선택을 확인.

- 총 8,328 조합, 265 고정 그룹; I+II-id 조건 충족 2,120건에서 동치 실패 0. 여기서 추가로 **Res 대상 허용**만 요구한 술어 조합 856건도 실패 0(전수 술어 검사에 완전 II 앵커 상속은 포함되지 않음).
- Des⇒Res(h,h) 4,712건 실패 0; Incoming 6,376건 실패 0. Incoming 성립하지만 Des⇒Res(h,h)가 거짓인 레코드 1,664건. Incoming이 없는 경우 실제 동치 실패 102건(기대된 음성 사례). 265 그룹에서 uniform equivalence iff Incoming 정확히 일치.
- typed witness에서는 위 두 완전 형성 모형의 I, II sound/identity, III, V, IV/VI/VII 결과를 직접 구성. Python은 F=Q, V=W=Q를 선택하고 사용된 0/1을 Fraction으로 정확히 계산하였다. 위 수기 구성은 R에도 그대로 성립한다. 두 E 전단사 모두 Res 보존/반영 실패. I0/I1의 존재는 원문에 대응한 항등 수기 증인으로 확인하며, 무한 value/term map의 전수 검사는 아니다. 두 삭제 반모형은 제거 대상 이외의 검사 통과 및 동치 실패. 기존 D2,3×3 회귀나 전체 FAS/Lean 검사와 동일하지 않다.
- 2회 실행 결과 byte-identical. [RESULT.json](https://github.com/dominicus9708/DSD_Method_Family/blob/376e26121be3345033a003fd9593369d125a6bcf/DSD_Audit/audits/formal_proof/verification_program/runs/20261226_VP01/RESULT.json) SHA256 233b59585ca57883ad72b10c518fed170633bbdb92d309d5ce9bd93ea6532593. script SHA256 37e1de3e588ba0639d5542d691b4eaef2f24588687c599520da16c7ad91a6e47.
- 저장소 루트에서 실행:

```sh
python DSD_Audit/audits/formal_proof/verification_program/runs/20261226_VP01/verify_vp01.py --output DSD_Audit/audits/formal_proof/verification_program/runs/20261226_VP01/RESULT.reproduced.json
```

원본 RESULT.json을 덮어쓰지 않으며 재현 파일 해시를 비교한다. Python patch version이 달라지면 결과 metadata가 바뀔 수 있으므로 그 경우 substantive data를 별도 비교한다.

## 5. 판정 / 범위 / 다음

- VP-G01: 네 EN PDF 식별 성공; EN/KR 기준판 자체 BASELINE_PENDING.
- VP-G02: L03b 실행 증거 재조회 성공; 신규 Lean 검증 없음.
- VP-F-A1.001: Z(일반 수기)/S(원문 대응)/F(유한) CONDITIONAL_INTERNAL_PASS, R(독립 리뷰)·L(새 Lean 실증) OPEN.
- VP-F-A2.001–004: Z/M/F 내부 확인; 추가 Incoming 조건의 정확한 양화 및 필요성 제한을 새 review obligation으로 등록. R/L OPEN.
- VP-F-A3.001: S/Z/M/F 내부 확인, 새 Lean 통합·D2/3×3 후보판 회귀·독립 검토 OPEN.
- VP-X01.001: 동일 C ≠ 동일 Stage VI의 음성 사례/원문 계약 확인; P53 full adapter OPEN.
- 전체 FPA OPEN. 원문·공개본·기존 Lean PR #3, 기존 Python 변경 0. 새 코드는 별도 VP 문서/실행 브랜치에만 저장. Claude 원본/로그 위치 및 실제 저자 채택·영한 잠금·문헌 승인 미결. 
- 다음: Claude의 독립 검토(특히 Incoming의 양화 및 b=2 I2 논증), 원문 P13/KR exact lock·§3/§7 후보 문장, VP-F-A4 비시간/고정량 범위, VP-C01/VP-D01 원문 전제 추출 및 L03c/L04와 영향 접속. 실제 원고 편집/병합/공개는 그 판본의 승인 절차에 따른다.
