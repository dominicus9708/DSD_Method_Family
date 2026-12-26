"""VP03 C-01: exact finite-family tests for FAS V2 Proposition 6.3.
No external dependencies. Models use a single fixed admissible kernel and
vary all roles and the one-dimensional terms, with J=id. See EXECUTION.md.
"""
from itertools import product
from fractions import Fraction
from pathlib import Path
import argparse
import json


def subsets(n):
    return [tuple(i for i in range(n) if mask & (1 << i))
            for mask in range(1 << n)]


def check_field(modulus):
    vals = tuple(map(Fraction, (-1, 0, 1))) if modulus is None else tuple(range(modulus))
    def norm(x):
        return Fraction(x) if modulus is None else x % modulus
    counts = dict(maps_with_terms=0, families=0, injective_maps=0,
                  noninjective_maps=0, collision_zero=0,
                  collision_nonzero=0, universal_equality=0,
                  noninjective_but_universal=0, family_failures=0,
                  family_criterion_mismatches=0, universal_criterion_mismatches=0,
                  injective_failures=0)
    witnesses = {}
    for n in range(5):
        families = subsets(n)
        for m in range(1, 4):
            for f in product(range(m), repeat=n):
                inj = len(set(f)) == n
                repeated = {j for j in range(m) if f.count(j) >= 2}
                for t in product(vals, repeat=m):
                    # F6 defines source terms from target terms for J=id.
                    s = tuple(t[j] for j in f)
                    zero_collision = all(t[j] == 0 for j in repeated)
                    counts["maps_with_terms"] += 1
                    counts["injective_maps" if inj else "noninjective_maps"] += 1
                    if not inj:
                        counts["collision_zero" if zero_collision else "collision_nonzero"] += 1
                    all_equal = True
                    for family in families:
                        image = {f[i] for i in family}
                        lhs = norm(sum(s[i] for i in family))
                        rhs = norm(sum(t[j] for j in image))
                        multiplicity = {j: sum(f[i] == j for i in family) for j in image}
                        excess = norm(sum((multiplicity[j] - 1) * t[j] for j in image))
                        eq = lhs == rhs
                        counts["families"] += 1
                        counts["family_failures"] += int(not eq)
                        counts["injective_failures"] += int(inj and not eq)
                        counts["family_criterion_mismatches"] += int(eq != (excess == 0))
                        all_equal &= eq
                        if not eq and "noninjective_failure" not in witnesses:
                            witnesses["noninjective_failure"] = dict(
                                f=list(f), target_terms=list(map(str, t)), family=list(family),
                                lhs=str(lhs), rhs=str(rhs), excess=str(excess))
                    counts["universal_equality"] += int(all_equal)
                    counts["universal_criterion_mismatches"] += int(all_equal != zero_collision)
                    counts["noninjective_but_universal"] += int(not inj and all_equal)
                    if not inj and all_equal and "noninjective_success" not in witnesses:
                        witnesses["noninjective_success"] = dict(f=list(f), target_terms=list(map(str, t)))
    return {"field": "Q" if modulus is None else f"F_{modulus}",
            "term_values": list(map(str, vals)), "counts": counts,
            "first_witnesses": witnesses}


def controls():
    # Drop F6 alone: one channel, identity J, source=1, target=2.
    a, b = Fraction(1), Fraction(2)
    # Drop linearity alone: injective channel map, J(x)=x^2;
    # individual F6 matches, but additivity of J fails on two 1's.
    f = lambda x: x*x
    src = (Fraction(1), Fraction(1))
    tgt = tuple(map(f, src))
    return {"drop_F6": {"injective": True, "J_linear": True,
                        "individual_F6": a == b, "lhs": str(a), "rhs": str(b),
                        "composite_equal": a == b},
            "drop_linearity": {"injective": True, "J_zero_preserving": f(0) == 0,
                               "individual_F6": all(f(x) == y for x, y in zip(src, tgt)),
                               "lhs": str(f(sum(src))), "rhs": str(sum(tgt)),
                               "composite_equal": f(sum(src)) == sum(tgt)}}


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--output", type=Path, required=True)
    a = p.parse_args()
    result = {"obligation": "VP03/C-01", "source": "FAS_EN_EDITORIAL_V2.tex",
              "source_sha256": "9599def10d607d3435bd1798f3b4c88ec06659fdb42731544819a841b62b54e7",
              "locator": "6.3 Forward preservation, composition conclusion",
              "bounds": {"source_roles": [0,1,2,3,4], "target_roles": [1,2,3],
                         "all_role_maps": True, "all_source_subsets": True,
                         "J": "identity"},
              "fields": [check_field(p) for p in (None, 2, 3)],
              "negative_controls": controls()}
    for field in result["fields"]:
        c = field["counts"]
        assert c["family_criterion_mismatches"] == c["universal_criterion_mismatches"] == c["injective_failures"] == 0
        assert c["noninjective_but_universal"] > 0 and c["family_failures"] > 0
        assert c["collision_zero"] == c["noninjective_but_universal"]
    assert not result["negative_controls"]["drop_F6"]["individual_F6"]
    assert not result["negative_controls"]["drop_F6"]["composite_equal"]
    assert result["negative_controls"]["drop_linearity"]["individual_F6"]
    assert not result["negative_controls"]["drop_linearity"]["composite_equal"]
    a.output.write_text(json.dumps(result, indent=2, sort_keys=True)+"\n", encoding="utf-8")
    print("VP03/C-01 finite exact checks PASS (not general proof)")


if __name__ == "__main__":
    main()
