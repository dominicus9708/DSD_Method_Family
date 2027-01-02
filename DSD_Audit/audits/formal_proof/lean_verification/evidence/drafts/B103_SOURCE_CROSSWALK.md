# Def 6.1 typed projection crosswalk — draft, source first

Source: locked V2 EN 889–907 / KR 906–925; file hashes:
- EN 9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7
- KR 0d1e71bf16b16b71c0c78af10af11847733d4e68034e677c3e596b2009641da3

| Source component | B12 actual record | Evidence in B103 (not yet checked) |
|---|---|---|
| fixed base, scalar field | parameters S, Sig, 𝕜 with Field 𝕜 | type of descriptor, not a data projection |
| material record | header M, records (FixedInput.records) | carrier and interpretation equalities |
| complete E and P | header E, P | carrier equalities, no restriction to DesCfg |
| matdata, act, expression/configuration anchors | header matdata, active, exprAnchor, cfgAnchor | exact anchor-domain/active set and partial-anchor projections |
| AdmE, DesE | Stage 1 pair | pair equality |
| Res | Stage 2 | restriction equality |
| Realize, AdmP, LC, BC | Stage 3 quadruple | quadruple equality |
| DesCfg, Kdes, A | Stage 4 desc, cfgClass, activeUnion | three equalities; psi and activeStar also checked (extra cached data) |
| Λ, Λδ | header K, Stage 5 enabled | carrier and enabled set equality |
| Vλ, zeroλ | header V, zero | HEq for dependent families |
| Qλ, qλ, Γλ | Stage 5 domain, assignment, graph | all three equalities; localDomains and localGraphs are extra cached data |
| size and δ | Stage 5 sizes (Option of NegligibleSpec) | bundled equality; NegligibleSpec contains size, delta and justifying conditions; absent iff kind not enabled |
| role carrier and predicate | header R, Stage 6 role | carrier and predicate equality |
| U, Chan, C | Stage 6 universeSet, channelPred, channels | three exact derived set projections |
| W | Stage 7 W, addW, moduleW | carrier and actual algebraic structure equalities |
| T | Stage 7 term | partial totalized map equality, some T on admitted subtype and none outside |
| composite-family domain | Stage 7 families | set projection and exact closure family equality |
| Comp | Stage 7 composite | partial totalized map equality, sum on admitted family and none outside |

**Limits:** Complete typed projection is not literal equality with a fixed ZFC tuple, a formal proof of individual set-coding, cross-universe equivalence, or proof of the metatheoretic class statement. The exact option-map relation is intentionally stronger than simply returning a numerical zero outside a domain. The additional cached fields do not change the original list. Source comparison is distinct from Lean compilation and must be reviewed independently. B103 is not added to the 522 successfully checked declarations until it passes.

**Before registration:** explicitly bind 𝕜 in the stage_seven_composite call, as B102 showed that a projected expression can fail to carry a scalar-type inference constraint. Preserve B103's theorem statements. No manuscript change.
