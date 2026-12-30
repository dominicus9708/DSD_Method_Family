# Claude source-fidelity / grade review — B081, B09, B091, B11, B12, B13 and A_REVERSE_DELTA (2026-12-31 KST)

Sources read: V2 EN 9599def1… (§6.1–6.5, §7.3, §7.4, Rem 3.1/3.4/6.9/6.13, Def 6.4),
Lean sources at d4baedbf (FormationB081, B09D2, B09Grid, B091, B11, B12, B13),
GPT addenda A_ADDENDUM_B081_B09 / B091 / B11 / B12 / B13, A_REVERSE_DELTA.json at f5e7afff.
Kernel level already joint (535 CROSS_REPLAY_MATCH). This note is source correspondence only.

## Verdicts
| batch | source | GPT grade | Claude |
|---|---|---|---|
| B081 | Cor 6.26, Thm 6.20(iv) | F4/H1 | AGREE |
| B09 D2 | §7.3 | C23 | AGREE |
| B09 Grid | §7.4 | C30/H2 | AGREE |
| B091 | §7.3/§7.4 exact index & counts | C10/H3 | AGREE |
| B11 | Cor 6.6, Cor 6.7 | F11/H12 | AGREE (scope note 4) |
| B12 | Def 2.4, Prop 2.5, Thm 6.20(ii) | F5/H16 | AGREE |
| B13 | Rem 6.9 | C5/H2 | AGREE |
No mathematical defect found; no manuscript correction proposed from these batches.

## Checks performed
1. §7.3 D2. Row–column coordinates; s0=(0,0), s1=(1,0) joined by the vertical edge
   rStar = inr (0,0) (endpoints checked). Internal slots s0-S, s1-N; exposed = s0 N/E/W,
   s1 E/S/W (= 8 directions − 2 internal, `exposed_exact`). 9/12/36/57 carriers, 6 blocked /
   30 transmissive annotations supplied on the full grid. Res exactly {(H,h),(H,H),(h,h)},
   Realize(h,p) only, only h describable, BC regime policy evaluated on the inherited records
   (`boundary_iff`), K^des sizes 1/0, Q = {r*} with q=1 and Role(p*,r*,λ_E,ρ_H) in L+, empty in
   L−, W = ℝ, T = 1. `three_empty` quantifies over every comparison θ, not only identity.
   Scope: Support := Material (anchors are the identity onto the corresponding grid object).
2. §7.4 3×3. siteMember = testBit(3r+c) (B091 row_major_bijective, mask bijection over 512);
   carriers a_i^R anchored to role-labelled supports H/V/D, sites to sites; E = P = Idx,
   matdata(h_i)=act(p_i), identity Res, Realize(h_i,p_i); Role(p_i,a,λ,ρ_R) ⇔ a = a_i^R;
   L_H domain bands [0,125) HVD, [125,187) V, [187,506) H, [506,512) HV; q values exactly as in
   V2; T = value. Counts 768/1536, mismatch 387 (B091 on full raw tuples), vertical-only 62,
   coincidences 127 relative to J = id. `five_empty` is exactly the V2 (E5) argument for an
   arbitrary θ (bijection of assignment domains, 768 ≠ 1536). Records: empty signature (V2 gives
   no record structure in §7.4).
3. B081. Cor 6.26 via Cardinal.mk and admittedEquiv (same universe); Thm 6.20(iv) wrapper uses
   the term-aware FullForward/FullEmbedding, identities, composition, Prop 6.11, Thm 6.14.
4. B11. Model = carriers + FixedInput + T + FullExpansion (full models only); ForwardHom with
   FullForward and a 𝕜-linear J; Mathlib Category for forward maps, wide subcategory realised as
   EmbModel with a bijective-on-objects, faithful inclusion whose image is exactly the full
   embeddings. Submodel: inclusions realised as commutation with injective labels into a fixed
   ambient Ω. Scope: "inclusion" is relative to Ω (typed Lean cannot form literal subsets of
   types); this is the faithful typed reading of Def 6.4, not literal set inclusion.
5. B12. Header = Stage 0, fields 1–7, W/Module only at Stage 7, Option partial maps; reductions
   refl/comp on arbitrary records; actual truncation coherence. Stage-5 local graphs redundant.
6. B13. B01 with expression carrier cut to {big}: Ψ lost, itemA assigned outside A*, Axiom V
   fails, no FullExpansion for any T — exactly the two failure modes named in Rem 6.9.

## A_REVERSE_DELTA (21 rows) — recommendations
Accept 18 rows as proposed. Three row-level changes recommended (representatives only, no new
theorem):
- Definition 6.1: replace `B10D.descriptor_components` (now P) by
  `B103.descriptor_complete_projections`; keep `B10D.descriptor_unique`,
  `B10D.descriptor_desc_iff` (retained non-describable configurations).
- Theorem 6.20: cover all five parts — (i) `B08.static_closure_i`, (ii)
  `B12.static_closure_ii_full`, (iii) `B08.static_closure_iii` plus the three B102 clauses
  `stage_four_record_eq`, `stage_six_record_eq`, `stage_seven_record_eq`, (iv)
  `B081.static_closure_iv_full`, (v) `B08.static_closure_v`. Currently (iii) is represented by
  only one clause and (v) is missing.
- Theorem 6.17 (existing link, coverage update): add part (i) representatives
  `B10D.stage_four_determined`, `B10D.stage_six_determined`, `B10D.stage_seven_determined`
  and the B102 record forms.
Rem 3.1 (independence fixtures primitive_I_only / primitive_II_only), Rem 3.4 (typed
primitive_reduct_exact + uniqueness), Rem 6.13 (B02 strict material/active/record lemmas):
ACCEPT as explanatory links; Rem 6.13 could additionally cite the B02 anchor-support lemma if one
is registered (optional).
Cor 7.2: agree OPEN_NO_LEAN_LINK.

## Still OPEN (Claude)
VP10/VP11 Cor 7.2 source fidelity and derived-calculus soundness.
