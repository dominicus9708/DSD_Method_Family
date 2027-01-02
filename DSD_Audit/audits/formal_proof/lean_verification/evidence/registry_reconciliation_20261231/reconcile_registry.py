#!/usr/bin/env python3
"""Audit inventory reconciliation only: no inference of source-proof completeness."""
import argparse
import collections
import hashlib
import json
from pathlib import Path
import re
import sys

HERE = Path(__file__).resolve().parent
STANDARD = {"propext", "Classical.choice", "Quot.sound"}
CODES = {"—": set(), "p": {"propext"}, "Q": {"Quot.sound"},
         "pQ": {"propext", "Quot.sound"}, "pCQ": STANDARD}
GRADES = {"C", "Cx", "F", "P", "S", "H"}

def require(condition, message):
    if not condition:
        raise ValueError(message)

def sha(raw):
    return hashlib.sha256(raw).hexdigest()

def reports(raw):
    items = []
    for line in raw.decode("utf-8").splitlines():
        m = re.fullmatch(r"'([^']+)' (does not depend on any axioms|depends on axioms: \[(.*?)\])", line)
        require(m is not None, f"unrecognized report: {line!r}")
        name, _, deps = m.groups()
        vals = set(deps.split(", ")) if deps else set()
        require(vals <= STANDARD, f"nonstandard dependency: {name}")
        require(name.startswith("DSDFormal."), f"unexpected namespace: {name}")
        items.append((name, vals))
    require(len(items) == len({name for name, _ in items}), "duplicate registered declaration")
    return items

def direct_rows(text):
    out = []
    for line in text.splitlines():
        if not re.match(r"^\| `[^`]+` \|", line):
            continue
        cols = [col.strip() for col in line.split("|")[1:-1]]
        name, locator, grade, dependency = cols[:4]
        require(grade in GRADES and dependency in CODES, f"bad ledger row: {name}")
        out.append(("DSDFormal." + name.strip("`"), locator, grade, CODES[dependency]))
    return out

def reverse_rows(text):
    part = text.split("## 원문 항목별 피복 (역방향)", 1)
    require(len(part) == 2, "missing original reverse table")
    part = part[1].split("**미형식화 항목", 1)[0]
    rows = []
    for line in part.splitlines():
        if not line.startswith("|") or line.startswith("|---") or "원문 항목 |" in line:
            continue
        cols = [col.strip() for col in line.split("|")[1:-1]]
        require(len(cols) == 4 and cols[1].isdigit(), f"bad reverse row: {line}")
        rows.append((cols[0], int(cols[1])))
    require(len(rows) == len({k for k, _ in rows}), "duplicate source locator")
    return rows

def group(name):
    p = name.split(".")
    if p[1] in ("Property", "L03c"):
        return p[1]
    if p[1] == "Formation" and re.fullmatch(r"[LB][0-9]+[A-Za-z0-9]*", p[2]):
        return p[2]
    return p[1]

def verify(report_raw, base_raw, addendum_raw, delta_raw):
    delta = json.loads(delta_raw)
    require(sha(report_raw) == delta["baseline_report_sha256"], "baseline hash mismatch")
    require(sha(base_raw) == delta["historical_base_sha256"], "historical base hash mismatch")
    require(sha(addendum_raw) == delta["historical_addendum_sha256"], "historical addendum hash mismatch")
    checked = reports(report_raw)
    require(len(checked) == 533, "expected 533 registered declarations")
    base = base_raw.decode("utf-8")
    rows = direct_rows(base.split("## 원문 항목별 피복", 1)[0])
    add = direct_rows(addendum_raw.decode("utf-8"))
    require(len(rows) == 182 and len(add) == 26, "unexpected historical direct-row count")
    for idx, (name, locator, grade, deps) in enumerate(rows + add):
        require(checked[idx] == (name, deps), f"historical direct row mismatch: {idx+1} {name}")
    counts = collections.Counter(group(name) for name, _ in checked)
    reverse = reverse_rows(base)
    absent = {name for name, n in reverse if n == 0}
    require(len(reverse) == 80 and len(absent) == 21, "original reverse counts changed")
    require(set(delta["delta"]) == absent, "reverse delta does not cover exactly the original unlinked rows")
    registered = [name for name, _ in checked]
    proposed = []
    opened = []
    for locator, d in delta["delta"].items():
        status = d["status"]
        names = d["representatives"]
        require(len(names) == len(set(names)), f"duplicate representative: {locator}")
        if status == "OPEN_NO_LEAN_LINK":
            require(not names, f"open row falsely claims representatives: {locator}")
            opened.append(locator)
            continue
        require(status == "PROPOSED_LINK" and names, f"invalid link status: {locator}")
        for name in names:
            hits = [r for r in registered if r.endswith("." + name)]
            require(len(hits) == 1, f"unknown/ambiguous representative: {locator}, {name}")
        proposed.append(locator)
    require(opened == ["Corollary 7.2"], "changed open locator")
    return {
        "status": "PASS_INVENTORY_ONLY",
        "scope": "Counts names/dependencies, verifies the historical 208-row prefix, and resolves proposed reverse references. Does not authenticate all source grades or prove source statements, Lean-ZFC correspondence, or Corollary 7.2.",
        "baseline_sha256": sha(report_raw),
        "historical_base_sha256": sha(base_raw),
        "historical_addendum_sha256": sha(addendum_raw),
        "delta_sha256": sha(delta_raw),
        "reports": len(registered),
        "unique_reports": len(set(registered)),
        "property_namespace": counts["Property"],
        "formation_workstream_including_L03c_and_cross_paper_bridge": len(registered)-counts["Property"],
        "report_counts_by_module_group": dict(counts),
        "historical_direct_rows_exact_name_order_dependency": len(rows + add),
        "historical_base_grades": dict(collections.Counter(r[2] for r in rows)),
        "historical_addendum_grades": dict(collections.Counter(r[2] for r in add)),
        "baseline_reverse_locators": len(reverse),
        "baseline_linked": len(reverse) - len(absent),
        "initially_unlinked": len(absent),
        "proposed_additional_links": len(proposed),
        "proposed_linked_if_accepted": len(reverse)-len(opened),
        "unlinked_direct_lean_locator": opened,
        "proposed_link_representatives_checked": sum(len(delta["delta"][k]["representatives"]) for k in proposed),
        "source_grade_and_independent_review": "OPEN",
    }

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--report", type=Path, default=HERE.parent / "B102_c8572eb9_dependencies.txt")
    parser.add_argument("--base", type=Path, default=HERE / "A_CORRESPONDENCE_DRAFT.md")
    parser.add_argument("--addendum", type=Path, default=HERE / "A_ADDENDUM_B02_B023.md")
    parser.add_argument("--delta", type=Path, default=HERE / "A_REVERSE_DELTA.json")
    parser.add_argument("--out", type=Path, default=HERE / "A_REGISTRY_RECONCILIATION_RESULT.json")
    ns = parser.parse_args()
    try:
        result = verify(*(p.read_bytes() for p in (ns.report, ns.base, ns.addendum, ns.delta)))
    except (ValueError, KeyError, IndexError, TypeError) as exc:
        print(f"FAIL: {exc}", file=sys.stderr)
        return 1
    ns.out.write_text(json.dumps(result, indent=2, sort_keys=True, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"PASS: {result['reports']} unique registered; {result['historical_direct_rows_exact_name_order_dependency']} historical direct rows exact; {result['proposed_linked_if_accepted']}/80 source locators proposed, not source-proof completion.")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
