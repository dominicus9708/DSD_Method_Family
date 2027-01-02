# FAS claim cards — frozen V2 source intake

76 source locator cards with exact EN/KR statement hash, environment, number,
line range, and directly associated proof anchor (33). These are **not**
76 completed semantic review cards. Every machine-readable semantic field
is null/OPEN. CORE_SOURCE_REVIEW.md holds an initial independent-in-scope
GPT source reading of five priority claims (VI, VII, 3.6, 7.1, 7.2).
It is not blind on prior work; a future independent Claude pass, exact Lean
type links, omitted subclaims and meaningful nonvacuity review are required.
The other 71 have locators only. No PAS card work or source edits.

Replay with the exact frozen V2 EN/KR .tex (the script rejects different
hashes). Use Python 3:

    python3 build_inventory.py /path/to/FAS_EN_EDITORIAL_V2.tex /path/to/FAS_KR_EDITORIAL_V2.tex /tmp/replay.json
    cmp FAS_V2_CLAIM_INVENTORY.json /tmp/replay.json
    python3 test_inventory.py /path/to/FAS_EN_EDITORIAL_V2.tex /path/to/FAS_KR_EDITORIAL_V2.tex /tmp/test.json
    cmp INVENTORY_TEST_RESULT.json /tmp/test.json

Two seed replay outputs identical (default and PYTHONHASHSEED=123).
No general TeX parser or natural-language semantic equivalence assertion.
Current document counters verified from both preambles (axiom/closure
shared Roman I–VII; other numbered environments share per-section counter).
Source text in the card is identified via exact byte hash and line span,
not copied out of context. Do not change established 535/101 or turn
locator success into manuscript validation.
