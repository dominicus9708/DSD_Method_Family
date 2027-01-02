# Corollary 7.2 — explicit finite pure-set witness and ZFC derivability argument

Status: `FINITE_PURE_SET_WITNESS_CHECKED` / `ZFC_DERIVATION_ARGUMENT_DRAFT` / `FULL_FIRST_ORDER_PROOF_CHECKER_OPEN`.

EN editorial V2 SHA-256 `9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7`; KR V2 SHA-256 `0d1e71bf16b16b71c0c78af10af11847733d4e68034e677c3e596b2009641da3`. Cor7.2 has the same existential claim in the two versions. EN lines 1582–1589, KR 1615–1622. This is a witness for *one* parameter-free existential sentence, not the assertion that the entire DSD class has been interpreted in a formally fixed ZFC proof language. Claude's B10 (general Thm7.1 and Thm7.3) remains independent.

## 1. Pure set coding

Write `0 = ∅`, `n+1 = n ∪ {n}` for finite von Neumann ordinals. All objects below are pure sets, including code labels. For ordered pairs use the Kuratowski pair `⟨x,y⟩ = {{x},{x,y}}`; tuples of arity ≥2 are right-nested pairs. A map is its finite graph of ordered pairs, and a typed record is a graph from finite ordinal field labels to values. Relations are sets of the relevant tuples. A type-indexed family is a graph from its finite index carrier to its set values. No Python atom, object identity, string, or floating-point number is a mathematical carrier. JSON strings are external file metadata, not elements of the represented record. The 55 labels are the ordinal positions in the explicitly recorded `field_labels` list; the 333 indexed DAG nodes form the transitive closure of the record (including the root), with rank 57.

## 2. The exact witness

Take the field `F = {0,1}` with addition and multiplication modulo 2, negation the identity and inverse of 1 equal to 1. The operations are the complete finite graphs (addition table: 00→0, 01→1, 10→1, 11→0; multiplication: 00→0, 01→0, 10→0, 11→1). Choose `s=2,a=3,h=4,p=5,k=6,r=7,v=8,w=9`; each is a finite ordinal. The base is the graph `{⟨0,{s}⟩}`, with support `{s}`. The material signature is the five-field record of empty relation/annotation symbol sets and empty argument/codomain families. The material interpretation has empty relation and annotation families. (Any extra nonessential base data may be empty; support is the only supplied base operation used by the source witness.)

Choose `M={a}`, `E={h}`, `P={p}`, `Λ={k}`, `R={r}`, `V_k={v}` with distinguished zero `v`. Choose `W={w}` with zero `w`, addition `w+w=w`, negation `-w=w`, and scalar action `f·w=w` for each `f∈F`. The distinguished zeros of the pointed value space and term space are named elements and need not be the same set as the field's zero.

- Material and active subsets: `matdata(h)={a}`, `act(p)={a}`. Both anchors are the graph `{⟨a,s⟩}`. Material records are induced from the empty signature.
- `AdmE=DesE={h}`, `Res={⟨h,h⟩}`, `Realize={⟨h,p⟩}`, and each of `AdmP,LC,BC` equals `{p}`.
- `Q_k={a}`, `q_k={⟨a,v⟩}`, `Λ^δ=∅`, size/threshold families empty; role relation `{⟨p,a,k,r⟩}`.
- From the actual predicate, `Psi={p}`, `A*={a}`, `DesCfg=Kdes={p}`, `A={a}`. Assignment and local graph both `{⟨a,v⟩}`, local domain `{a}`.
- The candidate universe and admitted channel set both equal `{c}` where `c=⟨p,a,k,v,r⟩`. `T={⟨c,w⟩}`. Its family domain is `{∅,{c}}`. `Comp={⟨∅,w⟩,⟨{c},w⟩}`.

## 3. Clause-by-clause derivation

