# VP18B1 independent replay and next bridge scope

Test commit 858ebb5133c8be214ece502645c68848ba067da9, hosted run 53144266618.
Check 10 ordered roots and permitted dependencies, compare all 6 artifact payloads
against VP18B1_RESULT.json, rerun Python finite graph/field shape checks and
11 checker mutations. Confirm original VP13Decode unchanged, generic.log byte-match.
No need to rebuild all VP17/18A or the 535-root baseline. Use PC runner only as needed.

Semantic review:
- ExactGraph rows genuine Kuratowski pairs; dependent allowed range not
  required to be onto; exact domain and unique output.
- Row roundtrip and raw graph extensionality need ambient extensionality;
  function-to-graph theorem assumes an already-existing exact graph object plus
  pair availability, not arbitrary external comprehension.
- ExactNested uses exact inner graph as dependent allowed outer range. Review
  both outer and inner no-junk, index validity, totality, domain and values.
- Base extraction is singleton-key convention only, conditional; not an actual
  instantiation on VP17 yet. Review actual source label mapping next.
- Verify field shape tags are prospective/manual, e.g. local graphs have
  paired (p,k) keys, no false promotion of empty material/size families.

Next step VP18B2: reuse already-audited typed Formation.Premodel,
L01.AnchoredPremodel, L02.PrimitiveInput/ClosureData and FullExpansion,
not a second independently defined typed formation system. Bridge exact
raw graph/subtype function to option representation of anchors and q,
typed carriers/predicates and dependent value spaces. Then construct coherent
whole record with exact rows (including tuples, signature, base, size).
Prior 535 audit includes B10.thm_7_1 and B10.thm_7_3 and L02 closure/finite
family theorems: typed arbitrary-field existence and standard finite-data
realization already checked, rather than open from scratch. What remains is
raw/set-coded transport of these constructions; internal finite family vs
external Finset must not be identified without needed hypotheses.
VP18A material signature uses finite arity, earlier L01 allows arbitrary
argument types; bridge only stated scope or extend deliberately. Do not
infer V2 mandates finite arity. No new manuscript change or count promotion.

VP18A Claude bundle 19 original not received in GPT workspace/Library search;
the room report is backed up, payload SHA still to be confirmed when available.
