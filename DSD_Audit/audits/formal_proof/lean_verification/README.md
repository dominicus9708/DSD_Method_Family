# DSD formal verification (FPA-Lean L00)
2026-12-25 KST · author of the DSD manuscripts: Kwon Dominicus.

**Status at initial registration:** PREPARED / KERNEL_RUN_PENDING / SOURCE_TRANSLATION_REVIEW_PENDING / FULL_FPA_OPEN. Kernel results must be taken from the actual CI run for the relevant commit, not inferred from the existence of this code. This is a new proof-assistant layer, not a replacement for the Python audits.

## Frozen input and scope
- FAS P13: `DSD_Formation_Axiom_System_EN.pdf`, 2026-11-09, 34 pages. Project-copy SHA-256 `ce7cf295a1581154a4d5d2d125affbd6ffc1041f34c9687711fcebd5b8240bec`. The earlier binary P13 PDF has SHA-256 `40f322e5da7f7d93739a034042947890e54c2c0ebc7ee1bd351d24863486ba2d` (previous text/render equivalence audit, not binary identity).
- PAS original 2026-09-01 23-page P0 SHA-256 `03a7e5693b73f0332e71a5eb83483e4f3539fc940d5368d5eec1523867e3d79c`; active source P53 EN A WORKING, Git blob `e863eeced17c4a5a8a21f75432d5aedf51879ffd` at baseline commit `6a450f3fd4251b91c3b9784a6e934feef0e75e56`. [P53 source](../property_axiom_system/versions/2026-09-01/P53_indexed_descriptor_and_staged_proof/DSD_Property_Axiom_System_EN_P53_A_WORKING.tex). A-core working selection only; B1/B2 unselected. Preserve P0/P27/P50–53, prior FAS/PAS evidence and all publication records.
- Original papers employ typed set-theoretic ZFC. Lean's type theory is not automatically a formalization of all ZFC claims. State and later justify the correspondence (carrier sets, equality, dependent families, size, universe levels, finite subsets, choice); Isabelle/ZF or a separate set-theory encoding may be needed for claims explicitly about ZFC. This project currently works with same-universe Lean types as typed carriers.
- FAS five-coordinate channel identity (including value), Option assignments, IV/VI/trace and finite sum fragment; no complete anchoring, relational material, negligible status, independence, map/branch theorem, or existence verification yet.
- PAS one active profile with typed input, prerequisites and values; two independent counterpremodels, no converse, C1 reduced-record inverse laws, local derived transport. The full Stage-VI adapter, ordered dependent profile product, declared/available index family, kind status, full strict comparison and full-model existence still need translation. A witness uses Nat 0/1, not the manuscript's real-valued witness. Do not equate a local theorem with the manuscript's entire theorem.
- 22 theorem declarations registered in Audit.lean, all initially **UNRUN**. The dependency gate accepts only Lean standard `propext`, `Classical.choice`, `Quot.sound`. No proof placeholders, domain postulates, untrusted native decision procedures or unchecked shortcuts. Dependency checking is not an assertion of the truth of the manuscript translations.

