"""Fail closed for the explicitly registered theorem dependency reports."""
import re
import sys
from pathlib import Path

expected = set(re.findall(r"^#print axioms (\S+)$", Path("Audit.lean").read_text(), re.M))
log = Path(sys.argv[1]).read_text(encoding="utf-8")
allowed = {"propext", "Classical.choice", "Quot.sound"}
observed = {}
for m in re.finditer(r"'([^']+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)", log):
    name = m.group(1)
    if name in observed:
        raise SystemExit(f"duplicate report: {name}")
    observed[name] = {x.strip() for x in (m.group(2) or "").split(",") if x.strip()}
if set(observed) != expected:
    raise SystemExit(f"report mismatch: missing={expected-set(observed)}, extra={set(observed)-expected}")
for name, deps in observed.items():
    if deps - allowed:
        raise SystemExit(f"nonstandard dependency: {name}: {deps-allowed}")
print(f"AXIOM DEPENDENCY GATE: {len(expected)} registered theorem reports; allowed standard dependencies only.")
