#!/usr/bin/env python3
"""VP02/D: P23 finite Stage-VI adapter binding regression.
This is an audit-only wrapper, NOT an arbitrary ZFC or real-valued adapter.
The original P23 script remains unmodified. Only schema-declared unordered
carriers and partial-map pairs are normalized; ordered property profiles are not.
Binding uses exact normalized records, not SHA-256 equality as a proof.
"""
from __future__ import annotations

import argparse
from dataclasses import dataclass, replace
from hashlib import sha256
from importlib.util import spec_from_file_location, module_from_spec
from itertools import permutations, product
import json
from pathlib import Path
import sys

DEFAULT_ADAPTER = (Path(__file__).resolve().parent / '../../../' /
    "property_axiom_system/versions/2026-09-01/scripts/verify_p23_typed_stagevi_adapter.py")
# Lock the precise original adapter after reading it, not a moving branch.
EXPECTED_ADAPTER_SHA = "fc896591c59aedec42555e4f8eb113865d9eafc08b247e1be2f1c1edf8876582"

def load_adapter(path):
    digest = sha256(path.read_bytes()).hexdigest()
    if digest != EXPECTED_ADAPTER_SHA:
        raise RuntimeError(f"adapter hash mismatch: {digest}")
    spec = spec_from_file_location("p23_original", path)
    mod = module_from_spec(spec)
    sys.modules[spec.name] = mod
    spec.loader.exec_module(mod)
    return mod, digest

def normalize_primitive(f):
    """P23 finite grammar only. Frozensets are already extensional.
    No change to semantic values, symbols, fields, relations, or map keys.
    The caller MUST validate original input before normalizing it.
    """
    return replace(f,
        material=tuple(sorted(f.material, key=lambda x: x.name)),
        expressions=tuple(sorted((replace(x, anchors=tuple(sorted(x.anchors))) for x in f.expressions),
                                 key=lambda x: x.name)),
        configurations=tuple(sorted((replace(x, anchors=tuple(sorted(x.anchors))) for x in f.configurations),
                                    key=lambda x: x.name)),
        quantities=tuple(sorted((replace(x, assignment=tuple(sorted(x.assignment))) for x in f.quantities),
                                key=lambda x: x.name)))

def normalized_stage(p23, s):
    p23.require(p23.valid_stage(s), "invalid_stage_VI_derived_record")
    return p23.build(normalize_primitive(s.primitive))

@dataclass(frozen=True)
class Bound:
    # The exact validated canonical primitive is retained, not only its hash.
    formation: object
    property: object

def bind(p23, s, p):
    # Do not silently rebind a property spec that was supplied for another record.
    p23.complete(s, p)
    n = normalized_stage(p23, s)
    canonical_p = replace(p, bound_formation_fingerprint=p23.fingerprint(n.primitive))
    p23.complete(n, canonical_p)
    return Bound(n.primitive, canonical_p)

def complete(p23, s, bound):
    n = normalized_stage(p23, s)
    p23.require(n.primitive == bound.formation, "formation_exact_normalized_record_identity")
    return p23.complete(n, bound.property)

def rejects(p23, fn, expected):
    try:
        fn()
    except p23.Invalid as e:
        assert str(e) == expected, (str(e), expected)
        return True
    raise AssertionError(f"unexpected acceptance, expected {expected}")

