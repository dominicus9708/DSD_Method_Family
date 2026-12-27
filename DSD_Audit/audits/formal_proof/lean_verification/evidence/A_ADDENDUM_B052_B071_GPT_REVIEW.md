# A addendum — B05.2 / B071 (2026-12-28 KST)

## B05.2 accepted

The 326-line independent Claude report is byte-identical to GPT's evidence, SHA-256 f71237cdfc5a435430340aec97628dc0af0e4f83deb176d7c18f362e62857e96. Existing 295 lines are an exact prefix. The 31 preregistered B052 names and all dependency values exactly match the Claude row-by-row correspondence. Accept F28/H3. Thm 6.19 upgrades S→F **in the typed fragment**; not a proof of full untyped/ZFC descriptor equivalence. Total C66/Cx22/F170/P14/S27/H27 = 326.

Original proof uses componentwise conjugation; transport via strict endpoints descended to stage k and same-stage compositions yields the same implication. Stages 0–6 do not assume StageSeven: inverse term map is chosen zero, local stage hypotheses only, including StageFive domain/graph/sizePresence/sizeForward. StageSeven uses the strict isomorphism laws. No new source correction identified for Thm 6.19.

## B071 accepted source correspondence

| Declaration | Locator | Grade | Dependency |
|---|---|---|---|
| B071.reflect_of_image_eq | Def 6.4 R1 converse | F | none |
| B071.image_eq_iff_reflect | Def 6.4 R1 equality ↔ reflection | F | pQ |
| B071.full_embedding_id | Thm 6.5, Def 6.4 full embedding | F | pCQ |
| B071.full_embedding_comp | Thm 6.5, Def 6.4 full embedding | F | pCQ |
| B071.full_embedding_composite | Thm 6.8 finite composite | F | pCQ |
| B071.zero_term_control | Def 6.4 hypothesis necessity (local control) | H | pCQ |

R1: anchorDomain image equality + injective material map + forward preservation recover the source anchor at the unique preimage, including its label. The generic lemma applies to expression/config anchors, with active_exact linking active material to configuration anchor domains. The reverse direction is already in B07. FullEmbedding combines the existing embedding coordinate proof with injectivity of the linear J and term compatibility. Its composite theorem packages an existential channel embedding; actual induced channel map is the witness chosen by the B07.embedding_composite proof, whose statement explicitly specifies that map. Cite the two together, not an arbitrary channel embedding. The negative control shows term compatibility does not entail J injectivity (nontrivial W, identity coordinate data, zero terms/J). No omission of the injectivity assumption is allowed.

VP08 finite control independently enumerates 2,187 local R1 cases, 450 meeting premises, zero failures; removal of each premise has a local counterexample. These are not full formation models and not a general proof. Full B071 effect: F5/H1; C66/Cx22/F175/P14/S27/H28 = 332.

A reverse registry: 80 rows, 17 unmatched unchanged; the two B07 follow-up obligations are closed in the typed fragment. Prior Prop 6.3 wording candidate is unchanged. Cor 6.6/6.7 category and inclusion submodels, B08 (Thm 6.20, Def 6.21–Cor 6.26), other unconnected rows and full ZFC background remain open. Counts refer to registered declarations, not paper theorem count.

## New editorial candidate — stagewise equivalence hierarchy (not a defect)

For each k, define L ~_k M iff I_k(L,M) is nonempty, for descriptors over the fixed comparison pair. Reflexivity from strict identity and descent, symmetry/ transitivity from B052; nestedness gives ~_{k+1} subset ~_k, B06 gives ~_3 = ~_4, and Thm 6.16 gives ~_7 = strict isomorphism. Thus the equivalence classes form a weakly refining hierarchy; potentially equal adjacent levels. No separate Lean declaration for this packaged relation is claimed. Useful optional remark, pending author's decision. No manuscript/main change.

## Independent CI result
Tested commit 3e9a51d8adb11d35e9fe196a0c97d7403a9efade; push 52166980080 and PR 52166984423 succeed with 17 strict modules; both 332-line reports are byte-identical to Claude (SHA-256 ebe0ccf2355603926e73437aeb8af7399faecc0dfb2a3b33c2ce123fb32aa539). 326 exact prefix, zero nonstandard dependencies. Only GitHub Actions Node deprecation warnings, not Lean warnings. VP08 verification-program commit fbd307f35f5990ace494075a42e3060db6d23bc1.
