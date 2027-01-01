# VP18A — typed material, anchor and size interfaces; independent candidate
Source: frozen FAS V2 EN 9599def10… and KR 0d1e71bf…, §2.2, §3.1 Axioms II–III,
Proposition 4.6(a,b), Lemma inheritance through successive restrictions,
§5.1 and §6.1. No manuscript changes. The previous 333-node VP17 existence
and cross-replay is unaffected.

The 55-label coverage manifest checks the exact label/value node of every
VP16 field against the frozen independent decode: 48 specialized, 5 empty
families (material relations, annotations, negligible kinds, sizes, thresholds),
one partial base and one partial empty-signature coding. The count is not
proof coverage or number of manuscript claims. Empty signature is represented
by a nonempty record of five empty components (not itself the empty set).

Material: arbitrary same-signature relational symbols of finite arity
(including arity zero), annotations into a fixed dependent external codomain,
induced structure via subtype tuples, exact preservation/reflection of relations
and annotation equality, arbitrary selected exposed boundary annotation symbols,
composition of restrictions, typed anchor domain and restriction forcing subset.
No claim that BC derives from boundary data or that material has internal
function symbols. General signatures in the ambient pure-set encoding still open.
Size: pointed set, declared eligible kind subset, real nonnegative size, zero iff,
positive threshold; no triangle inequality, norm, or linear structure assumed;
three assignment statuses remain disjoint. This is Lean typed mathematics,
not a reconstruction of arbitrary real-valued functions in the VP17 raw graph.
Examples require actual nonempty relation/annotation symbols, a proper nonempty
retention, detected changed annotation, and witnesses to all three statuses.
19 ordered strict root declarations intended (12 material + 4 size + 3 examples).
The Python log checker rejected 27 synthetic controls; the coverage checker rejected
6 mutations and matched all 55 label/value nodes. Kernel results pending at creation.

Remaining VP18B: general typed primitive/derived descriptor record and exact
outer/inner graph compatibility (domain, codomain, no junk rows, totality),
actual base-support extraction, specialization to pinned VP17 witness including
signature/zero size families, general channel dependent sum and finite sum
closure; typed arbitrary-field Theorem 7.1 and finite realization as separate
obligations. No FOL ZFC syntax proof or consistency claim. No official promotion.

Coverage replay from the existing project workspace:
```sh
python vp18_work/source/descriptor_manifest.py upload/FAS_EN_EDITORIAL_V2.tex upload/FAS_KR_EDITORIAL_V2.tex vp16_work/VP16Record.lean vp16_work/result/SOURCE_DECODE_RESULT.json vp18_work/source/DESCRIPTOR_CORRESPONDENCE_AUDIT.json
```
The manuscripts are not duplicated in this audit directory. The checker requires
the exact author-supplied frozen source bytes.
