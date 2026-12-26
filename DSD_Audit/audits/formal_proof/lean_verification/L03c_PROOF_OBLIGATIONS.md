# L03c — FAS-R01 restriction-stage obligations (2026-12-27 KST)

## Status and provenance

Registration on the existing FPA working branch, based on 68474d8717c4f558c83e452c0984449198855e95. Claude's Notion research-room module is preserved byte-for-byte (156 lines, 7864 bytes, SHA-256 `05d3163105c6d40cd895fa8744814ebff46dfe4177f25b864ef6f3f3634a4e8c`, independently matched on retrieval). Claude reported Lean 4.19.0 core standalone checks and 17 dependency-free declarations; that independent execution report is not the repository's CI result. 17 additional registered reports; 123 prior + 17 = 140 registered, pending CI. No main merge, manuscript edit, release approval, or source-lock decision.

Notion source: https://app.notion.com/p/44281f51e7fa80a1aaa6f75592039e6a (Claude request, L03c, 2026-12-27). Candidate manuscript review: https://app.notion.com/p/44281f51e7fa8151a580ed5fafff5650.

Source reference: project FAS P13 EN PDF SHA-256 ce7cf295a1581154a4d5d2d125affbd6ffc1041f34c9687711fcebd5b8240bec. Def. 2.1, §3.1 Axioms I and II (identity clause), Def. 3.5 and Def. 6.15 S3; FAS-R01 candidate §3.1/§7.5. Mappings below identify the logical fragments, not completed full-signature translation. For a fixed regime, ConfAdm(p) abbreviates all three primitive configuration predicates Adm_cfg(p), LC(p), BC(p). E and P abstract the two candidate carriers. The full FAS additionally has material, anchors, soundness, typed value/role/term/channel and closure data.

| Lean namespace / theorem | FAS-R01 obligation and scope |
| --- | --- |
| Agenda1.psi_iff_psiS | VP-F-A1 / F02: Def.2.1 witness formula simplifies under Axiom I + II identity; no change to primitive definition. |
| Agenda1.psi_invariant_in_Res | VP-F-A1 / F02: fixed DesE, AdmE, Realize and ConfAdm; both restriction relations satisfy identity premise. Only Psi invariance directly formalized; A*, Kdes, C and Comp need the further fixed-data source argument. |
| Agenda1.identity_clause_needed | VP-F-A2: Unit witness with empty Res, true DesE and realization/admission; dropping II identity defeats uniform equivalence, not full primitive-axiom independence. AdmE can be chosen true. |
| Agenda1.L_axioms | VP-F-A3: two-expression L satisfies I and II identity fragment; not II soundness, III, V, closures. |
| Agenda1.M_axioms | VP-F-A3: analogous M fragment. |
| Agenda1.same_Psi | VP-F-A3: equality of configuration-witness truth for both example relations, not complete operational records. |
| Agenda1.p_describable | VP-F-A3: L has explicit Psi witness for p. |
| Agenda1.no_Res_preserving_map | VP-F-A3 / F07: no f : Ex → Ex preserves AND reflects Res (biconditional). Forward-only preservation is not excluded. This is stronger than the candidate's required bijective case; Def.6.15 S3. |
| Agenda1.trace_L_has_Hh | VP-F-A3 / F04: L has fixed p's (H,h) restriction-realization predicate. |
| Agenda1.trace_M_lacks_Hh | VP-F-A3 / F04: M lacks that pair. |
| Agenda1.trace_both_have_hh | VP-F-A3 / F04: identity witness in both. TrPair is the logical part of Def.3.5, not the complete seven-tuple trace with assignment graph and role. |
| Agenda1.psi_iff_psiS_weak | VP-F-A1/A2: weaker sufficient condition DesE(h) ⇒ Res(h,h). |
| Agenda1.axiomI_needed | VP-F-A2: Unit countermodel to uniform equivalence after deleting I while keeping identity clause vacuously. No full FAS independence inference. |
| Incoming.incoming_sufficient | VP-F-A1/A2: Incoming alone suffices for all p and arbitrary Realize/ConfAdm. |
| Incoming.incoming_uniform_necessary | VP-F-A2: with Inhabited P and unrestricted Realize/ConfAdm, uniform equivalence forces Incoming; constructive witness. Not unconditional in full constrained FAS or for fixed p. |
| Incoming.incoming_not_necessary_pointwise | VP-F-A2: explicit fixed-realization example with false Incoming and preserved pointwise equivalence. |
| Incoming.I_IIid_implies_incoming | VP-F-A1/A2: standard FAS I + II identity entails Incoming; not a new primitive axiom. |

## Remaining gates

- Full ZFC-to-Lean source correspondence and dependent signature/typing validation remain open, as do the complete b=2 model and I0/I1 identity tuple proof in the full Lean model. VP01's Python complete finite witness and manuscript hand proof remain separate evidence; I0/I1 are true by identical declared background, not computed enumeration. Same operational C/Comp is not a common fixed Stage-VI base for PAS. No inference about time evolution or physical validity.
- CI: use current GitHub-hosted ubuntu-latest workflow, strict individual module plus full lake build and exact 140 matching reports. Verify all prior 123 dependency reports unchanged and all 17 additional reports are dependency-free, archive exact log/evidence separately; do not count independent Claude results twice.
- Incoming is an explanatory role condition only; no new axiom or mandatory manuscript theorem. Manuscript R01 editorial recommendations and owner approval are separate.

## L03c (2026-12-27 KST)
Claude independent logical restriction-stage module registered without proof-term changes; exact 17 new declarations and all 123 previous reports checked in push 51982933653 and PR 51982945700 on 8da83373b4c4ea3cafb6ead70d124c461ff50ae9. Both complete builds, all seven strict individual module checks and the exact 140-report gate passed. Both downloaded ZIP digests verified; identical lean-audit.log SHA-256 74dc743aba984e16d05582ea8b8edf991249d9e3a8f1dcc6e206f4e80247d563, manifest SHA-256 21ff23a1984bdcbeb8363d648ca6e65b77b14291f6f9336ed2fac5529e622062. All 17 new reports dependency-free, prior 123 byte-equivalent; 67 axiom-free, 73 allowed-standard-only; FAS-oriented 129/PAS 11 (including abstract fragments, not distinct manuscript theorem counts). See evidence/L03C_RESULT.json and L03c_PROOF_OBLIGATIONS.md. Full FPA OPEN, complete source correspondence and full b=2 model formalization pending; no main merge or publication.