def run(p23, digest):
    f = p23.formation_fixture()
    L = p23.build(f)
    property_L = p23.property_baseline(L)
    binding = bind(p23, L, property_L)
    expected = p23.complete(L, property_L)
    assert complete(p23, L, binding) == expected

    # Restriction-only difference, same operational output and inherited carriers.
    M = p23.build(replace(f, restrictions=f.restrictions - {("H", "h")}))
    assert L.channels == M.channels
    assert p23.inherited_carriers(L) == p23.inherited_carriers(M)
    assert len(dict(L.traces)[L.channels[0]]) == 2
    assert len(dict(M.traces)[M.channels[0]]) == 1
    ch = L.channels[0]
    assert p23.compose_after_stageVI(L, {ch: 1}) == p23.compose_after_stageVI(M, {ch: 1}) == 1
    assert rejects(p23, lambda: p23.complete(M, property_L), "formation_full_record_identity")
    assert rejects(p23, lambda: complete(p23, M, binding), "formation_exact_normalized_record_identity")
    assert rejects(p23, lambda: bind(p23, M, property_L), "formation_full_record_identity")

    # Exhaust all enumeration orders of the three carrier sets and H's anchor map.
    # Other map domains of this fixture have length one; relations are frozensets.
    order_cases = legacy_false_negatives = accepted = 0
    for mats, exs, cfgs, anch in product(permutations(f.material), permutations(f.expressions),
                                        permutations(f.configurations), permutations(f.expressions[0].anchors)):
        exs = tuple(replace(x, anchors=anch) if x.name == "H" else x for x in exs)
        r = p23.build(replace(f, material=mats, expressions=exs, configurations=cfgs))
        assert normalize_primitive(r.primitive) == binding.formation
        assert p23.inherited_carriers(r) == p23.inherited_carriers(L)
        assert r.channels == L.channels
        order_cases += 1
        try:
            assert p23.complete(r, property_L) == expected
        except p23.Invalid as e:
            assert str(e) == "formation_full_record_identity", str(e)
            legacy_false_negatives += 1
        assert complete(p23, r, binding) == expected
        accepted += 1
    assert (order_cases, legacy_false_negatives, accepted) == (48, 47, 48)

    # Extend only within the old finite grammar: two kinds, two assigned items.
    q1 = replace(f.quantities[0], assignment=(("a",0),("b",1)))
    q2 = replace(q1, name="second")
    ext = replace(f, described_expr=f.described_expr | {"H"},
                  realizations=f.realizations | {("H","failed")}, quantities=(q1,q2))
    ext_stage = p23.build(ext)
    ext_prop = p23.property_baseline(ext_stage)
    ext_bound = bind(p23, ext_stage, ext_prop)
    expected_ext = p23.complete(ext_stage, ext_prop)
    map_cases = 0
    for qord, a1, a2 in product(permutations((q1,q2)), permutations(q1.assignment),
                                permutations(q2.assignment)):
        qord = tuple(replace(q, assignment=a1 if q.name == q1.name else a2) for q in qord)
        r = p23.build(replace(ext, quantities=qord))
        assert normalize_primitive(r.primitive) == ext_bound.formation
        assert complete(p23, r, ext_bound) == expected_ext
        map_cases += 1
    assert map_cases == 8
    # Ordered profile semantics are deliberately untouched.
    assert ext_bound.property.kinds[0].profile == ext_prop.kinds[0].profile == ("channel","aux")

    # Exact canonical identity cannot bypass derived-closure validation.
    assert rejects(p23, lambda: complete(p23, replace(L, channels=()), binding),
                   "invalid_stage_VI_derived_record")
    malformed = replace(f, expressions=(replace(f.expressions[0],
        anchors=f.expressions[0].anchors + (f.expressions[0].anchors[0],)),) + f.expressions[1:])
    assert rejects(p23, lambda: p23.build(malformed), "duplicate_mapping_key")
    # New term values are Stage VII, not Stage VI binding coordinates.
    assert p23.compose_after_stageVI(L, {ch: 4}) == 4
    assert p23.compose_after_stageVI(L, {ch: 8}) == 8
    assert complete(p23, L, binding) == expected
    return {
        "schema": "dsd.fpa.vp02.p23-binding-regression.v1",
        "adapter_sha256": digest,
        "scope": "P23 finite integer-valued grammar and fixtures only, not the real-valued FAS V2 full model",
        "restriction_only_negative": {
            "equal_operational_channels": True, "equal_inherited_carriers": True,
            "equal_selected_composite": True, "trace_counts": [2,1],
            "legacy_rejects_old_binding": True, "candidate_rejects_old_binding": True,
            "incorrect_rebind_rejected": True
        },
        "enumeration_order": {"all_cases": order_cases, "legacy_false_negatives": legacy_false_negatives,
                              "candidate_accepts": accepted},
        "quantity_assignment_order": {"cases": map_cases, "candidate_accepts": map_cases},
        "derived_tamper_rejected": True,
        "duplicate_map_key_rejected": True,
        "ordered_property_profile_unchanged": True,
        "term_change_not_binding_coordinate": True,
        "general_stage_VI_adapter_certified": False,
        "legacy_adapter_modified": False
    }

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--adapter", type=Path, default=DEFAULT_ADAPTER)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    mod, digest = load_adapter(args.adapter)
    result = run(mod, digest)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(result, indent=2, ensure_ascii=False) + "\n", encoding="utf8")
    print(json.dumps(result, indent=2, ensure_ascii=False))

if __name__ == "__main__":
    main()

