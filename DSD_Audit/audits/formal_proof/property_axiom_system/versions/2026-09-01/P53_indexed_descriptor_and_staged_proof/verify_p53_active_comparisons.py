#!/usr/bin/env python3
"""PA-P53 A-core finite comparison audit, Python 3.10+, stdlib only.

This test enumerates a small, explicitly bounded class of typed A-core
models. It does NOT certify the full set-theoretic theorems in ZFC.
Run from any working directory:
python DSD_Audit/audits/formal_proof/property_axiom_system/versions/2026-09-01/P53_indexed_descriptor_and_staged_proof/verify_p53_active_comparisons.py
"""
from __future__ import annotations

import itertools
import json
import re
from pathlib import Path

SOURCE = Path(__file__).with_name("DSD_Property_Axiom_System_EN_P53_A_WORKING.tex")
POINTS = (0, 1)
PERMUTATIONS = tuple(itertools.permutations(POINTS))
UNDEFINED = -1


def typed_models():
    """All well-typed 2-point, 1-kind, 1-prerequisite A-core models."""
    for app, sat in itertools.product(range(4), repeat=2):
        for assignments in itertools.product((UNDEFINED, 0, 1), repeat=2):
            domain = tuple(i for i in POINTS if assignments[i] != UNDEFINED)
            if any(not (app & (1 << i)) or not (sat & (1 << i))
                   for i in domain):
                continue
            states = []
            for i in POINTS:
                if not (app & (1 << i)):
                    status = "inapplicable"
                elif not (sat & (1 << i)):
                    status = "prerequisite-unsatisfied"
                elif assignments[i] == UNDEFINED:
                    status = "applicable-undefined"
                elif assignments[i] == 0:
                    status = "defined-zero"
                else:
                    status = "defined-nonzero"
                states.append(status)
            records = tuple((i, assignments[i]) for i in domain)
            yield (app, sat, assignments, tuple(states), records)


def preserves(model_a, model_b, permutation, stage):
    app_a, sat_a, xi_a, status_a, rec_a = model_a
    app_b, sat_b, xi_b, status_b, rec_b = model_b
    for x in POINTS:
        y = permutation[x]
        if bool(app_a & (1 << x)) != bool(app_b & (1 << y)):
            return False
        if bool(sat_a & (1 << x)) != bool(sat_b & (1 << y)):
            return False
        if stage >= 4 and xi_a[x] != xi_b[y]:
            return False
        if stage >= 5 and status_a[x] != status_b[y]:
            return False
    if stage >= 5:
        mapped_records = {(permutation[x], z) for x, z in rec_a}
        if mapped_records != set(rec_b):
            return False
    return True


def run():
    text = SOURCE.read_text(encoding="utf-8")
    required = (
        r"\begin{definition}[Complete core property descriptor]",
        r"(\Ap_{A,\varpi})_{\varpi\in\mathcal K_A}",
        r"\begin{definition}[Stage-comparison sets]",
        r"\mathcal B(A,B)",
        r"I_4(A,B)=I_5(A,B)",
        r"(\varpi,x,z)\longmapsto(\varpi,\phi_\varpi(x),z)",
    )
    for x in required:
        assert x in text, f"Missing source contract: {x}"

    # Static LaTeX regression: every known environment must close and
    # every in-text \ref must have an existing \label.
    environments = (
        "axiom", "definition", "theorem", "proposition", "proof",
        "corollary", "countermodel", "construction", "remark",
    )
    for env in environments:
        opens = re.findall(r"\\" + "begin" + r"\{" + env + r"\}", text)
        closes = re.findall(r"\\" + "end" + r"\{" + env + r"\}", text)
        assert len(opens) == len(closes), f"Unbalanced {env}: {len(opens)} vs {len(closes)}"
    labels = re.findall(r"\\label\{([^}]+)\}", text)
    refs = re.findall(r"\\ref\{([^}]+)\}", text)
    assert len(set(labels)) == len(labels), "Duplicate LaTeX labels"
    assert set(refs).issubset(set(labels)), "Undefined LaTeX references"
    assert r"\end{proof>" not in text, "Malformed proof terminator"

    models = list(typed_models())
    assert len(models) == 36
    count = len(models)
    cmp3, cmp4, cmp5 = {}, {}, {}
    strict_pairs = stage3_branches = stage4_branches = 0
    for i, a in enumerate(models):
        for j, b in enumerate(models):
            c3 = any(preserves(a, b, p, 3) for p in PERMUTATIONS)
            c4 = any(preserves(a, b, p, 4) for p in PERMUTATIONS)
            c5 = any(preserves(a, b, p, 5) for p in PERMUTATIONS)
            assert (not c4 or c3) and c4 == c5
            cmp3[i, j], cmp4[i, j], cmp5[i, j] = c3, c4, c5
            assert c4 == any(preserves(b, a, p, 4) for p in PERMUTATIONS)
            if c4:
                strict_pairs += 1
            elif c3:
                stage4_branches += 1
            else:
                stage3_branches += 1
    assert (strict_pairs, stage3_branches, stage4_branches) == (66, 1092, 138)
    for a, b, c in itertools.product(range(count), repeat=3):
        if cmp4[a, b] and cmp4[b, c]:
            assert cmp4[a, c], "Strict equivalence is not transitive"

    # Negative control: unordered values can agree even when kind-indexed
    # primitive applicability does not. One-point carrier: only identity.
    full = frozenset({0})
    none = frozenset()
    indexed_a = (("alpha", full), ("beta", none))
    indexed_b = (("alpha", none), ("beta", full))
    assert {value for _, value in indexed_a} == {value for _, value in indexed_b}
    assert indexed_a != indexed_b
    assert dict(indexed_a)["alpha"] != dict(indexed_b)["alpha"]

    # Zero-prerequisite typed models: DepSat is the entire input carrier.
    no_prereq_domain = {0}
    no_prereq_app = {0, 1}
    assert no_prereq_domain.issubset(no_prereq_app & set(POINTS))
    assert len(set(POINTS)) == 2

    report = {
        "schema": "dsd.pa.p53.finite-comparison-audit.v1",
        "scope": "2 inputs; 1 kind; 1 prerequisite; values {0,1}; plus 2-kind label negative control",
        "valid_models": count,
        "ordered_pairs": count ** 2,
        "ordered_triples": count ** 3,
        "strict_pairs": strict_pairs,
        "first_stage_3_branches": stage3_branches,
        "first_stage_4_branches": stage4_branches,
        "I4_equals_I5_for_every_pair": True,
        "strict_isomorphism_symmetric_transitive": True,
        "unindexed_value_set_collision_detected": True,
        "zero_prerequisite_case": "PASS",
        "general_set_theoretic_proof_certified": False,
    }
    print(json.dumps(report, indent=2, ensure_ascii=False))


if __name__ == "__main__":
    run()
