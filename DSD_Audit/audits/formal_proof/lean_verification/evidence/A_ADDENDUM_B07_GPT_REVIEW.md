# B07 — GPT A correspondence review

2026-12-28 KST. V2 EN SHA256 9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7. Original Claude 30 rows preserved.

| Lean declaration | V2 locator | Claude/GPT grade | Dependency | GPT scope review |
|---|---|---|---|---|
| `B07.channel_id` | Thm 6.5 (Φ̂ 항등·합성 공식) | F | — | Accepted, typed fragment.  |
| `B07.channel_comp` | Thm 6.5 (Φ̂ 항등·합성 공식) | F | — | Accepted, typed fragment.  |
| `B07.injective_id` | Thm 6.5 (임베딩 단사성의 항등·합성) | H | — | Accepted, typed fragment.  |
| `B07.injective_comp` | Thm 6.5 (임베딩 단사성의 항등·합성) | H | — | Accepted, typed fragment.  |
| `B07.channel_injective` | Thm 6.8 증명 '성분 단사 ⇒ 유도 채널 사상 단사' | F | pCQ | Accepted, typed fragment. 종속 섬유: 종류 등식 후 값 단사 |
| `B07.ofReindex_channel` | Prop 6.11 보조 (Reindex ↔ 성분별 전단사 종속 사상) | H | Q | Accepted, typed fragment. Equiv.ofBijective, cast 없음 |
| `B07.ofReindex_bijective` | Prop 6.11 보조 (Reindex ↔ 성분별 전단사 종속 사상) | H | Q | Accepted, typed fragment. Equiv.ofBijective, cast 없음 |
| `B07.toReindex_channel` | Prop 6.11 보조 (Reindex ↔ 성분별 전단사 종속 사상) | H | CQ | Accepted, typed fragment. Equiv.ofBijective, cast 없음 |
| `B07.forward_expr_material` | Def 6.2 (F1) 재료·활성 상 포함 | F | pCQ | Accepted, typed fragment.  |
| `B07.forward_active` | Def 6.2 (F1) 재료·활성 상 포함 | F | pCQ | Accepted, typed fragment.  |
| `B07.forward_psi` | Prop 6.3 (Ψ 보존, f_M[A*] ⊆ A*) | F | pCQ | Pointwise Ψ proof uses F2/F3; F1 needed for active membership, not for Ψ itself. |
| `B07.forward_active_union` | Prop 6.3 (Ψ 보존, f_M[A*] ⊆ A*) | F | pCQ | Pointwise active-union preservation; image inclusion follows directly. |
| `B07.forward_admitted` | Prop 6.3 (허용 채널 보존) | F | pCQ | Actual conjuncts: Ψ from witness predicates/relations, active membership from F1, graph from F4, role from F5. |
| `B07.forward_composite` | Prop 6.3 (단사 시 합성 보존) | F | pCQ | F6 and injective admitted-channel map; statement uses linear (not necessarily injective) J, as required by Prop 6.3. |
| `B07.forward_id` | Thm 6.5 (전방 사상 항등·합성, (F1)–(F6)) | F | pCQ | Accepted, typed fragment.  |
| `B07.forward_comp` | Thm 6.5 (전방 사상 항등·합성, (F1)–(F6)) | F | pCQ | Accepted, typed fragment.  |
| `B07.admittedMap_comp` | Thm 6.5 (전방 사상 항등·합성, (F1)–(F6)) | F | pCQ | Accepted, typed fragment.  |
| `B07.term_id` | Thm 6.5 (전방 사상 항등·합성, (F1)–(F6)) | F | pCQ | Accepted, typed fragment.  |
| `B07.term_comp` | Thm 6.5 (전방 사상 항등·합성, (F1)–(F6)) | F | pCQ | Accepted, typed fragment.  |
| `B07.embedding_expr_material` | Def 6.4 (R1) 상 위의 정확한 재료·활성 소속 | F | pCQ | Anchor reflection → exact image equality; converse not registered as a separate theorem. |
| `B07.embedding_active_material` | Def 6.4 (R1) 상 위의 정확한 재료·활성 소속 | F | pCQ | Anchor reflection → exact active image equality; converse not registered as a separate theorem. |
| `B07.embedding_psi_iff` | Thm 6.8 | F | pCQ | Accepted, typed fragment.  |
| `B07.embedding_admitted_iff` | Thm 6.8 | F | pCQ | Accepted, typed fragment.  |
| `B07.embedding_admitted_injective` | Thm 6.8 | F | pCQ | Accepted, typed fragment.  |
| `B07.embedding_composite` | Thm 6.8 | F | pCQ | Requires coordinate embedding and compatible linear J; no term injectivity needed for composite formula (stronger than full embedding consequence). |
| `B07.embedding_id` | Thm 6.5 (임베딩 항등·합성) | F | pCQ | Coordinate identity only; term_id and injectivity of identity J are separate. |
| `B07.embedding_comp` | Thm 6.5 (임베딩 항등·합성) | F | pCQ | Coordinate composition only; term_comp and injectivity of composite J are separate. |
| `B07.strict_embedding` | Prop 6.11 정방향 (엄격 ⇒ 임베딩) | F | pCQ | Coordinates only; full E9 and J bijectivity handled by strictIso_iff_bijective_embedding. |
| `B07.embedding_strict` | Prop 6.11 역방향 (전단사 임베딩 ⇒ 엄격좌표) | F | pCQ | Coordinates only; complete equivalence with terms follows from last declaration. |
| `B07.strictIso_iff_bijective_embedding` | Prop 6.11 (항 자료·E9 포함 '정확히') | F | pCQ | Both directions, explicitly bijective linear J and term compatibility. Accept within typed fragment. |

