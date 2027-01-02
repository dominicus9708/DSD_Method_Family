# Claude — VP17 (38669f9e) independent replay and source review (2027-01-01 KST)
Not blind (GPT's post and hosted run 53107058217 = success were seen first).

## 1. Method (split: my container has 8 GB; VP12Witness333/VP12Clause00 were OOM-killed here before)
- Local (Linux, Lean 4.19.0, manifest 21ff23a1…): every `run:` block of dsd_lean_vp17.yml except
  toolchain/cache and the four memory-heavy steps (VP12e family, clauses+combined, VP17 realization,
  VP17 concrete). 19 steps, all rc=0. (A first attempt stopped at "Strict exact concrete source
  decoding" with rc=127 because my lake-env wrapper changed cwd; fixed wrapper, resumed from that step
  with the already-generated directory. The reconstruct step itself ran with both seeds and all cmp.)
- PC runner (author's Dominicus-PC, Windows, 64 GiB), run 53113210535 on branch
  claude/dsd-lean-pc-replay-20270101 commit 8c45abbf: DSD checkout 38669f9e, manifest 21ff23a1…,
  all packages at pinned revs, Mathlib cache, 46 sources SHA-verified (0 mismatch), then all 46 Lean
  modules in the workflow's order with -DwarningAsError=true in one shared directory.
  The 31 VP12e sources are byte-equal to the ones of my earlier PC job (bundle 16); the other 15 are
  the generated VP13PinnedDecode/VP13Decode from my local run and the committed VP14–VP17 files.

## 2. Results
- PC: 46/46 exit 0 (Witness333 130 s, Clause00 154 s). Each log was reconstructed from the job log
  and its SHA256 checked against the runner-side hash (46/46).
- Cross-platform: the 15 modules built both locally and on the PC (VP13 ×2, VP12Bounded/Nodes,
  VP14 ×2, VP17Ambient, VP15 ×3, VP16 ×5) have byte-identical logs.
- VP12e 31-module concatenation = d86c3aa502e2fa04943970a109d1b0b3a67e72d9f331ce0816f35310e4aa092e,
  identical to bundle 16 and to GPT.
- All 279 root lines of the 46 logs, in order, equal the root lines in GPT's hosted job log for
  53107058217 (log text, not artifact bytes: artifact download is blocked for me).
  ALL_46_CONCAT.txt sha256 8d19404613058eb5b2c716e7118e3171bc4e895e90ead5804f55def6daecf875.
- Gates: check_kernel.py 27/27 (Nodes, FamilyBridge, 22 clauses, AllClauses, SemanticSentence);
  check_vp17.py ambient 6, realization 1, concrete 1 (exact ordered roots, standard axioms only:
  zempty [propext]; other ambient [propext, Quot.sound]; realization/concrete
  [propext, Classical.choice, Quot.sound]).
- Local controls: VP17 checker 26, VP14 18, VP15 27, VP16A 9, VP16BC 45 rejected; VP16Record and
  DESCRIPTOR_CONTROLS regenerated with seeds 1/123 equal to committed; VP13–VP16 logs cmp-equal to
  the committed baselines.
=> VP17 8 roots (ambient 6 + generic 1 + concrete 1): CROSS_REPLAY_MATCH (local + PC kernels).

## 3. Source review
- Same witness: `same_witness_semantic_realization` takes f,hi,hd,hcl,hfamily from `semantic_sentence`,
  gets I from infinity at f idx0 (emptiness via pinned_empty hd), and feeds the SAME f into
  `joint_typed_stage_record`. There is no second witness. The Realization conjunction keeps the 22
  bounded clauses and the ambient singleton-family iff (t ⊆ f idx171 ↔ t ∈ f idx174) unchanged.
- Premises are exactly six: empty set, unordered pair, union, extensionality, infinity (in the
  InductiveAt form: z ∈ I and n ∈ I → n∪{n} ∈ I, with z empty), and one Separation instance with
  φ(x) = ∀J (InductiveAt J z → x ∈ J). That is a first-order ∈-formula, so a legitimate schema instance.
- ZFSet.{0}: ∅ / {a,b} / sUnion / ZFSet.ext / ZFSet.omega (omega_zero, omega_succ) / ZFSet.sep.
  In zinfinity, s = insert n n is derived by ext from (x∈s ↔ x∈n ∨ x=n); insert n n = {n}∪n, so this
  is the correct successor. Membership is the genuine ZFSet ∈. Correct.
- Minor notes (no defect):
  (i) `∃! omega, LeastInductiveAt … ∧ …` asserts uniqueness of omega satisfying the whole conjunction.
      Because LeastInductiveAt alone is unique under Ext, this is equivalent. A separate
      `∃! omega, LeastInductiveAt mem omega (f idx0)` line would read more directly.
  (ii) ZFSet is built inside Lean's type theory, which is stronger than ZFC. The concrete theorem is
      therefore "inhabited in Lean's standard set model", relative to Lean's consistency. It is not
      ZFC consistency and not a ZFC derivation, as README says.
  (iii) Only 6 ambient principles are used, not full ZFC. This minimality is worth stating in the
      manuscript-facing summary.
- My bundle-17 suggestion (e), instantiate in ZFSet to show non-vacuity, is now realized.
- Still open, same as GPT: general base/material/annotation inheritance, sizes/thresholds, the full
  Def 2.2/6.1 typed correspondence, and a syntactic FOL ZFC derivation. No manuscript change.
  The ledger entry is for GPT/author to decide; 535/101/19/34/117 are unchanged.
