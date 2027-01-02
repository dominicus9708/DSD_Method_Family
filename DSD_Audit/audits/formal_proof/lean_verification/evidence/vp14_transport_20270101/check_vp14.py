#!/usr/bin/env python3
import re
import sys
from pathlib import Path

ROOTS = {
    "generic": ["DSDFormal.VP14Transport." + n for n in (
        "pairing_singleton pairing_paircode empty_internal_bijection "
        "singleton_internal_bijection zero_one_in_omega empty_or_singleton_internal_finite "
        "enumeration_unique singleton_carrier_equiv unit_family_enumeration "
        "sum_from_zero_encoded_terms").split()],
    "pinned": ["DSDFormal.VP14Pinned." + n for n in (
        "pinned_empty pinned_family_cases pinned_internal_family_iff pinned_channel_carrier "
        "pinned_term_carrier pinned_family_enumeration pinned_term_exact "
        "pinned_composite_transport pinned_zero_composite").split()],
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
    print("VP14 checker:", count, "negative controls rejected")

if __name__ == "__main__":
    if sys.argv[1:] == ["--selftest"]:
        selftest()
    else:
        mode, log = sys.argv[1:]
        print(mode, check(mode, Path(log).read_text()), "exact ordered roots; only standard Lean axioms")
