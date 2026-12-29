#!/usr/bin/env python3
"""Independent process negative controls for inventory consistency checks."""
import argparse
import copy
import importlib.util
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("registry", HERE / "reconcile_registry.py")
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--report", type=Path, default=HERE.parent / "B102_c8572eb9_dependencies.txt")
    parser.add_argument("--out", type=Path, default=HERE / "A_REGISTRY_NEGATIVE_CONTROLS.json")
    ns = parser.parse_args()
    report = ns.report.read_bytes()
    base = (HERE / "A_CORRESPONDENCE_DRAFT.md").read_bytes()
    addendum = (HERE / "A_ADDENDUM_B02_B023.md").read_bytes()
    d_raw = (HERE / "A_REVERSE_DELTA.json").read_bytes()
    d = json.loads(d_raw)
    def delta_mutate(change):
        x = copy.deepcopy(d)
        change(x["delta"])
        return json.dumps(x).encode()
    checks = {
        "positive_baseline": lambda: m.verify(report, base, addendum, d_raw),
        "report_hash_drift": lambda: m.verify(report + b"\n", base, addendum, d_raw),
        "historical_source_drift": lambda: m.verify(report, base + b"\n", addendum, d_raw),
        "duplicate_registered_name": lambda: m.reports(report + report.splitlines(keepends=True)[0]),
        "nonstandard_axiom": lambda: m.reports(b"'DSDFormal.Formation.bad' depends on axioms: [sorryAx]\n"),
        "missing_delta_locator": lambda: m.verify(report, base, addendum, delta_mutate(lambda x: x.pop("Remark 3.1"))),
        "unregistered_representative": lambda: m.verify(report, base, addendum, delta_mutate(lambda x: x["Remark 3.1"]["representatives"].append("B102.not_a_registered_theorem"))),
        "false_open_lean_link": lambda: m.verify(report, base, addendum, delta_mutate(lambda x: x["Corollary 7.2"]["representatives"].append("B102.stage_four_record_eq"))),
    }
    results = {}
    for name, f in checks.items():
        try:
            f()
        except ValueError as e:
            results[name] = {"outcome": "REJECTED", "reason": str(e)}
        else:
            results[name] = {"outcome": "ACCEPTED"}
    valid = results["positive_baseline"]["outcome"] == "ACCEPTED" and all(
        r["outcome"] == "REJECTED" for k, r in results.items() if k != "positive_baseline")
    ns.out.write_text(json.dumps({"status": "PASS" if valid else "FAIL", "cases": results}, sort_keys=True, indent=2) + "\n", encoding="utf-8")
    print("PASS: positive baseline + seven malformed inventories rejected" if valid else "FAIL")
    return 0 if valid else 1

if __name__ == "__main__":
    raise SystemExit(main())
