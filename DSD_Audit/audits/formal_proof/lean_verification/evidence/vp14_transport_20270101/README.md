# VP14 — internal finite family and exact composition transport

Status at submission: candidate proof sources, CI pending. This is a distinct
verification layer; do not add its roots to the official 535 or separate 101.

## Frozen target

EN editorial V2 SHA256 9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7.
KR editorial V2 SHA256 0d1e71bf16b16b71c0c78af10af11847733d4e68034e677c3e596b2009641da3.
Clause VII (EN lines 433–445), minimal model Theorem 7.1 and ZFC
realizability Corollary 7.2 (EN lines 1550–1595). VP10 witness SHA256
e9c6a2836dd86a58499b874aed9ab7a2256f17a6a22fff0706cc3f5bd1754a1a.
VP13 exact decode yields the concrete rows 0 (empty), 1 (successor of 0),
104 (singleton W with member 83), 171 (singleton channel carrier with
member 163), 174 (family set with codes 0 and 171), 186 (term graph),
189 (composite graph). These are not new witness data.

## Objective and limitations

1. Construct an *internal* empty or singleton bijection graph in an ambient
   membership structure, using Pairing and a supplied omega satisfying only
   zero membership and successor closure. No least-inductive-set construction,
   and no identification of all internal finiteness with external Set.Finite.
2. Under exact diagram, Pairing, inductive omega and the supplied exact
   powerset specification, show that family membership is equivalent to being
   a subset of the carrier and internally finite. The powerset specification
   is explicitly a hypothesis; VP14 does not assemble the full ZFC proof.
3. Decode the actual ambient channel and term carrier members to Unit, and
   identify the unique typed Finset enumeration of every admitted family,
   ranging over *all* ambient members, not only named nodes.
4. The composite graph agrees with the sum over that exact enumeration using
   the term graph and an injective value encoding. No blanket subsingleton
   assumption on the target additive commutative monoid. This remains a
   zero-term singleton witness, not a nonzero/general model theorem or a
   transported vector-space law. The specialized zero-term result constructs
   the term map rather than supplying a graph-compatibility hypothesis.

19 candidate roots (10 generic, 9 pinned); strict checks require exact name
and order, reject any other lines, duplicate roots, or nonstandard axioms.
Checker self-test has 18 synthetic negative controls. They test the checker,
not the truth of a theorem. VP13's 13+31 existing roots are replayed first;
dependency baselines are copies of the previously archived GPT strict logs
and compared with Claude's independent uploaded strict logs.

## Replay
On the audit branch, run .github/workflows/dsd_lean_vp14.yml. It regenerates
VP12/13 concrete files from the same pinned witness, compares both seeds
and the archived VP13 generation result, compiles with warnings as errors,
then compiles both VP14 files, checks exact roots, uploads raw logs. Keep
all failures and their logs. The branch does not change the manuscript.

## Remaining
Full source-to-typed formation model (record, tuple, GF(2), zero module and
full formation clauses), machine-level ZFC syntax proof versus semantic
conditional satisfaction, independent Clause00 replay resource limit,
and 76 claim semantic coverage cards remain separate. Independent Claude
review: scrutinize the omega interface, exact family conditions, uniqueness,
and term-graph compatibility; replay separately after CI completion.
