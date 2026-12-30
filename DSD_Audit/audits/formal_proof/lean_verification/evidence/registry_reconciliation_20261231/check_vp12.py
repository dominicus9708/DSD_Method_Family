#!/usr/bin/env python3
"""Separate draft-only dependency gate; never modifies the 535 registry."""
import pathlib,re,sys
expected={"DSDFormal.VP12Draft."+x for x in ("exists_exact_members","bounded_all_iff","bounded_exists_iff","neg_bounded_exists_iff","neg_bounded_all_iff","distinct_of_membership","singleton_subset_cases","singleton_family_exact")}
allowed={"propext","Classical.choice","Quot.sound"}
seen={}
for line in pathlib.Path(sys.argv[1]).read_text().splitlines():
    m=re.fullmatch(r"'([^']+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)",line)
    if not m:raise SystemExit("unexpected draft output: "+line)
    name,ds=m.groups()
    if name in seen:raise SystemExit("duplicate "+name)
    deps=set(ds.split(", ")) if ds else set()
    if deps-allowed:raise SystemExit("nonstandard dependencies: "+str(deps-allowed))
    seen[name]=deps
if set(seen)!=expected:raise SystemExit("draft report names mismatch")
print("VP12 DRAFT: 8 registered rule reports; standard Lean axioms only. Not part of active 535.")