## Reverse coverage update

No new previously unmatched rows; 80 original reverse rows, 17 unmatched. Retain C66/Cx22/F142/P14/S27/H24 = 295 (previous agreed 265 + F25/H5). Claude explicitly accepted B03.const_preserves H, so no remaining grade disagreement.

Def 6.2, Prop 6.3, Def 6.4, Thm 6.5, Thm 6.8 strengthen general typed cross-kind and anchor-aware representations. Prop 6.11 goes from partial directional F to two-direction F with E9 and bijective J. No claim that full descriptors or ZFC are encoded. Cor 6.6/6.7 and Def 6.4 inclusion submodel remain componentwise/OPEN.

## Scope observations (do not confuse with a counterexample to V2)

- EmbeddingCoordinates has no term map. TermCompatible supplies a linear J and E9/F6 but does not impose J injectivity. Identity/composition of term-compatible linear maps and coordinate embeddings are separately proved. For a fully bundled embedding as in Def 6.4, add the explicit condition Function.Injective J, then show identity/composition of the bundled objects. Example demonstrating why this condition is distinct: identity carrier map, nonzero W, all admitted terms zero, J=0 satisfies TermCompatible but is not injective. The current strictIso_iff_bijective_embedding does require Function.Bijective J, so the claimed Prop 6.11 equivalence is not affected. No change of V2 hypothesis needed.

- R1: B07 derives exact image equations from anchor reflection. The reverse derivation is available mathematically from forward anchor preservation and f_M injectivity: target Some s at f_M(a) makes f_M(a) belong to image of source anchor domain, hence source Some t at a, and forward preservation forces t=s. Register the reverse direction separately if seeking a literal equivalence theorem. Not a flaw in V2.

- Prop 6.3 proof wording: Ψ is preserved by the expression/configuration predicates and restriction/realization (F2,F3). F1 preserves active material, and F1+F4 preserve local assignments. Role by F5. The term equation uses F6 and injectivity of the induced admitted-channel map for the finite summation. No mathematical conclusion change. Prior editorial candidate can be made more precise; EN/KR V2 remains unchanged.