**Typing.** Every carrier, record, relation, graph and index family is a finite pure set. Each anchor graph has exactly its asserted domain and unique value in the support; the assignment is a function with domain `{a}` and value in `V_k`. The empty signature requires no symbol interpretation and the enabled negligible-kind carrier is empty. The two-element field tables obey the field equations (closure, additive abelian group, nonzero multiplicative group, distributivity, distinct 0/1). The one-element term object obeys every vector space equation, since each side of a term-space equation is the sole element `w`. No field axiom asserts a nonzero vector.

**I.** The only candidate expression `h` is both describable and admitted. Thus the universal implication holds.

**II.** There is exactly one restriction pair `(h,h)`. The material subset relation is reflexive, the restricted anchor graph equals itself, the target `h` is admitted and the required identity is present. Relation/annotation inheritance is vacuous for the empty signature. No proper restriction or transitivity needed.

**III.** The only realization is `(h,p)`. Its active subset equals the expression material, and the two anchor graphs coincide; inherited record conditions are again vacuous.

**V.** The witness `(h,h)` satisfies the restriction, describability, realization and three configuration predicates, so `Psi(p)` and `a∈A*`. The global assignment domain `{a}` is therefore contained in `A*`; the sole assignment is uniquely `v` wherever present.

**IV.** There are no other configurations. Hence `DesCfg=Psi=Kdes={p}`, and both active unions equal `{a}`. This explicitly checks the closure, not a free additional hypothesis.

**VI.** Each carrier in the typed channel product is a singleton, and its one tuple has a describable configuration, a local assigned graph pair and the given role. Hence the universe and admitted sets are exactly `{c}`. The assigned zero does not erase the admitted channel.

**VII.** A subset of the singleton `{c}` either contains `c` or does not. By extensionality its value is respectively `{c}` or `∅`. Both are finite (explicit bijections with the finite ordinals 1 and 0). Thus the finite-family domain is exactly `{∅,{c}}`; the sum of the empty family is the term-space zero, and the singleton sum is `T(c)=w`, in agreement with the supplied graph. The two distinct families are not identified merely because their sums coincide.

This establishes the specialized empty-signature/no-negligible-data instance of Definition 2.2's well-typed full model, and hence is a witness for the existential assertion of Cor7.2 under the indicated encoding. It is not a proof of general finite-data realization (Thm7.3), general arbitrary-field existence (Thm7.1), or the correctness of unrelated physical models.

## 4. Why the explicit finite argument is formalizable in ZFC

For every DAG entry `i`, let `J_i` be its finite listed membership indices; each `j∈J_i` is strictly less than `i`. The pure set language has no named finite ordinal/concrete set constants, so introduce variables `x_0,...,x_332` and the finite diagram

```
D_i := ∀y ( y ∈ x_i ↔ ⋁_{j∈J_i} y = x_j ).
D   := ⋀_{i=0}^{332} D_i.
```

An empty disjunction means false. All displayed labels, ordered pairs and tuples can be expanded in this language using finite set formation; the diagram does not add a function symbol or axiom to ZFC. Empty set existence, Pairing and Union prove existence of each indicated finite set from earlier ones (finite induction in the metatheory, then existential introduction); Extensionality proves its uniqueness. Since no two index lists are equal and all children's indices precede the parent, finite induction additionally proves that distinct node indices designate unequal sets: a child in the symmetric difference distinguishes their memberships, using already proved distinctness of earlier children. Consequently for known node variables every true or false equality and membership atom has a ZFC derivation from the diagram. This is a direct syntactic proof construction, not an assumption that ZFC has a model.

More generally, fix any closed bounded formula in equality and membership with such named-set values (and bounded variables ranging over them). For a bounded universal over `x_i`, the finite diagram reduces the assertion to the conjunction of its instances at `x_j`, `j∈J_i`; the existential reduces to the disjunction. Induction on the formula structure using the atomic proofs and elementary classical predicate logic gives a derivation of the formula if true in this finite diagram, or of its negation if false. Eliminable abbreviations for pairs, graphs, finite products and set intersections are justified by their usual equality/membership definitions and the same diagram. For the singleton powerset/finite-family step, the preceding unbounded subset argument by Extensionality explicitly proves no other subsets exist; finite ordinal bijections witness finiteness. This avoids treating enumeration of only listed candidates as a proof of power-set completeness.

