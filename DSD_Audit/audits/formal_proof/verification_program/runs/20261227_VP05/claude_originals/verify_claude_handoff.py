#!/usr/bin/env python3
"""VP05 Claude handoff: exact-byte and registration correspondence only.
This checks supplied artifacts, not a new Lean kernel run or ZFC proof.
"""
import argparse
from collections import Counter
from hashlib import sha256
import json
from pathlib import Path
import re

def digest(p):
    return sha256(p.read_bytes()).hexdigest()

def main():
    p = argparse.ArgumentParser()
    for opt in ("originals", "b01", "b02", "b023", "vp05", "audit", "output"):
        p.add_argument("--" + opt, type=Path, required=True)
    a = p.parse_args()
    u = a.originals
    manifest = u / "MANIFEST.txt"
    assert digest(manifest) == "61157b78ad95019ef58ee92cecae3adc6c8d4e771b07e07f85995f955f12e3cc"
    expected = re.findall(r"^([0-9a-f]{64})  (\S+)$", manifest.read_text(encoding="utf-8"), re.M)
    assert len(expected) == 5
    for h, n in expected:
        assert digest(u / n) == h, n
    b01, b02, b023 = (getattr(a, n).read_bytes() for n in ("b01","b02","b023"))
    assert (u / "Claude_B01_5cc943a3_audit.log").read_bytes() == b01
    assert (u / "Claude_B023_4b8248af_audit.log").read_bytes() == b023
    assert (u / "Claude_VP05_replay.json").read_bytes() == a.vp05.read_bytes()
    assert b02.startswith(b01) and b023.startswith(b02)
    assert [len(x.splitlines()) for x in (b01,b02,b023)] == [182,193,208]
    pattern = re.compile(r"^'DSDFormal\.(.*?)' (?:depends on axioms: \[(.*?)\]|does not depend on any axioms)$")
    reports = [pattern.fullmatch(l) for l in b023.decode().splitlines()]
    assert all(reports)
    names = [r[1] for r in reports]
    assert len(set(names)) == 208
    assert names == re.findall(r"^#print axioms DSDFormal\.(\S+)\s*$",a.audit.read_text(),re.M)
    kinds = {None:"—","propext":"p","propext, Quot.sound":"pQ","propext, Classical.choice, Quot.sound":"pCQ"}
    deps = [(r[1],kinds[r[2]]) for r in reports]
    text = (u / "A_ADDENDUM_B02_B023.md").read_text()
    rows = re.findall(r"^\| `(Formation\.B02(?:3)?\.[^`]+)` \| .*? \| ([FH]) \| (.*?) \|",text,re.M)
    assert [(n,dep) for n,g,dep in rows] == deps[182:]
    grades = dict(Counter(g for _,g,_ in rows))
    assert grades == {"F":22,"H":4}
    out = {
        "status": "ORIGINAL_ARTIFACTS_MATCH",
        "manifest_sha256": digest(manifest),
        "manifest_files": {n:h for h,n in expected},
        "exact_source_reports": {"B01": digest(a.b01),"B02":digest(a.b02),"B023":digest(a.b023)},
        "exact_vp05": digest(a.vp05),
        "registered": len(names),
        "prefix_report_counts": [182,193,208],
        "prefix_exact": True,
        "addendum_rows": len(rows),
        "addendum_grades": grades,
        "dependency_counts": dict(Counter(dep for _,dep in deps)),
        "nonstandard": 0,
        "scope": "Artifact correspondence, no new Lean kernel run; addendum grades are not theorem counts."
    }
    a.output.write_text(json.dumps(out,ensure_ascii=False,sort_keys=True,indent=2)+"\n",encoding="utf-8")
    print("Claude handoff artifact correspondence PASS")

if __name__ == "__main__":
    main()
