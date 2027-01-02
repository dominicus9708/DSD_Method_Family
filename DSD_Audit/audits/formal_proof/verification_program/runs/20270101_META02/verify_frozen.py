#!/usr/bin/env python3
"""Fail-closed frozen-535 audit gate. Does not execute Lean or prove paper equivalence."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import sys

MANIFEST_SHA = "c9bd79a069c444db4e1a392a957a33a022993eeaffa34dd0b4f1014021b96315"
BASE = Path("DSD_Audit/audits/formal_proof/lean_verification")
COUNT = 535
NAME = r"DSDFormal(?:\.[A-Za-z_][A-Za-z0-9_']*)+"
DIRECTIVE = re.compile(r"#print axioms (" + NAME + r")")
REPORT = re.compile(r"'(" + NAME + r")' (?:depends on axioms: \[([^\]]+)\]|does not depend on any axioms)")
STANDARD = {"propext", "Classical.choice", "Quot.sound"}

class GateError(Exception):
    def __init__(self, code, detail):
        self.code = code
        super().__init__(f"{code}: {detail}")

def need(condition, code, detail):
    if not condition:
        raise GateError(code, detail)

def sha(data):
    return hashlib.sha256(data).hexdigest()

def exact_lines(data, label):
    # No BOM, CRLF, control bytes, blank/trailing extra lines in strict reports.
    try:
        text = data.decode("utf-8", errors="strict")
    except UnicodeError as exc:
        raise GateError("ENCODING", label) from exc
    need(text.endswith("\n") and "\r" not in text and "\x00" not in text,
         "LINE_FORMAT", label)
    return text[:-1].split("\n")

def load_manifest(path):
    raw = path.read_bytes()
    need(sha(raw) == MANIFEST_SHA, "MANIFEST_PIN", str(path.name))
    m = json.loads(raw)
    need(m["schema"] == "dsd-meta02-frozen-baseline-v1", "MANIFEST_SCHEMA", "schema")
    rows = m["ordered_reports"]
    need(m["expected_count"] == COUNT == len(rows), "MANIFEST_COUNT", "historical 535")
    names = [r["name"] for r in rows]
    need(len(set(names)) == COUNT and all(re.fullmatch(NAME, n) for n in names),
         "MANIFEST_NAMES", "invalid or repeated declaration")
    need(len(m["source_sha256"]) == 35, "MANIFEST_SOURCES", "35 frozen files")
    return m

def parse_audit(data):
    names = []
    for n, line in enumerate(exact_lines(data, "Audit.lean"), 1):
        if not line or line.startswith("--") or re.fullmatch(r"import [A-Za-z0-9_.]+", line):
            continue
        m = DIRECTIVE.fullmatch(line)
        need(m is not None, "AUDIT_SYNTAX", f"line {n}")
        names.append(m[1])
    need(len(names) == len(set(names)), "AUDIT_DUPLICATE", "duplicate declaration")
    return names

def parse_log(data):
    rows, seen = [], set()
    for n, line in enumerate(exact_lines(data, "Lean log"), 1):
        m = REPORT.fullmatch(line)
        need(m is not None, "LOG_SYNTAX", f"line {n}")
        name, dep = m.groups()
        need(name not in seen, "LOG_DUPLICATE", f"line {n}: {name}")
        seen.add(name)
        dependencies = dep.split(", ") if dep is not None else []
        need(len(dependencies) == len(set(dependencies)) and set(dependencies) <= STANDARD,
             "LOG_DEPENDENCY", f"line {n}: {name}")
        rows.append({"name": name, "dependencies": dependencies})
    return rows

def compare_ordered(expected, observed, code):
    need(len(observed) == len(expected), code, f"expected {len(expected)} observed {len(observed)}")
    for i, (a, b) in enumerate(zip(expected, observed), 1):
        need(a == b, code, f"row {i}: {a!r} != {b!r}")

def verify(repo, report_path, manifest_path):
    m = load_manifest(manifest_path)
    base = repo / BASE
    rows = m["ordered_reports"]
    names = [r["name"] for r in rows]
    directives = parse_audit((base / "Audit.lean").read_bytes())
    compare_ordered(names, directives, "AUDIT_INVENTORY")
    observed = parse_log(report_path.read_bytes())
    compare_ordered(rows, observed, "REPORT_INVENTORY_OR_DEPENDENCY")
    # A name and axiom list alone cannot bind a proposition. Bind every
    # project Lean source and Lake inputs to the reviewed historical bytes.
    actual = {x.relative_to(base).as_posix() for x in (base / "DSDFormal").rglob("*.lean")}
    actual |= {"Audit.lean", "DSDFormal.lean", "lean-toolchain", "lakefile.toml", "lake-manifest.json"}
    need(actual == set(m["source_sha256"]), "SOURCE_INVENTORY", "project file set changed")
    for name, digest in m["source_sha256"].items():
        target = base / name
        need(target.is_file() and not target.is_symlink(), "SOURCE_MISSING", name)
        need(sha(target.read_bytes()) == digest, "SOURCE_PIN", name)
    need(sha(report_path.read_bytes()) == m["historical_log_sha256"], "LOG_PIN", "exact historical bytes")
    return {"status":"PASS_FROZEN_535_GATE", "registered":COUNT, "pinned_sources":len(actual),
            "manifest_sha256":MANIFEST_SHA, "report_sha256":m["historical_log_sha256"],
            "historical_commit":m["historical_commit"],
            "scope":"Source byte and strict report identity only; no Lean kernel execution, semantic correspondence, or future declaration approval."}

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--repo", type=Path, required=True)
    p.add_argument("--log", type=Path, required=True)
    p.add_argument("--manifest", type=Path, default=Path(__file__).with_name("FROZEN_535.json"))
    p.add_argument("--out", type=Path, required=True)
    a = p.parse_args()
    try:
        r = verify(a.repo, a.log, a.manifest)
    except (GateError, OSError, ValueError, KeyError, TypeError) as e:
        print(f"REJECT: {e}", file=sys.stderr)
        return 1
    a.out.write_text(json.dumps(r, indent=2, sort_keys=True)+"\n", encoding="utf-8")
    print(r["status"], r["registered"], "registrations,", r["pinned_sources"], "sources")
    return 0
if __name__ == "__main__":
    raise SystemExit(main())
