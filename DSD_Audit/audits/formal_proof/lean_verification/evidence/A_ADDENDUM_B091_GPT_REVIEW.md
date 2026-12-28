# B091 — 13-line source audit and handoff (2026-12-29 KST)

V2 EN SHA256 9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7. Test 71b3560c15e5dea11cd3055ca640f5cd429c9412, dual CI success, 22 strict modules, 424 dependency rows, identical 411 prefix and dual report, standard axioms only. SHA256 8a8a33361f783be997abec249209fb63b34ad82919bee72f31eabef3cb1850e5.

| declaration | locator | proposed |
|---|---|---|
| row_major_bijective | §7.4 | C |
| mask_decode_membership | §7.4 | C |
| mask_reencode | §7.4 | C |
| mask_decode_injective | §7.4 | H |
| mask_decode_surjective | §7.4 | H |
| mask_bijection | §7.4 | C |
| d2_config_counts | §7.3 | C |
| grid_config_counts | §7.4 | C |
| raw_local_family | §7.4 | C |
| raw_local_iff | §7.4 | H |
| actual_local_agreement | §7.4 | C |
| actual_mismatch_count | §7.4 | C |
| actual_mismatch_coincidences | §7.4 | C |

The exact row-major bijection and finite subset bijection close the source-index correspondence gap: roundtrip uses ordinary kernel decide, and surjectivity uses the 512-element finset space. Actual rawLocal compares full raw channel tuples across the two admitted subtypes, with actual family membership and exact iff below index 125. Actual mismatch 387 and actual mismatch + full composite agreement 127. D2 and grid describable subtype cardinalities 1/0 and 512. C10/H3 proposed (three helper lemmas; all specific to source). Cumulative under previous GPT proposal C137/Cx22/F185/P18/S27/H35=424, not independently accepted by Claude. Reverse source locators unchanged 80/8 unlinked; the §7.4 previously partial source mapping now has stronger concrete coverage. Not a general physical interpretation or ZFC proof.
