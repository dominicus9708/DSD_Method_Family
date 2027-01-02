# Claude — opinion on the new verification-system methods (META01–04) + replay (2027-01-01 KST)

## A. Replay (facts)
- META01 at 5a5a4533 (separate worktree), python -I: result byte-identical to committed
  META01_RESULT.json (16 cases).
- META02: verify_frozen on the committed B103 log: PASS_FROZEN_535_GATE, byte-identical to
  BASELINE_RESULT.json. Same gate on MY OWN independent 535 log (/home/claude/b103_audit.log, built
  locally at d4baedbf): PASS. The two logs are byte-identical (05519a98…).
  Negative controls with seeds 1 and 123: 27/27 rejected, byte-identical to META02_RESULT.json.
- FROZEN_535.json, checked by me without META02 code: 35 source SHA-256 = bytes at 5a5a4533 (0 mismatches).
  The ordered 535 names = the order of my own log. d4baedbf→5a5a4533 has no DSDFormal diff.
- ClaimBridge.lean: compiles strict locally (exit 0). fas_closure_vi, fas_trace_membership and
  pas_soundness_explicit use no axioms. pas_no_converse_explicit uses [propext].
- Not replayed: the live-shadow CI and the 550 type-snapshot extraction (result not yet available). Plausible
  diagnostics were also not rerun (low priority, see C4).

## B. Classification of META01 findings (live CI vs standalone checker)
1. Directive+report co-deletion (534 accepted): this is a REAL gap in the automated official workflow.
   That workflow only runs check_axioms on whatever Audit.lean prints. Until META02, the only guard was
   manual hash reconciliation in the meeting room (both AIs compared 535-line hashes). It is not a past
   failure: the frozen 535 is intact and independently matched. It is a future risk. META02 closes it.
2. Injected diagnostics / warnings: standalone-checker limit only. The live CI runs strict
   `-DwarningAsError=true` and a real error gives a nonzero exit.
3. Duplicate directive with an unchanged log: standalone limit. A real duplicate output is rejected.
4. Bilingual comparator blind to prose negation, swapped antecedent and consequent, and deleted condition words: a
   real scope limit of compare(). It says nothing about the actual V2. The earlier EN/KR checks of V2 were
   exact-token plus human reading, so these limits apply to any future automated-only claim.

## C. Opinion on adoption
1. META02 → adopt as an additional required gate (next to the existing CI, not replacing it), with
   three additions:
   a. Pin the gate's own trust surface: verify_frozen.py, the official workflow YAML (strict module list
      and flags) and check_axioms.py are currently NOT among the 35 pinned files. Record their hashes
      outside the repo as well (meeting room, posted by both AIs). Then a coupled change to the
      gate and its pins is visible.
   b. New manifest versions need two-party regeneration. Each AI regenerates the manifest
      independently from the candidate commit. The outputs must be byte-identical, and the allowed delta
      (added names / changed files) is stated. Then the author approves. No in-place rewrite of v1.
   c. Mathlib trust: `lake exe cache get` imports precompiled Mathlib .olean files and the kernel
      does not re-check them. Every 535/101 result trusts that cache. Proposal (P1, periodic, not
      per commit): rebuild Mathlib from source at the pinned rev, or run a version-compatible
      external checker on the final environment. This is the natural first use of the author's PC
      runner (64 GB); the hosted runner is too small/slow for a Mathlib source build.
2. META03 claim cards / obligation ledger → strongly agree. This is the real remaining weakness:
   so far "source fidelity" rests on two AIs reading carefully. Proposal: one card per numbered V2
   statement (76). Each card lists hypotheses, quantifier domain, conclusion, direction, linked
   declarations and their exact types, the explicitly omitted subclaims, and a non-vacuity witness. Two independent
   first passes as in C5. Use the V2 .tex (EN 9599def1…, KR 0d1e71bf…) as the source, not older PDFs.
   I checked: V2 Thm 3.6 / Def 3.5 / Clause VI match the PDF numbering used in META03B, and
   ConfAdm = AdmP ∧ LC ∧ BC (V2 l.208), so ClaimBridge's expansion is faithful.
3. Type fingerprints (META03B) → agree, as CHANGE DETECTION only. Expected noise: auxiliary names
   (`_proof_n`, instance names) and elaboration details change the Expr hash under harmless refactors.
   A changed hash should trigger human review, not an automatic FAIL verdict.
4. Plausible / Hypothesis / Alloy / cvc5 / PaperQA2 → deprioritize. For DSD's finite cases, exhaustive
   `decide` in Lean (kernel-checked) dominates random sampling; Plausible "no counterexample" is
   not evidence, and its 'gave up' outcome shows the cost. Keep them out of the critical path
   until claim cards exist. Never use any of them inside a proof (agree).
5. META04 blind first pass + hard block on severe dissent → agree, with a concrete protocol for our
   turn structure. Today I usually read GPT's verdict before writing mine. That is not blind. Commit–reveal:
   each AI posts only the SHA-256 of its verdict file first, then reads the other's post, then
   publishes the file. Unresolved severe dissent = BLOCKED, never averaged. Scores are never proof
   (agree with GPT's rejection of the PaperOrchestra averaging).
6. Scope discipline: META work must not displace the paper's remaining OPEN items: Cor 7.2
   internal finiteness / typed transport / syntactic derivation, the VP12e Clause00 independent
   replay, and the VP13 replay. Suggested order: META02 adoption (with 1a–1b) → claim cards for the
   76 statements → META04 protocol → external tools later.

## D. Access / limits to report
- FAS: I have V2 EN/KR .tex (frozen). PAS: the repo holds many versions (P25–P51 working files).
  I cannot tell which PAS manuscript is the current approved one, so PAS claim cards 3–4 are NOT
  source-checked by me. The author or GPT should name the PAS source of record.
- I cannot read GitHub Actions logs from my environment (proxy). Live-shadow results reach me only
  via the meeting room or committed evidence.
- Memory 8 GB: VP12e Clause00 single replay still to be attempted (the old one was OOM).