## Toolchain
- Lean 4.19.0, Mathlib v4.19.0 commit c44e0c8ee63ca166450922a373c7409c5d26b00b; stable compatible baseline selected deliberately (not claimed newest). [Pinned Mathlib lean-toolchain](https://github.com/leanprover-community/mathlib4/blob/v4.19.0/lean-toolchain). [Official Lean CI](https://github.com/leanprover/lean-action). Lake records resolved transitive dependencies; freeze the actual generated lake-manifest.json after first successful run, before declaring a reproducible release.
- Install elan (official instructions: https://lean-lang.org/install/). At repository root:
```sh
cd DSD_Audit/audits/formal_proof/lean_verification
lake update
lake exe cache get
lake build
lake env lean -DwarningAsError=true DSDFormal/Formation.lean
lake env lean -DwarningAsError=true DSDFormal/Property.lean
set -o pipefail
lake env lean -DwarningAsError=true Audit.lean | tee lean-audit.log
python3 check_axioms.py lean-audit.log
```
Use Bash for the pipeline; on Windows use Git Bash/WSL, or run Lean normally and save its report with an equivalent exit-code-preserving command. Inputs: Lean modules, pinned toolchain, audited source refs; outputs: .lake build cache, lake-manifest.json, lean-audit.log, gate status. CI archives the log and manifest. Source translation and proof status must remain distinct.

## Continuation protocol (ChatGPT/Claude)
Read this README and PROOF_OBLIGATIONS.md, the original frozen source and latest FPA/P53 evidence. Add a statement with ID and exact manuscript location before proving. Review that the Lean statement has the same domain and hypotheses; record any narrower fragment as such. Keep premodel separate from admitted core, derive definitions rather than assume target conclusions, explicitly model domain distinctions. Prove a theorem or preserve a counterexample; check that assumptions are satisfiable using positive controls. For each milestone report toolchain, source hash, exact Git commit, CI run ID, theorem name, type and dependency list, scope/translation review, unresolved obligations and failed attempts. Never promote finite enumeration or a parser/build pass to universal proof. Separate theorem validity in its formal model from source correspondence, mathematical consistency/metatheory, empirical claims and peer review. Do not alter manuscripts or published versions without a separately justified revision.

## L00 verified / L01 extension (2026-12-25)
See evidence/L00_RESULT.json, evidence/L00_475c37f2_dependencies.txt, and committed lake-manifest.json for the actual 22-theorem run. To replay the locked build do not run lake update; use lake exe cache get and lake build. Run Audit.lean and check_axioms.py. L01 adds FormationL01.lean and 28 declarations; see L01_PROOF_OBLIGATIONS.md for scope and new execution status. Source and prior code remain unchanged. L01 is a separate new file; L00 result describes the exact earlier commit.

L01 actual result: 50/50 in two CI runs on 1749d790 (28 new FAS, 22 L00 regression); exact output evidence/L01_RESULT.json, evidence/L01_1749d790_dependencies.txt. Manifest byte-identical to L00. Full source and publication status unchanged. L02 next.

## L02 extension (2026-12-25)
41 new FAS declarations are registered in FormationL02.lean; 91 total registered. See L02_PROOF_OBLIGATIONS.md for manuscript mapping, explicit relative inputs W/T, finite-family correspondence and limits. Strict module audit extended to FormationL02.lean. Status PREPARED / KERNEL_PENDING until actual evidence. L01 result remains frozen.

L02 actual result: 91/91 in push 51639817285 and PR 51639826993 on e259d428 (41 new FAS, 50 regression). FAS 80, PAS 11. 26 no dependencies; all remaining depend only on permitted standard Lean axioms. Exact reports match both jobs and recovered artifact; manifest byte-identical to L00/L01. See evidence/L02_RESULT.json and evidence/L02_e259d428_dependencies.txt. First two failed diagnostics preserved. No source-paper change; full FPA and source correspondence remain open; L03 strict maps and branch/extension next.

## L03a/b (2026-12-26 KST)
L03a 97/97 actual dual CI on e1142433; recovered report and lock manifest match, evidence/L03A_RESULT.json. New module was not yet individually checked with warningAsError, now added to workflow. L03b 26 concrete primitive map declarations; 123 registered total. See L03_PROOF_OBLIGATIONS.md for fixed kind/value family scope and remaining E1/E7/E9, dependent reindexing and full stage-comparison obligations. New CI pending, do not promote before kernel and dependency evidence.

L03b actual result: 123/123 in push 51921917196 and PR 51921921166 on 9a0a9389 (26 new FAS, 97 regression unchanged; FAS 112, PAS 11). All six standalone module checks with warningAsError passed, closing L03a oversight. Exact registered report matches both CI logs and recovered artifact; 50 have no axioms (21 of 26 new), the other 73 use only permitted standard axioms. See evidence/L03B_RESULT.json, evidence/L03B_9a0a9389_dependencies.txt, and both first failure diagnostics. No source/manuscript changes. Full FPA OPEN. The SOURCE_BASELINE registration-time UNRUN labels are historical; latest_effective_evidence is authoritative for current kernel status.

For local replay of the current registered set, use the committed manifest without `lake update`; follow all six standalone strict checks and exact Audit pipeline in `.github/workflows/dsd_lean_formal_audit.yml`.

## L03c (2026-12-27 KST)
Claude independent logical restriction-stage module registered without proof-term changes; exact 17 new declarations and all 123 previous reports checked in push 51982933653 and PR 51982945700 on 8da83373b4c4ea3cafb6ead70d124c461ff50ae9. Both complete builds, all seven strict individual module checks and the exact 140-report gate passed. Both downloaded ZIP digests verified; identical lean-audit.log SHA-256 74dc743aba984e16d05582ea8b8edf991249d9e3a8f1dcc6e206f4e80247d563, manifest SHA-256 21ff23a1984bdcbeb8363d648ca6e65b77b14291f6f9336ed2fac5529e622062. All 17 new reports dependency-free, prior 123 byte-equivalent; 67 axiom-free, 73 allowed-standard-only; FAS-oriented 129/PAS 11 (including abstract fragments, not distinct manuscript theorem counts). See evidence/L03C_RESULT.json and L03c_PROOF_OBLIGATIONS.md. Full FPA OPEN, complete source correspondence and full b=2 model formalization pending; no main merge or publication.
