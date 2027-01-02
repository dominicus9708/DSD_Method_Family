# B02.1 — anchored, same-kind primitive map lift

Status: KERNEL_CHECKED_FRAGMENT / CLAUDE_REVIEW_PENDING.
V2 source SHA 9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7.
Source Def 6.2 F1/F4, Def 6.10 E1/E7, E2–E6/E8 channel transport.
New shared-signature FixedInput reuses actual L02 PrimitiveInput, cast along
signature equality, with shared support type and fixed K/V. F1 includes
material relation homomorphism, external annotation equality, positive
anchor transport, F4 zero and size/threshold preservation. Strict adds
reverse relation/anchors, all-part surjectivity/injectivity, size-enabled
reflection and uses L03 predicate reflection. The positive/negative
anchor predicates are typed, not defined by pre-assuming image equality.

| Registered declaration (Formation.B02.) | Correspondence | Scope |
| --- | --- | --- |
| anchor_image_subset | F1 anchored material inclusion | helper |
| anchor_image_eq | E1 anchored material image equality | helper, needs surj+reflection |
| forward_expr_material | F1 expression-image inclusion | anchored same-kind |
| forward_active_material | F1 active material image inclusion | derives from anchor, independently of base Forward.active |
| forward_channel | Prop 6.3 admitted-channel preservation | actual primitive input lift, L03 reuse |
| strict_expr_material | E1 expression image equality | anchored same-kind |
| strict_active_material | E1 active material image equality | anchored same-kind |
| strict_record_relation | E1 material relations preserved/reflected | common signature |
| strict_size_presence | E7 enabled status equivalence | value size/threshold preservation encoded in AnchoredForward.size |
| strict_embedded | Prop 6.11 strict-to-embedding fragment | same-kind, term map excluded |
| strict_admitted_bijective | Cor 6.12 induced admitted channel bijection fragment | same-kind, all-part bijections, no E9 term lift |

CI run 52008255382 (push) and 52008260153 (PR), tested commit 9abf5b5b9f0dbe22146bff7c9b38074ebcddaa1b.
9 strict modules and Audit.lean, 193 registered reports. Original 182
report lines unchanged as exact prefix. Both job logs directly retrieved,
193 extracted report lines byte identical SHA256
ddea012d803f3b7ef9ade09b5ff0e3f36aa1bbae4ebf62d327666ae0a07ca69d.
Nonstandard axiom dependency 0; all declarations 69 none, 10 propext,
35 propext+Quot.sound, 79 standard triple. Among 11 new: 1 none, 1
propext+Quot.sound, 9 standard triple. Reports are declarations, not
paper-theorem counts. Artifact ZIP bytes not directly downloaded.
Source module SHA256 dacd9bc0d8ec6321032be3aad771afd6b65a678d44c2d1d997c4635048957951.
No nonstandard axiom, sorry or admit added.

OPEN: genuinely different K/V and dependent value reindexing, full
scalar-field linear term transport E9 (rather than prior isolated
additive map), common base object identity beyond shared support type,
general stage comparison/transport and ZFC coding. No assertion of
full Def 6.10 strict iso or generic §6.14–6.26/§7 realization.
Independent Claude source-fidelity review and reexecution pending.
No V2 / main changes. Next B02.2 generalized K→K' with V/V' and
actual candidate-channel bijection, or independent review first.
