#!/usr/bin/env python3
import re
import sys
from pathlib import Path

ROOTS = {
    "omega": ["DSDFormal.VP15Omega." + n for n in (
        "successor_exists least_inductive_from_separation least_inductive_unique "
        "least_inductive_exists_unique least_finite_implies_relative").split()],
    "algebra": ["DSDFormal.VP15Algebra." + n for n in (
        "pair_object_unique binary_graph_transport binary_value_iff unary_graph_transport").split()],
    "pinned": ["DSDFormal.VP15Pinned." + n for n in (
        "pinned_least_family_iff pinned_omega_and_family gf2Field gf2ZeroModule gf_cases "
        "gf_zero gf_one gf_injective gf_carrier_exact gf_carrier_equiv zero_injective "
        "zero_carrier_exact zero_carrier_equiv pinned_gf_add pinned_gf_mul pinned_gf_neg "
        "pinned_gf_inv pinned_inverse_zero_absent pinned_gf_add_value pinned_gf_mul_value "
        "pinned_zero_add pinned_zero_neg pinned_zero_scalar pinned_zero_term "
        "pinned_module_composite").split()],
}
ALLOWED = {"propext", "Classical.choice", "Quot.sound"}
PATTERN = re.compile(r"'([^']+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)")

def check(mode, log):
    seen = []
    for line in log.splitlines():
        m = PATTERN.fullmatch(line)
        if not m:
            raise ValueError("unexpected strict log: " + line)
        name, deps = m.groups()
        ds = deps.split(", ") if deps is not None else []
        if ds and (set(ds) - ALLOWED or len(ds) != len(set(ds))):
            raise ValueError("dependency failure: " + line)
        if deps == "":
            raise ValueError("malformed empty dependency list")
        seen.append(name)
    if seen != ROOTS[mode]:
        raise ValueError("root identity/order mismatch")
    return len(seen)

def selftest():
    count = 0
    for mode, roots in ROOTS.items():
        lines = [f"'{n}' depends on axioms: [propext, Quot.sound]" for n in roots]
        assert check(mode, "\n".join(lines)) == len(roots)
        cases = [
            lines[:-1], lines + lines[:1], [lines[1], lines[0], *lines[2:]],
            [lines[0].replace("propext", "sorryAx"), *lines[1:]],
            [lines[0].replace("propext", "foreignAxiom"), *lines[1:]],
            ["warning: simulated", *lines],
            [lines[0].replace(roots[0], "wrong.root"), *lines[1:]],
            [lines[0].replace("propext, Quot.sound", ""), *lines[1:]],
            [lines[0].replace("propext, Quot.sound", "propext, propext"), *lines[1:]],
        ]
        for case in cases:
            try:
                check(mode, "\n".join(case))
            except ValueError:
                count += 1
            else:
                raise AssertionError("negative control was accepted")
    print("VP15 checker:", count, "negative controls rejected")

if __name__ == "__main__":
    if sys.argv[1:] == ["--selftest"]:
        selftest()
    else:
        mode, log = sys.argv[1:]
        print(mode, check(mode, Path(log).read_text()), "exact ordered roots; only standard Lean axioms")
