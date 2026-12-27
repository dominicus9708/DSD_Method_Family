#!/usr/bin/env python3
"""Finite negative controls for B071.R1. Independent of, not a replacement for, Lean."""
from itertools import product
import json
from pathlib import Path
from argparse import ArgumentParser

def conditions(f, a, b):
    inj = len(set(f)) == len(f)
    fw = all(v is None or b[f[x]] == v for x, v in enumerate(a))
    ref = all(b[f[x]] is None or a[x] == b[f[x]] for x in range(len(a)))
    img = {f[x] for x in range(len(a)) if a[x] is not None} == {
        y for y in set(f) if b[y] is not None}
    return dict(injective=inj, forward=fw, reflect=ref, image_equal=img)

def main():
    p = ArgumentParser()
    p.add_argument("--output", required=True, type=Path)
    args = p.parse_args()
    opts = (None, 0, 1)  # optional labels, not term-space zero values
    total = checked = bad = 0
    counters = {}
    for f in product(range(3), repeat=2):
        for a in product(opts, repeat=2):
            for b in product(opts, repeat=3):
                total += 1
                c = conditions(f, a, b)
                inj, fw, ref, img = (c[k] for k in ("injective","forward","reflect","image_equal"))
                if inj and fw:
                    checked += 1
                    bad += ref != img
                if fw and img and not inj and not ref:
                    counters.setdefault("without_injectivity", dict(f=f,a=a,b=b,conditions=c))
                if inj and img and not fw and not ref:
                    counters.setdefault("without_forward", dict(f=f,a=a,b=b,conditions=c))
    assert total == 2187 and checked == 450 and bad == 0 and len(counters) == 2
    result = dict(scope="2 source materials, 3 target materials, optional 2 labels; finite evidence only",
                  total=total,premises_met=checked,equivalence_failures=bad,counterexamples=counters)
    args.output.write_text(json.dumps(result, sort_keys=True, indent=2) + "\n")
    print("PASS", total, checked, bad)

if __name__ == "__main__":
    main()
