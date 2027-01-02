# L03a/b — stage-comparison and concrete primitive maps (2026-12-26 KST)

Frozen FAS P13 2026-11-09, project PDF SHA-256 ce7cf295a1581154a4d5d2d125affbd6ffc1041f34c9687711fcebd5b8240bec. Existing L00–L02 code and paper unchanged.

L03a: six abstract comparison-set lemmas in FormationL03Comparison.lean. Actual push/PR 51918667384/51918671434 passed 97/97 registered declarations on e1142433. This prior run did not independently lint the new module with warningAsError; the next run explicitly closes that gap. No claim that abstract hypotheses are proved for all P13 descriptors.

L03b: FormationL03Maps.lean uses actual Formation.Premodel, Formation.psi, Formation.admitted, L02.Admitted and assignmentDomain. It is a typed fragment with arbitrary expression, material, configuration and role carrier maps, fixed quantity kind type K and value family V, and separate pointwise value maps. Material signature/anchor support, exact negligible metadata, distinguished-zero preservation and general dependent re-indexing across K/K' are NOT yet encoded in this map. Term compatibility is an independent hypothesis, with an additive monoid homomorphism sufficient for finite sums. Do not call this complete P13 E1–E9 or a full ZFC category.

- Def.6.2 / Prop.6.3: Forward, forward_psi, forward_active_union, forward_channel, finite_composite_transport (injective induced channel map explicitly required).
- Def.6.4 / Thm.6.8: Reflect, InjectiveParts, WitnessReflect, Embedded; embedded_psi_iff, embedded_channel_iff, admitted_map_injective. Witness reflection is separate and not assumed to follow from injectivity.
- Thm.6.5: forward_identity, reflect_identity, injective_identity, surjective_identity, forward_comp, reflect_comp, injective_comp, surjective_comp, channel_comp, embedding_identity, embedding_comp. These are component identity/composition obligations, not formal CategoryTheory instance.
- Prop.6.11 / Cor.6.12: witness_reflect_of_surjective, graph_domain_iff, strict_fragment_embedding, strict_fragment_iff_bijective_embedding, candidate_channel_injective, candidate_channel_surjective, admitted_map_surjective. Domain equivalence is derived from full graph equivalence and pointwise surjectivity. Dependent value is included in channel injection.
- Thm.6.17 / Cor.6.18: stage_three_psi_iff proves transport under only the Stage I–III predicate/edge equivalences and surjectivity of expression map. Derived psi equivalence requires no assignment/role/term preservation. Full comparison sets, equality I3=I4 including all E1 coordinates, symmetry/invariance for exact comparison tuples, strict inverse maps, and §7 finite witnesses remain OPEN. L03a abstract no-stage-four-branch requires equality explicitly.

Registration: 26 new concrete declarations plus 6 L03a and 91 L00–L02 = 123; actual CI pending at registration. No manuscript edits or main merge; preserve all failure records. 

Actual L03b result: 123/123 in two CI runs on 9a0a9389, all strict standalone module checks and exact dependency report. See evidence/L03B_RESULT.json for exact declaration names and both first failed build records. Source correspondence and remaining obligations above are unchanged.
