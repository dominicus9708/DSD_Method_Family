# B10.2 — full typed-record determinacy (candidate)

V2 Thm 6.17(i), EN lines 1374–1376 and matching KR paragraph. B10D proved equality of newly introduced fields. B12 encodes all retained stage records as a dependent header and indexed fields; this candidate connects field equality to equality of the actual records.

- record_congr_heq, record_succ_eq: dependent projection congruence and exact prefix/last-field extensionality. Not an additional formation axiom.
- config_field_heq, channel_field_heq, term_field_heq: equality of all new components under matching header, including W and its actual group/module instances, determines last field.
- stage_three_inputs, stage_five_assignment_eq, premodel_eq_of_inputs: extract hypotheses from actual record equality; avoid adding unrelated primitive-equality assumptions.
- stage_four_record_eq, stage_six_record_eq, stage_seven_record_eq: entire actual B12 record equalities, given Stage 3 equality; Stage 5 equality and supplied role relation; or Stage 6 equality and the shared W/module and actual term restricted from one common J. B10D establishes each T has such an extension. No independent equality of the primitive premodel posited in Stage 7; recovered from prior record.
- Scope: common typed carriers and fixed base/signature/field, as in B10D; shared W/module and J are the same-term representation. No arbitrary reindexing or literal ZFC-code equivalence, no new locator.
- Proposed F3/H8 (11 reports, expected 533 if checked). Existing B10/B101 propositions unchanged; V2/main/public unchanged. This is an unverified candidate until strict CI proves the declarations.