Apply these constructions to the field, term space and each typed data and formation clause in §§1–3. ZFC proves existence of the indicated finite tuple of sets and proves the specialized formation-model predicate on it. With the chosen coding, existential generalization therefore gives the claimed parameter-free existential model statement. The source does not pin down a literal syntax tree for `σ_DSD`; the coding and clause expansion are supplied here as a mathematical derivation candidate. No claim that a full machine-checked Hilbert/sequent derivation of that exact syntax tree has been produced. The separate bounded-formula replay supplies ten actual formula schemata evaluated using only equality, membership, connectives and bounded quantifiers; it is not a checker of the external unbounded ZFC derivation. In particular an executable witness check alone does not entail `ZFC ⊢ σ_DSD` without this source correspondence and proof argument.

## 5. Evidence, negative controls, and remaining gate

`construct_witness.py` builds nested frozensets; `verify_witness.py` separately loads the extensional node DAG and decodes Kuratowski pairs and graph functions by membership, without importing the constructor. It computes predicates, derived sets, graph restrictions, candidate universe, admitted channels, complete finite-family domain and composite sums from raw data. 22 aggregate checks, 58 field and 20 module equations pass. 10 semantic mutations and 5 malformed-DAG mutations are rejected at the expected gates. Two executions with different hash seeds generate identical witness and verification bytes. The additional `verify_bounded_formula.py` expands Kuratowski pairs, nested tuples and graph lookup into bounded membership/equality formula schemata, using the DAG reader but not the semantic checks. Ten formulas (the record labels, empty signature/disabled-negligible profile, four axioms, three closures including the singleton case of VII, and local-graph restrictions) evaluate true; three false logical controls and a mutation of each of the seven corresponding clauses evaluate false; replay outputs match byte-for-byte. The all-subsets completeness step is the external singleton lemma in §3, not falsely represented as a bounded quantifier over only supplied families. No external empirical data. This is a finite concrete proof-obligation witness and an external mathematical proof argument, not an automated verification of ZFC's consistency or a formal proof of every model in the paper.

Independent review requested: (1) source-to-encoding fidelity, particularly empty material signature and all closures; (2) finite-diagram derivability lemma, bounded/unbounded distinctions, and existential generalization; (3) whether to specify the exact membership-language syntax tree and run a dedicated proof checker in the next phase; (4) editorial optional note below. Keep Cor7.2 in `OPEN-FORMAL` until that policy is resolved; record `WITNESS_CHECKED` independently. No manuscript release or proof-count increment.

## 6. Optional editorial candidate, not an applied edit

The existing statement is supported by an elementary finite construction; this audit does not establish a mathematical error. If the author prefers to make the chosen coding explicit, a short sentence after the proof's existing ZFC sentence (before the final model-class sentence) suffices. No new thesis or external citation is required for this standard finite construction.

EN: “For example, take the two-element field with its finite operation graphs, singleton support and singleton formation carriers, use Kuratowski pairs to encode tuples and function graphs, and take the zero term space. All the resulting data are hereditarily finite sets; the primitive and closure conditions reduce to the finite checks of the construction above.”

KR: “예를 들어, 유한 연산 그래프로 부호화한 두 원소 체, 한 점 지지와 한 원소 형성 담체를 취하고, 쿠라토프스키 순서쌍으로 튜플과 함수 그래프를 부호화하며, 항 공간은 영벡터공간으로 둔다. 이로써 얻는 모든 자료는 유전적으로 유한한 집합이며, 원시공리와 폐쇄절의 조건은 앞선 구성의 유한한 확인으로 환원된다.”
