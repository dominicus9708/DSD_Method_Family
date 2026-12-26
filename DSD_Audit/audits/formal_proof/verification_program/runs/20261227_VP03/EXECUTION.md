# VP03 / C-01 — individual hypothesis audit: forward-preservation composition

Date: 2026-12-27 KST. Status: CHECKED_FRAGMENT / REVIEW_PENDING.
Source: FAS_EN_EDITORIAL_V2.tex SHA-256
9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7;
KR parallel SHA-256 0d1e71bf16b16b71c0c78af10af11847733d4e68034e677c3e596b2009641da3.
§6 Proposition 6.3 (Forward preservation), specifically the last finite
composition assertion; Definition 6.2 (F1–F6), §3 Closure VII. No main,
published or manuscript edits. This is only one C obligation, not a complete
individual hypothesis audit. Existing VP01 and B01 proofs remain unaffected.

## General argument, for independent review

Write f = induced map of admitted channels, t = target term map, and
m_y = |{c in F : f(c)=y}| for a finite source set F. For a forward map,
F1–F5 give channel transport (including the witness transport from the first
assertion and active-material inclusion F1). F6 and linearity of J imply

    J(Comp_L(F)) - Comp_M(f[F])
      = sum_{y in f[F]} (m_y - 1) t(y).

Natural-number multiplicities act by repeated vector addition, so the
identity works in every scalar field, including positive characteristic.
The right side can cancel for a particular F; injectivity is sufficient,
not necessary. Universal preservation for every finite source set is
equivalent to: every target channel y with at least two distinct admitted
source preimages has t(y)=0. Sufficiency follows from the formula. Necessity:
take the two distinct preimages as F; 2t(y)=t(y) implies t(y)=0 by
additive cancellation in any characteristic. This is an exact condition
relative to the forward-map assumptions; not a change to the original
sufficient-condition assertion, and no absolute minimum for all F1–F6 claimed.

F6 is necessary for universal composition preservation (singleton F).
Without the linearity requirement, even injective f and pointwise F6 can
fail: over Q, J(x)=x^2, two distinct admitted channels with terms 1,1 on
both sides, f=id; J(2)=4 whereas target sum=2. Linearity is sufficient;
this is not a claim that full scalar linearity is necessary for every
particular map. F1–F5/five predicates individually remain to be audited.
In the full definition, F6 is typed only after channel transport; deletion
of F1–F5 cannot be treated as an independent Boolean switch if F6 is no
longer well-typed.

## Full-model witness schema and finite computational projection

Fix a common singleton support, empty material signature, one material a,
one expression h and one configuration p. Material and active sets both
{a}, identical anchors. Admit and describe h, set Res(h,h), Realize(h,p)
and AdmP/LC/BC true. I–III hold; IV derives p describable, active union
{a}; one quantity kind with pointed field value space, assigned 1 to a,
no negligible-kind data; V holds. Choose role carriers of cardinalities n
and m and declare all roles for (p,a,lambda). VI admits exactly one
channel for each role. W is the common scalar field; VII sums the role
terms over finite sets. All maps other than the role map are identities
and F1–F5 hold. For J=id, set source terms s_i=t(f(i)), so F6 holds.
This realizes every enumerated tuple as a full model; the Python test
implements only its finite channel/term projection, NOT an executable
checker of all primitive axioms or infinite field carriers. The argument
for the full model is separate. For F6 deletion and linearity deletion,
use the same singleton kernel with the term examples above.

## Execution and expected controls

The script defines its test predicates and assertions before running.
Test all role maps n=0..4, m=1..3; all target terms in {-1,0,1} for Q,
and every field term for F2/F3; all finite source subsets. J=id except
two explicit negative controls. Exact Fraction or modular arithmetic.
Expected: injective families never fail, no mismatches of either
criterion, noninjective universal success and nonzero collision failure
both occur; independent F6 and linearity removal controls fail.
No external data, randomness, floats, or additional packages.

From repository root (PowerShell or bash, Python 3):
```text
cd DSD_Audit/audits/formal_proof/verification_program/runs/20261227_VP03
python verify_forward_composition.py --output VP03_REPLAY.json
```
Compare against VP03_RESULT.json (PowerShell Get-FileHash -Algorithm SHA256
or sha256sum). Two actual runs on Python 3.12.16 were byte-identical.
Script SHA256 001ca276781b8b4e3341ce04eb9a0c1847610dda732c8c11e94c37d090109f27.
Result SHA256 e07c3decf812a6b1828ddc22db180f494f9bd49ace0fd913f09bff8dc1eae5b8.
8,224 map+term cases, 104,160 finite families; 2,245 noninjective maps
with universal preservation (term cases); 23,643 expected family failures
when injectivity is not assumed. Zero mismatches in both criteria and
zero failures under injectivity. F6/linearity deletion controls as expected.
Evidence is bounded regression, not a universal proof certificate.

Next: Claude independently review general argument, model lifting and
replay; potential general Lean finite-set lemma, source correspondence and
other F1–F5 obligations remain OPEN. No publication approval implied.
