# META02 — frozen obligation gate (2027-01-01 KST)

Status: LOCAL_REPLAY_AND_NEGATIVE_CONTROLS_PASS; separate shadow CI proposed. No active workflow replacement, no change to source manuscripts, registered Lean declarations, official 535 count or independent 101 roots.

The historical 535 dependency report has SHA256 05519a980f890542d5e0074608724b67f2b93cc5f37793de172e1bf9c43b7360 and the original Claude report was byte-identical. The source files were retrieved individually from commit 5a5a453318d202b60bd8453f787bd99f56a4dc92 using the public repository connector. All 35 Git blob identifiers independently recomputed from bytes matched the fixed tree. The manifest records exact ordered names/dependencies, 30 DSDFormal module files, root and Audit.lean, toolchain and two Lake files. Its SHA256 is pinned in verify_frozen.py; it is not derived from the candidate registration list at replay time. Matching the source bytes protects historical statements and definitions from unreviewed mutation. It is not a semantic fingerprint theorem for changed/new source.

- Strict report fullmatch, exact ordered declarations/dependencies and unique registration/report/dependency names.
- Source and manifest pinning, source inventory, exact original report bytes. Any unexpected diagnostic/blank row or other corruption is rejected.
- 27 malformed/co-mutated controls all rejected: co-removal, duplication, reordering both streams, altered allowed dependencies, nonstandard axioms, injected diagnostics, invalid encoding, empty, unexpected commands, same-name weakened theorem source, changed bytes/toolchain, source deletion/addition, manifest change.
- One historical valid baseline accepted. Two effective Python hash seeds 1/123 produce byte-identical reports. Existing META01 results retained.
- New independent shadow workflow reruns recorded evidence and the strict live audit separately; existing official workflow remains unchanged. Lack of Lean locally is not reported as live kernel success.
- Future legitimate new declarations require a new reviewed versioned manifest and explicit allowed delta; do not regenerate the old manifest from candidate source or rewrite this hash. This checks a fixed baseline, not all possible Lean syntax, untrusted arbitrary workflows or semantic correctness. Only after independent review consider incorporating this gate into active release CI. Coupled malicious changes to gate and its pins require separate trusted review; this is not an adversarial security sandbox.

## Reproduction (from repository root)
```sh
p=DSD_Audit/audits/formal_proof/verification_program/runs/20270101_META02
l=DSD_Audit/audits/formal_proof/lean_verification/evidence/B103_d4baedbf_dependencies.txt
python3 -I "$p/verify_frozen.py" --repo . --log "$l" --out /tmp/meta02_baseline.json
cmp "$p/BASELINE_RESULT.json" /tmp/meta02_baseline.json
PYTHONHASHSEED=1 python3 "$p/run_negative_controls.py" --repo . --log "$l" --out /tmp/meta02_controls.json
cmp "$p/META02_RESULT.json" /tmp/meta02_controls.json
```
