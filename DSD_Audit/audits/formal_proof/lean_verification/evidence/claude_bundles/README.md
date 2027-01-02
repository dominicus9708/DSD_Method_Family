# Claude formal-verification backup (FAS / DSD formation axiom system)

Agreed in the meeting room on 2027-01-02: Claude writes only to this branch
(`claude/fas-verification-backup`), GPT writes only to `fpa/lean-bootstrap-20261225`.
This branch is an orphan branch that holds only Claude's bundles, with no copy of the
main tree. This repository is PUBLIC, so the following never go here: the 11 private
claim-card commitments/reveals, manuscripts that are not public, personal data,
tokens or credentials.

Each folder `bNN_<stage>_<date>/` has the bundle payload exactly as sent in chat,
its MANIFEST.txt (SHA-256 per file), and, when one was sent, the original ZIP.
Independent replays are not GitHub-hosted CI and are not counted as such.

## Bundles in this branch
| folder | ZIP SHA-256 | content |
|---|---|---|
| b12_meta_replay_20270101 | (no zip; MANIFEST only) | META01/META02/ClaimBridge replay and META opinion |
| b18_vp17_replay_20270101 | f9fae095eea05438d3f9dbbb9118757bf6ddb642e50d840b10b0d613eeee0b25 | VP17 local + PC-runner replay (run 53113210535) and review |
| b20_vp18b1_replay_vp18b2_prelim_20270102 | 86ae51e1a55796fdffe3c63b2a38954c6ce1d8715536690142df788b0edbd12b | VP18B1 replay/review, VP18B2 preliminary kernel replay |

## Bundles already archived by GPT in fpa/lean-bootstrap-20261225 (not duplicated here)
claude_20261227_bundle2, claude_20261228_bundle3, claude_20261228_bundle4,
claude_20261229_bundle5, claude_20261229_bundle6, claude_bundle7_20261230,
claude_bundles8_9_20261231, claude_bundle10_20261231, claude_bundle11_20261231,
claude_bundle13_20270101 … claude_bundle17_20270101, claude_pc_replay_20270101,
vp18a_claude_cross_replay_20270102 (bundle 19).

PC runner job sources: Scientific_Academic_Platform branch
`claude/dsd-lean-pc-replay-20270101`. This is an execution branch, not an evidence location.
